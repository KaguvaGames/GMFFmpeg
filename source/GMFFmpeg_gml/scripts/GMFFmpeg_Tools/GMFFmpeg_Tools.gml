// GMFFmpeg_Tools: surfaces, buffers and sounds on top of the GMFFmpeg functions. Most games only need these.
//
//   Create:  player = ffmpeg_player_open(ffmpeg_included_file("intro.mp4"), undefined, function(_event) { });
//   Draw:    ffmpeg_player_draw(player, 0, 0, room_width, room_height);
//   CleanUp: ffmpeg_player_close(player);
//
// Everything made here for a player or recorder (surfaces, buffers) is freed by itself soon after it closes.

#region state and housekeeping

/// @ignore
function __ffmpeg_tools()
{
    static _state = undefined;
    if (_state != undefined) return _state;
    _state = {
        players: {},          // player -> view
        recorders: {},        // recorder -> view
        memory: [],           // { player, path }: memory files to free once the player has them
        included: {},         // name -> path
        sweep: undefined,
        swap_set: undefined,  // true: bytes written with buffer_set_surface come out with red and blue exchanged
        swap_get: undefined,  // the same for buffer_get_surface
        yuv: {
            size: shader_get_uniform(shd_ffmpeg_yuv, "u_size"), packed: shader_get_uniform(shd_ffmpeg_yuv, "u_packed"),
            stride: shader_get_uniform(shd_ffmpeg_yuv, "u_stride"), layout: shader_get_uniform(shd_ffmpeg_yuv, "u_layout"),
            luma: shader_get_uniform(shd_ffmpeg_yuv, "u_luma"), chroma: shader_get_uniform(shd_ffmpeg_yuv, "u_chroma"),
            swap: shader_get_uniform(shd_ffmpeg_yuv, "u_swap"),
        },
        pack: {
            size: shader_get_uniform(shd_ffmpeg_pack, "u_size"), packed: shader_get_uniform(shd_ffmpeg_pack, "u_packed"),
            stride: shader_get_uniform(shd_ffmpeg_pack, "u_stride"), swap: shader_get_uniform(shd_ffmpeg_pack, "u_swap"),
        },
    };
    return _state;
}

/// @desc Surfaces hold red, green, blue, alpha in memory on some platforms and blue first on others: finds out once
/// @ignore
function __ffmpeg_tools_calibrate()
{
    var _s = __ffmpeg_tools();
    if (_s.swap_set != undefined) return;
    var _surf = surface_create(4, 4), _buf = buffer_create(64, buffer_fixed, 1);
    for (var _i = 0; _i < 16; _i++) buffer_write(_buf, buffer_u32, 0xFF0000FF);   // bytes 255, 0, 0, 255
    buffer_set_surface(_buf, _surf, 0);
    _s.swap_set = colour_get_red(surface_getpixel(_surf, 1, 1)) < 128;
    surface_set_target(_surf);
    draw_clear_alpha(c_red, 1);
    surface_reset_target();
    buffer_get_surface(_buf, _surf, 0);
    _s.swap_get = buffer_peek(_buf, 0, buffer_u8) < 128;
    buffer_delete(_buf);
    surface_free(_surf);
}

/// @ignore
function __ffmpeg_tools_free_view(_view)
{
    if (surface_exists(_view.surface)) surface_free(_view.surface);
    if (surface_exists(_view.packed)) surface_free(_view.packed);
    if (_view.buffer >= 0 && buffer_exists(_view.buffer)) buffer_delete(_view.buffer);
}

/// @desc Once a second: frees what belongs to players and recorders that are gone
/// @ignore
function __ffmpeg_tools_sweep()
{
    var _s = __ffmpeg_tools();
    var _ids = struct_get_names(_s.players);
    for (var _i = 0; _i < array_length(_ids); _i++)
    {
        if (ffmpeg_player_get_state(real(_ids[_i])) != FFmpegPlayerState.Closed) continue;
        __ffmpeg_tools_free_view(_s.players[$ _ids[_i]]);
        struct_remove(_s.players, _ids[_i]);
    }
    _ids = struct_get_names(_s.recorders);
    for (var _i = 0; _i < array_length(_ids); _i++)
    {
        if (ffmpeg_recorder_is_open(real(_ids[_i]))) continue;
        __ffmpeg_tools_free_view(_s.recorders[$ _ids[_i]]);
        struct_remove(_s.recorders, _ids[_i]);
    }
    for (var _i = array_length(_s.memory) - 1; _i >= 0; _i--)
    {
        if (ffmpeg_player_get_state(_s.memory[_i].player) == FFmpegPlayerState.Opening) continue;
        ffmpeg_memory_file_free(_s.memory[_i].path);
        array_delete(_s.memory, _i, 1);
    }
}

