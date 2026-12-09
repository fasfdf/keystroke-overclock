if (state == ENEMY_STATE.DEAD) exit;
if (state == ENEMY_STATE.WINDUP)
{
    // The tell: it flashes and a short dashed line shows the dart
    var _k = 1 - state_timer / TICKET_WINDUP_FRAMES;
    telegraph_lines(x, y - 4, [dart_dir], TICKET_DART_SPEED * TICKET_DART_FRAMES, _k, make_colour_rgb(255, 80, 60));
}
event_inherited();
