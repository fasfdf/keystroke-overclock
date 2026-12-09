if (state == ENEMY_STATE.DEAD) exit;
if (state == ENEMY_STATE.WINDUP) telegraph_lines(x, y - 14, pattern_fan_dirs(aim, 3 + bullet_extra(), 30), 90, 1 - state_timer / RACK_WINDUP, make_colour_rgb(255, 70, 70));
draw_set_alpha(1);
event_inherited();
if (state == ENEMY_STATE.WINDUP) ui_text_draw_outlined(x - 1, bbox_top - 9, "!", make_colour_rgb(255, 60, 60), c_black);
