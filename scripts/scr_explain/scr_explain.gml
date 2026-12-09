// scr_explain: reads the board the way the carriage will type it, without typing it. The board strip (links,
// dimmed and warning keys), the board menu (tooltips that say what a key does where it is, warning marks) and
// the typing preview all use this, so they always agree with each other and with obj_carriage.
// Nothing here changes the board or the run.

/// What a boosting tag (a key that affects BELOW) does to the key under it. "%" is that key's label.
function explain_boost_phrases()
{
    static phrases = {
        MOD_ONCE_PER_LOOP_TRIPLE : "% DOES X3 ON ITS FIRST SHOT EACH LOOP",
        MOD_DOUBLE_FIRE          : "% FIRES TWICE",
        MOD_FAN_3                : "% FIRES A THREE-WAY FAN",
        MOD_WALL_BOUNCE_4        : "% BOUNCES OFF WALLS 4 TIMES",
        MOD_EVERY_5TH_CRIT       : "EVERY 5TH % SHOT IS A CRIT",
        MOD_BANK_6               : "% BANKS UP TO 6 SHOTS WHILE YOU WAIT",
        MOD_JACKPOT_7            : "% HAS A 1 IN 7 JACKPOT (X7)",
        MOD_BURST_8              : "% BURSTS INTO 8 ON IMPACT",
        MOD_CIRCLE_FIRST         : "% CIRCLES YOU BEFORE LAUNCHING",
        MOD_DOUBLE_BELOW         : "DOUBLES %",
    };
    return phrases;
}

/// What a shot key's own effect is, in plain words, by tag (the HERE line of the tooltip). First match wins.
function explain_shot_phrases()
{
    static phrases = [
        ["QUEUE", "HOLDS ITS SHOT OVER YOU; THE NEXT RETURN RELEASES TWO"],
        ["HOMING", "A SLOW PAPER PLANE THAT HOMES IN (ON YOUR TAB TARGET FIRST)"],
        ["TAPE_DETONATE", "STICKS TO WHAT IT HITS; BLOWS UP AT THE NEXT RETURN"],
        ["BEAM_INSTANT", "AN INSTANT LASER THAT PIERCES EVERYTHING IN LINE"],
        ["DIAG_BACK", "A RICOCHETING LASER 45 DEGREES CLOCKWISE OF YOUR AIM"],
        ["DIAG_FORWARD", "A LASER 45 DEGREES ANTI-CLOCKWISE OF YOUR AIM"],
        ["RING_BLAST", "A RING THAT SPREADS OUT AROUND YOU"],
        ["FLAG", "FLAGS WHAT IT HITS: +" + string(round(FLAG_BONUS * 100)) + "% DAMAGE TAKEN"],
        ["ROOT", "GLUES WHAT IT HITS IN PLACE (IT CAN STILL SHOOT)"],
        ["BURN_TRAIL", "LEAVES A BURNING LINE ALONG ITS PATH"],
        ["RECOIL", "HUGE KNOCKBACK, AND IT SHOVES YOU BACK"],
        ["BEAM_SWEEP", "A LASER THAT SWEEPS IN TO YOUR AIM AND FOLLOWS IT"],
        ["SLEEP", "PUTS WHAT IT HITS TO SLEEP: +" + string(round(SLEEP_BONUS * 100)) + "% DAMAGE TAKEN"],
        ["SLASH_SHORT", "SLASHES RIGHT IN FRONT OF YOU: VERY SHORT, VERY HARD"],
        ["CORROSIVE_PUDDLE", "SPLASHES A CORROSIVE PUDDLE THAT EATS MACHINES"],
        ["VACUUM", "PULLS MACHINES TOWARD WHERE IT LANDS"],
        ["STICKY_NOTE", "STICKS A NOTE: +" + string(round(STICKY_BONUS * 100)) + "% DAMAGE TAKEN PER NOTE, STACKING"],
        ["ALERT_SHOCKWAVE", "TYPED AS !: A CRIT SHOCKWAVE THAT STUNS AND FRIGHTENS"],
        ["STAR_BURST", "TYPED AS *: AN EIGHT-WAY STAR"],
        ["WILDCARD", "TYPED AS ?: A WILDCARD (BURN, POISON, FREEZE, CHARM, PLANT, OR A STASH KEY)"],
    ];
    return phrases;
}
function explain_shot_phrase(_k)
{
    var _p = explain_shot_phrases();
    for (var i = 0; i < array_length(_p); i++) if (keycap_has_tag(_k, _p[i][0])) return _p[i][1];
    return "FIRES";
}

