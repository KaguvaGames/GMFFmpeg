// GMFFmpeg's sound output (one miniaudio device for every player) and sound capture for recorders.
#pragma once

#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

namespace gmff {

constexpr int kOutRate = 48000;       // the device's and every player's mixing rate, stereo float

// Decoded sound of one player, on its way to the device. Its position is the player's clock.
class AudioSource
{
public:
    // Sound for the clock times [clock, clock + frames * step). step: media seconds per output frame (rate / 48000)
    void push(std::vector<float>&& samples, double clock, double step);
    void clear();                     // after a seek: drops everything; the clock is unknown until new sound plays
    void setPlaying(bool playing);
    void setVolume(double v);
    void setFinished(bool finished);  // no more sound is coming: running dry is not an underrun

    double queuedSeconds() const;     // seconds of output ready
    bool empty() const;
    int underruns() const;
    bool front(double& clock) const;  // clock time of the first frame waiting
    // What is heard at this moment. false before the first sound after a clear
    bool clock(double now, double& out) const;

    // Device thread: adds frames stereo samples to out. latency: seconds until they are heard
    void mix(float* out, int frames, double now, double latency);
    // Takes an empty buffer to fill (avoids allocating on every push)
    std::vector<float> recycled();

private:
    struct Chunk
    {
        std::vector<float> samples;
        std::size_t pos = 0;          // in frames
        double clock = 0, step = 0;
    };
    mutable std::mutex m_;
    std::deque<Chunk> q_;
    std::vector<std::vector<float>> spare_;
    std::int64_t frames_ = 0;
    bool playing_ = false, finished_ = false, starved_ = false, valid_ = false;
    float volume_ = 1, gain_ = 0;
    double next_ = 0, step_ = 0;      // clock of the next frame to mix, and the rate there
    double mixedAt_ = 0, ahead_ = 0;  // when mix last ran, and how far (output seconds) next_ is ahead of the ears then
    int underruns_ = 0;
};

// Adds a source to the device (opens it for the first one). false: no device, message says why
bool audioAttach(const std::shared_ptr<AudioSource>& source, std::string& message);
void audioDetach(const std::shared_ptr<AudioSource>& source);
void audioShutdown();

// Sound coming in: the game's own output (Windows, process loopback) or the microphone
class AudioCapture
{
public:
    using Sink = std::function<void(const float* samples, int frames)>;
    AudioCapture();
    ~AudioCapture();
    // channels / rate: what the sink gets
    bool start(bool microphone, int rate, int channels, Sink sink, std::string& message);
    void stop();

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace gmff
