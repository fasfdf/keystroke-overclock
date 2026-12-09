// scr_bullets: enemy bullet patterns. Every machine that shoots uses these, so bullets look and behave the same
// everywhere. Bullets are obj_enemy_shot (a child of obj_enemy_bullet: orbitals, Backspace's eraser and the EMP
// delete them). Speeds are scaled by the floor (DIFF_BULLET_SPEED); counts get the floor's extra bullets where the
// pattern says so. Always show the pattern before calling these (wind-up, telegraph lines): hard, never unfair.

/// One bullet from (x, y) heading _dir. _speed_mult multiplies the floor's bullet speed.
function bullet_fire(_x, _y, _dir, _speed_mult = 1)
{
    var _spd = EBULLET_SPEED * floor_diff(DIFF_BULLET_SPEED) * _speed_mult;
    return instance_create_depth(_x, _y, DEPTH_SHOTS + 1, obj_enemy_shot, { dir : _dir, spd : _spd });
}

/// Extra bullets this floor adds to a pattern.
function bullet_extra()
{
    return floor_diff(DIFF_BULLET_COUNT);
}

/// Aimed single (or a tight cluster): straight at (tx, ty).
function pattern_aimed(_x, _y, _tx, _ty, _speed_mult = 1)
{
    return bullet_fire(_x, _y, point_direction(_x, _y, _tx, _ty), _speed_mult);
}

/// Spread fan: _count bullets across _spread degrees, centred on _dir.
function pattern_fan(_x, _y, _dir, _count, _spread, _speed_mult = 1)
{
    for (var i = 0; i < _count; i++)
    {
        var _d = (_count > 1) ? _dir - _spread / 2 + _spread * i / (_count - 1) : _dir;
        bullet_fire(_x, _y, _d, _speed_mult);
    }
}

/// Directions of a fan (for its telegraph lines).
function pattern_fan_dirs(_dir, _count, _spread)
{
    var _out = [];
    for (var i = 0; i < _count; i++) array_push(_out, (_count > 1) ? _dir - _spread / 2 + _spread * i / (_count - 1) : _dir);
    return _out;
}

/// Radial burst: _count bullets evenly around a full circle, starting at _offset degrees.
function pattern_radial(_x, _y, _count, _offset = 0, _speed_mult = 1)
{
    for (var i = 0; i < _count; i++) bullet_fire(_x, _y, _offset + i * 360 / _count, _speed_mult);
}

/// One step of a spiral: _arms bullets evenly spaced from _angle. Call it every few frames, turning _angle.
function pattern_spiral(_x, _y, _angle, _arms, _speed_mult = 1)
{
    for (var i = 0; i < _arms; i++) bullet_fire(_x, _y, _angle + i * 360 / _arms, _speed_mult);
}

/// Wall of bullets with a gap: _count bullets in a line across _dir, _spacing apart, all flying along _dir.
/// Bullets _gap_at to _gap_at + _gap_size - 1 are left out: the way through.
function pattern_wall(_x, _y, _dir, _count, _spacing, _gap_at, _gap_size, _speed_mult = 1)
{
    var _px = lengthdir_x(1, _dir + 90), _py = lengthdir_y(1, _dir + 90);
    for (var i = 0; i < _count; i++)
    {
        if (i >= _gap_at && i < _gap_at + _gap_size) continue;
        var _o = (i - (_count - 1) / 2) * _spacing;
        bullet_fire(_x + _px * _o, _y + _py * _o, _dir, _speed_mult);
    }
}

/// Telegraph: faint dashed lines along the directions a pattern is about to use. _k (0..1) is how close it is.
function telegraph_lines(_x, _y, _dirs, _len, _k, _col)
{
    draw_set_colour(_col);
    draw_set_alpha(0.2 + 0.5 * _k);
    for (var i = 0; i < array_length(_dirs); i++)
    {
        var _d = _dirs[i];
        for (var s = 6; s < _len; s += 8)
        {
            var _x1 = _x + lengthdir_x(s, _d), _y1 = _y + lengthdir_y(s, _d);
            draw_line(_x1, _y1, _x1 + lengthdir_x(4, _d), _y1 + lengthdir_y(4, _d));
        }
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// The machine object for an encounter's machine name.
function enemy_object(_name)
{
    switch (_name)
    {
        case "hound":   return obj_shredder_hound;
        case "printer": return obj_jamming_printer;
        case "riot":    return obj_riot_bot;
        case "ticket":  return obj_ticket;
        case "fan":     return obj_desk_fan;
        case "juggernaut": return obj_server_juggernaut;
        case "rack":    return obj_rack_add;
    }
    return obj_shredder_hound;
}

/// How much of a wave's size one pick of this machine uses (a hound pack and a ticket flock are bigger).
function enemy_wave_cost(_name)
{
    switch (_name)
    {
        case "riot":   return 2;
        case "fan":    return 2;
        case "ticket": return 2;
        case "juggernaut": return 3;
    }
    return 1;
}
