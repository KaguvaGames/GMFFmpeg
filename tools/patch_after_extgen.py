# Run after every extgen run (tools/mac/extgen.sh does): HTML5, where FFmpeg does not run, gets a fallback.
#     python tools/patch_after_extgen.py
#  1. GMFFmpeg.js: every native function, answering "not supported". Written here from the list in GMFFmpeg.yy.
#  2. GMFFmpeg.yy: exports to HTML5 and names that file.
#  3. GMFFmpeg_API.gml: the wrappers do not start in a browser and return FFmpegError.Unsupported, "" or undefined.
import os, re
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMFFmpeg_gml")
E = os.path.join(G, "extensions", "GMFFmpeg")


def load(p): return open(p, encoding="utf8", newline="").read()
def save(p, s): open(p, "w", encoding="utf8", newline="").write(s)


yy = load(os.path.join(E, "GMFFmpeg.yy"))
names = re.findall(r'"externalName":\s*"([^"]+)".*?"returnType":\s*(\d)', yy, re.S)
assert len(names) > 50, "the function list in GMFFmpeg.yy looks different"
zero = ("_is_supported", "_get_open_count", "_get_state", "_is_open", "_is_frame_due", "_get_position", "_get_duration", "_get_loop", "_get_volume",
        "_get_playback_rate", "_recorder_get_width", "_recorder_get_height", "_recorder_get_pixel_format", "_shutdown")
js = ["// GMFFmpeg does not run in a browser: every call says so. Written by tools/patch_after_extgen.py", "// (a browser plays video itself: GameMaker's video_open does that on HTML5)"]
for n, kind in names:
    if kind == "1": body = 'return "HTML5 is not supported by GMFFmpeg";' if n.endswith("_last_error") else 'return "";'
    elif not n.startswith("__EXT_NATIVE__ffmpeg_") or n.endswith(zero): body = "return 0;"
    else: body = "return -18;"
    js.append("function %s() { %s }" % (n, body))
save(os.path.join(E, "GMFFmpeg.js"), "\n".join(js) + "\n")

if "GMFFmpeg.js" not in yy:
    m = re.search(r'("ProxyFiles":\s*\[)(.*?)(\s*\])', yy, re.S)
    item = '{"$GMProxyFile":"","%Name":"GMFFmpeg.js","name":"GMFFmpeg.js","resourceType":"GMProxyFile","resourceVersion":"2.0","TargetMask":5}'
    first = next(m for m in re.finditer(r'"ProxyFiles":\s*\[(.*?)\]', yy, re.S) if "GMFFmpeg.dll" in m.group(1))
    body = first.group(1).rstrip()
    yy = yy[:first.start(1)] + body + ("" if body.endswith(",") else ",") + "\n        " + item + "\n      " + yy[first.end(1):]
top = list(re.finditer(r'^  "copyToTargets":\s*(-?\d+)', yy, re.M))
assert len(top) == 1
v = int(top[0].group(1))
if v != -1 and not v & 32: yy = yy[:top[0].start(1)] + str(v | 32) + yy[top[0].end(1):]
yy = re.sub(r'"html5Props":\s*false', '"html5Props": true', yy)
yy = re.sub(r'"extensionVersion":\s*"[^"]*"', '"extensionVersion": "1.0.0"', yy)
save(os.path.join(E, "GMFFmpeg.yy"), yy)

p = os.path.join(G, "scripts", "GMFFmpeg_API", "GMFFmpeg_API.gml")
s = load(p)
if '(os_browser == browser_not_a_browser && extension_exists' not in s:
    s, n = re.subn(r'extension_exists\("GMFFmpeg"\)', '(os_browser == browser_not_a_browser && extension_exists("GMFFmpeg"))', s)
    assert n == 1, "extension_exists: %d" % n
    out, kind = [], ""
    for line in s.split("\n"):
        m = re.search(r"@returns \{(.*?)\}", line)
        if m: kind = m.group(1)
        if line.strip() == "if (!__available__) return;" and kind in ("Real", "String"):
            line = line.replace("return;", "return FFmpegError.Unsupported;" if kind == "Real" else 'return "";')
        out.append(line)
    s = "\n".join(out)
    save(p, s)
print("patched:", len(names), "functions,", s.count("return FFmpegError.Unsupported;"), "wrappers")
