if (phase == CRASH_PHASE.FREEZE)
{
    // A red flash that fades over the freeze
    draw_set_alpha(0.35 * (1 - t / CRASH_FREEZE_FRAMES));
    draw_set_colour(make_colour_rgb(255, 60, 40));
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    exit;
}
if (phase == CRASH_PHASE.RESULTS)
{
    // The run is over: what you reached, then a fresh run on Floor 1 with the three essential keys.
    draw_set_colour(make_colour_rgb(22, 20, 38));
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    var _r = obj_game.run;
    var _f = _r.floor_number;
    var _s = _r.time div 60;
    var _amber = make_colour_rgb(255, 222, 130), _w = make_colour_rgb(210, 210, 225);
    ui_text_draw_scaled(40, 40, "RUN REPORT", 3, make_colour_rgb(255, 110, 60));
    var _lines = [
        "FLOOR REACHED: " + ((_f >= BOSS_FLOOR) ? "TOP FLOOR (KERNEL-11)" : string(_f) + " - " + floor_name(_f)),
        "TIME: " + string(_s div 60) + ":" + string_replace(string_format(_s mod 60, 2, 0), " ", "0"),
        "KEYCAPS FOUND: " + string(_r.pickups),
        "MACHINES DESTROYED: " + string(_r.kills),
        "",
        (_f > best_before) ? "NEW BEST FLOOR!" : "BEST FLOOR: " + string(max(best_before, _f)),
    ];
    for (var i = 0; i < array_length(_lines); i++)
    {
        ui_scale_begin(40, 88 + i * 18, 2);
        ui_text_draw(0, 0, _lines[i], (i == 5) ? _amber : _w);
        ui_scale_end();
    }
    if (t > CRASH_INPUT_DELAY && (t div 20) mod 2 == 0)
    {
        ui_scale_begin(40, 88 + 7 * 18, 2);
        ui_text_draw(0, 0, "PRESS ANY KEY: A NEW RUN ON FLOOR 1_", make_colour_rgb(140, 235, 255));
        ui_scale_end();
    }
    draw_set_colour(c_white);
    exit;
}
var _in = min(1, t / 8);
draw_set_alpha(_in);
draw_set_colour(make_colour_rgb(22, 20, 38));
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);

// Heading at 3x in a warm bar, then the report
var _hx = 40, _hy = 44;
draw_set_colour(make_colour_rgb(255, 110, 60));
draw_rectangle(_hx - 6, _hy - 6, _hx + ui_text_width("FATAL ERROR") * 3 + 6, _hy + 18 + 4, false);
ui_text_draw_scaled(_hx, _hy, "FATAL ERROR", 3, make_colour_rgb(22, 20, 38), _in);

var _y = _hy + 44;
for (var i = 0; i < array_length(lines); i++)
{
    ui_scale_begin(_hx, _y, 2);
    ui_text_draw(0, 0, lines[i], (i == 0) ? make_colour_rgb(255, 222, 130) : make_colour_rgb(210, 210, 225), _in);
    ui_scale_end();
    _y += 16;
}
if (t > CRASH_INPUT_DELAY && (t div 20) mod 2 == 0)
{
    ui_scale_begin(_hx, _y + 16, 2);
    ui_text_draw(0, 0, prompt, make_colour_rgb(140, 235, 255));
    ui_scale_end();
}
draw_set_colour(c_white);
