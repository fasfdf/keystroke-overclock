if (world_paused()) exit;
switch (state)
{
    case ENCOUNTER_STATE.ARMED:
        if (player_inside() || holdout)
        {
            state = ENCOUNTER_STATE.ACTIVE;
            wave = 0;
            waves_total = (fixed != undefined) ? 1 : floor_diff(DIFF_WAVES) + (tough ? VAULT_WAVES_BONUS : 0);
            if (holdout) waves_total = 999;     // the holdout keeps coming until the doors close
            spawn_wave();
        }
        break;

    case ENCOUNTER_STATE.ACTIVE:
        var _alive = 0;
        for (var i = array_length(members) - 1; i >= 0; i--)
        {
            var _m = members[i];
            if (!instance_exists(_m)) { array_delete(members, i, 1); continue; }
            if (_m.object_index == obj_spawn_marker || _m.state != ENEMY_STATE.DEAD) _alive++;
        }
        if (gap > 0)
        {
            gap--;
            if (gap == 0) { wave++; spawn_wave(); }
            break;
        }
        if (holdout && holdout_stop) waves_total = wave + 1;
        if (pending == 0 && wave + 1 < waves_total && _alive <= floor(wave_size * WAVE_NEXT_SHARE + 0.01)) gap = holdout ? HOLDOUT_GAP : WAVE_GAP_FRAMES;
        else if (pending == 0 && wave + 1 >= waves_total && _alive == 0)
        {
            state = ENCOUNTER_STATE.CLEARED;
            board_unjam();      // a jammed Copier copy works again once the encounter it sat out is cleared
        }
        break;

    case ENCOUNTER_STATE.CLEARED:
        if (rearm_after && !player_inside())
        {
            away++;
            if (away >= ENCOUNTER_REARM_FRAMES) rearm();
        }
        else away = 0;
        break;
}
