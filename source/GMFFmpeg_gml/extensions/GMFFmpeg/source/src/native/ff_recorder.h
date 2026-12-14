// Writes one video, sound or GIF file.
//
// The game thread only copies pictures and sound in; one worker thread opens the encoders, encodes and writes. All
// sound goes through one mixer (a timeline of samples from the start of the file), so a stream, single sounds and a
// capture device can be used together.
#pragma once

#include "ff_audio.h"
#include "ff_common.h"

#include <condition_variable>
#include <deque>
#include <thread>
#include <utility>

namespace gmff {

using VCodec = gm_enums::FFmpegVideoCodec;
using ACodec = gm_enums::FFmpegAudioCodec;
using Hw = gm_enums::FFmpegHardware;

struct RecorderConfig
{
    std::string path;                          // absolute
    int width = 0, height = 0;                 // 0 x 0: sound only
    double fps = 30;
    VCodec videoCodec = VCodec::Auto;
    ACodec audioCodec = ACodec::None;          // None: no sound track
    int videoBitrate = 0, audioBitrate = 0;    // bits per second, 0 = default
    int keyframes = 0, sampleRate = 48000, channels = 2, queue = 12;
    Hw hardware = Hw::Auto;
    bool alpha = false, realtime = true, gifLocal = false;
    gm_enums::FFmpegAudioCapture capture = gm_enums::FFmpegAudioCapture::None;
    std::string title;
};

// ----- ff_encoders.cpp -------------------------------------------------------------------------------------------------
struct Candidate
{
    const char* name;
    bool hardware;
    std::vector<std::pair<const char*, const char*>> options;
    AVPixelFormat format;
};

// Checks the options against the file type and fills in the automatic ones. Ok or the error, with a message
Err prepareRecorder(RecorderConfig& c, std::string& message);
// "" = none here
std::string findVideoEncoder(VCodec codec, Hw hardware);
// The encoders to try for a codec, best first
std::vector<Candidate> candidates(VCodec codec, Hw hw, bool realtime, bool alpha);
CodecPtr openCandidate(const Candidate& c, const RecorderConfig& cfg, VCodec codec, bool globalHeader, int& err);
// Tries the encoder with one picture, once; the answer is remembered
bool encoderWorks(const Candidate& c, VCodec codec);
AVRational rateOf(double fps);
AVCodecID codecIdOf(VCodec c);
const char* audioEncoderName(ACodec c);
const char* muxerForPath(const std::string& path);   // nullptr = unknown extension
SwrPtr makeSwr(int inRate, int inChannels, AVSampleFormat inFormat, int outRate, int outChannels, AVSampleFormat outFormat);

// ----- ff_recorder.cpp -------------------------------------------------------------------------------------------------
class Recorder
{
public:
    using Event = gm_enums::FFmpegRecorderEventType;

    Recorder(int id, RecorderConfig config, gm::wire::GMFunction callback);
    ~Recorder();                               // completes the file when nobody finished it
    void start();
    void finish();
    void cancel();
    void silence();
    bool over() const { return over_; }        // the worker is done: the handle can go

    void setPaused(bool paused);
    bool frameDue();
    int addFrame(const std::uint8_t* data, std::size_t bytes, PixFmt format);
    int addAudio(const std::uint8_t* data, int bytes, gm_enums::FFmpegSampleFormat format, int rate, int channels);
    int mixAudio(const std::uint8_t* data, int bytes, gm_enums::FFmpegSampleFormat format, int rate, int channels, double gain, double delay);
    PixFmt wantedFormat() const { return wanted_; }
    int width() const { return cfg_.width; }
    int height() const { return cfg_.height; }
    gm_structs::FFmpegRecorderStats stats();

private:
    struct Frame
    {
        std::vector<std::uint8_t> data;
        PixFmt format = PixFmt::Rgba;
        std::int64_t index = 0;
    };

    void run();
    Err open(std::string& message);
    Err openVideo(std::string& message);
    Err openAudio(std::string& message);
    int flushAll();
    bool isCancelled();
    int encodeFrame(Frame& f);
    int encodePicture(const AVFrame* picture);      // nullptr: the end
    int encodeAudio(std::int64_t until, bool last);
    int writePackets(AVCodecContext* enc, AVStream* st);
    int gifGraph(bool local);
    int gifPull();
    int gifPush(const Frame& f);
    double mediaTime();                             // seconds in the file now (realtime) or by the pictures added
    double mediaTimeLocked(double now);
    int acceptSound(int bytes, gm_enums::FFmpegSampleFormat format, int rate, int channels, int& frames, double& now);
    void mixIn(const float* samples, std::int64_t frames, std::int64_t at, float gain);   // audioMutex_ held
    void capture(const float* samples, int frames);
    void send(Event type, Err error = Err::Ok, const std::string& message = {});
    std::int64_t audioLimit(bool last);

    const int id_;
    RecorderConfig cfg_;
    const bool hasVideo_, gifFile_;
    gm::wire::GMFunction callback_;
    std::mutex callbackMutex_;
    std::atomic<bool> silent_{ false }, over_{ false }, failed_{ false };
    std::thread thread_;
    PixFmt wanted_ = PixFmt::PackedI420;

    // game thread <-> worker
    std::mutex m_;
    std::condition_variable cv_;
    std::deque<Frame> queue_;
    std::vector<std::vector<std::uint8_t>> spare_;
    bool opened_ = false, finishing_ = false, cancelled_ = false, paused_ = false;
    double startTime_ = 0, pausedAt_ = 0, endTime_ = 0;
    std::int64_t lastIndex_ = -1;
    std::atomic<int> encoded_{ 0 }, dropped_{ 0 };
    int videoPackets_ = 0;                  // worker thread
    std::atomic<double> encodeMs_{ 0 }, bytes_{ 0 };

    // sound timeline (interleaved float, config rate and channels); positions count from the start of the file
    std::mutex audioMutex_;
    std::vector<float> mix_;
    std::int64_t mixBase_ = 0;                      // position of mix_[0]: everything before is encoded
    std::int64_t streamPos_ = -1, capturePos_ = -1, mixEnd_ = 0;
    SwrPtr streamSwr_;
    int streamRate_ = 0, streamChannels_ = 0, streamFormat_ = -1;
    AudioCapture capture_;

    // worker
    AVFormatContext* fmt_ = nullptr;
    bool headerWritten_ = false;
    CodecPtr venc_, aenc_;
    AVStream *vst_ = nullptr, *ast_ = nullptr;
    SwsPtr sws_;
    FramePtr picture_, sound_;
    PacketPtr packet_;
    SwrPtr encSwr_;
    std::int64_t audioPts_ = 0;
    int writeError_ = 0;
    bool hardware_ = false;
    std::string videoName_, audioName_;
    GraphPtr gif_;
    AVFilterContext *gifIn_ = nullptr, *gifOut_ = nullptr;
    std::deque<Frame> gifHeld_;
    std::size_t gifHeldBytes_ = 0;
};

}  // namespace gmff
