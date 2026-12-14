cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: FFmpeg (LGPL 2.1 or later, linked dynamically) + miniaudio (MIT-0 / public domain, compiled in).
#
#  - FFmpeg's headers are in third_party/ffmpeg/include.
#  - Its libraries are prebuilt from the unmodified source with tools/ffmpeg/build.sh into
#    third_party/ffmpeg/lib/<platform>. Set FFMPEG_LIB_ROOT to use another build with the same major versions.
#  - They are copied next to ours and stay separate files, so anyone can replace them (what the LGPL asks for).
# =============================================================================

add_library(ext_third_party INTERFACE)
target_include_directories(ext_third_party SYSTEM INTERFACE
  "${CMAKE_CURRENT_LIST_DIR}/ffmpeg/include"
  "${CMAKE_CURRENT_LIST_DIR}/vendor/miniaudio")

if(NOT FFMPEG_LIB_ROOT AND DEFINED ENV{FFMPEG_LIB_ROOT})
  set(FFMPEG_LIB_ROOT "$ENV{FFMPEG_LIB_ROOT}")
endif()
if(NOT FFMPEG_LIB_ROOT)
  set(FFMPEG_LIB_ROOT "${CMAKE_CURRENT_LIST_DIR}/ffmpeg/lib")
endif()
set(FFMPEG_LIB_ROOT "${FFMPEG_LIB_ROOT}" CACHE PATH "Folder with the prebuilt FFmpeg libraries (<platform>/...)")
message(STATUS "[third_party] FFMPEG_LIB_ROOT = ${FFMPEG_LIB_ROOT}")

function(_ff_require path)
  if(NOT EXISTS "${path}")
    message(FATAL_ERROR "[third_party] FFmpeg library not found: ${path}\n"
      "Build it on a Mac with tools/ffmpeg/fetch_sources.sh and tools/ffmpeg/build.sh <platform>, or set FFMPEG_LIB_ROOT.")
  endif()
endfunction()

set(_EXT_TP_RUNTIME_DLLS "")
set(_FF_LIBS avutil=60 swresample=6 swscale=9 avcodec=62 avformat=62 avfilter=11)

if(APPLE AND ((CMAKE_OSX_SYSROOT MATCHES "iphone") OR (CMAKE_SYSTEM_NAME STREQUAL "iOS")))
  # iOS: one dynamic framework, embedded in the app by GameMaker. Our static library leaves its symbols open
  set(_xcf "${FFMPEG_LIB_ROOT}/ios/FFmpeg.xcframework")
  _ff_require("${_xcf}")
else()
  if(WIN32)
    set(_dir "${FFMPEG_LIB_ROOT}/windows-x64")
  elseif(APPLE)
    set(_dir "${FFMPEG_LIB_ROOT}/macos")
  elseif(ANDROID)
    set(_dir "${FFMPEG_LIB_ROOT}/android-${CMAKE_ANDROID_ARCH_ABI}")
  else()
    set(_dir "${FFMPEG_LIB_ROOT}/linux-x64")
  endif()
  foreach(_entry IN LISTS _FF_LIBS)
    string(REPLACE "=" ";" _parts "${_entry}")
    list(GET _parts 0 _name)
    list(GET _parts 1 _major)
    add_library(ff_${_name} SHARED IMPORTED GLOBAL)
    if(WIN32)
      set(_file "${_dir}/${_name}-${_major}.dll")
      _ff_require("${_dir}/${_name}.lib")
      set_target_properties(ff_${_name} PROPERTIES IMPORTED_IMPLIB "${_dir}/${_name}.lib")
    elseif(APPLE)
      set(_file "${_dir}/lib${_name}.${_major}.dylib")
    elseif(ANDROID)
      set(_file "${_dir}/lib${_name}.so")
    else()
      set(_file "${_dir}/lib${_name}.so.${_major}")
    endif()
    _ff_require("${_file}")
    set_target_properties(ff_${_name} PROPERTIES IMPORTED_LOCATION "${_file}")
    target_link_libraries(ext_third_party INTERFACE ff_${_name})
    list(APPEND _EXT_TP_RUNTIME_DLLS "${_file}")
  endforeach()
  if(ANDROID)
    target_link_libraries(ext_third_party INTERFACE log OpenSLES)
  elseif(UNIX AND NOT APPLE)
    target_link_options(ext_third_party INTERFACE "-Wl,-rpath,$ORIGIN")
    target_link_libraries(ext_third_party INTERFACE pthread dl m)
  endif()
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
