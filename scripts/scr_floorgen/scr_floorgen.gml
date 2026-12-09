// scr_floorgen: one floor of the tower. A floor is an open-plan office on a 64 x 64 tile
// grid, split with BSP into 6 to 9 zones (bullpen, boardroom, server room, break area, copy centre). Neighbouring
// zones share a wall with a wide doorway (two on long walls) and glass partition panes, so most zones have more
// than one way in and the player can circle and flank. Each zone is furnished from a set of layouts for its type
// with the existing props. The plan is checked in code (every zone reachable, the points of interest reachable,
// few single-link zones, no pockets sealed off by furniture) and regenerated with a shifted seed if it fails.
//
// floorgen_plan(seed, floor) is pure data (the self-tests check hundreds of seeds); floorgen_build(plan) turns a
// plan into tiles, walls and instances in rm_floor.

// ------------------------------------------------------------------ a small deterministic random generator
// (xorshift32: the same seed gives the same floor on every platform, and it does not disturb the game's RNG)
function fg_rng(_seed)
{
    var _s = (abs(floor(_seed)) mod 2147483647) + 1;
    var _r = { s : _s };
    repeat (4) fg_next(_r);
    return _r;
}
function fg_next(_r)
{
    var _s = _r.s;
    _s = (_s ^ (_s << 13)) & $FFFFFFFF;
    _s = (_s ^ (_s >> 17)) & $FFFFFFFF;
    _s = (_s ^ (_s << 5)) & $FFFFFFFF;
    if (_s == 0) _s = 1;
    _r.s = _s;
    return _s;
}
function fg_rand(_r) { return fg_next(_r) / 4294967296; }
function fg_irange(_r, _a, _b) { return _a + floor(fg_rand(_r) * (_b - _a + 1)); }
function fg_pick(_r, _arr) { return _arr[floor(fg_rand(_r) * array_length(_arr))]; }
function fg_shuffle(_r, _arr)
{
    for (var i = array_length(_arr) - 1; i > 0; i--)
    {
        var j = floor(fg_rand(_r) * (i + 1));
        var _t = _arr[i]; _arr[i] = _arr[j]; _arr[j] = _t;
    }
    return _arr;
}

// ------------------------------------------------------------------ data

/// The floor's short name, shown on arrival.
function floor_name(_floor)
{
    static names = ["ORIENTATION", "ONBOARDING", "OPEN PLAN", "SERVER FARM", "MIDDLE MANAGEMENT", "THE C-SUITE", "THE MAINFRAME"];
    return names[clamp(_floor, 0, array_length(names) - 1)];
}

/// The seed for a floor of this run (or the debug SEED override).
function floor_seed(_run, _floor)
{
    if ((_run[$ "seed_override"] ?? -1) >= 0) return _run.seed_override;
    return (abs(floor(_run.seed)) + _floor * 7919) mod 1000000;
}

/// Which machines a zone sends, by floor and zone type. Juggernauts come from floor 3.
function floorgen_pool(_floor, _type)
{
    var _all = ["hound", "printer", "ticket"];
    if (_floor >= 2) { array_push(_all, "riot"); array_push(_all, "fan"); }
    if (_floor >= 3) array_push(_all, "juggernaut");
    var _like = [];
    switch (_type)
    {
        case "bullpen":   _like = ["hound", "ticket", "fan"]; break;
        case "boardroom": _like = ["riot", "printer", "ticket"]; break;
        case "server":    _like = ["juggernaut", "riot", "hound"]; break;
        case "break":     _like = ["fan", "ticket", "hound"]; break;
        case "copy":      _like = ["printer", "ticket", "riot"]; break;
    }
    // The zone's favourites that this floor allows, plus one of anything else so no two zones feel the same.
    var _out = [];
    for (var i = 0; i < array_length(_like); i++) if (array_contains(_all, _like[i])) array_push(_out, _like[i]);
    for (var i = 0; i < array_length(_all); i++) if (!array_contains(_out, _all[i])) { array_push(_out, _all[i]); break; }
    if (array_length(_out) == 0) _out = _all;
    return _out;
}

/// Floor tile (room builder sheet column, row) for each zone type.
function floorgen_floor_tile(_type)
{
    switch (_type)
    {
        case "bullpen":   return [14, 5];     // carpet
        case "boardroom": return [11, 13];    // herringbone
        case "break":     return [11, 7];     // yellow tile
        case "server":    return [11, 11];    // grey tile
        case "copy":      return [11, 11];
        case "arena":     return [11, 11];
    }
    return [14, 5];
}

// ------------------------------------------------------------------ the plan

/// The plan for a floor: the first seed that passes every check (seed, seed + 1 ...). Returns the plan with
/// .tries (how many seeds it took) and .ok.
function floorgen_plan(_seed, _floor, _kind = "")
{
    if (_kind == "") _kind = (_floor >= BOSS_FLOOR) ? "boss" : "office";
    var _p = undefined;
    for (var t = 0; t < FLOORGEN_TRIES; t++)
    {
        _p = floorgen_try(_seed + t * 104729, _floor, _kind);
        _p.tries = t + 1;
        _p.seed = _seed;
        if (_p.ok) return _p;
    }
    return _p;      // the last attempt, not ok (the caller logs it; never happens in the self-test's seeds)
}

