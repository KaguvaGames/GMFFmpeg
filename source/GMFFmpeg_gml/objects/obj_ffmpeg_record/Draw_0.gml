draw_rectangle_colour(0, 0, room_width, room_height, $402018, $402018, $90406A, $90406A, false);
gpu_set_blendmode(bm_add);
for (var _i = 0; _i < 40; _i++)
{
    var _x = (_i * 173 + clock * (8 + _i mod 5 * 6)) mod room_width, _y = (_i * 97) mod 600;
    draw_circle_colour(_x, _y, 2 + _i mod 3, make_colour_hsv(150, 80, 120 + 60 * sin(clock * 2 + _i)), c_black, false);
}
for (var _i = 0; _i < array_length(lights); _i++)
{
    var _l = lights[_i], _c = make_colour_hsv(_l.hue, 200, 255);
    draw_circle_colour(_l.px, _l.py, 44, merge_colour(_c, c_black, 0.5), c_black, false);
    draw_circle_colour(_l.px, _l.py, 16, c_white, _c, false);
}
for (var _i = 0; _i < array_length(sparks); _i++)
{
    var _p = sparks[_i];
    draw_circle_colour(_p.px, _p.py, 9 * _p.life + 1, make_colour_hsv(_p.hue, 160, 255 * _p.life), c_black, false);
}
gpu_set_blendmode(bm_normal);
draw_set_colour(c_white);
draw_roundrect_ext(paddle - 70, 654, paddle + 70, 672, 18, 18, false);
draw_text_transformed(24, 20, "lights " + string(points), 2, 2, 0);
