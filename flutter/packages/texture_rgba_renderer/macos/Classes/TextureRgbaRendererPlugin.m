#import "TextureRgbaRendererPlugin.h"

#import <CoreVideo/CoreVideo.h>

@interface RustViewerPixelTexture : NSObject <FlutterTexture>
@property(nonatomic, weak) id<FlutterTextureRegistry> registry;
@property(nonatomic) int64_t textureId;
- (void)submit:(const uint8_t *)bytes length:(int)length width:(int)width
        height:(int)height alignment:(int)alignment;
- (void)stop;
@end

@implementation RustViewerPixelTexture {
  NSLock *_lock;
  CVPixelBufferRef _latest;
  CVPixelBufferPoolRef _pool;
  size_t _width;
  size_t _height;
  BOOL _closed;
  BOOL _notificationPending;
}

- (instancetype)init {
  self = [super init];
  if (self) _lock = [[NSLock alloc] init];
  return self;
}

- (void)dealloc {
  if (_latest) CVPixelBufferRelease(_latest);
  if (_pool) CVPixelBufferPoolRelease(_pool);
}

- (CVPixelBufferRef)copyPixelBuffer {
  [_lock lock];
  CVPixelBufferRef frame = _latest ? CVPixelBufferRetain(_latest) : NULL;
  [_lock unlock];
  return frame;
}

- (void)stop {
  [_lock lock];
  _closed = YES;
  [_lock unlock];
}

- (void)submit:(const uint8_t *)bytes length:(int)length width:(int)width
        height:(int)height alignment:(int)alignment {
  if (!bytes || length <= 0 || width <= 0 || height <= 0 || alignment <= 0 ||
      width > length / 4) return;
  const size_t rowBytes = (size_t)width * 4;
  const size_t stride = rowBytes + (alignment - rowBytes % alignment) % alignment;
  if (stride > (size_t)length / height) return;

  [_lock lock];
  if (_closed) {
    [_lock unlock];
    return;
  }
  if (!_pool || _width != (size_t)width || _height != (size_t)height) {
    if (_pool) CVPixelBufferPoolRelease(_pool);
    _pool = NULL;
    NSDictionary *attributes = @{
      (__bridge NSString *)kCVPixelBufferWidthKey: @(width),
      (__bridge NSString *)kCVPixelBufferHeightKey: @(height),
      (__bridge NSString *)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_32BGRA),
      (__bridge NSString *)kCVPixelBufferMetalCompatibilityKey: @YES,
      (__bridge NSString *)kCVPixelBufferOpenGLCompatibilityKey: @YES,
      (__bridge NSString *)kCVPixelBufferIOSurfacePropertiesKey: @{},
    };
    CVPixelBufferPoolCreate(kCFAllocatorDefault, NULL,
                           (__bridge CFDictionaryRef)attributes, &_pool);
    _width = width;
    _height = height;
  }

  CVPixelBufferRef frame = NULL;
  if (!_pool || CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, _pool, &frame)
                    != kCVReturnSuccess) {
    [_lock unlock];
    return;
  }
  if (CVPixelBufferLockBaseAddress(frame, 0) != kCVReturnSuccess) {
    CVPixelBufferRelease(frame);
    [_lock unlock];
    return;
  }
  uint8_t *destination = CVPixelBufferGetBaseAddress(frame);
  const size_t destinationStride = CVPixelBufferGetBytesPerRow(frame);
  for (int y = 0; y < height; ++y) {
    memcpy(destination + y * destinationStride, bytes + y * stride, rowBytes);
  }
  CVPixelBufferUnlockBaseAddress(frame, 0);
  if (_latest) CVPixelBufferRelease(_latest);
  _latest = frame;
  const BOOL notify = !_notificationPending;
  _notificationPending = YES;
  [_lock unlock];

  if (notify) {
    __weak RustViewerPixelTexture *weakTexture = self;
    dispatch_async(dispatch_get_main_queue(), ^{ [weakTexture notifyFlutter]; });
  }
}