/// One attempt with one seed.
function floorgen_try(_seed, _floor, _kind)
{
    var _r = fg_rng(_seed);
    var W = FLOOR_W, H = FLOOR_H;
    var _p = {
        floor : _floor, kind : _kind, ok : false, why : "",
        cells : array_create(W * H, 1),     // 1 wall, 0 floor, 2 glass
        zone  : array_create(W * H, -1),    // zone index of each floor cell (doors and glass: a neighbour's)
        keep  : array_create(W * H, false), // kept free of furniture (doorways, in front of points of interest)
        rects : [],                         // furniture and point-of-interest collision boxes, grid pixels [l, t, r, b]
        zones : [], links : [], panes : [], props : [],
        start : [0, 0], kiosk : undefined, copier : undefined, vault : undefined, elevator : undefined, kernel : undefined,
        bridges : 0, dead_ends : 0,
    };

    // ---- zones
    var _leaves;
    if (_kind == "boss")
    {
        // The boss floor: a lobby (safe, the last Kiosk and Copier) and KERNEL-11's arena above it, about two
        // screens across so its tells stay in view.
        _leaves = [{ x0 : 20, y0 : FLOOR_TOP_WALL, x1 : 43, y1 : 20 }, { x0 : 20, y0 : 23, x1 : 43, y1 : 34 }];
    }
    else if (_kind == "arena")
    {
        // The difficulty runs (obj_sim): a waiting room and one open zone the size of a big office.
        _leaves = [{ x0 : 16, y0 : FLOOR_TOP_WALL, x1 : 47, y1 : 24 }, { x0 : 16, y0 : 27, x1 : 47, y1 : 36 }];
    }
    else _leaves = floorgen_bsp(_r);
    if (_kind == "office" && array_length(_leaves) < ZONES_MIN) { _p.why = "TOO FEW ZONES"; return _p; }
    for (var i = 0; i < array_length(_leaves); i++)
    {
        var _l = _leaves[i];
        array_push(_p.zones, { x0 : _l.x0, y0 : _l.y0, x1 : _l.x1, y1 : _l.y1, type : "bullpen", nb : [], dist : -1,
                                start : false, elevator : false, kiosk : false, copier : false, vault : false });
        for (var yy = _l.y0; yy <= _l.y1; yy++)
            for (var xx = _l.x0; xx <= _l.x1; xx++) { _p.cells[yy * W + xx] = 0; _p.zone[yy * W + xx] = i; }
    }

    // ---- links: every pair of zones that share enough wall gets a doorway (two on long walls) and glass panes
    var _n = array_length(_p.zones);
    for (var a = 0; a < _n; a++)
    {
        for (var b = 0; b < _n; b++)
        {
            if (a == b) continue;
            var A = _p.zones[a], B = _p.zones[b];
            var _vert = (A.x1 + 2 == B.x0);
            var _horz = (A.y1 + 3 == B.y0);
            if (!_vert && !_horz) continue;
            var _lo = _vert ? max(A.y0, B.y0) : max(A.x0, B.x0);
            var _hi = _vert ? min(A.y1, B.y1) : min(A.x1, B.x1);
            if (_hi - _lo + 1 < DOOR_W + 2) continue;
            floorgen_link(_p, _r, a, b, _vert, _vert ? A.x1 + 1 : A.y1 + 1, _lo, _hi);
        }
    }

    // ---- the zone graph: start, distances, the elevator far away
    var _starts = [];
    for (var i = 0; i < _n; i++) if (_p.zones[i].y1 == H - 2) array_push(_starts, i);
    var _s = (_kind == "office") ? fg_pick(_r, _starts) : 1;
    _p.zones[_s].start = true;
    floorgen_distances(_p, _s);
    for (var i = 0; i < _n; i++) if (_p.zones[i].dist < 0) { _p.why = "ZONE " + string(i) + " HAS NO DOORWAY"; return _p; }
    if (_kind == "office")
    {
        _p.bridges = floorgen_bridges(_p);
        if (_p.bridges > FLOORGEN_MAX_BRIDGES) { _p.why = string(_p.bridges) + " SINGLE-LINK ZONES"; return _p; }
        for (var i = 0; i < _n; i++) if (array_length(_p.zones[i].nb) < 2) _p.dead_ends++;
    }

    // ---- types and points of interest
    if (_kind == "office") floorgen_assign(_p, _r, _s);
    else
    {
        _p.zones[0].type = "arena";
        _p.zones[1].type = "break";
    }

    // ---- furniture, then the points of interest are placed and kept clear, then the checks
    if (!floorgen_place_pois(_p, _r)) { _p.why = "NO ROOM FOR A POINT OF INTEREST"; return _p; }
    if (_kind != "arena") for (var i = 0; i < _n; i++) floorgen_furnish(_p, _r, i);
    var _why = floorgen_check(_p);
    if (_why != "") { _p.why = _why; return _p; }
    _p.ok = true;
    return _p;
}

/// BSP: split the biggest splittable zone until there are 6 to 9.
function floorgen_bsp(_r)
{
    var _leaves = [{ x0 : 1, y0 : FLOOR_TOP_WALL, x1 : FLOOR_W - 2, y1 : FLOOR_H - 2 }];
    var _target = fg_irange(_r, ZONES_MIN, ZONES_MAX);
    var _guard = 0;
    while (array_length(_leaves) < _target && _guard < 200)
    {
        _guard++;
        var _best = -1, _ba = -1;
        for (var i = 0; i < array_length(_leaves); i++)
        {
            var L = _leaves[i];
            var w = L.x1 - L.x0 + 1, h = L.y1 - L.y0 + 1;
            var _can = (w >= 2 * ZONE_MIN_W + 1) || (h >= 2 * ZONE_MIN_H + 2);
            // a little randomness in which zone splits next keeps the layouts varied
            var _area = w * h * (0.75 + 0.5 * fg_rand(_r));
            if (_can && _area > _ba) { _ba = _area; _best = i; }
        }
        if (_best < 0) break;
        var L = _leaves[_best];
        var w = L.x1 - L.x0 + 1, h = L.y1 - L.y0 + 1;
        var _cv = (w >= 2 * ZONE_MIN_W + 1), _ch = (h >= 2 * ZONE_MIN_H + 2);
        var _vert = _cv;
        if (_cv && _ch) _vert = (w > h * 1.2) ? true : ((h > w * 1.2) ? false : (fg_rand(_r) < 0.5));
        array_delete(_leaves, _best, 1);
        if (_vert)
        {
            var _lo = L.x0 + ZONE_MIN_W, _hi = L.x1 - ZONE_MIN_W;
            var _q = (_hi - _lo) div 4;
            var c = fg_irange(_r, _lo + _q, _hi - _q);
            array_push(_leaves, { x0 : L.x0, y0 : L.y0, x1 : c - 1, y1 : L.y1 }, { x0 : c + 1, y0 : L.y0, x1 : L.x1, y1 : L.y1 });
        }
        else
        {
            var _lo = L.y0 + ZONE_MIN_H, _hi = L.y1 - 1 - ZONE_MIN_H;
            var _q = (_hi - _lo) div 4;
            var rr = fg_irange(_r, _lo + _q, _hi - _q);
            array_push(_leaves, { x0 : L.x0, y0 : L.y0, x1 : L.x1, y1 : rr - 1 }, { x0 : L.x0, y0 : rr + 2, x1 : L.x1, y1 : L.y1 });
        }
    }
    return _leaves;
}

