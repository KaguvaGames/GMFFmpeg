if (recorder > 0) ffmpeg_recorder_finish(recorder);
if (surface_exists(last_picture)) surface_free(last_picture);
for (var _i = 0; _i < array_length(notes); _i++) ffmpeg_sound_free(notes[_i]);
if (tune != undefined) ffmpeg_sound_free(tune);
