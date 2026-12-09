/// Stamps, callouts and the volley flash over the world, and the paper tape above the board strip.
if (instance_exists(obj_board_menu) || instance_exists(obj_crash) || !instance_exists(obj_player)) exit;
var _cam = view_camera[0];
var _cx = camera_get_view_x(_cam), _cy = camera_get_view_y(_cam);
var _gs = GUI_W / VIEW_W;     // GUI pixels per game pixel

// ------------------------------------------------------------ volley flash: one wide flash across the muzzle
if (flash_t > 0)
{
    var _m = muzzle(flash_dir);
    var _gx = (_m[0] - _cx) * _gs, _gy = (_m[1] - _cy) * _gs;
    var _k = flash_t / VOLLEY_FLASH_FRAMES;
    var _w = flash_w * _gs, _d = 4 * _gs * _k;
    var _px = lengthdir_x(1, flash_dir + 90), _py = lengthdir_y(1, flash_dir + 90);
    var _fx = lengthdir_x(1, flash_dir), _fy = lengthdir_y(1, flash_dir);
    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.8 * _k);
    draw_set_colour(make_colour_rgb(255, 240, 180));
    draw_triangle(_gx + _px * _w, _gy + _py * _w, _gx - _px * _w, _gy - _py * _w, _gx + _fx * _d * 3, _gy + _fy * _d * 3, false);
    draw_triangle(_gx + _px * _w, _gy + _py * _w, _gx - _px * _w, _gy - _py * _w, _gx - _fx * _d, _gy - _fy * _d, false);
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
}

// ------------------------------------------------------------ stamps: newest at the muzzle, older ones sink back and fade
for (var i = 0; i < array_length(stamps); i++)
{
    var _s = stamps[i];
    var _m = muzzle(_s.dir);
    var _back = _s.t * 0.25;
    var _gx = (_m[0] - lengthdir_x(_back, _s.dir) - _cx) * _gs;
    var _gy = (_m[1] - lengthdir_y(_back, _s.dir) - _cy) * _gs;
    var _a = (_s.t < STAMP_FRAMES * 0.5) ? 1 : 1 - (_s.t - STAMP_FRAMES * 0.5) / (STAMP_FRAMES * 0.5);
    var _pop = min(1, (_s.t + 1) / STAMP_POP_FRAMES);
    var _n = array_length(_s.labels);
    var _kw = UI_KEY_ART_W * STAMP_SCALE;
    var _total = _n * (_kw + 1) - 1;
    var _x0 = round(_gx - _total / 2);
    var _y0 = round(_gy - 8 * STAMP_SCALE - (1 - _pop) * 6);
    for (var j = 0; j < _n; j++)
    {
        var _l = _s.labels[j];
        var _tint = _l.dim ? make_colour_rgb(90, 90, 105) : (_l.upper ? explain_colour("caps") : (_l.power > 1 ? explain_colour("flow") : c_white));
        ui_scale_begin(_x0 + j * (_kw + 1), _y0, STAMP_SCALE);
        ui_draw_keycap(0, 0, UI_KEY_ART_W, _l.label, false, _tint, UI_LABEL_COLOUR, _a * (_l.dim ? 0.6 : 1));
        ui_scale_end();
        if (_l.dim)
        {
            draw_set_colour(make_colour_rgb(255, 120, 80));
            draw_set_alpha(_a);
            draw_line(_x0 + j * (_kw + 1), _y0 + 14, _x0 + j * (_kw + 1) + _kw, _y0 + 2);
            draw_set_alpha(1);
        }
    }
    if (_s.group)
    {
        // The bracket joining a volley's stamps
        draw_set_colour(explain_colour("flow"));
        draw_set_alpha(_a);
        var _bx0 = _x0 - 3, _bx1 = _x0 + _total + 2, _by0 = _y0 - 1, _by1 = _y0 + 16 * STAMP_SCALE;
        draw_line(_bx0, _by0, _bx0, _by1); draw_line(_bx0, _by0, _bx0 + 2, _by0); draw_line(_bx0, _by1, _bx0 + 2, _by1);
        draw_line(_bx1, _by0, _bx1, _by1); draw_line(_bx1, _by0, _bx1 - 2, _by0); draw_line(_bx1, _by1, _bx1 - 2, _by1);
        draw_set_alpha(1);
    }
}
draw_set_colour(c_white);