/// A link between zones a and b across a shared wall: _line is the wall column (vertical wall) or its first row
/// (a horizontal wall is two rows deep); _lo.._hi is the shared stretch.
function floorgen_link(_p, _r, _a, _b, _vert, _line, _lo, _hi)
{
    var W = FLOOR_W;
    var _len = _hi - _lo + 1;
    var _doors = [];
    if (_len >= DOOR_EXTRA_AT)
    {
        var _mid = (_lo + _hi) div 2;
        array_push(_doors, fg_irange(_r, _lo + 1, _mid - DOOR_W - 1));
        array_push(_doors, fg_irange(_r, _mid + 1, _hi - DOOR_W));
    }
    else array_push(_doors, fg_irange(_r, _lo + 1, max(_lo + 1, _hi - DOOR_W)));
    var _depth = _vert ? 1 : 2;
    var _is_door = function(_doors, _k, _gap) { for (var d = 0; d < array_length(_doors); d++) if (_k >= _doors[d] - _gap && _k < _doors[d] + DOOR_W + _gap) return true; return false; };
    for (var d = 0; d < array_length(_doors); d++)
    {
        for (var k = _doors[d]; k < _doors[d] + DOOR_W; k++)
        {
            for (var t = 0; t < _depth; t++)
            {
                var _cx = _vert ? _line + t : k, _cy = _vert ? k : _line + t;
                _p.cells[_cy * W + _cx] = 0;
                _p.zone[_cy * W + _cx] = _a;
                _p.keep[_cy * W + _cx] = true;
            }
            // keep the way through clear on both sides
            for (var s = 1; s <= POI_CLEAR + 1; s++)
            {
                var _c1 = _vert ? [_line - s, k] : [k, _line - s];
                var _c2 = _vert ? [_line + _depth - 1 + s, k] : [k, _line + _depth - 1 + s];
                _p.keep[_c1[1] * W + _c1[0]] = true;
                _p.keep[_c2[1] * W + _c2[0]] = true;
            }
        }
    }
    // glass panes along the rest of the shared wall
    for (var k = _lo; k + GLASS_PANE - 1 <= _hi; k += GLASS_PANE)
    {
        var _clash = false;
        for (var q = k; q < k + GLASS_PANE; q++) if (_is_door(_doors, q, 1)) _clash = true;
        if (_clash || fg_rand(_r) >= GLASS_CHANCE) continue;
        for (var q = k; q < k + GLASS_PANE; q++)
            for (var t = 0; t < _depth; t++)
            {
                var _cx = _vert ? _line + t : q, _cy = _vert ? q : _line + t;
                _p.cells[_cy * W + _cx] = 2;
                _p.zone[_cy * W + _cx] = _a;
            }
        array_push(_p.panes, { x : _vert ? _line : k, y : _vert ? k : _line, w : _vert ? 1 : GLASS_PANE, h : _vert ? GLASS_PANE : 2 });
    }
    array_push(_p.links, { a : _a, b : _b, vertical : _vert, doors : _doors });
    array_push(_p.zones[_a].nb, _b);
    array_push(_p.zones[_b].nb, _a);
}

/// Zone-graph distances from zone _s (doors only).
function floorgen_distances(_p, _s)
{
    for (var i = 0; i < array_length(_p.zones); i++) _p.zones[i].dist = -1;
    _p.zones[_s].dist = 0;
    var _q = [_s];
    while (array_length(_q) > 0)
    {
        var _z = _q[0];
        array_delete(_q, 0, 1);
        var _nb = _p.zones[_z].nb;
        for (var i = 0; i < array_length(_nb); i++)
            if (_p.zones[_nb[i]].dist < 0) { _p.zones[_nb[i]].dist = _p.zones[_z].dist + 1; array_push(_q, _nb[i]); }
    }
}

/// How many links are bridges (losing one would cut the floor in two).
function floorgen_bridges(_p)
{
    var _n = array_length(_p.zones);
    var _count = 0;
    for (var e = 0; e < array_length(_p.links); e++)
    {
        var _seen = array_create(_n, false);
        _seen[0] = true;
        var _q = [0], _got = 1;
        while (array_length(_q) > 0)
        {
            var _z = _q[0];
            array_delete(_q, 0, 1);
            for (var f = 0; f < array_length(_p.links); f++)
            {
                if (f == e) continue;
                var L = _p.links[f];
                var _o = (L.a == _z) ? L.b : ((L.b == _z) ? L.a : -1);
                if (_o >= 0 && !_seen[_o]) { _seen[_o] = true; _got++; array_push(_q, _o); }
            }
        }
        if (_got < _n) _count++;
    }
    return _count;
}

/// Zone types (every type at least once) and which zone holds the Kiosk, the Copier, the Vault and the elevator.
function floorgen_assign(_p, _r, _s)
{
    var _n = array_length(_p.zones);
    // The elevator: the zone furthest from the start (graph distance, then straight-line distance).
    var _sz = _p.zones[_s];
    var _best = -1, _bd = -1;
    for (var i = 0; i < _n; i++)
    {
        var Z = _p.zones[i];
        var _d = Z.dist * 10000 + point_distance((Z.x0 + Z.x1) / 2, (Z.y0 + Z.y1) / 2, (_sz.x0 + _sz.x1) / 2, (_sz.y0 + _sz.y1) / 2);
        if (i != _s && _d > _bd) { _bd = _d; _best = i; }
    }
    _p.zones[_best].elevator = true;
    // Types: the start is the break area (safe, coffee); the others get the other four types at least once.
    _p.zones[_s].type = "break";
    var _types = ["bullpen", "boardroom", "server", "copy"];
    while (array_length(_types) < _n - 1) array_push(_types, fg_pick(_r, ["bullpen", "bullpen", "boardroom", "server", "break"]));
    fg_shuffle(_r, _types);
    var _t = 0;
    for (var i = 0; i < _n; i++) if (i != _s) { _p.zones[i].type = _types[_t]; _t++; }
    // The Copier lives in the copy centre (never the elevator zone if it can help it).
    var _copy = -1;
    for (var i = 0; i < _n; i++) if (_p.zones[i].type == "copy" && !_p.zones[i].elevator) { _copy = i; break; }
    if (_copy < 0) for (var i = 0; i < _n; i++) if (_p.zones[i].type == "copy") { _copy = i; break; }
    _p.zones[_copy].copier = true;
    // The Kiosk: next door to the start if possible.
    var _k = -1;
    for (var pass = 0; pass < 3 && _k < 0; pass++)
        for (var i = 0; i < _n; i++)
        {
            var Z = _p.zones[i];
            if (Z.elevator || Z.copier || (pass < 2 && Z.start)) continue;
            if (pass == 0 && Z.dist != 1) continue;
            _k = i; break;
        }
    if (_k < 0) _k = _s;
    _p.zones[_k].kiosk = true;
    // The Vault: deep in the floor, in a zone with nothing else in it.
    var _v = -1, _vd = -1;
    for (var i = 0; i < _n; i++)
    {
        var Z = _p.zones[i];
        if (Z.start || Z.elevator || Z.kiosk || Z.copier) continue;
        if (Z.dist > _vd) { _vd = Z.dist; _v = i; }
    }
    if (_v < 0) for (var i = 0; i < _n; i++) if (!_p.zones[i].start && !_p.zones[i].elevator) { _v = i; break; }
    _p.zones[_v].vault = true;
}

