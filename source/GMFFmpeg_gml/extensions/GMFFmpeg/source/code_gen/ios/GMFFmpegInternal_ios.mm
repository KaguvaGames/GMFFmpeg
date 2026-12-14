// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMFFmpegInternal_ios.h"
#import "native/GMFFmpegInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMFFmpegInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMFFmpegInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE__ffmpeg_is_supported
{
    return __EXT_NATIVE__ffmpeg_is_supported();
}
- (char*)__EXT_NATIVE__ffmpeg_get_version
{
    return __EXT_NATIVE__ffmpeg_get_version();
}
- (char*)__EXT_NATIVE__ffmpeg_get_license
{
    return __EXT_NATIVE__ffmpeg_get_license();
}
- (char*)__EXT_NATIVE__ffmpeg_get_configuration
{
    return __EXT_NATIVE__ffmpeg_get_configuration();
}
- (char*)__EXT_NATIVE__ffmpeg_last_error
{
    return __EXT_NATIVE__ffmpeg_last_error();
}
- (double)__EXT_NATIVE__ffmpeg_set_log_level:(double)level
{
    return __EXT_NATIVE__ffmpeg_set_log_level(level);
}
- (double)__EXT_NATIVE__ffmpeg_set_folders:(char*)save_folder arg1:(char*)included_folder
{
    return __EXT_NATIVE__ffmpeg_set_folders(save_folder, included_folder);
}
- (double)__EXT_NATIVE__ffmpeg_shutdown
{
    return __EXT_NATIVE__ffmpeg_shutdown();
}
- (double)__EXT_NATIVE__ffmpeg_get_open_count
{
    return __EXT_NATIVE__ffmpeg_get_open_count();
}
- (char*)__EXT_NATIVE__ffmpeg_find_video_encoder:(double)codec arg1:(double)hardware
{
    return __EXT_NATIVE__ffmpeg_find_video_encoder(codec, hardware);
}
- (char*)__EXT_NATIVE__ffmpeg_memory_file_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_memory_file_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_memory_file_free:(char*)path
{
    return __EXT_NATIVE__ffmpeg_memory_file_free(path);
}
- (double)__EXT_NATIVE__ffmpeg_player_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_player_open(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_player_close:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_close(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_play:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_play(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_pause:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_pause(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_state:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_get_state(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_seek:(double)player arg1:(double)seconds arg2:(double)accurate
{
    return __EXT_NATIVE__ffmpeg_player_seek(player, seconds, accurate);
}
- (double)__EXT_NATIVE__ffmpeg_player_step:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_step(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_position:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_get_position(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_duration:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_get_duration(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_set_playback_rate:(double)player arg1:(double)rate
{
    return __EXT_NATIVE__ffmpeg_player_set_playback_rate(player, rate);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_playback_rate:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_get_playback_rate(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_set_loop:(double)player arg1:(double)loop
{
    return __EXT_NATIVE__ffmpeg_player_set_loop(player, loop);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_loop:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_get_loop(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_set_volume:(double)player arg1:(double)volume
{
    return __EXT_NATIVE__ffmpeg_player_set_volume(player, volume);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_volume:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_get_volume(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_info:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ffmpeg_player_get_info(player, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_stats:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ffmpeg_player_get_stats(player, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_player_update:(double)player
{
    return __EXT_NATIVE__ffmpeg_player_update(player);
}
- (double)__EXT_NATIVE__ffmpeg_player_get_frame_info:(double)player arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ffmpeg_player_get_frame_info(player, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_player_read_frame:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_player_read_frame(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_player_read_frame_rgba:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_player_read_frame_rgba(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_probe:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_probe(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_thumbnail:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_thumbnail(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_image_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_image_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_image_free:(double)image
{
    return __EXT_NATIVE__ffmpeg_image_free(image);
}
- (double)__EXT_NATIVE__ffmpeg_audio_clip_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_audio_clip_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_audio_clip_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_audio_clip_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_audio_clip_free:(double)clip
{
    return __EXT_NATIVE__ffmpeg_audio_clip_free(clip);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_recorder_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_finish:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_finish(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_cancel:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_cancel(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_is_open:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_is_open(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_set_paused:(double)recorder arg1:(double)paused
{
    return __EXT_NATIVE__ffmpeg_recorder_set_paused(recorder, paused);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_is_frame_due:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_is_frame_due(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_get_pixel_format:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_get_pixel_format(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_get_width:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_get_width(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_get_height:(double)recorder
{
    return __EXT_NATIVE__ffmpeg_recorder_get_height(recorder);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_add_frame:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_recorder_add_frame(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_add_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_recorder_add_audio(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_mix_audio:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__ffmpeg_recorder_mix_audio(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__ffmpeg_recorder_get_stats:(double)recorder arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__ffmpeg_recorder_get_stats(recorder, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMFFmpeg_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMFFmpeg_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMFFmpeg_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMFFmpeg_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

