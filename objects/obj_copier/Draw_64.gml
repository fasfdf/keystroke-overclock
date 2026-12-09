if (!open) exit;
draw_set_alpha(0.7);
draw_set_colour(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
var _px = 60, _py = 30, _pw = GUI_W - 120, _ph = GUI_H - 60;
var _blue = make_colour_rgb(160, 200, 255), _gold = make_colour_rgb(255, 222, 130), _red = make_colour_rgb(255, 120, 90);
draw_set_alpha(0.92);
draw_set_colour(make_colour_rgb(30, 30, 46));
draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
draw_set_alpha(1);
draw_set_colour(_blue);
draw_rectangle(_px, _py, _px + _pw, _py + _ph, true);
ui_text_draw_scaled(_px + 8, _py + 6, "COPIER", 2, _blue);
var _scrap_txt = "SCRAP: " + string(obj_game.run.scrap) + "   NEXT COPY: " + string(copier_price());
ui_text_draw(_px + _pw - 8 - ui_text_width(_scrap_txt), _py + 8, _scrap_txt, _gold);
var _odds = "JAM CHANCE: " + string(round(COPIER_JAM_CHANCE * 100)) + "%   A JAMMED COPY DOES NOTHING UNTIL THE NEXT ENCOUNTER IS CLEARED";
ui_text_draw(_px + 8, _py + 26, _odds, _red);
if (line != undefined) ui_text_draw_lines(_px + 8, _py + 38, ui_text_wrap(line.speaker + ": " + line.text, _pw - 16), c_white);

var _list = copier_candidates();
var _n = array_length(_list) + 1;
var _ly = _py + 58;
if (confirm)
{
    var _k = keycap_get(_list[sel].key);
    ui_text_draw_scaled(_px + 8, _ly, "COPY " + _k.label + " " + string_upper(_k.name) + " FOR " + string(copier_price()) + " SCRAP?", 2, _gold);
    if (obj_game.run.scrap < copier_price()) ui_text_draw(_px + 8, _ly + 60, "NOT ENOUGH SCRAP (YOU HAVE " + string(obj_game.run.scrap) + "). SMASH SMALL PROPS AND MACHINES FOR PAPERCLIPS.", _red);
    ui_text_draw(_px + 8, _ly + 22, string(round((1 - COPIER_JAM_CHANCE) * 100)) + "%: A WORKING COPY GOES TO YOUR STASH (SAME TIER).", make_colour_rgb(140, 235, 140));
    ui_text_draw(_px + 8, _ly + 32, string(round(COPIER_JAM_CHANCE * 100)) + "%: PAPER JAM. THE COPY STILL GOES TO YOUR STASH, BUT DOES NOTHING UNTIL THE NEXT ENCOUNTER IS CLEARED.", _red);
    ui_text_draw(_px + 8, _ly + 50, "ENTER OR SPACE: COPY IT    ESC: NO", c_white);
}
else
{
    var _first = clamp(sel - 8, 0, max(0, _n - 16));
    for (var i = _first; i < min(_n, _first + 16); i++)
    {
        var _yy = _ly + (i - _first) * 10;
        var _txt = (i == _n - 1) ? "LEAVE (ESC)" : (keycap_get(_list[i].key).label + "  " + string_upper(keycap_get(_list[i].key).name) + "  " + string_upper(tier_name(_list[i].tier)) + "  " + string(copier_price()) + " SCRAP");
        if (i == sel) { draw_set_colour(_gold); draw_rectangle(_px + 4, _yy - 1, _px + 7, _yy + 5, false); }
        ui_text_draw(_px + 10, _yy, _txt, (i == sel) ? _gold : c_white);
    }
    if (_n == 1) ui_text_draw(_px + 10, _ly + 12, "NOTHING TO COPY: PUT A KEYCAP ON YOUR BOARD (EACH KEYCAP CAN BE COPIED ONCE).", _red);
}
if (result != undefined)
{
    var _rk = keycap_get(result.key);
    ui_text_draw(_px + 8, _py + _ph - 24, result.jammed ? ("JAMMED: " + _rk.label + " COPY IS IN YOUR STASH, OUT OF ORDER UNTIL THE NEXT FIGHT IS CLEARED.") : ("COPIED: " + _rk.label + " IS IN YOUR STASH. PUT IT ON THE BOARD WITH ` OR B."), result.jammed ? _red : make_colour_rgb(140, 235, 140));
}
ui_text_draw(_px + 8, _py + _ph - 12, "UP / DOWN: CHOOSE    ENTER OR SPACE: SELECT    ESC: BACK", make_colour_rgb(180, 180, 200));
draw_set_colour(c_white);
