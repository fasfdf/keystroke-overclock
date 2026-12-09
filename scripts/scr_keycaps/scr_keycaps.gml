// scr_keycaps: the keycap table. One entry per key of the ANSI 60% board, in board order
// (row 1 left to right, then rows 2 to 5). Adding or changing a key means editing its entry here.
// Tags are pipeline tags (scr_pipeline) or carriage flow tags; keycap_implemented_tags() lists the ones
// that work today, and the board strip flags any keycap whose tags are not all implemented yet.

enum KEY_KIND
{
    SHOT,       // typed: fires through the pipeline
    MODIFIER,   // typed: changes another key (usually the key below)
    FLOW,       // typed: changes the typing itself (skips, groups, repeats, the Return)
    RAIL,       // row 5 only: never typed, always-on passive
    UTILITY,    // typed or pressed: does something that is not a shot
    MOVE,       // W, A, S, D: movement only. Never typed (the carriage skips them), no effect on shots
}

enum KEY_AFFECTS
{
    NONE,
    NEXT,       // the next key typed on the same row
    PREV,       // the key typed just before it
    BELOW,      // the socket directly underneath (column trace)
    ABOVE,      // the sockets directly above (Space, AltGr); needed by those two keys
    ROW,        // every key on its row
    GROUP,      // every key between [ and ]
}

/// Stats are multipliers on the base values in scr_tuning (SHOT_DAMAGE, SHOT_SPEED, SHOT_RANGE, SHOT_SIZE).
function key_stats(_damage = KEY_DMG_NORMAL, _speed = KEY_SPD_NORMAL, _range = KEY_RNG_NORMAL, _size = KEY_SIZE_NORMAL)
{
    return { damage : _damage, speed : _speed, range : _range, size : _size };
}

function keycap_def(_id, _label, _name, _width, _kind, _heat, _stats, _tags, _affects, _desc)
{
    return {
        id      : _id,       // "KEY_Q"
        label   : _label,    // text on the keycap
        name    : _name,
        width   : _width,    // in key units (1u, 1.25u ...); a keycap fits any socket of the same width
        kind    : _kind,
        heat    : _heat,     // Heat added when typed
        stats   : _stats,
        tags    : _tags,
        affects : _affects,
        desc    : _desc,
    };
}

