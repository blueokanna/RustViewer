Pod::Spec.new do |s|
  s.name = 'texture_rgba_renderer'
  s.version = '1.0.0'
  s.summary = 'RustViewer pixel-buffer textures for Flutter desktop.'
  s.homepage = 'https://github.com/blueokanna/RustViewer'
  s.license = 'AGPL-3.0-only'
  s.author = 'RustViewer contributors'
  s.source = { :path => '.' }
  s.source_files = 'Classes/*.{h,m}'
  s.public_header_files = 'Classes/TextureRgbaRendererPlugin.h'
  s.dependency 'FlutterMacOS'
  s.framework = 'CoreVideo'
  s.platform = :osx, '10.14'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
