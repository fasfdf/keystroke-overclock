if (!applied) apply_progress();
if (world_paused()) exit;
var _pl = instance_find(obj_player, 0);
if (_pl == noone) exit;

moved += point_distance(last_x, last_y, _pl.x, _pl.y);
last_x = _pl.x;
last_y = _pl.y;
if (done_t > 0) done_t--;

// Which room is the player in? Entering a new one sets the checkpoint.
for (var i = array_length(rooms) - 1; i > cur_room; i--)
{
    if (_pl.x >= rooms[i].x0 + 8) { cur_room = i; checkpoint(); break; }
}

// Skip, for players who have finished it before
if (skip_ok && !obj_game.tut_from_menu && cur_room == 0 && step <= 1 && keyboard_check_pressed(vk_space)) { skip(); exit; }

// The current step's goal: done opens its door
if (step < array_length(steps) && goal_met(step))
{
    with (obj_door) if (index == other.step) open();
    step++;
    done_t = 90;
    start_step();
    sfx_play(snd_pickup, 0.6, 1.3);
}