/// All 61 keycaps in board order. Rows have 14, 14, 13, 12 and 8 keys (see scr_board).
function keycap_list()
{
    static list = undefined;
    if (list != undefined) return list;

    // One row per key: id, label, name, tier, kind, Heat, stats, tags, what it affects, description.
    list = [
        // --- Row 1: numbers and operators (modify the key below) ---------------------------------------
        keycap_def("KEY_ESC", "ESC", "Emergency Abort", 1, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["TIME_FREEZE", "ABORT_NOVA"], KEY_AFFECTS.NONE,
            "Passive, never typed. Auto-triggers when a hit would crash you: time freezes briefly and all Heat vents in a nova with brief invulnerability. Once per floor. The physical Esc key is always pause."),
        keycap_def("KEY_1", "1", "Orbital One", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_ONCE_PER_LOOP_TRIPLE", "SHIFTS_TO_BANG"], KEY_AFFECTS.BELOW,
            "A floating \"1\" orbits you, blocking shots and dealing contact damage, and it boosts the key below it: that key fires once per loop at triple damage."),
        keycap_def("KEY_2", "2", "Orbital Two", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_DOUBLE_FIRE"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: it fires twice."),
        keycap_def("KEY_3", "3", "Orbital Three", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_FAN_3"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: it fires in a three-way fan."),
        keycap_def("KEY_4", "4", "Orbital Four", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_WALL_BOUNCE_4"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: its shots bounce off walls four times."),
        keycap_def("KEY_5", "5", "Orbital Five", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_EVERY_5TH_CRIT"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: every fifth shot is a guaranteed crit with knockback."),
        keycap_def("KEY_6", "6", "Orbital Six", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_BANK_6"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: it banks up to six charges while you are not firing, then dumps them at once."),
        keycap_def("KEY_7", "7", "Lucky Seven", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_JACKPOT_7"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: a 1-in-7 chance to jackpot for x7 damage."),
        keycap_def("KEY_8", "8", "Orbital Eight", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_BURST_8", "SHIFTS_TO_STAR"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: its shots burst into eight mini shots on impact."),
        keycap_def("KEY_9", "9", "Orbital Nine", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["ORBITAL", "MOD_CIRCLE_FIRST"], KEY_AFFECTS.BELOW,
            "Orbital as above. Boost to the key below: its shots circle you briefly before launching."),
        keycap_def("KEY_0", "0", "Zero", 1, KEY_KIND.MODIFIER, KEY_HEAT_NONE, key_stats(), ["MOD_DOUBLE_BELOW", "CRIT_VENT"], KEY_AFFECTS.BELOW,
            "Doubles the effect of the key directly below it, and vents Heat when you land a crit."),
        keycap_def("KEY_MINUS", "-", "Minus", 1, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["SMALL_HITBOX", "AGILITY"], KEY_AFFECTS.NONE,
            "Passive, never typed. Tightens your hitbox and increases your agility: faster acceleration and turning, and a shorter dash cooldown."),
        keycap_def("KEY_EQUALS", "=", "Equals", 1, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["SHARE_DAMAGE"], KEY_AFFECTS.NONE,
            "Passive, never typed. Equalises: a portion of the damage you deal is shared with every enemy within a radius of the target you hit."),
        keycap_def("KEY_BACKSPACE", "BKSP", "Backspace", 2, KEY_KIND.FLOW, KEY_HEAT_MED, key_stats(), ["ERASE_SWEEP", "REWIND_LAST_SHOT"], KEY_AFFECTS.PREV,
            "Typed (takes a beat): an eraser sweep in your aim direction deletes the enemy projectiles it touches, and your last shot is rewound back to you, dealing double damage on the way and cooling Heat when it arrives."),
        // --- Row 2 -------------------------------------------------------------------------------------
        keycap_def("KEY_TAB", "TAB", "Tab", 1.5, KEY_KIND.FLOW, KEY_HEAT_LOW, key_stats(), ["INDENT", "DASH_LATERAL", "TARGET_SWAP", "SPAWN_SNAP"], KEY_AFFECTS.NEXT,
            "Press for a lateral dash (also target-swap). Typed: skips the next key in the sequence and boosts (doubles) the key after it. Can snap a shot's spawn point toward a target."),
        keycap_def("KEY_Q", "Q", "Queue", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "QUEUE"], KEY_AFFECTS.NONE,
            "Holds its shot and releases two at the next Carriage Return."),
        keycap_def("KEY_W", "W", "Forward", 1, KEY_KIND.MOVE, KEY_HEAT_NONE, key_stats(), ["MOVE_UP"], KEY_AFFECTS.NONE,
            "Movement key. Passive, never typed. Boosts your speed when moving up, more per tier. (You can always move; the keycap makes that direction faster.)"),
        keycap_def("KEY_E", "E", "Espresso", 1, KEY_KIND.FLOW, KEY_HEAT_HIGH, key_stats(), ["ESPRESSO"], KEY_AFFECTS.NONE,
            "Typed (takes a beat): a sip that raises fire rate for a few seconds, refreshed each time it is typed; adds extra Heat."),
        keycap_def("KEY_R", "R", "Reply All", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_NORMAL, KEY_SPD_SLOW, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "HOMING"], KEY_AFFECTS.NONE,
            "Paper plane: a slow homing glider."),
        keycap_def("KEY_T", "T", "Tape", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "TAPE_DETONATE"], KEY_AFFECTS.NONE,
            "Sticks to the target and detonates at the next Carriage Return."),
        keycap_def("KEY_Y", "Y", "Y-Split", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "FORK"], KEY_AFFECTS.NONE,
            "Forks into two shots partway through its flight."),
        keycap_def("KEY_U", "U", "U-Turn", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "BOOMERANG"], KEY_AFFECTS.NONE,
            "Boomerang: flies out and returns, hitting both ways."),
        keycap_def("KEY_I", "I", "I-Beam", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BEAM_INSTANT"], KEY_AFFECTS.NONE,
            "Thin instant laser, like a text cursor."),
        keycap_def("KEY_O", "O", "O-Ring", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["RING_BLAST"], KEY_AFFECTS.NONE,
            "Expanding ring shockwave centred on you."),
        keycap_def("KEY_P", "P", "Piercing Thumbtacks", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_NORMAL, KEY_SPD_FAST, KEY_RNG_NORMAL, KEY_SIZE_SMALL), ["BASIC", "PIERCE"], KEY_AFFECTS.NONE,
            "Thumbtacks that pierce through enemies."),
        keycap_def("KEY_LBRACKET", "[", "Open Bracket", 1, KEY_KIND.FLOW, KEY_HEAT_LOW, key_stats(), ["GROUP_OPEN"], KEY_AFFECTS.GROUP,
            "Starts a group."),
        keycap_def("KEY_RBRACKET", "]", "Close Bracket", 1, KEY_KIND.FLOW, KEY_HEAT_LOW, key_stats(), ["GROUP_CLOSE"], KEY_AFFECTS.GROUP,
            "Ends a group: every key between [ and ] fires at the same instant as one volley."),
        keycap_def("KEY_BACKSLASH", "\\", "Backslash", 1.5, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["DIAG_BACK", "BEAM_DIAGONAL", "BEAM_RICOCHET"], KEY_AFFECTS.NONE,
            "Diagonal ricocheting laser. With / on the board: both become the X-Factor cross-laser."),
        // --- Row 3 -------------------------------------------------------------------------------------
        keycap_def("KEY_CAPS", "CAPS", "Overclock Toggle", 1.75, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["OVERCLOCK_TOGGLE"], KEY_AFFECTS.NONE,
            "Never typed; press Caps Lock (or Q, because Caps Lock is unreliable on some keyboards and in browsers) to toggle. While lit it cranks output, speed and fire rate to 11 while increasing Heat build-up and incoming risk."),
        keycap_def("KEY_A", "A", "Left", 1, KEY_KIND.MOVE, KEY_HEAT_NONE, key_stats(), ["MOVE_LEFT"], KEY_AFFECTS.NONE,
            "Movement key. Passive, never typed. Boosts your speed when moving left, more per tier. (You can always move; the keycap makes that direction faster.)"),
        keycap_def("KEY_S", "S", "Back", 1, KEY_KIND.MOVE, KEY_HEAT_NONE, key_stats(), ["MOVE_DOWN"], KEY_AFFECTS.NONE,
            "Movement key. Passive, never typed. Boosts your speed when moving down, more per tier. (You can always move; the keycap makes that direction faster.)"),
        keycap_def("KEY_D", "D", "Right", 1, KEY_KIND.MOVE, KEY_HEAT_NONE, key_stats(), ["MOVE_RIGHT"], KEY_AFFECTS.NONE,
            "Movement key. Passive, never typed. Boosts your speed when moving right, more per tier. (You can always move; the keycap makes that direction faster.)"),
        keycap_def("KEY_F", "F", "Flag", 1, KEY_KIND.SHOT, KEY_HEAT_LOW, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "FLAG"], KEY_AFFECTS.NONE,
            "Flags the target: flagged enemies take bonus damage. (Ctrl + F makes shots curve toward it.)"),
        keycap_def("KEY_G", "G", "Glue", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "ROOT"], KEY_AFFECTS.NONE,
            "Roots the target briefly."),
        keycap_def("KEY_H", "H", "Highlighter", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "BURN_TRAIL"], KEY_AFFECTS.NONE,
            "Leaves a burning line along its path."),
        keycap_def("KEY_J", "J", "Paper Jam", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(), ["BASIC", "STUN"], KEY_AFFECTS.NONE,
            "Stuns the target and stops it shooting for a moment."),
        keycap_def("KEY_K", "K", "Kickback", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_HEAVY, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "KNOCKBACK_HUGE", "RECOIL"], KEY_AFFECTS.NONE,
            "Huge knockback on the target and a recoil shove on you."),
        keycap_def("KEY_L", "L", "Laser Pointer", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BEAM_SWEEP"], KEY_AFFECTS.NONE,
            "Laser pointer beam that sweeps with your aim."),
        keycap_def("KEY_SEMICOLON", ";", "Semicolon", 1, KEY_KIND.FLOW, KEY_HEAT_LOW, key_stats(), ["CHARGE_NEXT"], KEY_AFFECTS.NEXT,
            "A pause for effect: a brief delay, then the next key is charged for double power."),
        keycap_def("KEY_QUOTE", "'", "Quote", 1, KEY_KIND.FLOW, KEY_HEAT_LOW, key_stats(), ["REPEAT_PREV"], KEY_AFFECTS.PREV,
            "Repeats the previous key's shot at half power."),
        keycap_def("KEY_ENTER", "ENTER", "Carriage Return", 2.25, KEY_KIND.FLOW, KEY_HEAT_NONE, key_stats(), ["CARRIAGE_RETURN", "RETURN_VENT", "RETURN_CHAIN_LIGHTNING", "RETURN_COOLDOWN_RESET"], KEY_AFFECTS.ROW,
            "Triggers the row-completion finisher and vents Heat; scaled by the sequence length and Enter's tier. Every Return fires a shockwave. At Heat 70 or more the Return also discharges chain lightning that jumps between the last three enemies you hit and yanks loose keycaps and scrap toward you. At tier 3 or higher a Return also resets the dash, Tab and Space cooldowns."),
        // --- Row 4 -------------------------------------------------------------------------------------
        keycap_def("KEY_LSHIFT", "SHIFT", "Shift", 2.25, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["DASH", "SHIFT_NEIGHBOURS", "UPPERCASE", "SHIFTED_SYMBOLS"], KEY_AFFECTS.NEXT,
            "Dash with brief invulnerability and an afterimage decoy. Boosts velocity and piercing on the keys next to it (up, down, left, right). Typed: the next key is capitalised (bigger, slower, double damage) and symbols take their shifted form."),
        keycap_def("KEY_Z", "Z", "Zzz", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "SLEEP"], KEY_AFFECTS.NONE,
            "Sleep dart: the target sleeps. The first hit on a sleeping enemy deals bonus damage and wakes it."),
        keycap_def("KEY_X", "X", "X-Acto", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_HEAVY, KEY_SPD_FAST, KEY_RNG_SHORT, KEY_SIZE_NORMAL), ["SLASH_SHORT", "CUTTING"], KEY_AFFECTS.NONE,
            "Very short range, very high damage slash."),
        keycap_def("KEY_C", "C", "Corrosive Coffee", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "CORROSIVE_PUDDLE"], KEY_AFFECTS.NONE,
            "Splashes a corrosive puddle that deals damage over time."),
        keycap_def("KEY_V", "V", "Vacuum", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "VACUUM"], KEY_AFFECTS.NONE,
            "Pulls nearby enemies toward the impact point."),
        keycap_def("KEY_B", "B", "Bouncing Rubber Bands", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_NORMAL, KEY_SPD_FAST, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "RICOCHET"], KEY_AFFECTS.NONE,
            "Rubber bands that ricochet between walls and enemies."),
        keycap_def("KEY_N", "N", "Sticky Note", 1, KEY_KIND.SHOT, KEY_HEAT_LOW, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "STICKY_NOTE"], KEY_AFFECTS.NONE,
            "Sticks to the target; each note makes it take 10% more damage, stacking."),
        keycap_def("KEY_M", "M", "Magnet", 1, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["MAGNET"], KEY_AFFECTS.NONE,
            "Passive, never typed. Magnetises pickups and paperclips toward you."),
        keycap_def("KEY_COMMA", ",", "Comma", 1, KEY_KIND.FLOW, KEY_HEAT_LOW, key_stats(), ["COMMA_SPLIT"], KEY_AFFECTS.PREV,
            "Typed: the previous shot key on the row splits into three sub-projectiles on impact, each keeping its flight effects. With nothing before it, the comma fires a small shot of its own that splits. Rhythm bonus: if you have held fire without a break since the row began, it splits into five."),
        keycap_def("KEY_PERIOD", ".", "Full Stop", 1, KEY_KIND.SHOT, KEY_HEAT_HIGH, key_stats(KEY_DMG_HEAVY, KEY_SPD_SLOW, KEY_RNG_NORMAL, KEY_SIZE_BIG), ["BASIC", "KNOCKBACK_HUGE", "STUN"], KEY_AFFECTS.NONE,
            "Heavy \"Full Stop\" shot: high damage, massive knockback and a stun."),
        keycap_def("KEY_SLASH", "/", "Slash", 1, KEY_KIND.SHOT, KEY_HEAT_MED, key_stats(KEY_DMG_LIGHT, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["DIAG_FORWARD", "BEAM_DIAGONAL", "SHIFTS_TO_QUESTION"], KEY_AFFECTS.NONE,
            "Diagonal laser. With \\ on the board: X-Factor."),
        keycap_def("KEY_RSHIFT", "SHIFT", "Shift", 2.75, KEY_KIND.UTILITY, KEY_HEAT_NONE, key_stats(), ["DASH", "SHIFT_NEIGHBOURS", "UPPERCASE", "DASH_SECOND_CHARGE"], KEY_AFFECTS.NEXT,
            "Same as Left Shift: dash with brief invulnerability and an afterimage decoy, and velocity and piercing for the keys next to it. Owning both gives a second dash charge."),
        // --- Row 5: the modifier rail (never typed) ----------------------------------------------------
        keycap_def("KEY_LCTRL", "CTRL", "Control", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["UNLOCK_CTRL"], KEY_AFFECTS.NONE,
            "Unlocks Ctrl shortcuts (section 7)."),
        keycap_def("KEY_WIN", "WIN", "Start Menu", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["FLOOR_PICK_3"], KEY_AFFECTS.NONE,
            "At the start of each floor, choose one of three free keycaps."),
        keycap_def("KEY_LALT", "ALT", "Alt", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["UNLOCK_ALT", "IDLE_VENT"], KEY_AFFECTS.NONE,
            "Unlocks Alt shortcuts. Heat vents faster while you are not firing."),
        keycap_def("KEY_SPACE", "SPACE", "Spacebar", 6.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["AREA_ABOVE", "SHOCKWAVE_ACTIVE"], KEY_AFFECTS.ABOVE,
            "A long stabiliser key on the rail. Boosts area size and knockback on the keys slotted above it. Press Space to slam a room-wide shockwave that clears enemy projectiles (cooldown)."),
        keycap_def("KEY_RALT", "ALT", "AltGr", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["BURN_ABOVE"], KEY_AFFECTS.ABOVE,
            "Accents the keys directly above it: their shots also burn."),
        keycap_def("KEY_FN", "FN", "Function Layer", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["UNLOCK_FN"], KEY_AFFECTS.NONE,
            "Unlocks Fn shortcuts: the number row doubles as F1 to F12, Backspace as Delete, and WASD as arrow keys."),
        keycap_def("KEY_MENU", "MENU", "Context Menu", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["PICKUP_CHOICE_2"], KEY_AFFECTS.NONE,
            "Every keycap pickup offers a choice of two."),
        keycap_def("KEY_RCTRL", "CTRL", "Second Control", 1.25, KEY_KIND.RAIL, KEY_HEAT_NONE, key_stats(), ["CTRL_DOUBLE"], KEY_AFFECTS.NONE,
            "Ctrl shortcuts trigger twice as often."),
    ];
    return list;
}

