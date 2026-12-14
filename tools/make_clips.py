# Draws and encodes the demo's included files: the clip of the player page and the small clips the autotest checks.
# Everything in them is generated here (no third-party footage or music), so they are free to use.
#     python tools/make_clips.py            (needs numpy, Pillow and any ffmpeg with x264, x265, libvpx, an AV1 encoder)
import math, os, shutil, subprocess, sys, tempfile, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

try:
    import imageio_ffmpeg
    FF = imageio_ffmpeg.get_ffmpeg_exe()
except ImportError:
    FF = "ffmpeg"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMFFmpeg_gml", "datafiles")
TMP = tempfile.mkdtemp(prefix="gmffmpeg_clips_")
RATE = 48000
os.makedirs(OUT, exist_ok=True)


def wav(name, samples):
    path = os.path.join(TMP, name)
    with wave.open(path, "wb") as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(RATE)
        f.writeframes((np.clip(samples, -1, 1) * 32767).astype("<i2").tobytes())
    return path


def encode(name, size, fps, frames, pix, sound, args, before=()):
    cmd = [FF, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", pix, "-s", "%dx%d" % size, "-r", str(fps), "-i", "-"]
    if sound: cmd += ["-i", sound]
    p = subprocess.Popen(cmd + list(args) + [os.path.join(OUT, name)], stdin=subprocess.PIPE)
    for f in frames: p.stdin.write(f)
    p.stdin.close()
    if p.wait(): sys.exit("ffmpeg failed for " + name)
    print(name, os.path.getsize(os.path.join(OUT, name)) // 1024, "KB")


# ----- the test pattern: four colours, and the picture's number as 8 black or white cells --------------------------------
W, H, FPS, COUNT = 320, 240, 30, 120
COLOURS = [(200, 30, 30), (30, 200, 30), (30, 30, 200), (200, 200, 40)]


def pattern(i, alpha=False):
    a = np.zeros((H, W, 4), np.uint8); a[..., 3] = 255
    for c, rgb in enumerate(COLOURS): a[0:180, c * 80:(c + 1) * 80, :3] = rgb
    for b in range(8): a[180:240, b * 40:(b + 1) * 40, :3] = 235 if (i >> b) & 1 else 16
    if alpha: a[0:90, :, 3] = 0; a[90:180, :, 3] = 128
    return a.tobytes() if alpha else a[..., :3].tobytes()


t = np.arange(RATE * 4) / RATE
tone = 0.3 * np.sin(2 * math.pi * 440 * t)
beep = np.where((t % 1.0) < 0.05, 0.5 * np.sin(2 * math.pi * 2000 * t), 0)
test_wav = wav("test.wav", np.stack([tone + beep, tone * 0.5 + beep], 1))
TV = ["-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv"]
plain = lambda: (pattern(i) for i in range(COUNT))

encode("ffmpeg_test_h264.mp4", (W, H), FPS, plain(), "rgb24", test_wav,
       TV + ["-c:v", "libx264", "-crf", "18", "-g", "30", "-bf", "2", "-c:a", "aac", "-b:a", "96k", "-movflags", "+faststart", "-metadata", "title=GMFFmpeg test", "-metadata:s:a:0", "language=eng", "-shortest"])
encode("ffmpeg_test_vp9_alpha.webm", (W, H), FPS, (pattern(i, True) for i in range(COUNT)), "rgba", test_wav,
       ["-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuva420p", "-colorspace", "bt709", "-color_range", "tv", "-c:v", "libvpx-vp9", "-crf", "24", "-b:v", "0", "-g", "30",
        "-auto-alt-ref", "0", "-c:a", "libopus", "-b:a", "64k", "-shortest"])
encode("ffmpeg_test_av1.mkv", (W, H), FPS, plain(), "rgb24", test_wav,
       TV + ["-c:v", "libaom-av1", "-cpu-used", "8", "-b:v", "0", "-crf", "28", "-g", "30", "-c:a", "libopus", "-b:a", "64k", "-shortest"])
encode("ffmpeg_test_hevc.mov", (W, H), FPS, plain(), "rgb24", test_wav,
       TV + ["-c:v", "libx265", "-x265-params", "log-level=error", "-crf", "22", "-g", "30", "-tag:v", "hvc1", "-c:a", "aac", "-shortest"])
# the same pictures, marked to be shown turned by 90 degrees (as phones do)
p = os.path.join(OUT, "ffmpeg_test_hevc.mov"); turned = os.path.join(TMP, "turned.mov")
subprocess.check_call([FF, "-y", "-loglevel", "error", "-display_rotation", "-90", "-i", p, "-c", "copy", "-tag:v", "hvc1", turned]); shutil.move(turned, p)

# ----- a sound file with a cover picture ----------------------------------------------------------------------------------
cover = os.path.join(TMP, "cover.png")
im = Image.new("RGB", (256, 256), (240, 120, 40)); ImageDraw.Draw(im).ellipse((48, 48, 208, 208), fill=(40, 60, 160)); im.save(cover)
subprocess.check_call([FF, "-y", "-loglevel", "error", "-i", test_wav, "-i", cover, "-map", "0:a", "-map", "1:v", "-c:a", "libmp3lame", "-b:a", "96k", "-c:v", "png",
                       "-disposition:v", "attached_pic", "-id3v2_version", "3", "-metadata", "title=Test tone", "-metadata", "artist=GMFFmpeg", os.path.join(OUT, "ffmpeg_test_cover.mp3")])

# ----- the demo clip: hills, a sun and birds, with a small tune ------------------------------------------------------------
DW, DH, DF, SECONDS = 960, 540, 30, 16
yy, xx = np.mgrid[0:DH, 0:DW].astype(np.float32)
rng = np.random.default_rng(7)
stars = [(rng.integers(0, DW), rng.integers(0, DH // 2), rng.random()) for _ in range(90)]


def mix(a, b, k): return np.array(a, np.float32) * (1 - k) + np.array(b, np.float32) * k


def scene(i):
    s = i / (DF * SECONDS)                     # 0 .. 1, the last picture leads into the first
    day = 0.5 - 0.5 * math.cos(2 * math.pi * s)   # night -> day -> night
    top, low = mix((14, 16, 48), (70, 150, 226), day), mix((86, 44, 104), (255, 214, 150), day)
    k = (yy / DH)[..., None] ** 1.2
    a = top * (1 - k) + low * k
    sx, sy = DW * (0.2 + 0.6 * s), DH * (0.78 - 0.58 * math.sin(math.pi * s))
    d = np.sqrt((xx - sx) ** 2 + (yy - sy) ** 2)
    glow = np.exp(-d / 130)[..., None]
    a = a + glow * np.array((255, 190, 90), np.float32) * 0.65
    a = np.where((d < 42)[..., None], np.array((255, 244, 206), np.float32), a)
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)); dr = ImageDraw.Draw(im)
    if day < 0.6:
        for x, y, p in stars:
            b = int(200 * (1 - day / 0.6) * (0.6 + 0.4 * math.sin(2 * math.pi * (p + s * 6))))
            if b > 8: dr.ellipse((x, y, x + 2, y + 2), fill=(min(255, int(top[0]) + b), min(255, int(top[1]) + b), min(255, int(top[2]) + b)))
    for layer in range(4):
        base, amp, turns = DH * (0.56 + layer * 0.11), 46 - layer * 5, layer + 1   # whole turns: the loop has no seam
        dark, light = mix((24, 22, 58), (88, 148, 150), day), mix((10, 12, 26), (26, 84, 66), day)
        col = tuple(int(v) for v in mix(dark, light, layer / 3))
        pts = [(0, DH)]
        for x in range(0, DW + 9, 8):
            u = 2 * math.pi * (x / DW * (1 + layer) + s * turns)
            pts.append((x, base + amp * math.sin(u + layer * 2) + amp * 0.35 * math.sin(2 * u + layer)))
        dr.polygon(pts + [(DW + 8, DH)], fill=col)
        if layer == 2:
            for n in range(22):                  # trees ride on the third hill
                x = (n * 48 - s * DW * 1.0) % DW
                u = 2 * math.pi * (x / DW * 3 + s * turns); y = base + amp * math.sin(u + 4) + amp * 0.35 * math.sin(2 * u + 2)
                h = 30 + (n * 37) % 22; c = tuple(int(v * 0.72) for v in col)
                for q in range(3): dr.polygon([(x, y - h - 14 + q * 13), (x - 10 - q * 3, y - h + 10 + q * 13), (x + 10 + q * 3, y - h + 10 + q * 13)], fill=c)
                dr.rectangle((x - 2, y - 12, x + 2, y + 4), fill=c)
    for n in range(6):
        x = (n * 170 + s * DW * 2) % (DW + 80) - 40; y = 120 + n * 14 + 16 * math.sin(2 * math.pi * (s * 4 + n / 6)); f = 7 * math.sin(2 * math.pi * (s * 32 + n / 3))
        dr.line([(x - 12, y - f), (x, y), (x + 12, y - f)], fill=(24, 26, 40), width=3)
    return im.tobytes()


n = RATE * SECONDS
song = np.zeros((n, 2))
chords = [(220.0, 261.63, 329.63, 440.0), (174.61, 220.0, 261.63, 349.23), (130.81, 196.0, 261.63, 329.63), (196.0, 246.94, 293.66, 392.0)]
step = RATE // 4
for k in range(SECONDS * 4):
    ch = chords[(k // 8) % 4]; f = ch[[0, 1, 2, 3, 2, 1, 3, 2][k % 8]] * (2 if k % 16 > 7 else 1)
    L = int(RATE * 0.9); tt = np.arange(L) / RATE
    note = (np.sin(2 * math.pi * f * tt) + 0.35 * np.sin(4 * math.pi * f * tt) + 0.12 * np.sin(6 * math.pi * f * tt)) * np.exp(-tt * 5) * np.minimum(1, tt * 300) * 0.22
    pan = 0.5 + 0.35 * math.sin(k * 0.9); at = k * step
    idx = (at + np.arange(L)) % n
    song[idx, 0] += note * (1 - pan); song[idx, 1] += note * pan
    if k % 8 == 0:
        L = RATE * 2; tt = np.arange(L) / RATE; b = np.sin(2 * math.pi * ch[0] / 2 * tt) * np.minimum(1, tt * 60) * np.minimum(1, (2 - tt) * 8) * 0.16
        idx = (at + np.arange(L)) % n; song[idx, 0] += b; song[idx, 1] += b
encode("ffmpeg_demo.mp4", (DW, DH), DF, (scene(i) for i in range(DF * SECONDS)), "rgb24", wav("song.wav", song),
       TV + ["-c:v", "libx264", "-crf", "24", "-preset", "slow", "-g", "60", "-c:a", "aac", "-b:a", "112k", "-movflags", "+faststart", "-metadata", "title=Hills (generated)", "-shortest"])