/// @ignore
function __ffmpeg_tools_watch()
{
    var _s = __ffmpeg_tools();
    if (_s.sweep != undefined) return;
    _s.sweep = time_source_create(time_source_global, 1, time_source_units_seconds, __ffmpeg_tools_sweep, [], -1);
    time_source_start(_s.sweep);
}

/// @desc The view (surfaces and buffer) of a player or recorder
/// @ignore
function __ffmpeg_tools_view(_map, _id)
{
    var _view = _map[$ _id];
    if (_view == undefined)
    {
        _view = { surface: -1, packed: -1, buffer: -1, bytes: 0, info: undefined, stale: true, width: 0, height: 0, format: 0 };
        _map[$ _id] = _view;
        __ffmpeg_tools_watch();
    }
    return _view;
}

/// @ignore
function __ffmpeg_tools_buffer(_view, _bytes)
{
    if (_view.buffer >= 0 && _view.bytes == _bytes) return;
    if (_view.buffer >= 0) buffer_delete(_view.buffer);
    _view.buffer = buffer_create(_bytes, buffer_fixed, 1);
    _view.bytes = _bytes;
    // The extension writes the bytes itself: GameMaker has to know they are in use
    buffer_set_used_size(_view.buffer, _bytes);
}

/// @ignore
function __ffmpeg_tools_surface(_surface, _width, _height)
{
    if (surface_exists(_surface))
    {
        if (surface_get_width(_surface) == _width && surface_get_height(_surface) == _height) return _surface;
        surface_free(_surface);
    }
    return surface_create(_width, _height);
}

/// @desc Draws a texture over the whole target, turned clockwise by _rotation
/// @ignore
function __ffmpeg_tools_quad(_texture, _width, _height, _rotation)
{
    // corners of the target in strip order (left top, right top, left bottom, right bottom) -> corners of the picture
    static _uv = [
        [0, 0, 1, 0, 0, 1, 1, 1],
        [0, 1, 0, 0, 1, 1, 1, 0],
        [1, 1, 0, 1, 1, 0, 0, 0],
        [1, 0, 1, 1, 0, 0, 0, 1],
    ];
    var _t = _uv[(_rotation div 90) mod 4];
    draw_primitive_begin_texture(pr_trianglestrip, _texture);
    draw_vertex_texture_colour(0, 0, _t[0], _t[1], c_white, 1);
    draw_vertex_texture_colour(_width, 0, _t[2], _t[3], c_white, 1);
    draw_vertex_texture_colour(0, _height, _t[4], _t[5], c_white, 1);
    draw_vertex_texture_colour(_width, _height, _t[6], _t[7], c_white, 1);
    draw_primitive_end();
}

#endregion

#region files

/// @desc A path every ffmpeg_* function can open for one of the project's included files. On Android those are packed
///       inside the app: the file is loaded into memory (once) and the memory file's path is returned.
/// @param {String} _name
/// @returns {String}
function ffmpeg_included_file(_name)
{
    if (os_type != os_android) return _name;
    var _s = __ffmpeg_tools(), _path = _s.included[$ _name];
    if (_path != undefined) return _path;
    if (!file_exists(_name)) return _name;
    var _buffer = buffer_load(_name);
    if (_buffer < 0) return _name;
    _path = ffmpeg_memory_file_create(_buffer, 0, buffer_get_size(_buffer), filename_name(_name));
    buffer_delete(_buffer);
    if (_path == "") return _name;
    _s.included[$ _name] = _path;
    return _path;
}

/// @desc Forgets the memory ffmpeg_included_file took on Android for a file ("" = all of them)
/// @param {String} _name
function ffmpeg_included_file_free(_name = "")
{
    var _s = __ffmpeg_tools(), _names = _name == "" ? struct_get_names(_s.included) : [_name];
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (_s.included[$ _names[_i]] == undefined) continue;
        ffmpeg_memory_file_free(_s.included[$ _names[_i]]);
        struct_remove(_s.included, _names[_i]);
    }
}