/// Struct of keycaps keyed by id.
function keycap_table()
{
    static table = undefined;
    if (table != undefined) return table;
    table = {};
    var _list = keycap_list();
    for (var i = 0; i < array_length(_list); i++) table[$ _list[i].id] = _list[i];
    return table;
}

function keycap_get(_id)
{
    var _k = keycap_table()[$ _id];
    if (_k != undefined) return _k;
    if (_id == "PLAIN") return keycap_plain_shot();
    if (string_pos("SHIFT_", _id) == 1)
    {
        var _l = keycap_shifted_list();
        for (var i = 0; i < array_length(_l); i++) if (_l[i].id == _id) return _l[i];
    }
    return undefined;
}

function keycap_has_tag(_key, _tag)
{
    return array_contains(_key.tags, _tag);
}

/// Tags that do something today: pipeline tags with a handler in scr_pipeline, plus carriage flow tags, player
/// abilities and passives (scr_player / obj_player) and the rail.
function keycap_implemented_tags()
{
    // ACCELERATE, CONE_BLAST, ARC_SPLASH and SLOW_PUDDLE work in scr_pipeline but no key uses them at the moment.
    static tags = [
        "ABORT_NOVA", "ACCELERATE", "AGILITY", "ARC_SPLASH", "AREA_ABOVE", "BASIC", "BEAM_DIAGONAL", "BEAM_INSTANT",
        "BEAM_RICOCHET", "BEAM_SWEEP", "BOOMERANG", "BURN_ABOVE", "BURN_TRAIL", "CARRIAGE_RETURN", "CHARGE_NEXT",
        "COMMA_SPLIT", "CONE_BLAST", "CORROSIVE_PUDDLE", "CRIT_VENT", "CTRL_DOUBLE", "CUTTING", "DASH", "DASH_LATERAL",
        "DASH_SECOND_CHARGE", "DIAG_BACK", "DIAG_FORWARD", "ERASE_SWEEP", "ESPRESSO", "FLAG", "FLOOR_PICK_3", "FORK",
        "GROUP_CLOSE", "GROUP_OPEN", "HOMING", "IDLE_VENT", "INDENT", "KNOCKBACK_HUGE", "MAGNET", "MOD_BANK_6",
        "MOD_BURST_8", "MOD_CIRCLE_FIRST", "MOD_DOUBLE_BELOW", "MOD_DOUBLE_FIRE", "MOD_EVERY_5TH_CRIT", "MOD_FAN_3",
        "MOD_JACKPOT_7", "MOD_ONCE_PER_LOOP_TRIPLE", "MOD_WALL_BOUNCE_4", "MOVE_DOWN", "MOVE_LEFT", "MOVE_RIGHT",
        "MOVE_UP", "ORBITAL", "OVERCLOCK_TOGGLE", "PICKUP_CHOICE_2", "PIERCE", "QUEUE", "RECOIL", "REPEAT_PREV",
        "RETURN_CHAIN_LIGHTNING", "RETURN_COOLDOWN_RESET", "RETURN_VENT", "REWIND_LAST_SHOT", "RICOCHET", "RING_BLAST",
        "ROOT", "SHARE_DAMAGE", "SHIFT_NEIGHBOURS", "SHIFTED_SYMBOLS", "SHIFTS_TO_BANG", "SHIFTS_TO_QUESTION",
        "SHIFTS_TO_STAR", "SHOCKWAVE_ACTIVE", "SLASH_SHORT", "SLEEP", "SLOW_PUDDLE", "SMALL_HITBOX", "SPAWN_SNAP",
        "STICKY_NOTE", "STUN", "TAPE_DETONATE", "TARGET_SWAP", "TIME_FREEZE", "UNLOCK_ALT", "UNLOCK_CTRL",
        "UNLOCK_FN", "UPPERCASE", "VACUUM",
    ];
    return tags;
}

