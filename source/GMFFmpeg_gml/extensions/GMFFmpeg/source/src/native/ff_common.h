// GMFFmpeg: what the player, the recorder and the file functions share.
#pragma once

#include "native/GMFFmpegInternal_native.h"

#include <atomic>
#include <chrono>
#include <cstdint>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4244 4267)
#endif
extern "C" {
#include <libavcodec/avcodec.h>
#include <libavfilter/avfilter.h>
#include <libavfilter/buffersink.h>
#include <libavfilter/buffersrc.h>
#include <libavformat/avformat.h>
#include <libavutil/audio_fifo.h>
#include <libavutil/channel_layout.h>
#include <libavutil/display.h>
#include <libavutil/hwcontext.h>
#include <libavutil/imgutils.h>
#include <libavutil/mathematics.h>
#include <libavutil/opt.h>
#include <libavutil/pixdesc.h>
#include <libswresample/swresample.h>
#include <libswscale/swscale.h>
}
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

#define GMFFMPEG_VERSION "1.0.0"

namespace gmff {

using Err = gm_enums::FFmpegError;
using PixFmt = gm_enums::FFmpegPixelFormat;

// Seconds on a clock that never goes back
inline double nowSeconds()
{
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// Stores the text for ffmpeg_last_error and returns the error as a number
int fail(Err e, const std::string& message);
std::string lastError();

// FFmpeg's words for an AVERROR
std::string avText(int averror);
// The FFmpegError that fits an AVERROR
Err mapError(int averror, Err fallback);

// ----- names and files ------------------------------------------------------------------------------------------------
void setFolders(std::string_view save, std::string_view included);
bool isUrl(std::string_view path);
// What to give FFmpeg for a path the game passed. "" when a local file does not exist
std::string resolveInput(std::string_view path);
// An absolute path for a file to write; its folder is created
std::string resolveOutput(std::string_view path);

using Bytes = std::shared_ptr<const std::vector<std::uint8_t>>;
std::string memoryFileCreate(const std::uint8_t* data, std::size_t size, std::string_view name);
bool memoryFileFree(std::string_view path);
void memoryFileClear();

// ----- smart pointers -------------------------------------------------------------------------------------------------
struct FrameDel { void operator()(AVFrame* f) const { av_frame_free(&f); } };
struct PacketDel { void operator()(AVPacket* p) const { av_packet_free(&p); } };
struct CodecDel { void operator()(AVCodecContext* c) const { avcodec_free_context(&c); } };
struct SwsDel { void operator()(SwsContext* s) const { sws_freeContext(s); } };
struct SwrDel { void operator()(SwrContext* s) const { swr_free(&s); } };
struct GraphDel { void operator()(AVFilterGraph* g) const { avfilter_graph_free(&g); } };
using FramePtr = std::unique_ptr<AVFrame, FrameDel>;
using PacketPtr = std::unique_ptr<AVPacket, PacketDel>;
using CodecPtr = std::unique_ptr<AVCodecContext, CodecDel>;
using SwsPtr = std::unique_ptr<SwsContext, SwsDel>;
using SwrPtr = std::unique_ptr<SwrContext, SwrDel>;
using GraphPtr = std::unique_ptr<AVFilterGraph, GraphDel>;

// ----- an open media file ---------------------------------------------------------------------------------------------
class Input
{
public:
    Input() = default;
    ~Input() { close(); }
    Input(const Input&) = delete;
    Input& operator=(const Input&) = delete;

    // Opens and reads the headers. abortFlag stops a blocked read; timeout: seconds without data
    Err open(const std::string& path, std::string& message, const std::atomic<bool>* abortFlag, double timeout, const std::string& headers = {});
    void close();
    // av_read_frame with the timeout
    int read(AVPacket* pkt);
    // To a time in seconds from the file's start, to the full picture before it
    int seek(double seconds);
    // Opens the same file again from the start (formats that cannot seek)
    Err reopen(std::string& message);

    AVFormatContext* fmt() const { return fmt_; }
    double startTime() const { return start_; }
    double duration() const;
    bool seekable() const;
    bool network() const { return network_; }
    int videoStream() const;                 // the main pictures (never a cover image), -1 = none
    int coverStream() const;                 // an attached picture, -1 = none
    std::vector<int> audioStreams() const;
    int defaultAudioStream() const;
    gm_structs::FFmpegMediaInfo info() const;

private:
    static int interrupt(void* self);
    static int memRead(void* self, std::uint8_t* buf, int size);
    static std::int64_t memSeek(void* self, std::int64_t offset, int whence);

    AVFormatContext* fmt_ = nullptr;
    AVIOContext* io_ = nullptr;
    Bytes data_;
    std::size_t pos_ = 0;
    std::string path_, headers_;
    const std::atomic<bool>* abort_ = nullptr;
    double timeout_ = 15, deadline_ = 0, start_ = 0;
    bool network_ = false;
};

int rotationOf(const AVStream* st);          // degrees clockwise: 0, 90, 180, 270
bool streamHasAlpha(const AVStream* st);

// Opens a decoder on the CPU (hwDevice == nullptr) or with a hardware device; hwFormat must outlive it
CodecPtr openDecoder(const AVStream* st, const AVCodec* codec, AVBufferRef* hwDevice, AVPixelFormat* hwFormat, int& err);
const AVCodec* softwareDecoder(const AVStream* st);

// ----- pictures ready for GameMaker ------------------------------------------------------------------------------------
struct Picture
{
    PixFmt format = PixFmt::Rgba;
    int width = 0, height = 0;               // picture pixels
    int stride = 0, rows = 0;                // the packed rgba8 surface is stride / 4 x rows
    std::vector<std::uint8_t> data;
    double yOffset = 0, yScale = 1, rv = 0, gu = 0, gv = 0, bu = 0;
    double pts = 0, duration = 0;            // seconds in the file
    double clock = 0;                        // seconds on the player's clock (loops add up)
    int serial = 0;

    bool sameLayout(const Picture& o) const
    {
        return format == o.format && width == o.width && height == o.height && yOffset == o.yOffset && rv == o.rv && bu == o.bu;
    }
};

// The sizes of a picture of a format (data is resized)
void layoutPicture(Picture& p, PixFmt format, int width, int height);
// Any decoded frame (in system memory) to the layout that needs the least work. 0 or an AVERROR
int packPicture(const AVFrame* f, bool keepAlpha, SwsPtr& sws, Picture& out);
// RGBA, scaled; rotation in degrees clockwise is applied (width x height are the turned sizes)
bool pictureToRgba(const Picture& p, int rotation, int width, int height, std::uint8_t* out);
// An AVFrame view of packed bytes (no copy, not reference counted)
void viewPacked(AVFrame* f, PixFmt format, int width, int height, const std::uint8_t* data);

// ----- background work -------------------------------------------------------------------------------------------------
// Small jobs (probe, thumbnail, sound tracks) on two worker threads
void runJob(std::function<void(const std::atomic<bool>& abort)> job);
// Destroying something that may block (a player waiting for the network) away from the game thread
void disposeLater(std::function<void()> work);
void stopJobs();

}  // namespace gmff
