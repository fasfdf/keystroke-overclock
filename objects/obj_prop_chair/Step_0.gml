/// Rolling chairs: shots, knockback and the dash shove them; a fast chair hurts the machines
/// it runs into and bounces off walls.
if (world_paused()) exit;
if (abs(vx) < 0.05 && abs(vy) < 0.05) { vx = 0; vy = 0; exit; }
var _sp = point_distance(0, 0, vx, vy);
if (_sp >= CHAIR_HIT_SPEED)
{
    var _e = collision_rectangle(bbox_left + vx - 2, bbox_top + vy - 6, bbox_right + vx + 2, bbox_bottom + vy, obj_enemy_parent, false, true);
    if (_e != noone && _e.can_be_hit())
    {
        combat_damage_enemy(_e, CHAIR_HIT_DAMAGE * _sp, vx * 0.8, vy * 0.8, false);
        vx *= -0.3;
        vy *= -0.3;
        prop_hit(id, 1);
        if (!instance_exists(id)) exit;
    }
}
// Move one axis at a time; walls, props and the player stop it (it bounces back a little).
if (place_meeting(x + vx, y, obj_solid) || place_meeting(x + vx, y, obj_player))
{
    var _g = instance_place(x + vx, y, obj_glass);
    if (_g != noone && _sp >= CHAIR_HIT_SPEED) prop_hit(_g, _sp * 2);
    vx *= -0.35;
}
else x += vx;
if (place_meeting(x, y + vy, obj_solid) || place_meeting(x, y + vy, obj_player))
{
    var _g = instance_place(x, y + vy, obj_glass);
    if (_g != noone && _sp >= CHAIR_HIT_SPEED) prop_hit(_g, _sp * 2);
    vy *= -0.35;
}
else y += vy;
vx *= CHAIR_FRICTION;
vy *= CHAIR_FRICTION;
depth = -y;
image_angle = 0;
