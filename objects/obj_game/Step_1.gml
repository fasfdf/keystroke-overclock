/// Begin Step: note the first input (audio is allowed from then on), then decide whether the world advances.
if (!heard_input && (keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_any))) heard_input = true;

// The board key this frame: backquote by keycode, or by the character it types (layouts that move the key
// still type "`"), or the second key B. The menu and obj_game both read board_key; the character is consumed.
board_key = !debug_typing && (keyboard_check_pressed(BOARD_MENU_KEY) || keyboard_check_pressed(BOARD_MENU_KEY_ALT) || keyboard_lastchar == "`");
if (keyboard_lastchar == "`") keyboard_lastchar = "";
if (menu_cooldown > 0) menu_cooldown--;
ui_was_open = instance_exists(obj_board_menu) || instance_exists(obj_crash) || instance_exists(obj_pause) || instance_exists(obj_choice) || station_open()
              || instance_exists(obj_ride) || instance_exists(obj_win);

// The crash, the pause screen, a choice panel, the kiosk and copier, and Esc's abort freeze it; the board menu
// runs it at 10% (one frame in MENU_SLOWDOWN).
if (world_freeze > 0)
{
    world_freeze--;
    world_hold = true;
}
else if (instance_exists(obj_crash) || instance_exists(obj_pause) || instance_exists(obj_choice) || station_open()
         || instance_exists(obj_ride) || instance_exists(obj_win))     // the elevator ride: full pause, board menu included
{
    world_hold = true;
}
else if (instance_exists(obj_board_menu))
{
    menu_tick = (menu_tick + 1) mod MENU_SLOWDOWN;
    world_hold = (menu_tick != 0);
}
else
{
    menu_tick = 0;
    world_hold = false;
}

// Floors: count the run's time, and let instances well outside the view sleep (deactivated) so a full floor
// runs smoothly, web build included. Only furniture, pickups and scrap sleep; walls and machines stay awake.
if (room == rm_floor)
{
    if (!world_hold && instance_exists(obj_player)) run.time++;
    cull_t++;
    if (cull_t mod CULL_EVERY == 0) cull_world();
}
