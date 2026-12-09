/// obj_crash: a hit while Overclocked. The world freezes and shakes, then the error screen; any key reboots.
// While this exists the world is held (obj_game Begin Step), so nothing moves behind it.
enum CRASH_PHASE
{
    FREEZE,
    SCREEN,
    RESULTS,    // the run is over: floor reached, time, keycaps found, machines destroyed (not in the tutorial)
}
phase = CRASH_PHASE.FREEZE;
t = 0;
camera_shake(CRASH_SHAKE);
sfx_play(snd_crash, 0.9);

// The error report, in the game's own words. Font is uppercase only.
var _codes = ["0X0B11", "0X0FF1CE", "0X0C0FFEE", "0X11"];
code = _codes[irandom(array_length(_codes) - 1)];
lines = [
    "KEYSTROKE.EXE HAS STOPPED TYPING",
    "",
    "A FATAL THERMAL EXCEPTION " + code + " OCCURRED IN THE INTERN.",
    "THE INTERN WAS RUNNING AT 11 AND TOOK ONE MORE HIT.",
    "",
    "- UNSAVED KEYCAPS HAVE BEEN RETURNED TO THE SUPPLY CLOSET.",
    "- KERNEL-11 HAS LOGGED THE INCIDENT. IT IS THRILLED.",
    "- TIP: A CARRIAGE RETURN VENTS HEAT. SO DOES LETTING GO.",
];
// In the tutorial a crash only restarts the room you are in.
prompt = (room == rm_tutorial) ? tutorial_floor_text().retry : "PRESS ANY KEY_";
// The run's results (a crash ends the run). The best floor is saved now.
results = (room != rm_tutorial && room != rm_test_office);
best_before = obj_game.best_floor();
if (results) obj_game.save_best(obj_game.run.floor_number);
