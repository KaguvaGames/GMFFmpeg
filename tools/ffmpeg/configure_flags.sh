# What goes into GMFFmpeg's FFmpeg. LGPL 2.1 or later: no --enable-gpl, no --enable-nonfree, no --enable-version3.
# Everything is off first; each list below turns on one kind of component.
DECODERS=h264,hevc,vp8,vp9,libdav1d,libvpx_vp8,libvpx_vp9,mpeg1video,mpeg2video,mpeg4,h263,flv,mjpeg,theora,prores,qtrle,gif,png,apng,webp,rawvideo
DECODERS=$DECODERS,aac,aac_latm,mp3float,mp2float,ac3,eac3,opus,vorbis,flac,alac,wmav2,adpcm_ms,adpcm_ima_wav,adpcm_ima_qt
DECODERS=$DECODERS,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_f32le,pcm_f32be,pcm_f64le,pcm_u8,pcm_s8,pcm_alaw,pcm_mulaw
ENCODERS=libvpx_vp8,libvpx_vp9,mpeg4,mjpeg,gif,png,aac,libopus,flac,pcm_s16le,pcm_f32le
DEMUXERS=mov,matroska,avi,flv,mpegts,mpegps,mpegvideo,h264,hevc,m4v,ivf,obu,ogg,mp3,aac,ac3,eac3,wav,w64,aiff,caf,flac,asf,gif,apng,image_png_pipe,image_jpeg_pipe,image_webp_pipe,hls
MUXERS=mp4,mov,ipod,matroska,webm,gif,ogg,opus,wav,flac,adts,image2,mjpeg
PARSERS=h264,hevc,vp8,vp9,av1,mpeg4video,mpegvideo,h263,mjpeg,png,gif,webp,aac,aac_latm,ac3,mpegaudio,opus,vorbis,flac
PROTOCOLS=file,http,tcp,hls,crypto,data
FILTERS=aresample,aformat,anull,atempo,asetrate,scale,format,null,split,palettegen,paletteuse,fps
BSFS=aac_adtstoasc,extract_extradata,h264_mp4toannexb,hevc_mp4toannexb,h264_metadata,vp9_superframe,vp9_superframe_split,av1_frame_merge,av1_frame_split,av1_metadata,mpeg4_unpack_bframes,null

common_flags() {
  echo --disable-everything --disable-autodetect --disable-programs --disable-doc --disable-avdevice --disable-debug \
    --enable-pic --enable-swscale --enable-swresample --enable-avfilter --enable-network \
    --enable-libvpx --enable-libopus --enable-libdav1d --enable-zlib --pkg-config-flags=--static \
    --enable-demuxer=$DEMUXERS --enable-muxer=$MUXERS --enable-parser=$PARSERS --enable-filter=$FILTERS --enable-bsf=$BSFS
}
