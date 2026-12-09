if (!open) exit;
draw_set_alpha(0.7);
draw_set_colour(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
var _px = 30, _py = 30, _pw = GUI_W - 60, _ph = GUI_H - 60;
draw_set_alpha(0.92);
draw_set_colour(make_colour_rgb(30, 30, 46));
draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
draw_set_alpha(1);
draw_set_colour(make_colour_rgb(140, 235, 180));
draw_rectangle(_px, _py, _px + _pw, _py + _ph, true);
ui_text_draw_scaled(_px + 8, _py + 6, "IT REQUISITION KIOSK", 2, make_colour_rgb(140, 235, 180));
ui_text_draw(_px + _pw - 8 - ui_text_width("SCRAP: " + string(obj_game.run.scrap)), _py + 9, "SCRAP: " + string(obj_game.run.scrap), make_colour_rgb(220, 225, 240));

// The kiosk talking: a big portrait and its line
var _fx = _px + 12, _fy = _py + 30;
draw_set_colour(make_colour_rgb(50, 50, 70));
draw_rectangle(_fx, _fy, _fx + 90, _fy + 110, false);
draw_sprite_ext(sprite_index, 0, _fx + 45, _fy + 104, 3, 3, 0, c_white, 1);
kiosk_face(_fx + 45, _fy + 104 - (y - bbox_top) * 3 + 21, 3, (t div 8) mod 2 == 0);
if (line != undefined)
{
    var _ll = ui_text_wrap(line.text, _pw - 130);
    ui_text_draw(_fx + 100, _fy, line.speaker + ":", make_colour_rgb(140, 235, 180));
    ui_text_draw_lines(_fx + 100, _fy + 10, _ll, c_white);
}

var _lx = _fx + 100, _ly = _fy + 40;
var _gold = make_colour_rgb(255, 222, 130);
if (page == "main")
{
    var _detail = "";
    for (var i = 0; i < 6; i++)
    {
        var _txt = "", _col = c_white;
        if (i <= 2)
        {
            var _o = offer[i];
            var _k = keycap_get(_o.key);
            _txt = _o.sold ? "SOLD OUT" : (_k.label + "  " + string_upper(_k.name) + " (" + string_upper(tier_name(_o.tier)) + ")  " + string(kiosk_price(_o.tier)) + " SCRAP");
            if (_o.sold) _col = make_colour_rgb(120, 120, 140);
            else if (obj_game.run.scrap < kiosk_price(_o.tier)) _col = make_colour_rgb(200, 140, 140);
            if (i == sel && !_o.sold) _detail = _k.desc + (run_has_key(_k.id) ? "  (OWNED: BUYING IT ADDS A TIER)" : "");
        }
        else if (i == 3) { _txt = "REROLL THE OFFER  " + string(kiosk_reroll_price()) + " SCRAP (PRICE RISES EACH TIME)"; if (i == sel) _detail = "THREE NEW KEYCAPS. EACH REROLL THIS FLOOR COSTS " + string(KIOSK_REROLL_STEP) + " MORE."; }
        else if (i == 4) { _txt = "UPGRADE AN OWNED KEYCAP ONE TIER"; if (i == sel) _detail = "PICK ANY KEYCAP ON YOUR BOARD OR IN YOUR STASH. PRICE DEPENDS ON ITS TIER."; }
        else _txt = "LEAVE (ESC)";
        if (i == sel) { draw_set_colour(_gold); draw_rectangle(_lx - 6, _ly + i * 11 - 1, _lx - 3, _ly + i * 11 + 5, false); }
        ui_text_draw(_lx, _ly + i * 11, _txt, (i == sel) ? _gold : _col);
    }
    if (_detail != "") ui_text_draw_lines(_lx, _ly + 74, ui_text_wrap(_detail, _pw - 130), make_colour_rgb(200, 200, 215));
}
else
{
    var _list = kiosk_upgradable();
    var _n = array_length(_list) + 1;
    var _first = clamp(up_sel - 7, 0, max(0, _n - 14));
    for (var i = _first; i < min(_n, _first + 14); i++)
    {
        var _yy = _ly + (i - _first) * 10;
        var _txt;
        if (i == _n - 1) _txt = "BACK (ESC)";
        else
        {
            var _u = _list[i];
            var _k = keycap_get(_u.key);
            _txt = _k.label + "  " + string_upper(_k.name) + "  " + string_upper(tier_name(_u.tier)) + " -> " + string_upper(tier_name(_u.tier + 1))
                 + "  " + string(kiosk_upgrade_price(_u.tier)) + " SCRAP" + ((_u.where == "stash") ? "  (STASH)" : "");
        }
        if (i == up_sel) { draw_set_colour(_gold); draw_rectangle(_lx - 6, _yy - 1, _lx - 3, _yy + 5, false); }
        ui_text_draw(_lx, _yy, _txt, (i == up_sel) ? _gold : c_white);
    }
    if (_n == 1) ui_text_draw(_lx, _ly + 14, "NOTHING TO UPGRADE: EVERY KEYCAP IS AT MAX TIER, OR YOU OWN NONE.", make_colour_rgb(200, 140, 140));
}
ui_text_draw(_px + 8, _py + _ph - 12, "UP / DOWN: CHOOSE    ENTER OR SPACE: CONFIRM    ESC: BACK", make_colour_rgb(180, 180, 200));
draw_set_colour(c_white);