// ------------------------------------------------------------ callouts: words beside the stamps, floating up
// (hidden while a kiosk, copier, choice or pause panel covers the screen)
var _panel = instance_exists(obj_choice) || instance_exists(obj_pause);
with (obj_kiosk) if (open) _panel = true;
with (obj_copier) if (open) _panel = true;
if (!_panel) for (var i = 0; i < array_length(callouts); i++)
{
    var _c = callouts[i];
    var _side = (abs(lengthdir_x(1, _c.dir)) > 0.5) ? 0 : 1;      // firing sideways: words above; vertically: to the right
    var _gx = (_c.wx - _cx) * _gs, _gy = (_c.wy - _cy) * _gs;
    var _h = 6 * _c.scale + 2;
    var _x, _y;
    if (_side == 0) { _x = _gx - ui_text_width(_c.word) * _c.scale / 2; _y = _gy - 12 - _h * (_c.slot + 1) - _c.t * 0.3; }
    else { _x = _gx + 10; _y = _gy - 6 + _h * _c.slot - _c.t * 0.3; }
    var _a = min(1, (_c.life - _c.t) / 10);
    ui_text_draw_scaled(_x, _y, _c.word, _c.scale, explain_colour(_c.cat), _a);
}

// ------------------------------------------------------------ the paper tape: the line being typed
if (array_length(tape) > 0)
{
    var _top = GUI_H - UI_STRIP_BOTTOM - BOARD_TYPED_ROWS * UI_ROW_PITCH - 14;
    var _ty = _top - 6 * TAPE_SCALE - 8;
    var _tx = UI_STRIP_X;
    var _a = (tape_done > 0) ? min(1, tape_done / 20) : 1;
    // measure, then a paper strip behind the text
    var _w = 0;
    for (var i = 0; i < array_length(tape); i++)
    {
        var _t = tape[i];
        var _txt = _t.text;
        if (array_length(_t.group) > 0) { _txt = "["; for (var j = 0; j < array_length(_t.group); j++) _txt += ((j > 0) ? " " : "") + _t.group[j].text; _txt += "]"; }
        _w += (ui_text_width(_txt) + ((_t.power > 1) ? ui_text_width("X2") + 2 : 0) + 4) * TAPE_SCALE;
    }
    draw_set_alpha(0.85 * _a);
    draw_set_colour(make_colour_rgb(236, 230, 210));
    draw_rectangle(_tx - 4, _ty - 3, _tx + _w + 2, _ty + 6 * TAPE_SCALE + 1, false);
    draw_set_colour(make_colour_rgb(180, 170, 150));
    for (var hx = _tx; hx < _tx + _w; hx += 6) draw_point(hx, _ty - 3);   // sprocket holes
    draw_set_alpha(1);
    var _ink = make_colour_rgb(40, 36, 50);
    for (var i = 0; i < array_length(tape); i++)
    {
        var _t = tape[i];
        var _parts = (array_length(_t.group) > 0) ? _t.group : [_t];
        if (array_length(_t.group) > 0) { ui_text_draw_scaled(_tx, _ty, "[", TAPE_SCALE, explain_colour("flow"), _a); _tx += (ui_text_width("[") + 1) * TAPE_SCALE; }
        for (var j = 0; j < array_length(_parts); j++)
        {
            var _p = _parts[j];
            var _col = (_p[$ "dim"] ?? false) ? make_colour_rgb(150, 140, 130) : (_p.upper ? make_colour_rgb(150, 60, 200) : _ink);
            if (_p.text == "~") _col = make_colour_rgb(40, 120, 170);
            ui_scale_begin(_tx, _ty, TAPE_SCALE);
            ui_text_draw(0, 0, _p.text, _col, _a);
            ui_scale_end();
            var _tw = ui_text_width(_p.text) * TAPE_SCALE;
            if (_p.upper) { draw_set_colour(_col); draw_rectangle(_tx, _ty - 2, _tx + _tw, _ty - 2, false); }   // a capital: an accent bar
            if (_p[$ "dim"] ?? false) { draw_set_colour(make_colour_rgb(200, 80, 60)); draw_line(_tx - 1, _ty + 3 * TAPE_SCALE, _tx + _tw + 1, _ty + 3 * TAPE_SCALE); }
            _tx += _tw + 2;
            if (_p.power > 1)
            {
                var _pw = "X" + string(round(_p.power * 10) / 10);
                ui_text_draw(_tx, _ty + 6 * TAPE_SCALE - 6, _pw, make_colour_rgb(30, 130, 160), _a);
                _tx += ui_text_width(_pw) + 2;
            }
            if (j < array_length(_parts) - 1) _tx += 2 * TAPE_SCALE;
        }
        if (array_length(_t.group) > 0) { ui_text_draw_scaled(_tx, _ty, "]", TAPE_SCALE, explain_colour("flow"), _a); _tx += (ui_text_width("]") + 1) * TAPE_SCALE; }
        _tx += 4 * TAPE_SCALE;
    }
    draw_set_colour(c_white);
}
