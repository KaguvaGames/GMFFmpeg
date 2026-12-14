// Reading whole files in the background: pictures at a time, sound tracks.
#pragma once

#include "ff_common.h"

namespace gmff {

struct Image
{
    int width = 0, height = 0;
    double time = 0;
    std::vector<std::uint8_t> data;      // rgba
};

struct Clip
{
    int rate = 0, channels = 0;
    std::vector<std::uint8_t> data;      // 16-bit samples
    double duration() const { return rate > 0 && channels > 0 ? static_cast<double>(data.size()) / (2.0 * channels * rate) : 0.0; }
};

// path: from resolveInput. maxW / maxH 0 = no limit
Err readThumbnail(const std::string& path, double seconds, int maxW, int maxH, const std::atomic<bool>& abort, Image& out, std::string& message);
Err readClip(const std::string& path, int rate, int channels, const std::atomic<bool>& abort, Clip& out, std::string& message);

}  // namespace gmff