/// What a passive or pressed key does, by tag (keys that are never typed). First match wins.
function explain_passive_phrase(_k)
{
    static phrases = [
        ["ABORT_NOVA", "PASSIVE: ONCE PER FLOOR, A HIT THAT WOULD CRASH YOU FREEZES TIME AND VENTS ALL HEAT INSTEAD"],
        ["OVERCLOCK_TOGGLE", "NEVER TYPED: PRESS CAPS LOCK OR Q TO TOGGLE OVERCLOCK MODE"],
        ["MAGNET", "PASSIVE: PULLS KEYCAPS, PAPERCLIPS AND PICKUPS FROM FAR AWAY"],
        ["DASH", "PRESS SHIFT TO DASH"],
    ];
    for (var i = 0; i < array_length(phrases); i++) if (keycap_has_tag(_k, phrases[i][0])) return phrases[i][1];
    return "PASSIVE: ALWAYS ON, NEVER TYPED";
}

/// A rail key's tooltip: what it does, and the shortcuts it is part of (active, or what is missing).
function explain_rail(_i, _k)
{
    var _t = "RAIL KEY: ONLY WORKS ON ROW 5. ";
    if (keycap_has_tag(_k, "AREA_ABOVE") || keycap_has_tag(_k, "BURN_ABOVE"))
    {
        var _tg = board_rail_targets(_i);
        var _names = "";
        for (var j = 0; j < array_length(_tg); j++)
        {
            var _tk = board_keycap(_tg[j]);
            if (_tk != undefined && _tk.kind == KEY_KIND.SHOT) _names += ((_names == "") ? "" : ", ") + _tk.label;
        }
        var _what = keycap_has_tag(_k, "AREA_ABOVE") ? "BIGGER AREA AND KNOCKBACK FOR: " : "BURN ADDED TO: ";
        _t += (_names == "") ? "NO SHOT KEYS ABOVE IT ON ROW 4 TO BOOST" : _what + _names;
        if (keycap_has_tag(_k, "SHOCKWAVE_ACTIVE")) _t += ". PRESS SPACE: BULLET-CLEARING SHOCKWAVE";
    }
    else if (keycap_has_tag(_k, "FLOOR_PICK_3")) _t += "EACH FLOOR STARTS WITH A PICK OF 3 FREE KEYCAPS";
    else if (keycap_has_tag(_k, "PICKUP_CHOICE_2")) _t += "EVERY KEYCAP PICKUP OFFERS A CHOICE OF 2";
    else if (keycap_has_tag(_k, "CTRL_DOUBLE")) _t += "WITH THE OTHER CTRL: CTRL SHORTCUTS TRIGGER TWICE AS OFTEN";
    if (keycap_has_tag(_k, "IDLE_VENT")) _t += "HEAT VENTS " + string(ALT_IDLE_VENT_MULT) + "X FASTER WHILE YOU ARE NOT FIRING";
    // Shortcuts this key is part of
    var _list = shortcut_list();
    var _on = "", _off = "";
    for (var j = 0; j < array_length(_list); j++)
    {
        var _keys = _list[j].keys;
        var _in = false;
        for (var m = 0; m < array_length(_keys); m++)
        {
            var _km = is_array(_keys[m]) ? _keys[m] : [_keys[m]];
            if (array_contains(_km, _k.id)) _in = true;
        }
        if (!_in) continue;
        var _miss = shortcut_missing(_list[j].id);
        if (array_length(_miss) == 0) _on += ((_on == "") ? "" : ", ") + string_upper(_list[j].combo);
        else _off += ((_off == "") ? "" : ", ") + string_upper(_list[j].combo) + " (NEEDS " + _miss[0] + ((array_length(_miss) > 1) ? " +" + string(array_length(_miss) - 1) : "") + ")";
    }
    if (_on != "") _t += ". UNLOCKS: " + _on;
    if (_off != "") _t += ". COULD UNLOCK: " + _off;
    return _t;
}