function keycap_tag_implemented(_tag)
{
    return array_contains(keycap_implemented_tags(), _tag);
}

/// True when every tag on the keycap works. The board strip flags keycaps where this is false.
function keycap_is_implemented(_key)
{
    var _tags = _key.tags;
    for (var i = 0; i < array_length(_tags); i++)
    {
        if (!keycap_tag_implemented(_tags[i])) return false;
    }
    return array_length(_tags) > 0;
}

/// Typed keys take a beat and add Heat when the carriage reaches them ("What gets typed"):
/// shot keys and flow keys. Everything else (movement, number keys, passives, Esc, both Shifts, the rail) is
/// skipped exactly like an empty socket. Enter is not typed: it is the Carriage Return itself.
function keycap_is_typed(_key)
{
    if (_key.kind != KEY_KIND.SHOT && _key.kind != KEY_KIND.FLOW) return false;
    return !keycap_has_tag(_key, "CARRIAGE_RETURN");
}

/// The plain shot: what each beat fires while the board has no typed keys. Not a keycap; never on the board.
function keycap_plain_shot()
{
    static plain = keycap_def("PLAIN", "", "Plain Shot", 1, KEY_KIND.SHOT, PLAIN_HEAT,
        key_stats(PLAIN_DAMAGE_MULT, PLAIN_SPEED_MULT, PLAIN_RANGE_MULT, KEY_SIZE_SMALL), ["BASIC"], KEY_AFFECTS.NONE,
        "A bare switch click: weak, slow, a little Heat.");
    return plain;
}

