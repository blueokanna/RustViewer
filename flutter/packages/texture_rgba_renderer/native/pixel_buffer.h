#ifndef RUSTVIEWER_PIXEL_BUFFER_H_
#define RUSTVIEWER_PIXEL_BUFFER_H_

#include <cstddef>
#include <cstdint>
#include <cstring>
#include <memory>
#include <mutex>
#include <unordered_map>
#include <vector>

namespace rustviewer {

struct PixelFrame {
  std::vector<uint8_t> pixels;
  size_t width = 0;
  size_t height = 0;
};

class PixelBuffer {
 public:
  bool Submit(const uint8_t* data, int length, int width, int height,
              int alignment) {
    if (!data || length <= 0 || width <= 0 || height <= 0 || alignment <= 0 ||
        width > length / 4) {
      return false;
    }
    const size_t row_bytes = static_cast<size_t>(width) * 4;
    const size_t padding = (alignment - row_bytes % alignment) % alignment;
    const size_t stride = row_bytes + padding;
    if (stride > static_cast<size_t>(length) / height) return false;

    std::lock_guard<std::mutex> lock(mutex_);
    if (!spare_ || spare_.use_count() != 1) spare_ = std::make_shared<PixelFrame>();
    spare_->width = width;
    spare_->height = height;
    spare_->pixels.resize(row_bytes * height);
    if (row_bytes == stride) {
      std::memcpy(spare_->pixels.data(), data, spare_->pixels.size());
    } else {
      for (int y = 0; y < height; ++y) {
        std::memcpy(spare_->pixels.data() + y * row_bytes, data + y * stride,
                    row_bytes);
      }
    }
    latest_.swap(spare_);
    return true;
  }

  std::shared_ptr<const PixelFrame> Latest() {
    std::lock_guard<std::mutex> lock(mutex_);
    return latest_;
  }

 private:
  std::mutex mutex_;
  std::shared_ptr<PixelFrame> latest_;
  std::shared_ptr<PixelFrame> spare_;
};

// The C ABI transports an opaque handle in a pointer-sized slot. A late frame
// after removal cannot access a freed texture or reach a newer registration.
template <class Texture>
class TextureHandles {
 public:
  uintptr_t Insert(std::shared_ptr<Texture> texture) {
    std::lock_guard<std::mutex> lock(mutex_);
    const auto handle = next_++;
    active_.emplace(handle, std::move(texture));
    return handle;
  }

  std::shared_ptr<Texture> Find(uintptr_t handle) {
    std::lock_guard<std::mutex> lock(mutex_);
    const auto entry = active_.find(handle);
    return entry == active_.end() ? nullptr : entry->second;
  }

  void Remove(uintptr_t handle) {
    std::lock_guard<std::mutex> lock(mutex_);
    active_.erase(handle);
  }

 private:
  std::mutex mutex_;
  uintptr_t next_ = 1;
  std::unordered_map<uintptr_t, std::shared_ptr<Texture>> active_;
};

}  // namespace rustviewer

#endif  // RUSTVIEWER_PIXEL_BUFFER_H_