/// @desc Plays a video or audio file that is in a buffer. The bytes are copied: the buffer can be deleted at once
/// @param {Id.Buffer} _buffer
/// @param {Struct.FFmpegPlayerOptions} _options undefined for the defaults
/// @param {Function} _callback function(FFmpegPlayerEvent)
/// @returns {Real} the player, or a negative FFmpegError
function ffmpeg_player_open_buffer(_buffer, _options, _callback)
{
    if (!ffmpeg_is_supported()) return FFmpegError.Unsupported;
    var _path = ffmpeg_memory_file_create(_buffer, 0, buffer_get_size(_buffer), "buffer");
    if (_path == "") return FFmpegError.InvalidArgument;
    var _player = ffmpeg_player_open(_path, _options, _callback);
    if (_player < 0) { ffmpeg_memory_file_free(_path); return _player; }
    array_push(__ffmpeg_tools().memory, { player: _player, path: _path });
    __ffmpeg_tools_watch();
    return _player;
}

#endregion

#region player

/// @desc The player's picture as a surface of the video's size (pixels of the file, turned upright). Call it every
///       frame you need the picture (it also moves the video along), outside of other surface_set_target calls or
///       inside: the target is kept. -1 until the first picture is there.
/// @param {Real} _player
/// @returns {Id.Surface}
function ffmpeg_player_get_surface(_player)
{
    var _got = ffmpeg_player_update(_player);
    if (_got < 0) return -1;
    var _s = __ffmpeg_tools(), _view = __ffmpeg_tools_view(_s.players, _player);
    if (_got & 1)
    {
        if (_got & 2 || _view.info == undefined)
        {
            _view.info = ffmpeg_player_get_frame_info(_player);
            if (_view.info == undefined) return -1;
            __ffmpeg_tools_buffer(_view, _view.info.bytes);
        }
        if (ffmpeg_player_read_frame(_player, _view.buffer, 0) < 0) return -1;
        _view.stale = true;
    }
    if (_view.info == undefined) return -1;
    if (!_view.stale && surface_exists(_view.surface)) return _view.surface;

    // A new picture, or the surface was lost (a minimised window): the bytes are still in the buffer
    __ffmpeg_tools_calibrate();
    var _i = _view.info, _turned = (_i.rotation == 90 || _i.rotation == 270);
    var _w = _turned ? _i.height : _i.width, _h = _turned ? _i.width : _i.height;
    _view.packed = __ffmpeg_tools_surface(_view.packed, _i.packed_width, _i.packed_height);
    _view.surface = __ffmpeg_tools_surface(_view.surface, _w, _h);
    buffer_set_surface(_view.buffer, _view.packed, 0);

    var _filter = gpu_get_tex_filter(), _blend = gpu_get_blendenable(), _shader = shader_current(), _test = gpu_get_alphatestenable();
    surface_set_target(_view.surface);
    gpu_set_blendenable(false);
    gpu_set_alphatestenable(false);
    gpu_set_tex_filter(false);
    shader_set(shd_ffmpeg_yuv);
    var _u = _s.yuv;
    shader_set_uniform_f(_u.size, _i.width, _i.height);
    shader_set_uniform_f(_u.packed, _i.packed_width, _i.packed_height);
    shader_set_uniform_f(_u.stride, _i.packed_width * 4);
    shader_set_uniform_f(_u.layout, _i.pixel_format);
    shader_set_uniform_f(_u.luma, _i.y_offset, _i.y_scale);
    shader_set_uniform_f(_u.chroma, _i.r_v, _i.g_u, _i.g_v, _i.b_u);
    shader_set_uniform_f(_u.swap, _s.swap_set ? 1 : 0);
    __ffmpeg_tools_quad(surface_get_texture(_view.packed), _w, _h, _i.rotation);
    if (_shader == -1) shader_reset();
    else shader_set(_shader);
    gpu_set_tex_filter(_filter);
    gpu_set_alphatestenable(_test);
    gpu_set_blendenable(_blend);
    surface_reset_target();
    _view.stale = false;
    return _view.surface;
}

/// @desc How ffmpeg_player_draw fits the picture into the box
enum FFmpegFit
{
    Contain = 0,   // the whole picture, centred; the rest of the box stays as it is
    Cover = 1,     // fills the box; what does not fit is cut off
    Stretch = 2
}