/// Shifted symbols: what a key typed right after Left Shift becomes. Not keycaps; never on
/// the board. A 1 or 8 in the socket right after Left Shift is typed as ! or * instead of being skipped
///; / after Left Shift becomes ?. Returns the symbol's keycap struct, or undefined.
function keycap_shifted_form(_key)
{
    static forms = {
        SHIFTS_TO_BANG : keycap_def("SHIFT_BANG", "!", "Alert!", 1, KEY_KIND.SHOT, KEY_HEAT_HIGH,
            key_stats(KEY_DMG_HEAVY, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["ALERT_SHOCKWAVE"], KEY_AFFECTS.NONE,
            "\"Alert!\" high-crit shockwave that stuns and frightens nearby enemies."),
        SHIFTS_TO_STAR : keycap_def("SHIFT_STAR", "*", "Star", 1, KEY_KIND.SHOT, KEY_HEAT_HIGH,
            key_stats(KEY_DMG_NORMAL, KEY_SPD_NORMAL, KEY_RNG_NORMAL, KEY_SIZE_NORMAL), ["BASIC", "STAR_BURST"], KEY_AFFECTS.NONE,
            "Multi-way radial burst: an eight-way star pattern."),
        SHIFTS_TO_QUESTION : keycap_def("SHIFT_QUESTION", "?", "Wildcard", 1, KEY_KIND.SHOT, KEY_HEAT_MED,
            key_stats(), ["BASIC", "WILDCARD"], KEY_AFFECTS.NONE,
            "Wildcard: rolls a random effect (burn, poison, freeze, charm or potted-plant transmutation), or mimics a key from your stash that is not equipped."),
    };
    var _names = variable_struct_get_names(forms);
    for (var i = 0; i < array_length(_names); i++) if (keycap_has_tag(_key, _names[i])) return forms[$ _names[i]];
    return undefined;
}

/// Every shifted symbol keycap (self-tests and the key table read these).
function keycap_shifted_list()
{
    return [keycap_shifted_form(keycap_get("KEY_1")), keycap_shifted_form(keycap_get("KEY_8")), keycap_shifted_form(keycap_get("KEY_SLASH"))];
}

function keycap_kind_name(_kind)
{
    static names = ["SHOT", "MODIFIER", "FLOW", "RAIL", "UTILITY", "MOVE"];
    return names[_kind];
}

/// Switch tiers: name and colour.
function tier_name(_tier)
{
    static names = ["", "Membrane", "Tactile", "Linear", "Overclocked"];
    return names[clamp(_tier, 0, TIER_MAX)];
}

function tier_colour(_tier)
{
    switch (_tier)
    {
        case 2:  return make_colour_rgb(110, 220, 110);   // Tactile: green
        case 3:  return make_colour_rgb(100, 170, 255);   // Linear: blue
        case 4:  return make_colour_rgb(255, 150, 50);    // Overclocked: orange
        default: return make_colour_rgb(200, 200, 210);   // Membrane: grey
    }
}

/// Find a keycap by what a person would type: its label ("T", "BKSP", "SHIFT") or its id without "KEY_"
/// ("BACKSPACE", "RSHIFT", "MINUS"). The first match in board order wins, so "SHIFT" is the left one.
function keycap_find_by_text(_text)
{
    var _t = string_upper(_text);
    var _list = keycap_list();
    for (var i = 0; i < array_length(_list); i++)
    {
        var _k = _list[i];
        if (_t == string_upper(_k.label) || _t == string_delete(_k.id, 1, 4)) return _k;
    }
    return undefined;
}
