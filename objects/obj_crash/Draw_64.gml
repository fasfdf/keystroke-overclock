if (phase == CRASH_PHASE.FREEZE)
{
    draw_set_alpha(0.45 * (1 - t / CRASH_FREEZE_FRAMES));
    draw_set_colour(make_colour_rgb(255, 52, 92));
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    exit;
}
if (phase == CRASH_PHASE.RESULTS)
{
    draw_set_colour(make_colour_rgb(16, 12, 34));
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    var _r = instance_exists(obj_game) ? obj_game.run : undefined;
    var _f = (_r != undefined) ? _r.floor_number : 1;
    var _s = ((_r != undefined) ? _r.time : 0) div 60;
    var _pickups = (_r != undefined) ? _r.pickups : 0;
    var _kills = (_r != undefined) ? _r.kills : 0;
    var _amber = make_colour_rgb(255, 224, 82), _w = make_colour_rgb(235, 240, 255);
    ui_text_draw_scaled(40, 40, "RUN REPORT", 3, make_colour_rgb(255, 76, 110));
    var _lines = [
        "FLOOR REACHED: " + ((_f >= BOSS_FLOOR) ? "TOP FLOOR (KERNEL-11)" : string(_f) + " - " + floor_name(_f)),
        "TIME: " + string(_s div 60) + ":" + string_replace(string_format(_s mod 60, 2, 0), " ", "0"),
        "KEYCAPS FOUND: " + string(_pickups),
        "MACHINES DESTROYED: " + string(_kills),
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
        ui_text_draw(0, 0, "ANY KEY: NEW RUN   M / ESC: MAIN MENU", make_colour_rgb(72, 238, 255));
        ui_scale_end();
    }
    draw_set_colour(c_white);
    exit;
}
var _in = min(1, t / 8);
draw_set_alpha(_in);
draw_set_colour(make_colour_rgb(16, 12, 34));
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);

var _hx = 40, _hy = 44;
draw_set_colour(make_colour_rgb(255, 76, 110));
draw_rectangle(_hx - 6, _hy - 6, _hx + ui_text_width("FATAL ERROR") * 3 + 18, _hy + 18 + 4, false);
ui_text_draw_scaled(_hx, _hy, "FATAL ERROR", 3, make_colour_rgb(255, 240, 120), _in);

var _y = _hy + 44;
for (var i = 0; i < array_length(lines); i++)
{
    ui_scale_begin(_hx, _y, 2);
    ui_text_draw(0, 0, lines[i], (i == 0) ? make_colour_rgb(255, 224, 82) : make_colour_rgb(235, 240, 255), _in);
    ui_scale_end();
    _y += 16;
}
if (t > CRASH_INPUT_DELAY && (t div 20) mod 2 == 0)
{
    ui_scale_begin(_hx, _y + 16, 2);
    ui_text_draw(0, 0, prompt + "   [M / ESC: MAIN MENU]", make_colour_rgb(72, 238, 255));
    ui_scale_end();
}
draw_set_colour(c_white);