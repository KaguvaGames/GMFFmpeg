// Apple platforms: miniaudio reaches CoreAudio / AVFoundation through Objective-C, so its implementation is compiled
// as Objective-C++ here (Xcode picks the language from the file extension, not from compile flags).
#include "../native/ff_miniaudio.cpp"