/// A column along the zone's top wall where a wall-standing thing _half tiles either side fits (solid wall
/// above, nothing claimed yet). Returns a column or -1.
function floorgen_top_spot(_p, _r, _z, _half)
{
    var W = FLOOR_W;
    var Z = _p.zones[_z];
    var _cols = [];
    for (var c = Z.x0 + _half + 1; c <= Z.x1 - _half - 1; c++) array_push(_cols, c);
    fg_shuffle(_r, _cols);
    for (var i = 0; i < array_length(_cols); i++)
    {
        var c = _cols[i];
        var _ok = true;
        for (var dx = -_half; dx <= _half && _ok; dx++)
        {
            if (_p.cells[(Z.y0 - 1) * W + c + dx] != 1) _ok = false;      // a doorway or glass above: no
            for (var dy = 0; dy < 4 && _ok; dy++) if (_p.keep[(Z.y0 + dy) * W + c + dx]) _ok = false;
        }
        if (_ok && floorgen_rect_free(_p, [(c - _half) * 16, Z.y0 * 16, (c + _half + 1) * 16 - 1, (Z.y0 + 4) * 16 - 1])) return c;
    }
    return -1;
}

/// No furniture or point of interest overlaps this pixel box (grid pixels, inclusive)?
function floorgen_rect_free(_p, _b, _pad = 0)
{
    for (var i = 0; i < array_length(_p.rects); i++)
    {
        var R = _p.rects[i];
        if (_b[0] <= R[2] + _pad && _b[2] >= R[0] - _pad && _b[1] <= R[3] + _pad && _b[3] >= R[1] - _pad) return false;
    }
    return true;
}

/// The collision box of an object placed with its origin at grid pixel (_x, _y): [l, t, r, b].
function floorgen_box(_obj, _x, _y)
{
    var _spr = object_get_sprite(_obj);
    if (_spr < 0) return [_x - 8, _y - 8, _x + 7, _y + 7];
    var _ox = sprite_get_xoffset(_spr), _oy = sprite_get_yoffset(_spr);
    return [_x + sprite_get_bbox_left(_spr) - _ox, _y + sprite_get_bbox_top(_spr) - _oy,
            _x + sprite_get_bbox_right(_spr) - _ox, _y + sprite_get_bbox_bottom(_spr) - _oy];
}

/// Mark a rectangle of cells (inclusive) as kept clear.
function floorgen_mark(_p, _arr, _x0, _y0, _x1, _y1)
{
    for (var yy = max(0, _y0); yy <= min(FLOOR_H - 1, _y1); yy++)
        for (var xx = max(0, _x0); xx <= min(FLOOR_W - 1, _x1); xx++) _arr[@ yy * FLOOR_W + xx] = true;
}

/// Player start, Kiosk, Copier, Vault, Freight Elevator, KERNEL-11. Positions are grid pixels (no margin).
function floorgen_place_pois(_p, _r)
{
    var W = FLOOR_W;
    for (var i = 0; i < array_length(_p.zones); i++)
    {
        var Z = _p.zones[i];
        var _cx = (Z.x0 + Z.x1 + 1) * 8, _cy = (Z.y0 + Z.y1 + 1) * 8;
        if (Z.start)
        {
            var _sy = Z.y1 - 2;
            _p.start = [_cx, _sy * 16 + 8];
            floorgen_mark(_p, _p.keep, (_cx div 16) - 2, _sy - 2, (_cx div 16) + 2, _sy + 1);
        }
        if (Z.elevator)
        {
            var c = floorgen_top_spot(_p, _r, i, 2);
            if (c < 0) return false;
            _p.elevator = [c * 16 + 8, Z.y0 * 16];
            floorgen_mark(_p, _p.keep, c - 3, Z.y0, c + 3, Z.y0 + 4);
        }
        if (Z.kiosk)
        {
            var c = floorgen_top_spot(_p, _r, i, 1);
            if (c < 0) return false;
            _p.kiosk = [c * 16 + 8, Z.y0 * 16 + 30];
            array_push(_p.rects, floorgen_box(obj_kiosk, _p.kiosk[0], _p.kiosk[1]));
            floorgen_mark(_p, _p.keep, c - 2, Z.y0 + 2, c + 2, Z.y0 + 4);
        }
        if (Z.copier)
        {
            var c = floorgen_top_spot(_p, _r, i, 1);
            if (c < 0) return false;
            _p.copier = [c * 16 + 8, Z.y0 * 16 + 18];
            array_push(_p.rects, floorgen_box(obj_copier, _p.copier[0], _p.copier[1]));
            floorgen_mark(_p, _p.keep, c - 2, Z.y0 + 2, c + 2, Z.y0 + 4);
        }
        if (Z.vault)
        {
            _p.vault = [_cx, _cy + 8];
            array_push(_p.rects, floorgen_box(obj_vault, _p.vault[0], _p.vault[1]));
            floorgen_mark(_p, _p.keep, (_cx div 16) - 3, (_cy div 16) - 3, (_cx div 16) + 2, (_cy div 16) + 3);
        }
    }
    if (_p.kind == "boss")
    {
        var A = _p.zones[0];
        _p.kernel = [(A.x0 + A.x1 + 1) * 8, (A.y0 + 5) * 16];
        floorgen_mark(_p, _p.keep, A.x0 + 1, A.y0, A.x1 - 1, A.y1 - 1);     // the arena floor stays open
        // the lobby keeps its Kiosk and Copier: the last shop before the fight
        var Z = _p.zones[1];
        var c1 = floorgen_top_spot(_p, _r, 1, 1);
        if (c1 < 0) return false;
        _p.kiosk = [c1 * 16 + 8, Z.y0 * 16 + 30];
        array_push(_p.rects, floorgen_box(obj_kiosk, _p.kiosk[0], _p.kiosk[1]));
        floorgen_mark(_p, _p.keep, c1 - 2, Z.y0 + 2, c1 + 2, Z.y0 + 4);
        var c2 = floorgen_top_spot(_p, _r, 1, 1);
        if (c2 < 0) return false;
        _p.copier = [c2 * 16 + 8, Z.y0 * 16 + 18];
        array_push(_p.rects, floorgen_box(obj_copier, _p.copier[0], _p.copier[1]));
        floorgen_mark(_p, _p.keep, c2 - 2, Z.y0 + 2, c2 + 2, Z.y0 + 4);
    }
    return true;
}

