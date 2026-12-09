// scr_tutorial_text: every tutorial word, as data, so it can be rewritten without touching the objects.
// The font is uppercase only. Keep each line to about 60 characters (it is drawn at 2x).

/// The tutorial floor (rm_tutorial): one step per room, in order. obj_tut_floor checks
/// each step's goal by id. keys: keycaps drawn beside the text ("@0" to "@3" are the arrow keys: right, up,
/// left, down).
function tutorial_floor_steps()
{
    static steps = [
        { id : "move", keys : ["W", "A", "S", "D"],
          lines : ["MOVE WITH W A S D.",
                   "YOU CAN ALWAYS MOVE. W A S D KEYCAPS JUST ADD SPEED."] },
        { id : "fire", keys : ["@1", "@2", "@3", "@0"],
          lines : ["HOLD AN ARROW KEY TO FIRE: UP, DOWN, LEFT OR RIGHT.",
                   "NO KEYCAPS YET, SO IT IS A PLAIN SHOT. BREAK THE CABINET."] },
        { id : "enter", keys : ["ENTER"],
          lines : ["ENTER IS YOUR CARRIAGE RETURN. FIRING BUILDS HEAT.",
                   "TAKE IT, THEN WHILE FIRING PRESS ENTER: A RETURN VENTS HEAT."] },
        { id : "typing", keys : ["P"],
          lines : ["HOLDING FIRE TYPES YOUR BOARD, LEFT TO RIGHT, ROW BY ROW.",
                   "TAKE P AND FIRE. EACH KEY POPS UP; THE TAPE PRINTS THE LINE."] },
        { id : "board", keys : ["`", "B"],
          lines : ["PRESS ` OR B FOR THE BOARD. GOLD SOCKETS DOUBLE OUTPUT.",
                   "DRAG P ONTO A GOLD SOCKET, THEN CLICK TEST FIRE."] },
        { id : "dash", keys : ["SHIFT"],
          lines : ["TAKE SHIFT. SHIFT DASHES, AND NOTHING HITS YOU MID-DASH.",
                   "DASH THROUGH THE BULLET STREAM TO OPEN THE DOOR."] },
        { id : "fight", keys : [],
          lines : ["EVERY ATTACK IS TELEGRAPHED: WATCH FOR RATTLES AND MARKS.",
                   "DESTROY ALL THREE MACHINES."] },
        { id : "overclock", keys : ["ENTER"],
          lines : ["AT 100 HEAT YOU OVERCLOCK: STRONGER, BUT ONE HIT CRASHES.",
                   "STAND IN THE HOT EXHAUST TO REACH 100, THEN VENT BELOW IT."] },
        { id : "elevator", keys : [],
          lines : ["THE ELEVATOR GOES UP TO FLOOR 1, WHERE THE RUN BEGINS.",
                   "STEP IN WHEN YOU ARE READY."] },
    ];
    return steps;
}

/// Extra lines on the tutorial floor.
function tutorial_floor_text()
{
    static text = {
        skip     : "SPACE: SKIP THE TUTORIAL (YOU HAVE FINISHED IT BEFORE)",
        done     : "DONE. THE DOOR IS OPEN.",
        retry    : "PRESS ANY KEY TO RETRY THIS ROOM_",
        floor_1  : "FLOOR 1",
        floor_1b : "THE RUN BEGINS",
    };
    return text;
}

/// Contextual hints for things that first happen later in a run (obj_tutorial): one line above the board strip,
/// shown once (saved), gone after a few seconds.
function tutorial_hint_text()
{
    static text = {
        passive  : "PASSIVE KEYS ARE NEVER TYPED: THEY WORK JUST BY BEING ON THE BOARD",
        number   : "NUMBER KEYS ORBIT YOU AND BOOST THE KEY BELOW THEM ON THE BOARD",
        bracket  : "KEYS BETWEEN [ AND ] ON ONE ROW FIRE TOGETHER AS ONE VOLLEY",
        shortcut : "SHORTCUT: KEYS THAT BELONG TOGETHER UNLOCK A BONUS ON THE BOARD",
    };
    return text;
}
