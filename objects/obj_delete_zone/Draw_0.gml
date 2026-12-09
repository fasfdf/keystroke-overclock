var _l = x - h, _tp = y - h, _r = x + h, _b = y + h;
if (state == "warn")
{
    var _k = t / KERNEL_DELETE_WARN;
    var _on = (t div 6) mod 2 == 0;
    draw_set_colour(make_colour_rgb(255, 60, 60));
    draw_set_alpha(0.12 + 0.25 * _k);
    draw_rectangle(_l, _tp, _l + (_r - _l) * _k, _b, false);
    draw_set_alpha(_on ? 0.9 : 0.5);
    draw_rectangle(_l, _tp, _r, _b, true);
    draw_set_alpha(1);
    ui_text_draw_outlined(x - ui_text_width("DEL") / 2, _tp - 9, "DEL", make_colour_rgb(255, 90, 90), c_black);
}
else
{
    var _fade = min(1, (KERNEL_DELETE_FRAMES - t) / 30);
    draw_set_alpha(0.92 * _fade);
    draw_set_colour(make_colour_rgb(6, 6, 12));
    draw_rectangle(_l, _tp, _r, _b, false);
    // glitchy edge
    draw_set_colour(make_colour_rgb(120, 220, 160));
    for (var i = 0; i < 6; i++)
    {
        var _yy = _tp + irandom(_b - _tp);
        draw_line(_l + irandom(6), _yy, _l + irandom(12), _yy);
        draw_line(_r - irandom(12), _yy, _r - irandom(6), _yy);
    }
    draw_rectangle(_l, _tp, _r, _b, true);
    draw_set_alpha(1);
}
draw_set_colour(c_white);
