if (state == ENEMY_STATE.DEAD)
{
    draw_sprite_ext(sprite_index, 0, x, y, 1, 1, 0, c_dkgray, 0.6);
    ui_text_draw_outlined(x - floor(ui_text_width("KO") / 2), bbox_top - 10, "KO", c_red, c_black);
    exit;
}
event_inherited();
var _txt = string(ceil(hp));
var _col = (hp > hp_max * 0.5) ? c_white : ((hp > hp_max * 0.25) ? c_yellow : c_orange);
ui_text_draw_outlined(x - floor(ui_text_width(_txt) / 2), bbox_top - 10, _txt, _col, c_black);
