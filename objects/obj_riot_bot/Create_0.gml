/// obj_riot_bot: a security robot. Advances slowly behind a frontal shield that blocks your
/// shots (flank it: the shield turns toward you slowly). Its attack sweeps a laser pointer across the room:
/// a faint line and a wedge show where the sweep starts and how far it goes, then the beam turns bright and
/// sweeps; touching it costs Heat. Elite: an aimed three-bullet fan after each sweep.
hp_max = RIOT_HP;
eye_dy = -26;       // the vending machine's top panel
eye_gap = 3;
eye_shift = 1;
knock_mult = 0.3;   // heavy
event_inherited();
death_colour = make_colour_rgb(120, 200, 255);
shield_dir = 270;
sweep_from = 0;     // locked when the wind-up starts
sweep_to = 0;
laser_dir = 0;
laser_len = 0;

blocks_shot = function(_dir)
{
    // A shot travelling _dir arrives from _dir + 180: blocked if that is within the shield's front arc.
    return state != ENEMY_STATE.DEAD && abs(angle_difference(_dir + 180, shield_dir)) <= RIOT_SHIELD_ARC / 2;
};

/// Length of the beam at angle _a before it hits a wall.
laser_reach = function(_a)
{
    var _len = 0;
    while (_len < RIOT_LASER_RANGE)
    {
        if (position_meeting(x + lengthdir_x(_len, _a), y - 12 + lengthdir_y(_len, _a), obj_wall)) break;
        _len += 4;
    }
    return _len;
};
