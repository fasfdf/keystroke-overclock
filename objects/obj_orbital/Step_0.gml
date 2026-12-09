if (world_paused()) exit;
if (!instance_exists(owner)) { instance_destroy(); exit; }
var _k = board_keycap(socket);
if (_k == undefined || !keycap_has_tag(_k, "ORBITAL")) { instance_destroy(); exit; }
label = _k.label;
frame++;

// Slide toward this orbital's even slot, the short way round, then ride the shared ring.
offset += angle_difference(target_offset, offset) * ORBITAL_SLIDE;
angle = owner.ring_angle + offset;
var _dy = lengthdir_y(ORBITAL_RADIUS, angle) * ORBITAL_SQUASH;     // the ring is squashed for the top-down view
x = owner.x + lengthdir_x(ORBITAL_RADIUS, angle);
y = owner.y - SHOT_ORIGIN_LIFT + _dy;
// Depth-sort against the player by the ring point's ground y: in front on the near half, behind on the far half.
depth = -(owner.y + _dy) - ((_dy >= 0) ? 1 : -1);

// Blocks enemy projectiles
with (obj_enemy_bullet)
{
    if (point_distance(x, y, other.x, other.y) <= ORBITAL_SIZE + 3)
    {
        instance_create_depth(x, y, DEPTH_FX, obj_fx, { kind : "ring", radius : 5, colour : c_white });
        instance_destroy();
    }
}

// Contact damage, once per ORBITAL_HIT_COOLDOWN per enemy
var _dmg = ORBITAL_DAMAGE * board_tier_mult(board_slot(socket).tier) * owner.ring_bonus();   // consecutive numbers
var _me = id;
var _times = hit_times;
with (obj_enemy_parent)
{
    if (!can_be_hit() || point_distance(x, y - 8, _me.x, _me.y) > ORBITAL_SIZE + 6) continue;
    var _key = string(id);
    if (_me.frame - (_times[$ _key] ?? -1000) < ORBITAL_HIT_COOLDOWN) continue;
    _times[$ _key] = _me.frame;
    combat_damage_enemy(id, _dmg, lengthdir_x(SHOT_KNOCKBACK, _me.angle), lengthdir_y(SHOT_KNOCKBACK, _me.angle));
}
