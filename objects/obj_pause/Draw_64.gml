draw_set_alpha(0.6);
draw_set_colour(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
ui_text_draw_scaled(GUI_W / 2 - ui_text_width("PAUSED") * 2, GUI_H / 2 - 30, "PAUSED", 4, make_colour_rgb(140, 235, 255));
ui_text_draw_centred(GUI_W / 2, GUI_H / 2 + 6, "ESC OR ENTER: RESUME", c_white);
if (room == rm_floor)
{
    var _r = obj_game.run;
    var _fl = (_r.floor_number >= BOSS_FLOOR) ? "TOP FLOOR" : "FLOOR " + string(_r.floor_number);
    ui_text_draw_centred_outline(GUI_W / 2, GUI_H / 2 + 34, _fl + " - " + floor_name(_r.floor_number) + "    SEED " + string(_r.floor_seed_used), make_colour_rgb(255, 222, 130));
    if (DEBUG_ENABLED) ui_text_draw_centred(GUI_W / 2, GUI_H / 2 + 46, "(DEBUG: HOLD RIGHT MOUSE, TYPE SEED" + string(_r.floor_seed_used) + ", RELEASE TO REPLAY THIS FLOOR)", make_colour_rgb(150, 150, 170));
}
if (board_has_tag("ABORT_NOVA"))
{
    var _left = (floor_uses("ABORT_NOVA") >= 1) ? "USED THIS FLOOR" : "READY";
    ui_text_draw_centred_outline(GUI_W / 2, GUI_H / 2 + 20, "EMERGENCY ABORT (ESC KEYCAP): " + _left, make_colour_rgb(200, 200, 215));
}
ui_text_draw_centred_outline(GUI_W / 2, GUI_H / 2 + 54, "M: MAIN MENU", make_colour_rgb(255, 222, 130));
draw_set_colour(c_white);