/// Try to put a prop down in zone _z: its box must sit on this zone's floor, off the cells kept clear, clear of
/// other furniture, and (unless _hug) a tile away from the zone's walls, so a walkway runs all the way round.
/// Returns true if placed.
function floorgen_put(_p, _z, _obj, _x, _y, _frame = 0, _hug = false)
{
    var W = FLOOR_W;
    var Z = _p.zones[_z];
    var _b = floorgen_box(_obj, _x, _y);
    var _f = [floor(_b[0] / 16), floor(_b[1] / 16), floor(_b[2] / 16), floor(_b[3] / 16)];
    var _m = _hug ? 0 : 1;
    if (_f[0] < Z.x0 + _m || _f[2] > Z.x1 - _m || _f[1] < Z.y0 + _m || _f[3] > Z.y1 - _m) return false;
    for (var yy = _f[1]; yy <= _f[3]; yy++)
        for (var xx = _f[0]; xx <= _f[2]; xx++)
        {
            var _i = yy * W + xx;
            if (_p.cells[_i] != 0 || _p.zone[_i] != _z || _p.keep[_i]) return false;
        }
    if (!floorgen_rect_free(_p, _b, 1)) return false;
    array_push(_p.rects, _b);
    array_push(_p.props, { obj : _obj, x : _x, y : _y, frame : _frame });
    return true;
}

/// Furnish zone _z from one of the layouts for its type.
function floorgen_furnish(_p, _r, _z)
{
    var Z = _p.zones[_z];
    var _x0 = (Z.x0 + 1) * 16, _y0 = (Z.y0 + 1) * 16, _x1 = Z.x1 * 16, _y1 = Z.y1 * 16;   // inner box, pixels
    var _w = _x1 - _x0, _h = _y1 - _y0;
    var _alt = fg_rand(_r) < 0.5;
    var CH_R = 0, CH_U = 1, CH_L = 2, CH_D = 3;
    switch (Z.type)
    {
        case "bullpen":
            if (_alt)
            {
                // Cubicle pods: back panel, two side panels (cubicle walls), a desk and a chair, in a grid.
                for (var py = _y0 + 8; py + 48 <= _y1 - 8; py += 80)
                    for (var px = _x0 + 8; px + 48 <= _x1 - 8; px += 72)
                    {
                        if (fg_rand(_r) < 0.15) continue;
                        if (!floorgen_put(_p, _z, obj_prop_desk, px + 23, py + 31, fg_irange(_r, 0, 2))) continue;
                        floorgen_put(_p, _z, obj_prop_partition_h, px + 23, py + 20);
                        floorgen_put(_p, _z, obj_prop_partition_v, px + 2, py + 33);
                        floorgen_put(_p, _z, obj_prop_partition_v, px + 44, py + 33);
                        floorgen_put(_p, _z, obj_prop_chair, px + 23, py + 44, CH_U);
                    }
            }
            else
            {
                // Open desks in rows, chairs pulled up, plants at the row ends.
                for (var py = _y0 + 24; py + 24 <= _y1 - 8; py += 64)
                {
                    for (var px = _x0 + 24; px + 16 <= _x1 - 16; px += 34)
                    {
                        if (floorgen_put(_p, _z, obj_prop_desk, px, py, fg_irange(_r, 0, 2))) floorgen_put(_p, _z, obj_prop_chair, px, py + 13, CH_U);
                    }
                    floorgen_put(_p, _z, obj_prop_plant, _x0 + 6, py, 0);
                }
                floorgen_put(_p, _z, obj_prop_cooler, _x1 - 8, _y0 + 20);
            }
            break;

        case "boardroom":
        {
            var _cx = (_x0 + _x1) div 2, _cy = (_y0 + _y1) div 2 + 12;
            var _tables = clamp((_w - 64) div 38, 1, 4);
            if (_alt && _h >= 150)
            {
                // Two meeting tables, one above the other.
                for (var k = -1; k <= 1; k += 2) floorgen_boardroom_table(_p, _z, _cx, _cy + k * 52, max(1, _tables - 1));
            }
            else floorgen_boardroom_table(_p, _z, _cx, _cy, _tables);
            floorgen_put(_p, _z, obj_prop_whiteboard, _cx, (Z.y0 + 1) * 16 + 2, 0, true);
            floorgen_put(_p, _z, obj_prop_plant, _x0 - 4, _y0 + 4, 1, true);
            floorgen_put(_p, _z, obj_prop_plant, _x1 + 4, _y0 + 4, 2, true);
            floorgen_put(_p, _z, obj_prop_cooler, _x1 - 4, _y1 - 4, 0, true);
            break;
        }

        case "server":
            // Rows of server racks with aisles; shelves along the back wall.
            for (var py = _y0 + 40; py <= _y1 - 8; py += 56)
            {
                var _run = _alt ? 3 : 5;
                for (var px = _x0 + 16; px + 15 * _run <= _x1 - 8; px += 15 * _run + 32)
                    for (var k = 0; k < _run; k++) floorgen_put(_p, _z, obj_prop_server, px + 7 + k * 15, py);
            }
            for (var px = _x0 + 8; px <= _x1 - 8; px += 16) if (fg_rand(_r) < 0.6) floorgen_put(_p, _z, obj_prop_shelf, px, (Z.y0 + 1) * 16 + 4, 0, true);
            break;

        case "break":
            // Fridges and counters along the back wall, tables with chairs, a water cooler or two.
            var _bx = _x0;
            floorgen_put(_p, _z, obj_prop_fridge, _bx + 8, (Z.y0 + 1) * 16 + 8, 0, true);
            floorgen_put(_p, _z, obj_prop_fridge, _bx + 24, (Z.y0 + 1) * 16 + 8, 0, true);
            for (var k = 0; k < 3; k++) floorgen_put(_p, _z, obj_prop_counter, _bx + 40 + k * 16, (Z.y0 + 1) * 16 + 4, 0, true);
            for (var py = _y0 + 64; py + 8 <= _y1 - 8; py += 72)
                for (var px = _x0 + 40; px + 40 <= _x1 - 8; px += _alt ? 96 : 112)
                {
                    if (!floorgen_put(_p, _z, obj_prop_table, px, py)) continue;
                    floorgen_put(_p, _z, obj_prop_chair, px - 26, py - 10, CH_R);
                    floorgen_put(_p, _z, obj_prop_chair, px + 26, py - 10, CH_L);
                }
            floorgen_put(_p, _z, obj_prop_cooler, _x1 - 4, (Z.y0 + 1) * 16 + 10, 0, true);
            if (_alt) floorgen_put(_p, _z, obj_prop_cooler, _x0 + 4, _y1 - 4, 0, true);
            floorgen_put(_p, _z, obj_prop_plant, _x1 + 4, _y1 - 2, 3, true);
            break;

        case "copy":
            // Printers along the back wall, printer islands, shelves and cabinets of paper.
            for (var px = _x0 + 8; px <= _x1 - 8; px += 24) if (fg_rand(_r) < 0.7) floorgen_put(_p, _z, obj_prop_printer, px, (Z.y0 + 1) * 16 + 8, 0, true);
            for (var py = _y0 + 56; py + 8 <= _y1 - 8; py += 64)
                for (var px = _x0 + 32; px + 32 <= _x1 - 8; px += _alt ? 64 : 80)
                {
                    floorgen_put(_p, _z, obj_prop_printer, px, py);
                    floorgen_put(_p, _z, obj_prop_printer, px + 16, py);
                    if (fg_rand(_r) < 0.4) floorgen_put(_p, _z, obj_prop_cabinet, px + 8, py + 24);
                }
            floorgen_put(_p, _z, obj_prop_shelf, _x0 - 2, _y1 - 2, 0, true);
            floorgen_put(_p, _z, obj_prop_shelf, _x1 + 2, _y1 - 2, 0, true);
            floorgen_put(_p, _z, obj_prop_cooler, _x0 + 2, (Z.y0 + 1) * 16 + 10, 0, true);
            break;
    }
    // Every zone: a plant in a corner or two, and the odd cabinet against a wall (cover and scrap).
    if (fg_rand(_r) < 0.7) floorgen_put(_p, _z, obj_prop_plant, _x0 - 4, _y1 + 6, fg_irange(_r, 0, 3), true);
    if (fg_rand(_r) < 0.5) floorgen_put(_p, _z, obj_prop_plant, _x1 + 4, _y1 + 6, fg_irange(_r, 0, 3), true);
    repeat (2) if (fg_rand(_r) < 0.5) floorgen_put(_p, _z, obj_prop_cabinet, fg_irange(_r, _x0, _x1), _y1 + 8, 0, true);
}

