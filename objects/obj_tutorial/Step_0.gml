/// Track what the player has done, trigger prompts, show one at a time, retire them when done.
if (world_paused()) exit;

if (instance_exists(obj_player))
{
    moved += point_distance(last_x, last_y, obj_player.x, obj_player.y);
    last_x = obj_player.x;
    last_y = obj_player.y;
    if (instance_exists(obj_player.carriage) && obj_player.carriage.aiming) aim_frames++;
}

// Trigger: anything that matters now joins the queue once.
for (var i = 0; i < array_length(steps); i++)
{
    var _s = steps[i];
    if (is_done(_s.id) || array_contains(pending, i) || i == current) continue;
    if (_s.trigger(self)) array_push(pending, i);
}

// Pending prompts the player has already done (before seeing them) are retired quietly.
for (var i = array_length(pending) - 1; i >= 0; i--)
{
    var _s = steps[pending[i]];
    if (_s.done(self)) { mark_done(_s.id); array_delete(pending, i, 1); }
}

// The prompt on screen
if (current >= 0)
{
    var _s = steps[current];
    shown_for++;
    if (!leaving && shown_for >= TUT_MIN_FRAMES && (_s.done(self) || (_s.info && shown_for >= TUT_INFO_FRAMES)))
    {
        leaving = true;
        mark_done(_s.id);
    }
    fade = leaving ? fade - 1 / TUT_FADE_FRAMES : min(1, fade + 1 / TUT_FADE_FRAMES);
    if (leaving && fade <= 0) { current = -1; leaving = false; fade = 0; }
}
else if (array_length(pending) > 0)
{
    current = pending[0];
    array_delete(pending, 0, 1);
    shown_for = 0;
    fade = 0;
    leaving = false;
}
