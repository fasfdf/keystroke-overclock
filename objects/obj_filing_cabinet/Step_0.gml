if (world_paused()) exit;
event_inherited();
// Asleep, frozen or frightened (statuses on obj_enemy_parent): its own behaviour waits.
if (state != ENEMY_STATE.DEAD && (status_halted() || status_has("fear"))) exit;
// It cannot move, but it looks at you.
if (instance_exists(obj_player)) facing = (obj_player.x >= x) ? 1 : -1;
switch (state)
{
    case ENEMY_STATE.DEAD:      // knocked out
        state_timer++;
        if (state_timer >= CABINET_RESPAWN_FRAMES)
        {
            hp = hp_max;
            state = ENEMY_STATE.IDLE;
        }
        break;
    case ENEMY_STATE.STUNNED:
        state_timer--;
        if (state_timer <= 0) state = ENEMY_STATE.IDLE;
        break;
    default:                    // IDLE: it just stands there
        break;
}
