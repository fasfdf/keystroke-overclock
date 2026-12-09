t++;
if (instance_exists(obj_player))
{
    obj_player.heat = heat0 * max(0, 1 - t / RIDE_VENT_FRAMES);
    obj_player.overclocked = false;
}
if (t > 30 && !instance_exists(obj_board_menu) && obj_game.menu_cooldown <= 0 && keyboard_check_pressed(vk_enter)) obj_game.next_floor();
