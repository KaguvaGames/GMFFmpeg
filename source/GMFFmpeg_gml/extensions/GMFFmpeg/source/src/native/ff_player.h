// One open video or audio file being played.
//
// Threads: the demux thread opens the file, reads packets, seeks, loops and sends the events; one thread decodes
// pictures and one decodes sound. The game thread only takes finished pictures (update). Every seek starts a new
// "serial": whatever still carries an older one is thrown away.
//
// Time: clock time never goes back while playing: each loop adds the file's length (Segment). Sound is the master clock;
// without sound (or after it ended) a steady clock goes on from the last known time.
#pragma once

#include "ff_audio.h"
#include "ff_common.h"

#include <condition_variable>
#include <deque>
#include <optional>
#include <thread>

namespace gmff {

using State = gm_enums::FFmpegPlayerState;
using Event = gm_enums::FFmpegPlayerEventType;

struct PlayerConfig
{
    std::string path, name;                   // what FFmpeg opens, what the game said
    bool autoplay = true, loop = false, video = true, audio = true;
    double volume = 1, rate = 1, start = 0, timeout = 15;
    gm_enums::FFmpegHardware hardware = gm_enums::FFmpegHardware::Auto;
    int audioTrack = -1, bufferFrames = 4;
    std::string headers;
};

class Player
{
public:
    Player(int id, PlayerConfig config, gm::wire::GMFunction callback);
    ~Player();                                // joins the threads: may block, see disposeLater
    void start();
    void silence();                           // no more events, no more sound (ffmpeg_player_close)

    void play();
    void pause();
    void seek(double seconds, bool accurate);
    int step();
    void setRate(double rate);
    void setLoop(bool loop) { loop_ = loop; }
    void setVolume(double v);

    State state();
    double position();
    double rate() const { return rate_; }
    bool loop() const { return loop_; }
    double volume() const { return volume_; }
    bool opened() const { return opened_; }
    gm_structs::FFmpegMediaInfo info();
    gm_structs::FFmpegPlayerStats stats();

    // Game thread
    int update();
    const Picture* current() const { return current_ ? current_.get() : nullptr; }
    int rotation() const { return rotation_; }
    int currentSerial() const { return shownCount_; }

private:
    enum class Kind { Data, Loop, End };
    struct Item
    {
        PacketPtr pkt;
        Kind kind = Kind::Data;
        int serial = 0;
        double offset = 0;                    // Loop: the next round's start on the clock
        double seconds = 0;
    };
    struct Queue
    {
        std::mutex m;
        std::condition_variable cv;
        std::deque<Item> q;
        std::size_t bytes = 0;
        double seconds = 0;
    };
    struct Seek { double time = 0; bool accurate = false; };
    using PicturePtr = std::unique_ptr<Picture>;

    void demuxMain();
    void videoMain();
    void audioMain();
    bool openStreams(std::string& message);
    bool openVideoDecoder(bool allowHardware);
    void push(Queue& q, Item&& item, double seconds);
    bool pop(Queue& q, Item& out);
    void flush(Queue& q);
    bool queuesFull();
    double queuedPacketSeconds();
    void doSeek(const Seek& s);
    bool loopBack();
    void pushEnd();
    void discardOthers();
    void tick();
    void send(Event type, double position, Err error = Err::Ok, const std::string& message = {}, bool withInfo = false);
    void failWith(Err e, const std::string& message);

    void showDecoded(AVFrame* frame, int serial, double& skip);
    void queuePicture(PicturePtr p, int serial);
    void recycle(PicturePtr p);               // picMutex_ held
    bool pushSound(std::vector<float>&& samples, double clock, double step, int serial);
    bool pushSilence(double from, double to, int serial);

    // Clock. running_ = playing, not waiting for data, not at the end; otherwise time stands at frozen_
    double master(double now);
    double masterLocked(double now);
    void updateRunning();
    double segmentStart(double clock);        // clockMutex_ held

    const int id_;
    PlayerConfig cfg_;
    gm::wire::GMFunction callback_;
    std::mutex callbackMutex_;
    std::atomic<bool> silent_{ false };
    double packSeconds_ = 0;                  // video thread: what the last picture took to fetch and pack
    std::string soundProblem_;                // demux thread: why it plays without sound

    std::atomic<bool> abort_{ false };
    std::thread demux_, videoThread_, audioThread_;
    Input in_;
    std::mutex inputMutex_;                   // reopening the file against reopening a decoder
    std::atomic<double> duration_{ 0.0 }, mediaStart_{ 0.0 };
    AVRational vTb_{ 0, 1 }, aTb_{ 0, 1 };
    gm_structs::FFmpegMediaInfo info_{};
    std::mutex infoMutex_;
    std::atomic<bool> opened_{ false }, failed_{ false }, ended_{ false }, buffering_{ false };
    std::atomic<bool> playing_{ false }, loop_{ false };
    std::atomic<double> rate_{ 1.0 }, volume_{ 1.0 };
    std::atomic<int> rotation_{ 0 };

    // demux
    std::mutex controlMutex_;
    std::condition_variable controlCv_;
    std::optional<Seek> seekRequest_;
    std::atomic<int> serial_{ 1 };
    std::atomic<double> skipUntil_{ -1.0 };   // accurate seeks: pictures and sound before this are decoded, not shown
    std::atomic<double> roundStart_{ 0.0 };   // clock offset of the round being read
    std::atomic<double> startClock_{ 0.0 };   // where the last seek went
    double roundEnd_ = 0;                     // the furthest media time seen in this round
    bool demuxEof_ = false;
    int vIndex_ = -1, aIndex_ = -1;
    Queue vq_, aq_;

    // video decoder
    CodecPtr vdec_;
    AVPixelFormat hwFormat_ = AV_PIX_FMT_NONE;
    AVBufferRef* hwDevice_ = nullptr;
    std::string vName_, aName_, hwUsed_;      // infoMutex_
    bool keepAlpha_ = false;
    SwsPtr sws_;
    FramePtr late_;                           // the last picture that came too late to be shown
    FramePtr skipped_;                        // the last picture an accurate seek passed over
    double vOffset_ = 0, vNext_ = 0, vFrameDur_ = 1.0 / 30.0, lateNext_ = 0;
    bool vShown_ = false;
    std::atomic<bool> videoDone_{ false }, audioDone_{ false };
    std::atomic<int> decoded_{ 0 }, dropped_{ 0 }, shown_{ 0 };
    std::atomic<double> decodeMs_{ 0 }, syncOffset_{ 0 };

    // pictures
    std::mutex picMutex_;
    std::condition_variable picCv_;
    std::deque<PicturePtr> pictures_;
    std::vector<PicturePtr> sparePictures_;
    double lastQueuedEnd_ = 0;                // clock time when the last queued picture is over
    PicturePtr current_;                      // game thread
    int shownCount_ = 0;
    bool showNext_ = true;                    // paused: show one picture anyway (after opening, seeking, step)
    std::atomic<bool> stepped_{ false };

    // audio decoder
    CodecPtr adec_;
    std::shared_ptr<AudioSource> sound_;
    bool soundAttached_ = false;

    // clock
    std::mutex clockMutex_;
    double frozen_ = 0, anchorClock_ = 0, anchorTime_ = 0;
    bool running_ = false;
    std::atomic<bool> waiting_{ true };       // nothing decoded yet since the last seek
    std::vector<double> rounds_{ 0.0 };       // clock starts of the rounds (loops), ascending
    std::size_t roundsPassed_ = 0;
    bool seekPending_ = false;
    std::atomic<bool> seekAccurate_{ false };
    double starvedSince_ = 0;
};

}  // namespace gmff
