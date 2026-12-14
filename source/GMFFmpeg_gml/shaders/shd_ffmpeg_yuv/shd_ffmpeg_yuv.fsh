// A decoded picture, packed into an rgba8 surface (4 bytes of the picture per texel), to RGBA.
// Rows 0 .. height: brightness. Below: one row of colour per 2 rows, U then V (PackedI420) or alternating (PackedNv12).
// PackedI420Alpha has the transparency below that.
#ifdef GL_ES
precision highp float;
#endif
varying vec2 v_uv;

uniform vec2 u_size;      // picture
uniform vec2 u_packed;    // surface
uniform float u_stride;   // bytes per row
uniform float u_layout;   // FFmpegPixelFormat
uniform vec2 u_luma;      // offset, scale
uniform vec4 u_chroma;    // r_v, g_u, g_v, b_u
uniform float u_swap;     // surfaces keep blue first here

vec4 texel(float x, float row)
{
    vec4 c = texture2D(gm_BaseTexture, (vec2(x, row) + 0.5) / u_packed);
    return u_swap > 0.5 ? c.bgra : c;
}

float byteAt(float x, float row)
{
    float t = floor(x / 4.0 + 0.001);
    vec4 c = texel(t, row);
    vec4 pick = 1.0 - step(0.5, abs(vec4(0.0, 1.0, 2.0, 3.0) - (x - t * 4.0)));
    return dot(c, pick);
}

vec2 chromaAt(vec2 p)
{
    float row = u_size.y + p.y;
    if (u_layout > 1.5 && u_layout < 2.5)
    {
        float t = floor(p.x / 2.0 + 0.001);
        vec4 c = texel(t, row);
        return p.x - t * 2.0 < 0.5 ? c.xy : c.zw;
    }
    return vec2(byteAt(p.x, row), byteAt(p.x + u_stride * 0.5, row));
}

void main()
{
    vec2 p = min(floor(v_uv * u_size), u_size - 1.0);
    if (u_layout < 0.5)
    {
        gl_FragColor = texel(p.x, p.y);
        return;
    }
    float y = (byteAt(p.x, p.y) - u_luma.x) * u_luma.y;

    // Colour has half the size: smooth between the four nearest samples
    vec2 half_size = floor((u_size + 1.0) * 0.5);
    vec2 c = (p + 0.5) * 0.5 - 0.5;
    vec2 c0 = floor(c), f = c - c0;
    vec2 lo = clamp(c0, vec2(0.0), half_size - 1.0), hi = clamp(c0 + 1.0, vec2(0.0), half_size - 1.0);
    vec2 uv = mix(mix(chromaAt(lo), chromaAt(vec2(hi.x, lo.y)), f.x), mix(chromaAt(vec2(lo.x, hi.y)), chromaAt(hi), f.x), f.y) - 128.0 / 255.0;

    float a = 1.0;
    if (u_layout > 2.5) a = byteAt(p.x, u_size.y + half_size.y + p.y);
    gl_FragColor = vec4(clamp(vec3(y + u_chroma.x * uv.y, y + u_chroma.y * uv.x + u_chroma.z * uv.y, y + u_chroma.w * uv.x), 0.0, 1.0), a);
}