- (void)notifyFlutter {
  [_lock lock];
  _notificationPending = NO;
  const BOOL active = !_closed;
  [_lock unlock];
  if (active) [self.registry textureFrameAvailable:self.textureId];
}

@end

static NSMutableDictionary<NSNumber *, RustViewerPixelTexture *> *ActiveTextures(void) {
  static NSMutableDictionary<NSNumber *, RustViewerPixelTexture *> *textures;
  static dispatch_once_t once;
  dispatch_once(&once, ^{ textures = [[NSMutableDictionary alloc] init]; });
  return textures;
}

static RustViewerPixelTexture *FindTexture(NSNumber *handle) {
  NSMutableDictionary *textures = ActiveTextures();
  @synchronized (textures) {
    return textures[handle];
  }
}

static RustViewerPixelTexture *RemoveTexture(NSNumber *handle) {
  NSMutableDictionary *textures = ActiveTextures();
  @synchronized (textures) {
    RustViewerPixelTexture *texture = textures[handle];
    [textures removeObjectForKey:handle];
    [texture stop];
    return texture;
  }
}

@implementation TextureRgbaRendererPlugin {
  __weak id<FlutterTextureRegistry> _registry;
  NSMutableDictionary<NSNumber *, NSNumber *> *_handles;
}

+ (void)registerWithRegistrar:(id<FlutterPluginRegistrar>)registrar {
  TextureRgbaRendererPlugin *plugin = [[self alloc] init];
  plugin->_registry = registrar.textures;
  plugin->_handles = [[NSMutableDictionary alloc] init];
  FlutterMethodChannel *channel = [FlutterMethodChannel
      methodChannelWithName:@"texture_rgba_renderer" binaryMessenger:registrar.messenger];
  [registrar addMethodCallDelegate:plugin channel:channel];
}

- (void)dealloc {
  for (NSNumber *handle in _handles.allValues) RemoveTexture(handle);
}

- (void)handleMethodCall:(FlutterMethodCall *)call result:(FlutterResult)result {
  NSNumber *key = [call.arguments isKindOfClass:NSDictionary.class] ? call.arguments[@"key"] : nil;
  if (![key isKindOfClass:NSNumber.class]) {
    result([FlutterError errorWithCode:@"invalid_key" message:@"An integer texture key is required"
                               details:nil]);
    return;
  }
  NSNumber *handle = _handles[key];
  if ([call.method isEqualToString:@"createTexture"]) {
    if (handle) {
      result(@(-1));
      return;
    }
    RustViewerPixelTexture *texture = [[RustViewerPixelTexture alloc] init];
    texture.registry = _registry;
    texture.textureId = [_registry registerTexture:texture];
    if (texture.textureId <= 0) {
      result(@(-1));
      return;
    }
    static uintptr_t nextHandle = 1;
    NSMutableDictionary *textures = ActiveTextures();
    @synchronized (textures) {
      handle = @(nextHandle++);
      textures[handle] = texture;
    }
    _handles[key] = handle;
    result(@(texture.textureId));
  } else if ([call.method isEqualToString:@"getTexturePtr"]) {
    result(handle ?: @0);
  } else if ([call.method isEqualToString:@"closeTexture"]) {
    if (handle) {
      RustViewerPixelTexture *texture = RemoveTexture(handle);
      [_handles removeObjectForKey:key];
      [_registry unregisterTexture:texture.textureId];
    }
    result(@(handle != nil));
  } else {
    result(FlutterMethodNotImplemented);
  }
}

@end

__attribute__((visibility("default"), used))
void FlutterRgbaRendererPluginOnRgba(void *handle, const uint8_t *bytes,
                                    int length, int width, int height,
                                    int alignment) {
  @autoreleasepool {
    RustViewerPixelTexture *texture = FindTexture(@((uintptr_t)handle));
    [texture submit:bytes length:length width:width height:height alignment:alignment];
  }
}