/// A boardroom table: _n meeting-table pieces in a row centred on (_cx, _cy), chairs above, below and at the ends.
function floorgen_boardroom_table(_p, _z, _cx, _cy, _n)
{
    var _left = _cx - (_n - 1) * 19;
    for (var k = 0; k < _n; k++) floorgen_put(_p, _z, obj_prop_table_meeting, _left + k * 38, _cy);
    for (var k = 0; k < _n * 2; k++)
    {
        var _x = _left - 14 + k * 19 + 5;
        floorgen_put(_p, _z, obj_prop_chair, _x, _cy - 34, 3);
        floorgen_put(_p, _z, obj_prop_chair, _x, _cy + 14, 1);
    }
    floorgen_put(_p, _z, obj_prop_chair, _left - 30, _cy - 8, 0);
    floorgen_put(_p, _z, obj_prop_chair, _left + (_n - 1) * 38 + 30, _cy - 8, 2);
}

/// The checks. Returns "" when the floor is good, or why not. Reachability is worked out on an 8 px grid for a
/// 16 x 16 px walker (bigger than the intern's feet), so a gap it finds is a gap you can really walk through.
function floorgen_check(_p)
{
    var W = FLOOR_W, H = FLOOR_H;
    var FW = W * 2, FH = H * 2;
    var _blk = array_create(FW * FH, false);
    for (var i = 0; i < W * H; i++)
    {
        if (_p.cells[i] == 0) continue;
        var _x = (i mod W) * 2, _y = (i div W) * 2;
        _blk[_y * FW + _x] = true; _blk[_y * FW + _x + 1] = true; _blk[(_y + 1) * FW + _x] = true; _blk[(_y + 1) * FW + _x + 1] = true;
    }
    for (var r = 0; r < array_length(_p.rects); r++)
    {
        var R = _p.rects[r];
        for (var yy = max(0, floor(R[1] / 8)); yy <= min(FH - 1, floor(R[3] / 8)); yy++)
            for (var xx = max(0, floor(R[0] / 8)); xx <= min(FW - 1, floor(R[2] / 8)); xx++) _blk[yy * FW + xx] = true;
    }
    // a 16 px walker standing with its top-left on fine cell i
    var _walk = array_create(FW * FH, false);
    for (var yy = 0; yy < FH - 1; yy++)
        for (var xx = 0; xx < FW - 1; xx++)
        {
            var i = yy * FW + xx;
            _walk[i] = !_blk[i] && !_blk[i + 1] && !_blk[i + FW] && !_blk[i + FW + 1];
        }
    var _seen = array_create(FW * FH, false);
    var _s = floorgen_walk_cell(_walk, FW, _p.start[0], _p.start[1]);
    if (_s < 0) return "START BLOCKED";
    var _q = [_s];
    _seen[_s] = true;
    var _h = 0;
    while (_h < array_length(_q))
    {
        var i = _q[_h]; _h++;
        var _x = i mod FW, _y = i div FW;
        if (_x > 0 && !_seen[i - 1] && _walk[i - 1]) { _seen[i - 1] = true; array_push(_q, i - 1); }
        if (_x < FW - 2 && !_seen[i + 1] && _walk[i + 1]) { _seen[i + 1] = true; array_push(_q, i + 1); }
        if (_y > 0 && !_seen[i - FW] && _walk[i - FW]) { _seen[i - FW] = true; array_push(_q, i - FW); }
        if (_y < FH - 2 && !_seen[i + FW] && _walk[i + FW]) { _seen[i + FW] = true; array_push(_q, i + FW); }
    }
    _p.reach_fine = _seen;
    // Every zone: almost all of the floor a walker fits on is reachable (no pockets sealed off by furniture).
    for (var z = 0; z < array_length(_p.zones); z++)
    {
        var Z = _p.zones[z];
        var _open = 0, _got = 0;
        for (var yy = Z.y0 * 2; yy < Z.y1 * 2 + 1; yy++)
            for (var xx = Z.x0 * 2; xx < Z.x1 * 2 + 1; xx++)
            {
                var i = yy * FW + xx;
                if (!_walk[i]) continue;
                _open++;
                if (_seen[i]) _got++;
            }
        if (_got == 0) return "ZONE " + string(z) + " UNREACHABLE";
        if (_got < _open * 0.95) return "ZONE " + string(z) + " HAS A SEALED POCKET";
    }
    // The points of interest: where you stand to use each one.
    var _spots = [];
    if (_p.kiosk != undefined) array_push(_spots, [_p.kiosk[0], _p.kiosk[1] + 20, "KIOSK"]);
    if (_p.copier != undefined) array_push(_spots, [_p.copier[0], _p.copier[1] + 20, "COPIER"]);
    if (_p.vault != undefined) array_push(_spots, [_p.vault[0], _p.vault[1] + 20, "VAULT"]);
    if (_p.elevator != undefined) array_push(_spots, [_p.elevator[0], _p.elevator[1] + 14, "ELEVATOR"]);
    for (var i = 0; i < array_length(_spots); i++)
    {
        var _c = floorgen_walk_cell(_walk, FW, _spots[i][0], _spots[i][1]);
        if (_c < 0 || !_seen[_c]) return _spots[i][2] + " UNREACHABLE";
    }
    return "";
}

