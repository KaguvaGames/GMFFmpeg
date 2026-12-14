// A surface to the bytes a video encoder wants (PackedI420 / PackedI420Alpha, BT.709, 16 .. 235), four of them per texel.
// The graphics card does the conversion and only 1.5 bytes per pixel come back instead of 4.
#ifdef GL_ES
precision highp float;
#endif
varying vec2 v_uv;

uniform vec2 u_size;      // video
uniform vec2 u_packed;    // this target
uniform float u_stride;   // bytes per row; 0: no packing, plain RGBA
uniform float u_swap;     // surfaces keep blue first here

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

vec4 pixel(vec2 p) { return texture2D(gm_BaseTexture, min(p, u_size - 0.5) / u_size); }

float luma(float x, float y) { return 16.0 / 255.0 + dot(pixel(vec2(x, y) + 0.5).rgb, LUMA) * (219.0 / 255.0); }

// x: byte in a colour row. The left half holds U, the right half V
float chroma(float x, float y)
{
    float v = step(u_stride * 0.5 - 0.25, x);
    vec3 c = pixel(vec2(x - v * u_stride * 0.5, y) * 2.0 + 1.0).rgb;   // between four pixels: their average
    float l = dot(c, LUMA);
    return 128.0 / 255.0 + mix((c.b - l) / 1.8556, (c.r - l) / 1.5748, v) * (224.0 / 255.0);
}

void main()
{
    vec4 o;
    if (u_stride < 0.5) o = pixel(v_uv * u_size);
    else
    {
        vec2 t = floor(v_uv * u_packed);
        float x = t.x * 4.0, half_rows = floor((u_size.y + 1.0) * 0.5);
        if (t.y < u_size.y - 0.5) o = vec4(luma(x, t.y), luma(x + 1.0, t.y), luma(x + 2.0, t.y), luma(x + 3.0, t.y));
        else if (t.y < u_size.y + half_rows - 0.5)
        {
            float y = t.y - u_size.y;
            o = vec4(chroma(x, y), chroma(x + 1.0, y), chroma(x + 2.0, y), chroma(x + 3.0, y));
        }
        else
        {
            float y = t.y - u_size.y - half_rows + 0.5;
            o = vec4(pixel(vec2(x + 0.5, y)).a, pixel(vec2(x + 1.5, y)).a, pixel(vec2(x + 2.5, y)).a, pixel(vec2(x + 3.5, y)).a);
        }
    }
    gl_FragColor = u_swap > 0.5 ? o.bgra : o;
}
