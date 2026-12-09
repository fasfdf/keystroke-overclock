/// obj_keystroke: makes the typing readable without looking away from the action. obj_carriage reports every
/// key it types (receive); this shows it:
///  - a stamp: the typed key's keycap pops up at the muzzle for half a second and the shot leaves through it
///  - callouts: a word or two next to the stamp when one key changes another ("X2", "SKIP", "VOLLEY" ...),
///    large for the first few uses of each word, then small (or always small with reduced callouts)
///  - volleys: the bracket group's stamps side by side inside brackets, one wide muzzle flash, a volley sound
///  - the paper tape: the line being typed, printed as text above the board strip, cleared on the next row
// Drawn in the GUI layer (twice the game's resolution) so the keycap labels stay crisp.
stamps = [];        // { labels : [{ label, upper, power, dim }], dir, t, group }
callouts = [];      // { word, cat, t, life, scale, wx, wy (world anchor), dy (stack slot) }
tape = [];          // tokens of the current line: { text, col, power, upper, dim, group : [labels] }
tape_done = 0;      // > 0: the line was Returned; it stays this long, and the next key starts a new line
flash_t = 0;        // the volley's wide muzzle flash
flash_dir = 0;
flash_w = 0;

/// Muzzle point in the world: the shot origin pushed out along the aim.
muzzle = function(_dir)
{
    var _pl = instance_find(obj_player, 0);
    if (_pl == noone) return [0, 0];
    var _o = _pl.carriage.shot_origin();
    return [_o[0] + lengthdir_x(STAMP_AHEAD, _dir), _o[1] + lengthdir_y(STAMP_AHEAD, _dir)];
};

reduced = function()
{
    return obj_game.reduced_callouts;
};

/// Show a callout word near the muzzle. Each word is big the first CALLOUT_FULL_USES times it appears.
add_callout = function(_word, _cat, _dir)
{
    if (reduced() && (_cat == "gold" || _word == "PIERCE+" || _word == "FASTER")) return;
    var _uses = obj_game.callout_uses;
    var _n = (_uses[$ _word] ?? 0) + 1;
    _uses[$ _word] = _n;
    var _full = (_n <= CALLOUT_FULL_USES) && !reduced();
    var _m = muzzle(_dir);
    // The same word already showing: restart it instead of drawing a second copy on top
    for (var i = 0; i < array_length(callouts); i++)
    {
        if (callouts[i].word == _word) { callouts[i].t = 0; callouts[i].wx = _m[0]; callouts[i].wy = _m[1]; callouts[i].dir = _dir; return; }
    }
    // Too many at once: the oldest goes
    while (array_length(callouts) >= CALLOUT_MAX) array_delete(callouts, 0, 1);
    // The lowest stack slot no showing word is using, so words never sit on top of each other
    var _slot = 0;
    var _busy = true;
    while (_busy)
    {
        _busy = false;
        for (var i = 0; i < array_length(callouts); i++) if (callouts[i].slot == _slot) { _busy = true; _slot++; break; }
    }
    array_push(callouts, { word : _word, cat : _cat, t : 0, life : _full ? CALLOUT_FRAMES_FULL : CALLOUT_FRAMES_SMALL,
                           scale : _full ? 2 : 1, wx : _m[0], wy : _m[1], slot : _slot, dir : _dir });
};

tape_token = function(_ev)
{
    return { text : _ev.label, upper : _ev.upper, power : _ev.power, dim : false, group : [] };
};

tape_start_if_done = function()
{
    if (tape_done > 0) { tape = []; tape_done = 0; }
};

/// An event from obj_carriage (see its emit()).
receive = function(_ev)
{
    var _pl = instance_find(obj_player, 0);
    if (_pl == noone) return;
    var _dir = _pl.carriage.aim_dir;
    switch (_ev.type)
    {
        case "key":
            if (_ev.group >= 0) break;          // volley members are shown together by the "volley" event
            tape_start_if_done();
            array_push(stamps, { labels : [{ label : _ev.label, upper : _ev.upper, power : _ev.power, dim : false }], dir : _dir, t : 0, group : false });
            array_push(tape, tape_token(_ev));
            for (var i = 0; i < array_length(_ev.notes); i++) add_callout(_ev.notes[i].word, _ev.notes[i].cat, _dir);
            break;
        case "skip":
            tape_start_if_done();
            array_push(stamps, { labels : [{ label : _ev.label, upper : false, power : 1, dim : true }], dir : _dir, t : 0, group : false });
            array_push(tape, { text : _ev.label, upper : false, power : 1, dim : true, group : [] });
            add_callout("SKIP", "flow", _dir);
            break;
        case "volley":
            var _m = _ev.members;
            if (array_length(_m) == 0) break;
            var _labels = [];
            var _tok = { text : "", upper : false, power : 1, dim : false, group : [] };
            for (var i = 0; i < array_length(_m); i++)
            {
                array_push(_labels, { label : _m[i].label, upper : _m[i].upper, power : _m[i].power, dim : false });
                array_push(_tok.group, { text : _m[i].label, upper : _m[i].upper, power : _m[i].power });
                for (var j = 0; j < array_length(_m[i].notes); j++) add_callout(_m[i].notes[j].word, _m[i].notes[j].cat, _dir);
            }
            array_push(stamps, { labels : _labels, dir : _dir, t : 0, group : true });
            array_push(tape, _tok);
            add_callout("VOLLEY", "flow", _dir);
            flash_t = VOLLEY_FLASH_FRAMES;
            flash_dir = _dir;
            flash_w = 6 + 5 * array_length(_m);
            sfx_play(snd_volley, 0.6);
            break;
        case "plain":
            tape_start_if_done();
            if (array_length(tape) < 12) array_push(tape, { text : "*", upper : false, power : 1, dim : false, group : [] });
            break;
        case "return":
            array_push(tape, { text : "~", upper : false, power : 1, dim : false, group : [] });
            tape_done = TAPE_HOLD_FRAMES;
            break;
        case "reset":
            if (tape_done <= 0 && array_length(tape) > 0) tape_done = TAPE_HOLD_FRAMES div 2;
            break;
    }
};
