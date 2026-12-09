/// Type while an arrow is held. The beat keeps counting down while released, so tapping cannot beat the fire rate.
if (dry) exit;      // a test carriage is stepped by whoever made it
if (!instance_exists(owner)) { instance_destroy(); exit; }
if (world_paused()) exit;

/// Aim: the arrow keys, four directions only (no diagonals). The most recently pressed arrow wins; letting it go
/// falls back to another arrow that is still held. The mouse is never used for play.
var _blocked = obj_game.debug_typing || instance_exists(obj_board_menu);
var _keys = [vk_right, vk_up, vk_left, vk_down];
for (var i = 0; i < 4; i++)
{
    if (!_blocked && input_pressed(_keys[i]))
    {
        var _at = array_get_index(arrows_held, i);
        if (_at >= 0) array_delete(arrows_held, _at, 1);
        array_push(arrows_held, i);
    }
}
for (var j = array_length(arrows_held) - 1; j >= 0; j--)
{
    if (_blocked || !input_check(_keys[arrows_held[j]])) array_delete(arrows_held, j, 1);
}
var _n = array_length(arrows_held);
sim_step(_n > 0, (_n > 0) ? arrows_held[_n - 1] * 90 : aim_dir);

/// Enter: a Carriage Return right now.
if (!_blocked && input_pressed(vk_enter)) try_return();
