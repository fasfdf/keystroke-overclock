/// obj_server_juggernaut: a server rack on treads. Slow tank. Its front armour (the way its
/// treads point, turning slowly toward you) cuts damage arriving from the front: flank it. Close in and it slams:
/// a red ring marks the reach while it rears up, then a shockwave ring rolls out (dash through it). Every few
/// seconds it vents heat: a glowing cone shows where, then a blast of heat fills the cone.
hp_max = JUGG_HP;
eye_dy = -24;
eye_gap = 4;
eye_shift = 2;
knock_mult = 0.08;      // very heavy
event_inherited();
death_colour = make_colour_rgb(255, 150, 80);
front_dir = 270;
attack = "";            // "slam" or "cone" during WINDUP / ATTACK
cone_dir = 0;
cone_cd = rate(JUGG_CONE_EVERY) div 2;

// Front armour: the knockback says where the damage came from (damage over time has none: full damage).
base_take_damage = take_damage;
take_damage = function(_amount, _kx = 0, _ky = 0, _crit = false)
{
    if ((_kx != 0 || _ky != 0) && abs(angle_difference(point_direction(0, 0, _kx, _ky) + 180, front_dir)) <= JUGG_FRONT_ARC / 2)
    {
        _amount *= JUGG_FRONT_MULT;
        if (random(1) < 0.3) instance_create_depth(x + lengthdir_x(10, front_dir), y - 12 + lengthdir_y(6, front_dir), DEPTH_FX, obj_fx,
            { kind : "ring", radius : 4, colour : make_colour_rgb(150, 200, 255) });
    }
    base_take_damage(_amount, _kx, _ky, _crit);
};

/// Is the player inside the heat cone?
in_cone = function()
{
    if (!instance_exists(obj_player)) return false;
    var _p = obj_player;
    var _d = point_distance(x, y - 12, _p.x, _p.y - 6);
    return _d <= JUGG_CONE_RANGE && abs(angle_difference(point_direction(x, y - 12, _p.x, _p.y - 6), cone_dir)) <= JUGG_CONE_ARC / 2;
};