/// The walkable fine cell nearest grid pixel (_x, _y) (searching a few cells around it), or -1.
function floorgen_walk_cell(_walk, _fw, _x, _y)
{
    var _cx = floor(_x / 8) - 1, _cy = floor(_y / 8) - 1;
    for (var r = 0; r <= 2; r++)
        for (var dy = -r; dy <= r; dy++)
            for (var dx = -r; dx <= r; dx++)
            {
                var _i = (_cy + dy) * _fw + _cx + dx;
                if (_i >= 0 && _i < array_length(_walk) && _walk[_i]) return _i;
            }
    return -1;
}

// ------------------------------------------------------------------ building the room from a plan

/// Wall-tile kind of grid cell (x, y): undefined (not a wall), "lower" / "upper" (faces) or "top".
function floorgen_wall_kind(_p, _x, _y)
{
    if (_x < 0 || _y < 0 || _x >= FLOOR_W || _y >= FLOOR_H) return "oob";
    if (_p.cells[_y * FLOOR_W + _x] != 1) return undefined;
    var _s1 = (_y + 1 >= FLOOR_H) || (_p.cells[(_y + 1) * FLOOR_W + _x] == 1);
    if (!_s1) return "lower";
    var _s2 = (_y + 2 >= FLOOR_H) || (_p.cells[(_y + 2) * FLOOR_W + _x] == 1);
    if (!_s2) return "upper";
    return "top";
}

/// The room builder tile for a wall cell (same rules as the hand-built rooms' generator).
function floorgen_wall_tile(_p, _x, _y, _cols)
{
    var _k = floorgen_wall_kind(_p, _x, _y);
    if (_k == undefined || _k == "oob") return 0;
    if (_k == "top")
    {
        // Solid rock more than a tile from any floor: the dark void, like the margin.
        var _deep = true;
        for (var dy = -1; dy <= 1 && _deep; dy++)
            for (var dx = -1; dx <= 1 && _deep; dx++)
            {
                var _nk = floorgen_wall_kind(_p, _x + dx, _y + dy);
                if (_nk != "top" && _nk != "oob") _deep = false;
            }
        if (_deep) return 12;
        var _n = floorgen_wall_kind(_p, _x, _y - 1) != "top";
        var _w = floorgen_wall_kind(_p, _x - 1, _y) != "top";
        var _e = floorgen_wall_kind(_p, _x + 1, _y) != "top";
        var _key = string(real(_n)) + string(real(_w)) + string(real(_e));
        var _c = 15, _r = 3;
        switch (_key)
        {
            case "111": _c = 16; _r = 1; break;
            case "011": _c = 15; _r = 1; break;
            case "110": _c = 0;  _r = 21; break;
            case "100": _c = 15; _r = 2; break;
            case "101": _c = 1;  _r = 21; break;
            case "010": _c = 14; _r = 3; break;
            case "000": _c = 15; _r = 3; break;
            case "001": _c = 16; _r = 3; break;
        }
        return _r * _cols + _c;
    }
    var _ls = floorgen_wall_kind(_p, _x - 1, _y) == _k, _rs = floorgen_wall_kind(_p, _x + 1, _y) == _k;
    var _col = (_ls && _rs) ? 1 : (_rs ? 0 : (_ls ? 2 : 3));
    return (17 + ((_k == "upper") ? 0 : 1)) * _cols + _col;
}

/// The floor tile for a cell (shaded along walls on its north and west sides).
function floorgen_floor_tile_at(_p, _x, _y, _cols)
{
    var _i = _y * FLOOR_W + _x;
    if (_p.cells[_i] == 1) return 0;
    var _z = _p.zone[_i];
    var _base = floorgen_floor_tile((_z >= 0) ? _p.zones[_z].type : "bullpen");
    var _wall = function(_p, _x, _y) { return _x < 0 || _y < 0 || _p.cells[_y * FLOOR_W + _x] == 1; };
    var _n = _wall(_p, _x, _y - 1), _w = _wall(_p, _x - 1, _y), _nw = _wall(_p, _x - 1, _y - 1);
    var _c = 1, _r = 1;
    if (_n && _w) { _c = 0; _r = 0; }
    else if (_n) { _c = 1; _r = 0; }
    else if (_w) { _c = 0; _r = 1; }
    else if (_nw) { _c = 2; _r = 0; }
    return (_base[1] + _r) * _cols + _base[0] + _c;
}

