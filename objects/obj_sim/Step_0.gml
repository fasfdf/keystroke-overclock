switch (phase)
{
    case "next":
        idx++;
        if (idx >= array_length(scen))
        {
            summary();
            obj_game.bot = undefined;
            phase = "done";
            break;
        }
        var _s = scen[idx];
        with (obj_game)
        {
            new_run(_s.floor);
            run.seed_override = 1000 + other.idx;
            world_hold = false;
        }
        with (obj_crash) instance_destroy();
        phase = "wait";
        t = 0;
        if (room == rm_floor) room_restart(); else room_goto(rm_floor);
        break;

    case "wait":
        if (room != rm_floor || !instance_exists(obj_player) || !instance_exists(obj_floorgen)) break;
        t++;
        if (t < 3) break;
        var _s = scen[idx];
        var _kit = kit(_s.floor);
        for (var i = 0; i < array_length(_kit); i++) if (!run_has_key(_kit[i])) keycap_collect(_kit[i], 1);
        with (obj_hud) card_queue = [];
        obj_game.callout_timer = 0;
        // count hits and the Heat they cost (the player's own Heat from typing is not counted)
        var _pl = obj_player;
        _pl.sim_base_hit = _pl.take_hit;
        _pl.take_hit = method(_pl, function(_c)
        {
            var _h0 = heat;
            var _r = sim_base_hit(_c);
            if (_r && instance_exists(obj_sim)) { obj_sim.hits++; obj_sim.heat_hits += max(0, heat - _h0); }
            return _r;
        });
        var _pz = obj_floorgen.plan.zones[0];
        var _O = FLOOR_MARGIN * 16;
        var _zone = [(_pz.x0) * 16 + _O, (_pz.y0) * 16 + _O, (_pz.x1 + 1) * 16 + _O, (_pz.y1 + 1) * 16 + _O];
        var _cx = (_zone[0] + _zone[2]) / 2;
        arena = _zone;
        _pl.x = _cx; _pl.y = _zone[3] - 24;
        if (_s.zone) enc = instance_create_depth(0, 0, 0, obj_encounter, { zone : _zone, pool : floorgen_pool(_s.floor, "bullpen") });
        else
        {
            var _obj = enemy_object(_s.what);
            if (_s.what == "ticket") { for (var k = 0; k < TICKET_FLOCK; k++) instance_create_depth(_cx + k * 10 - 20, _zone[1] + 60, 0, obj_ticket, { respawns : false, phase : k * 360 / TICKET_FLOCK }); }
            else instance_create_depth(_cx, _zone[1] + 60, 0, _obj, { respawns : false });
        }
        hits = 0; heat_hits = 0; t = 0;
        phase = "run";
        break;

    case "run":
        t++;
        if (instance_exists(obj_crash)) { log_result("crash"); phase = "next"; break; }
        var _s = scen[idx];
        var _done = false;
        if (_s.zone) _done = instance_exists(enc) && enc.state == ENCOUNTER_STATE.CLEARED;
        else
        {
            _done = true;
            with (obj_enemy_parent) if (can_be_hit()) _done = false;
        }
        if (_done) { log_result("cleared"); phase = "next"; break; }
        if (t >= sim_cap) { log_result("timeout"); phase = "next"; }
        break;
}
