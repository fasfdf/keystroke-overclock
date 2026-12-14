/// obj_win: KERNEL-11 is down. A simple win screen for now: the run's numbers, then a new run.
t = 0;
returning_menu = false;
if (instance_exists(obj_game))
{
    obj_game.save_best(BOSS_FLOOR);
    obj_game.clear_saved_run();
    obj_game.tut_from_menu = false;
}
ini_open(SAVE_FILE);
ini_write_real("run", "won", ini_read_real("run", "won", 0) + 1);
ini_close();