/// Wall cells merged into as few rectangles as possible (rows, then equal rows stacked).
function floorgen_wall_rects(_p)
{
    var W = FLOOR_W, H = FLOOR_H;
    var _used = array_create(W * H, false);
    var _rects = [];
    for (var yy = 0; yy < H; yy++)
    {
        var xx = 0;
        while (xx < W)
        {
            var _i = yy * W + xx;
            if (_p.cells[_i] == 1 && !_used[_i])
            {
                var x1 = xx;
                while (x1 + 1 < W && _p.cells[yy * W + x1 + 1] == 1 && !_used[yy * W + x1 + 1]) x1++;
                var y1 = yy;
                var _more = true;
                while (_more && y1 + 1 < H)
                {
                    for (var k = xx; k <= x1; k++) if (_p.cells[(y1 + 1) * W + k] != 1 || _used[(y1 + 1) * W + k]) { _more = false; break; }
                    if (_more) y1++;
                }
                for (var a = yy; a <= y1; a++) for (var b = xx; b <= x1; b++) _used[a * W + b] = true;
                array_push(_rects, [xx, yy, x1 - xx + 1, y1 - yy + 1]);
                xx = x1 + 1;
            }
            else xx++;
        }
    }
    return _rects;
}

/// Build rm_floor from a plan: tiles, walls, glass, furniture, points of interest, encounters, the player.
function floorgen_build(_p)
{
    var W = FLOOR_W, H = FLOOR_H, M = FLOOR_MARGIN;
    var OFF = M * 16;
    var _cols = TS_ROOM_COLS;     // tile ids count the source sheet's columns (not the texture page layout)
    var _void = 12;     // room builder (12, 0): the dark ceiling
    var _tw = layer_tilemap_get_id(layer_get_id("Walls"));
    var _tf = layer_tilemap_get_id(layer_get_id("Floor"));
    for (var yy = 0; yy < H + 2 * M; yy++)
        for (var xx = 0; xx < W + 2 * M; xx++)
        {
            var _gx = xx - M, _gy = yy - M;
            if (_gx < 0 || _gy < 0 || _gx >= W || _gy >= H) { tilemap_set(_tw, _void, xx, yy); tilemap_set(_tf, 0, xx, yy); continue; }
            tilemap_set(_tw, floorgen_wall_tile(_p, _gx, _gy, _cols), xx, yy);
            tilemap_set(_tf, floorgen_floor_tile_at(_p, _gx, _gy, _cols), xx, yy);
        }
    var _rects = floorgen_wall_rects(_p);
    for (var i = 0; i < array_length(_rects); i++)
    {
        var R = _rects[i];
        instance_create_layer((R[0] + M) * 16, (R[1] + M) * 16, "Collision", obj_wall, { image_xscale : R[2], image_yscale : R[3] });
    }
    for (var i = 0; i < array_length(_p.panes); i++)
    {
        var G = _p.panes[i];
        instance_create_layer((G.x + M) * 16, (G.y + M) * 16, "Instances", obj_glass, { image_xscale : G.w, image_yscale : G.h, pane : i });
    }
    for (var i = 0; i < array_length(_p.props); i++)
    {
        var P = _p.props[i];
        var _o = instance_create_layer(P.x + OFF, P.y + OFF, "Instances", P.obj);
        _o.image_index = P.frame;
    }
    if (_p.kiosk != undefined) instance_create_layer(_p.kiosk[0] + OFF, _p.kiosk[1] + OFF, "Instances", obj_kiosk);
    if (_p.copier != undefined) instance_create_layer(_p.copier[0] + OFF, _p.copier[1] + OFF, "Instances", obj_copier);
    var _elev_zone = undefined;
    for (var z = 0; z < array_length(_p.zones); z++)
    {
        var Z = _p.zones[z];
        var _rect = [(Z.x0 + M) * 16, (Z.y0 + M) * 16, (Z.x1 + 1 + M) * 16, (Z.y1 + 1 + M) * 16];
        if (Z.elevator) _elev_zone = { rect : _rect, z : z };
        if (Z.start || Z.type == "arena") continue;
        instance_create_layer(0, 0, "Instances", obj_encounter, { zone : _rect, pool : floorgen_pool(_p.floor, Z.type), tough : Z.vault,
                                                                  zone_type : Z.type });
    }
    if (_p.vault != undefined) instance_create_layer(_p.vault[0] + OFF, _p.vault[1] + OFF, "Instances", obj_vault);
    if (_p.elevator != undefined)
    {
        // Holdout waves pour in through the elevator zone's doorways.
        var _entries = floorgen_entries(_p, _elev_zone.z);
        instance_create_layer(_p.elevator[0] + OFF, _p.elevator[1] + OFF, "Instances", obj_freight,
            { zone : _elev_zone.rect, entries : _entries, pool : floorgen_pool(_p.floor, _p.zones[_elev_zone.z].type) });
    }
    if (_p.kernel != undefined) instance_create_layer(_p.kernel[0] + OFF, _p.kernel[1] + OFF, "Instances", obj_kernel,
        { arena : [(_p.zones[0].x0 + M) * 16, (_p.zones[0].y0 + M) * 16, (_p.zones[0].x1 + 1 + M) * 16, (_p.zones[0].y1 + 1 + M) * 16] });
    with (obj_player)
    {
        x = _p.start[0] + OFF;
        y = _p.start[1] + OFF;
    }
    with (obj_camera)
    {
        cam_x = clamp(_p.start[0] + OFF - VIEW_W / 2, 0, room_width - VIEW_W);
        cam_y = clamp(_p.start[1] + OFF - VIEW_H / 2, 0, room_height - VIEW_H);
        camera_set_view_pos(cam, round(cam_x), round(cam_y));
    }
}

/// Room pixels just inside each doorway of zone _z (where holdout waves come in).
function floorgen_entries(_p, _z)
{
    var W = FLOOR_W, OFF = FLOOR_MARGIN * 16;
    var Z = _p.zones[_z];
    var _out = [];
    for (var yy = Z.y0; yy <= Z.y1; yy++)
        for (var xx = Z.x0; xx <= Z.x1; xx++)
        {
            if (xx != Z.x0 && xx != Z.x1 && yy != Z.y0 && yy != Z.y1) continue;
            var _out_cells = [[xx - 1, yy], [xx + 1, yy], [xx, yy - 1], [xx, yy + 1]];
            for (var k = 0; k < 4; k++)
            {
                var _c = _out_cells[k];
                if (_c[0] < Z.x0 || _c[0] > Z.x1 || _c[1] < Z.y0 || _c[1] > Z.y1)
                {
                    if (_p.cells[_c[1] * W + _c[0]] == 0) { array_push(_out, [xx * 16 + 8 + OFF, yy * 16 + 12 + OFF]); break; }
                }
            }
        }
    return _out;
}
