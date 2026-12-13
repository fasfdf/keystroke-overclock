t++;
if (returning_menu) exit;

switch (phase)
{
    case CRASH_PHASE.FREEZE:
        camera_shake(CRASH_SHAKE * (1 - t / CRASH_FREEZE_FRAMES));
        if (t >= CRASH_FREEZE_FRAMES) { phase = CRASH_PHASE.SCREEN; t = 0; }
        break;
    case CRASH_PHASE.SCREEN:
        if (t > CRASH_INPUT_DELAY && (keyboard_check_pressed(ord("M")) || keyboard_check_pressed(vk_escape)))
        {
            returning_menu = true;
            ui_return_to_main_menu();
            exit;
        }
        if (t > CRASH_INPUT_DELAY && keyboard_check_pressed(vk_anykey))
        {
            if (results) { phase = CRASH_PHASE.RESULTS; t = 0; }
            else if (instance_exists(obj_game)) obj_game.restart_run();
        }
        break;
    case CRASH_PHASE.RESULTS:
        if (t > CRASH_INPUT_DELAY && (keyboard_check_pressed(ord("M")) || keyboard_check_pressed(vk_escape)))
        {
            returning_menu = true;
            ui_return_to_main_menu();
            exit;
        }
        if (t > CRASH_INPUT_DELAY && keyboard_check_pressed(vk_anykey) && instance_exists(obj_game))
        {
            obj_game.restart_run();
        }
        break;
}