/// @desc Draws the player's picture into a box, with the video's right shape. Call it every Draw event.
/// @param {Real} _player
/// @param {Real} _x
/// @param {Real} _y
/// @param {Real} _width undefined: the video's own size
/// @param {Real} _height
/// @param {Enum.FFmpegFit} _fit
/// @param {Real} _alpha
/// @returns {Bool} false while there is no picture yet
function ffmpeg_player_draw(_player, _x, _y, _width = undefined, _height = undefined, _fit = FFmpegFit.Contain, _alpha = 1)
{
    var _surface = ffmpeg_player_get_surface(_player);
    if (!surface_exists(_surface)) return false;
    var _sw = surface_get_width(_surface), _sh = surface_get_height(_surface), _view = __ffmpeg_tools().players[$ _player];
    if (_view.width == 0)
    {
        // The shape to show: pixels that are not square (DVDs, some cameras) are stretched
        var _info = ffmpeg_player_get_info(_player);
        _view.width = _info == undefined || _info.width <= 0 ? _sw : _info.width;
        _view.height = _info == undefined || _info.height <= 0 ? _sh : _info.height;
    }
    if (_width == undefined) _width = _height == undefined ? _view.width : _height * _view.width / _view.height;
    if (_height == undefined) _height = _width * _view.height / _view.width;
    var _scale = min(_width / _view.width, _height / _view.height);
    switch (_fit)
    {
        case FFmpegFit.Stretch:
            draw_surface_stretched_ext(_surface, _x, _y, _width, _height, c_white, _alpha);
            break;
        case FFmpegFit.Cover:
            _scale = max(_width / _view.width, _height / _view.height);
            var _pw = _width / _scale * _sw / _view.width, _ph = _height / _scale * _sh / _view.height;   // the part shown
            draw_surface_part_ext(_surface, (_sw - _pw) / 2, (_sh - _ph) / 2, _pw, _ph, _x, _y, _width / _pw, _height / _ph, c_white, _alpha);
            break;
        default:
            var _w = _view.width * _scale, _h = _view.height * _scale;
            draw_surface_stretched_ext(_surface, _x + (_width - _w) / 2, _y + (_height - _h) / 2, _w, _h, c_white, _alpha);
            break;
    }
    return true;
}

/// @desc A picture of a video at a time, or a sound file's cover, as a surface that is yours (surface_free it).
/// @param {String} _path
/// @param {Real} _seconds
/// @param {Real} _max_width 0 = no limit
/// @param {Real} _max_height
/// @param {Function} _callback function(surface, FFmpegThumbnailResult): surface is -1 when it failed (see result.message)
/// @returns {Real} FFmpegError
function ffmpeg_thumbnail_surface(_path, _seconds, _max_width, _max_height, _callback)
{
    if (!ffmpeg_is_supported()) return FFmpegError.Unsupported;
    return ffmpeg_thumbnail(_path, _seconds, _max_width, _max_height, method({ callback: _callback }, function(_result)
    {
        var _surface = -1;
        if (_result.success)
        {
            __ffmpeg_tools_calibrate();
            var _bytes = _result.width * _result.height * 4, _buffer = buffer_create(_bytes, buffer_fixed, 1);
            buffer_set_used_size(_buffer, _bytes);
            ffmpeg_image_read(_result.image, _buffer, 0);
            ffmpeg_image_free(_result.image);
            if (__ffmpeg_tools().swap_set) __ffmpeg_tools_swap(_buffer, _bytes);
            _surface = surface_create(_result.width, _result.height);
            buffer_set_surface(_buffer, _surface, 0);
            buffer_delete(_buffer);
        }
        callback(_surface, _result);
    }));
}

/// @desc Exchanges red and blue in a buffer of pixels
/// @ignore
function __ffmpeg_tools_swap(_buffer, _bytes)
{
    for (var _i = 0; _i < _bytes; _i += 4)
    {
        var _c = buffer_peek(_buffer, _i, buffer_u32);
        buffer_poke(_buffer, _i, buffer_u32, (_c & 0xFF00FF00) | ((_c & 0xFF) << 16) | ((_c >> 16) & 0xFF));
    }
}

#endregion

#region recorder

