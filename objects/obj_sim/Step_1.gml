/// The scripted player's keys for this frame (obj_player and obj_carriage read them through scr_input).
if (phase == "done") exit;
var _held = {}, _pressed = {};
obj_game.bot = { held : _held, pressed : _pressed };
if (phase != "run" || !instance_exists(obj_player)) exit;
var _p = obj_player;
// the nearest machine that can be hit
var _tg = noone, _bd = 1000000000;
with (obj_enemy_parent) if (can_be_hit()) { var _d = point_distance(x, y, _p.x, _p.y); if (_d < _bd) { _bd = _d; _tg = id; } }
if (_tg == noone) exit;
var _dx = _tg.x - _p.x, _dy = (_tg.y - 6) - (_p.y - 6);
var _dir;           // 0 right, 1 up, 2 left, 3 down
var _mx = 0, _my = 0;
var _want = 80;
// Machine-specific play: get close under a Desk Fan's airflow (it bends shots from range), chase a
// Jamming Printer (it keeps its distance), and walk around a Riot Bot's shield.
if (_tg.object_index == obj_desk_fan) _want = 26;
if (_tg.object_index == obj_jamming_printer) _want = 44;
if (abs(_dx) >= abs(_dy))
{
    _dir = (_dx > 0) ? 0 : 2;
    _my = (abs(_dy) > 4) ? sign(_dy) : 0;                                  // line up on its row
    _mx = (abs(_dx) < _want - 10) ? -sign(_dx) : ((abs(_dx) > _want + 30) ? sign(_dx) : 0);
}
else
{
    _dir = (_dy > 0) ? 3 : 1;
    _mx = (abs(_dx) > 4) ? sign(_dx) : 0;
    _my = (abs(_dy) < _want - 10) ? -sign(_dy) : ((abs(_dy) > _want + 30) ? sign(_dy) : 0);
}
if (_tg.object_index == obj_riot_bot && _tg.blocks_shot(_dir * 90))
{
    if (_dir == 0 || _dir == 2) { _my = flank; _mx = (abs(_dx) < 50) ? -sign(_dx) : 0; }
    else { _mx = flank; _my = (abs(_dy) < 50) ? -sign(_dy) : 0; }
}
// a bullet about to reach it: dash across its path
var _danger = false, _bx = 0, _by = 0;
with (obj_enemy_shot)
{
    var _d2 = point_distance(x, y, _p.x, _p.y - 6);
    if (_d2 < 26 && abs(angle_difference(dir, point_direction(x, y, _p.x, _p.y - 6))) < 30) { _danger = true; _bx = lengthdir_x(1, dir); _by = lengthdir_y(1, dir); }
}
if (_danger)
{
    _mx = round(-_by); _my = round(_bx);
    if (_mx == 0 && _my == 0) _mx = 1;
    _pressed[$ string(vk_shift)] = true;
}
// stand clear of a Juggernaut's slam and heat cone
with (obj_server_juggernaut) if (state == ENEMY_STATE.WINDUP && point_distance(x, y, _p.x, _p.y) < JUGG_SLAM_RADIUS + 30)
{
    var _aw = point_direction(x, y, _p.x, _p.y);
    _mx = sign(round(lengthdir_x(1, _aw))); _my = sign(round(lengthdir_y(1, _aw)));
    if (attack == "cone") { _mx = sign(round(lengthdir_x(1, _aw + 90))); _my = sign(round(lengthdir_y(1, _aw + 90))); }
}
// stay inside the arena (no pathfinding: through the doorway it would lose the fight)
if (_p.x < arena[0] + 20) _mx = 1;
if (_p.x > arena[2] - 20) _mx = -1;
if (_p.y < arena[1] + 24) _my = 1;
if (_p.y > arena[3] - 12) _my = -1;
if (_mx > 0) _held[$ string(ord("D"))] = true;
if (_mx < 0) _held[$ string(ord("A"))] = true;
if (_my > 0) _held[$ string(ord("S"))] = true;
if (_my < 0) _held[$ string(ord("W"))] = true;
var _keys = [vk_right, vk_up, vk_left, vk_down];
// Fire only within range: walking in while firing lets Kickback's recoil push it back out.
if (_bd < SIM_FIRE_RANGE)
{
    _held[$ string(_keys[_dir])] = true;
    if (_dir != last_dir) _pressed[$ string(_keys[_dir])] = true;
    last_dir = _dir;
}
else last_dir = -1;
if (_p.heat >= 55 && (t mod 20) == 0) _pressed[$ string(vk_enter)] = true;