/// The boosting tag of a keycap that affects BELOW, or "" (number keys and Zero have one each).
function explain_boost_tag(_k)
{
    var _handlers = pipeline_boost_handlers();
    for (var i = 0; i < array_length(_k.tags); i++) if (_handlers[$ _k.tags[i]] != undefined) return _k.tags[i];
    return "";
}

/// Read the whole board. Returns:
///   sock[i]  : { state, warn, here, mods }  state = "empty", "typed", "skipped" (Tab or a lone ]), "passive",
///              "rail"; warn = "" or why the key does nothing where it is; here = what it does where it is;
///              mods = what other keys do to it (shot keys)
///   links    : { kind, a, b, cat }  kind = "below" (number or Zero to the key under it), "arrow" (Shift or Tab to
///              the key it changes), "curve" (Comma or Quote back to the shot it uses)
///   groups   : { open, close (-1 if unclosed), members : [sockets] }
function explain_board()
{
    var _all = board_sockets();
    var _n = array_length(_all);
    var _sock = [];
    for (var i = 0; i < _n; i++) array_push(_sock, { state : "empty", warn : "", here : "", mods : [] });
    var _links = [];
    var _groups = [];

    // ---- typed rows, walked like the carriage walks them
    for (var r = 0; r < BOARD_TYPED_ROWS; r++)
    {
        var _cells = board_row_sockets(r);
        var _shift = -1;            // a Left Shift waiting to capitalise the next typed key
        var _shift_sym = false;     // ... and it is a Left Shift (symbols take their shifted form)
        var _tab = -1;              // a Tab: skips the next typed key ...
        var _tab_phase = 0;         // 1 = skip the next one, 2 = boost the one after
        var _tab_skipped = -1;
        var _charge = -1;           // a Semicolon waiting
        var _group = undefined;     // the open volley
        var _last_shot = -1;
        for (var c = 0; c < array_length(_cells); c++)
        {
            var _s = _cells[c];
            var _k = board_keycap(_s);
            if (_k == undefined) continue;
            var _e = _sock[_s];
            if (keycap_has_tag(_k, "UPPERCASE"))
            {
                _e.state = "passive";
                _shift = _s;
                _shift_sym = keycap_has_tag(_k, "SHIFTED_SYMBOLS");
                continue;
            }
            var _bang = board_shift_symbol(_s);
            if (_bang != undefined && _tab_phase != 1)
            {
                // A 1 or 8 right after Left Shift: typed as ! or *.
                _e.state = "typed";
                _e.here = explain_shot_phrase(_bang);
                _sock[_shift].here = "TYPES " + _k.label + " AS " + _bang.label;
                array_push(_links, { kind : "arrow", a : _shift, b : _s, cat : "caps" });
                _shift = -1;
                if (_tab_phase == 2)
                {
                    array_push(_e.mods, "DOUBLED BY TAB");
                    _sock[_tab].here = "SKIPS " + board_keycap(_tab_skipped).label + ", DOUBLES " + _bang.label;
                    array_push(_links, { kind : "arrow", a : _tab, b : _s, cat : "flow" });
                    _tab_phase = 0; _tab = -1;
                }
                _last_shot = _s;
                continue;
            }
            if (!keycap_is_typed(_k)) { _e.state = "passive"; continue; }
            var _close = keycap_has_tag(_k, "GROUP_CLOSE");
            if (_close && _group == undefined)
            {
                _e.state = "skipped";
                _e.warn = "NO [ BEFORE IT";
                _e.here = "NO [ BEFORE IT ON THIS ROW: IT DOES NOTHING";
                continue;
            }
            if (_tab_phase == 1 && !_close)
            {
                // Tab skips this one (no beat, no Heat). A Shift waiting before it is used up by the skip.
                _e.state = "skipped";
                _e.here = "SKIPPED BY TAB: IT IS NOT TYPED";
                _tab_skipped = _s;
                _tab_phase = 2;
                _shift = -1;
                array_push(_links, { kind : "arrow", a : _tab, b : _s, cat : "skip" });
                continue;
            }
            if (_close)
            {
                _group.close = _s;
                _e.state = "typed";
                _e.here = "CLOSES THE GROUP: " + string(array_length(_group.members)) + " KEYS FIRE AS ONE VOLLEY";
                array_push(_groups, _group);
                _group = undefined;
                continue;
            }
            _e.state = "typed";
            var _sym = (_shift >= 0 && _shift_sym) ? keycap_shifted_form(_k) : undefined;
            if (_sym != undefined)
            {
                _e.here = explain_shot_phrase(_sym);
                _sock[_shift].here = "TYPES " + _k.label + " AS " + _sym.label;
                array_push(_links, { kind : "arrow", a : _shift, b : _s, cat : "caps" });
                _shift = -1;
            }
            if (_shift >= 0)
            {
                if (_k.kind == KEY_KIND.SHOT) array_push(_e.mods, "CAPITALISED BY SHIFT");
                _sock[_shift].here = "CAPITALISES " + _k.label + (_k.kind == KEY_KIND.SHOT ? "" : " (NOT A SHOT: NO EFFECT)");
                if (_k.kind != KEY_KIND.SHOT) _sock[_shift].warn = "NEXT KEY IS NOT A SHOT";
                array_push(_links, { kind : "arrow", a : _shift, b : _s, cat : "caps" });
                _shift = -1;
            }
            if (_tab_phase == 2)
            {
                array_push(_e.mods, "DOUBLED BY TAB");
                _sock[_tab].here = "SKIPS " + board_keycap(_tab_skipped).label + ", DOUBLES " + _k.label
                                 + ((_k.kind == KEY_KIND.SHOT) ? " (IT FIRES FROM IN FRONT OF YOUR TARGET). PRESS TAB: SIDE DASH + NEXT TARGET" : "");
                array_push(_links, { kind : "arrow", a : _tab, b : _s, cat : "flow" });
                _tab_phase = 0;
                _tab = -1;
            }
            if (_charge >= 0)
            {
                array_push(_e.mods, "CHARGED X2 BY ;");
                _sock[_charge].here = "PAUSES, THEN CHARGES " + _k.label + " (X2)";
                array_push(_links, { kind : "arrow", a : _charge, b : _s, cat : "flow" });
                _charge = -1;
            }
            if (_group != undefined) { array_push(_group.members, _s); array_push(_e.mods, "IN A VOLLEY"); }

            if (keycap_has_tag(_k, "INDENT")) { _tab = _s; _tab_phase = 1; _tab_skipped = -1; }
            if (keycap_has_tag(_k, "CHARGE_NEXT")) _charge = _s;
            if (keycap_has_tag(_k, "GROUP_OPEN") && _group == undefined) _group = { open : _s, close : -1, members : [] };
            if (keycap_has_tag(_k, "COMMA_SPLIT"))
            {
                if (_last_shot >= 0)
                {
                    _e.here = "SPLITS " + board_keycap(_last_shot).label + " INTO 3 ON IMPACT (5 IF FIRE IS HELD ALL ROW)";
                    array_push(_links, { kind : "curve", a : _s, b : _last_shot, cat : "flow" });
                }
                else
                {
                    _e.here = "NO SHOT BEFORE IT: FIRES ITS OWN SMALL SHOT THAT SPLITS";
                    _e.warn = "NO SHOT BEFORE IT";
                }
            }
            if (keycap_has_tag(_k, "REPEAT_PREV"))
            {
                if (_last_shot >= 0)
                {
                    _e.here = "REPEATS " + board_keycap(_last_shot).label + " AT HALF POWER";
                    array_push(_links, { kind : "curve", a : _s, b : _last_shot, cat : "flow" });
                }
                else
                {
                    _e.here = "NO SHOT BEFORE IT ON THIS ROW: NOTHING TO REPEAT";
                    _e.warn = "NOTHING TO REPEAT";
                }
            }
            if (_k.kind == KEY_KIND.SHOT) _last_shot = _s;
        }
        // Row end: whatever was still waiting has nothing to act on.
        if (_group != undefined)
        {
            var _g = _sock[_group.open];
            _g.warn = "NO ] ON THIS ROW";
            _g.here = "NO ] ON THIS ROW: GROUPS THE REST OF THE ROW (" + string(array_length(_group.members)) + " KEYS)";
            array_push(_groups, _group);
        }
        if (_tab >= 0 && _tab_phase == 1) { _sock[_tab].warn = "NOTHING TO SKIP"; _sock[_tab].here = "NOTHING AFTER IT ON THIS ROW TO SKIP"; }
        if (_tab >= 0 && _tab_phase == 2) { _sock[_tab].warn = "NOTHING TO DOUBLE"; _sock[_tab].here = "SKIPS " + board_keycap(_tab_skipped).label + ", BUT NOTHING IS LEFT TO DOUBLE"; }
        if (_charge >= 0) { _sock[_charge].warn = "NOTHING TO CHARGE"; _sock[_charge].here = "NOTHING AFTER IT ON THIS ROW TO CHARGE"; }
        if (_shift >= 0 && _sock[_shift].here == "") { _sock[_shift].warn = "NOTHING TO CAPITALISE"; _sock[_shift].here = "NOTHING TYPED AFTER IT ON THIS ROW TO CAPITALISE"; }
    }
    for (var g = 0; g < array_length(_groups); g++)
    {
        var _gr = _groups[g];
        if (array_length(_gr.members) == 0) { _sock[_gr.open].warn = "EMPTY GROUP"; _sock[_gr.open].here = "NOTHING BETWEEN THE BRACKETS"; }
        else if (_gr.close >= 0) _sock[_gr.open].here = "STARTS A GROUP OF " + string(array_length(_gr.members)) + ": THEY FIRE TOGETHER ON ONE BEAT";
    }

    // ---- every key: the rail, boosts to the key below, Shift neighbours, gold and capacitor sockets
    var _phrases = explain_boost_phrases();
    for (var i = 0; i < _n; i++)
    {
        var _k = board_keycap(i);
        if (_k == undefined) continue;
        var _e = _sock[i];
        var _sk = _all[i];
        if (_sk.row >= BOARD_TYPED_ROWS)
        {
            if (keycap_is_typed(_k)) { _e.state = "skipped"; _e.warn = "ROW 5 IS NEVER TYPED"; _e.here = "ROW 5 IS NEVER TYPED: THIS KEY DOES NOTHING HERE"; }
            else _e.state = "rail";
            if (_k.kind == KEY_KIND.RAIL)
            {
                _e.here = explain_rail(i, _k);
                if ((keycap_has_tag(_k, "AREA_ABOVE") || keycap_has_tag(_k, "BURN_ABOVE")))
                {
                    var _tg = board_rail_targets(i);
                    for (var j = 0; j < array_length(_tg); j++)
                    {
                        var _tk = board_keycap(_tg[j]);
                        if (_tk == undefined || _tk.kind != KEY_KIND.SHOT || _sock[_tg[j]].state != "typed") continue;
                        array_push(_sock[_tg[j]].mods, keycap_has_tag(_k, "AREA_ABOVE") ? "BIGGER AREA (SPACE BELOW)" : "BURNS (ALTGR BELOW)");
                        array_push(_links, { kind : "arrow", a : i, b : _tg[j], cat : "rail" });
                    }
                }
            }
        }
        if (_k.affects == KEY_AFFECTS.BELOW)
        {
            var _tag = explain_boost_tag(_k);
            if (_tag != "")
            {
                var _b = board_socket_below(i);
                var _bk = (_b >= 0) ? board_keycap(_b) : undefined;
                var _shots_only = pipeline_boost_handlers()[$ _tag].shots_only;
                if (_bk == undefined) { _e.warn = "NOTHING BELOW IT"; _e.here = "NOTHING BELOW IT: NO BOOST"; }
                else if (_sock[_b].state != "typed") { _e.warn = "BELOW IS NOT TYPED"; _e.here = _bk.label + " BELOW IS NOT TYPED: NO BOOST"; }
                else if (_shots_only && _bk.kind != KEY_KIND.SHOT) { _e.warn = "BELOW IS NOT A SHOT"; _e.here = _bk.label + " BELOW IS NOT A SHOT: NO BOOST"; }
                else
                {
                    _e.here = string_replace(_phrases[$ _tag], "%", _bk.label) + " (BELOW)";
                    array_push(_sock[_b].mods, "BOOSTED BY " + _k.label + " ABOVE");
                    array_push(_links, { kind : "below", a : i, b : _b, cat : "boost" });
                }
                if (keycap_has_tag(_k, "ORBITAL")) _e.here += ". ITS ORBITAL CIRCLES YOU WHEREVER IT IS";
            }
        }
        if (keycap_has_tag(_k, "SHIFT_NEIGHBOURS"))
        {
            var _nb = board_neighbours(i);
            var _list = [_nb.left, _nb.right, _nb.above, _nb.below];
            var _names = "";
            for (var j = 0; j < 4; j++)
            {
                var _nk = (_list[j] >= 0) ? board_keycap(_list[j]) : undefined;
                if (_nk == undefined || _nk.kind != KEY_KIND.SHOT) continue;
                _names += ((_names == "") ? "" : ", ") + _nk.label;
                array_push(_sock[_list[j]].mods, "FASTER AND PIERCING (NEXT TO SHIFT)");
                array_push(_links, { kind : "arrow", a : i, b : _list[j], cat : "caps" });
            }
            var _nbtxt = (_names == "") ? "NO SHOT KEYS NEXT TO IT TO SPEED UP" : "SPEEDS UP AND PIERCES: " + _names;
            _e.here = (_e.here == "") ? _nbtxt : _e.here + ". " + _nbtxt;
        }
        // Defaults for keys nothing above has described
        if (_e.here == "")
        {
            if (_e.state == "typed" && _k.kind == KEY_KIND.SHOT) _e.here = explain_shot_phrase(_k);
            else if (keycap_has_tag(_k, "CARRIAGE_RETURN")) _e.here = "RETURNS AT THE END OF EVERY LINE AND VENTS HEAT";
            else if (_e.state == "typed") _e.here = "TYPED: " + string_upper(_k.name);
            else if (_e.state == "passive" || _e.state == "rail") _e.here = explain_passive_phrase(_k);
        }
        // Held shots wait for a Carriage Return: without Enter they never come back down.
        if (_e.state == "typed" && (keycap_has_tag(_k, "QUEUE") || keycap_has_tag(_k, "TAPE_DETONATE")) && !board_has_tag("CARRIAGE_RETURN"))
        {
            _e.warn = "NO ENTER: NOTHING RELEASES IT";
            _e.here += ". NO ENTER ON THE BOARD, SO NO RETURN EVER RELEASES IT";
        }
        // Rail keys on a typed row: they only work on row 5.
        if (_k.kind == KEY_KIND.RAIL && _sk.row < BOARD_TYPED_ROWS) { _e.warn = "RAIL KEY: ROW 5 ONLY"; _e.here = "RAIL KEY: ONLY WORKS ON ROW 5. IT DOES NOTHING HERE"; }
        if (board_slot(i)[$ "copy"] ?? false) _e.here += ". COPIER COPY";
        if (_k.kind == KEY_KIND.SHOT && _e.state == "typed" && array_length(_e.mods) > 0)
        {
            var _m = "";
            for (var j = 0; j < array_length(_e.mods); j++) _m += ((j == 0) ? "" : ", ") + _e.mods[j];
            _e.here += ": " + _m;
        }
        if (_sk.gold) _e.here += ". GOLD SOCKET: X2 OUTPUT";
        if (_sk.capacitor)
        {
            if (_e.state == "typed") _e.here += ". CAPACITOR: EMP EVERY 5TH PRESS";
            else _e.here += ". CAPACITOR: NOT TYPED HERE, SO NO EMP YET";
        }
        if (!keycap_is_implemented(_k)) _e.here = "NOT BUILT YET. " + _e.here;
    }
    return { sock : _sock, links : _links, groups : _groups };
}

/// Colour of a link or callout category.
function explain_colour(_cat)
{
    switch (_cat)
    {
        case "boost": return make_colour_rgb(255, 222, 130);   // keys above (number keys, Zero)
        case "flow":  return make_colour_rgb(140, 235, 255);   // Tab, Comma, Quote, Semicolon, brackets
        case "caps":  return make_colour_rgb(215, 150, 255);   // Shift
        case "gold":  return make_colour_rgb(255, 190, 60);
        case "emp":   return make_colour_rgb(170, 200, 255);
        case "skip":  return make_colour_rgb(120, 120, 140);
        case "warn":  return make_colour_rgb(255, 120, 80);
        case "effect": return make_colour_rgb(150, 240, 150);  // what a key's own effect did (queued, rolled, ...)
        case "shortcut": return make_colour_rgb(255, 150, 210); // a shortcut triggering
        case "rail":  return make_colour_rgb(200, 170, 255);   // the modifier rail (row 5)
    }
    return c_white;
}