/// @desc Adds a surface (application_surface, or any other) as the next picture of a recorder; it is scaled to the
///       video's size. Call it every frame: it only does something when the recorder wants a picture.
/// @param {Real} _recorder
/// @param {Id.Surface} _surface
/// @returns {Real} FFmpegError: Ok, also when no picture was wanted; Busy when the encoder is behind
function ffmpeg_recorder_add_surface(_recorder, _surface)
{
    if (!ffmpeg_recorder_is_frame_due(_recorder)) return ffmpeg_recorder_is_open(_recorder) ? FFmpegError.Ok : FFmpegError.InvalidHandle;
    if (!surface_exists(_surface)) return FFmpegError.InvalidArgument;
    var _s = __ffmpeg_tools(), _view = __ffmpeg_tools_view(_s.recorders, _recorder);
    __ffmpeg_tools_calibrate();
    if (_view.width == 0)
    {
        _view.width = ffmpeg_recorder_get_width(_recorder);
        _view.height = ffmpeg_recorder_get_height(_recorder);
        _view.format = ffmpeg_recorder_get_pixel_format(_recorder);
    }
    var _w = _view.width, _h = _view.height, _half = (_h + 1) div 2, _stride = ((_w + 7) div 8) * 8;
    var _pw = _w, _ph = _h;
    if (_view.format != FFmpegPixelFormat.Rgba)
    {
        _pw = _stride / 4;
        _ph = _h + _half + (_view.format == FFmpegPixelFormat.PackedI420Alpha ? _h : 0);
    }
    _view.packed = __ffmpeg_tools_surface(_view.packed, _pw, _ph);
    __ffmpeg_tools_buffer(_view, _pw * _ph * 4);

    var _filter = gpu_get_tex_filter(), _blend = gpu_get_blendenable(), _shader = shader_current(), _test = gpu_get_alphatestenable();
    var _swap = _s.swap_get;
    surface_set_target(_view.packed);
    gpu_set_blendenable(false);
    gpu_set_alphatestenable(false);
    gpu_set_tex_filter(true);   // averages the 2 x 2 pixels that share a colour
    shader_set(shd_ffmpeg_pack);
    var _u = _s.pack;
    shader_set_uniform_f(_u.size, _w, _h);
    shader_set_uniform_f(_u.packed, _pw, _ph);
    shader_set_uniform_f(_u.stride, _view.format == FFmpegPixelFormat.Rgba ? 0 : _stride);
    shader_set_uniform_f(_u.swap, _swap ? 1 : 0);
    __ffmpeg_tools_quad(surface_get_texture(_surface), _pw, _ph, 0);
    if (_shader == -1) shader_reset();
    else shader_set(_shader);
    gpu_set_tex_filter(_filter);
    gpu_set_alphatestenable(_test);
    gpu_set_blendenable(_blend);
    surface_reset_target();

    buffer_get_surface(_view.buffer, _view.packed, 0);
    return ffmpeg_recorder_add_frame(_recorder, _view.buffer, 0, _view.format);
}

#endregion

#region sounds

/// @desc Loads a sound file (or a video's sound) in any format FFmpeg reads as a GameMaker sound. callback(sound, result):
///       sound is undefined when it failed, else { sound, buffer, bytes, sample_rate, channels, duration }. Play it with
///       ffmpeg_sound_play (or audio_play_sound(sound.sound, ...)) and free it with ffmpeg_sound_free.
/// @param {String} _path
/// @param {Function} _callback function(sound, FFmpegAudioClipResult)
/// @returns {Real} FFmpegError
function ffmpeg_sound_load(_path, _callback)
{
    if (!ffmpeg_is_supported()) return FFmpegError.Unsupported;
    return ffmpeg_audio_clip_load(_path, 0, 0, method({ callback: _callback }, function(_result)
    {
        var _sound = undefined;
        if (_result.success)
        {
            var _buffer = buffer_create(_result.bytes, buffer_fixed, 1);
            buffer_set_used_size(_buffer, _result.bytes);
            ffmpeg_audio_clip_read(_result.clip, _buffer, 0);
            ffmpeg_audio_clip_free(_result.clip);
            _sound = {
                sound: audio_create_buffer_sound(_buffer, buffer_s16, _result.sample_rate, 0, _result.bytes, _result.channels == 1 ? audio_mono : audio_stereo),
                buffer: _buffer, bytes: _result.bytes, sample_rate: _result.sample_rate, channels: _result.channels, duration: _result.duration,
            };
        }
        callback(_sound, _result);
    }));
}

/// @desc Plays a sound from ffmpeg_sound_load, and puts it into a recording as well
/// @param {Struct} _sound
/// @param {Real} _recorder -1 = only play it
/// @param {Real} _gain
/// @returns {Id.Sound} the playing sound
function ffmpeg_sound_play(_sound, _recorder = -1, _gain = 1)
{
    if (_recorder > 0) ffmpeg_recorder_mix_audio(_recorder, _sound.buffer, 0, _sound.bytes, FFmpegSampleFormat.S16, _sound.sample_rate, _sound.channels, _gain, 0);
    return audio_play_sound(_sound.sound, 10, false, _gain);
}

/// @param {Struct} _sound
function ffmpeg_sound_free(_sound)
{
    audio_stop_sound(_sound.sound);
    audio_free_buffer_sound(_sound.sound);
    buffer_delete(_sound.buffer);
}

#endregion

// Relative names are looked for in the save folder, then among the included files
if (ffmpeg_is_supported()) ffmpeg_set_folders(game_save_id, working_directory);
