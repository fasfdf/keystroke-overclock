t++;
switch (phase)
{
    case CRASH_PHASE.FREEZE:
        camera_shake(CRASH_SHAKE * (1 - t / CRASH_FREEZE_FRAMES));
        if (t >= CRASH_FREEZE_FRAMES) { phase = CRASH_PHASE.SCREEN; t = 0; }
        break;
    case CRASH_PHASE.SCREEN:
        // Any key reboots (after a short delay, so a key held while dying does not skip the screen).
        if (t > CRASH_INPUT_DELAY && keyboard_check_pressed(vk_anykey))
        {
            if (results) { phase = CRASH_PHASE.RESULTS; t = 0; }
            else obj_game.restart_run();
        }
        break;
    case CRASH_PHASE.RESULTS:
        if (t > CRASH_INPUT_DELAY && keyboard_check_pressed(vk_anykey)) obj_game.restart_run();
        break;
}
