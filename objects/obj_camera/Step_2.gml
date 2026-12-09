/// End Step: runs after the player has moved this frame.
if (!instance_exists(obj_player)) exit;

var _px = obj_player.x;
var _py = obj_player.y;

// Lean in the aim direction while aiming (arrow keys).
var _lx = 0, _ly = 0;
var _car = obj_player.carriage;
if (instance_exists(_car) && _car.aiming)
{
    _lx = lengthdir_x(CAM_LEAN_DISTANCE, _car.aim_dir);
    _ly = lengthdir_y(CAM_LEAN_DISTANCE, _car.aim_dir);
}

var _tx = _px + _lx - VIEW_W * 0.5;
var _ty = _py + _ly - VIEW_H * 0.5;

// KERNEL-11's fight: frame the boss and the intern together (pulled toward the mainframe, never losing the
// intern), so its tells stay on screen.
with (obj_kernel)
{
    if (!active || state == ENEMY_STATE.DEAD) break;
    _tx = lerp(_tx, x - VIEW_W * 0.5, CAM_BOSS_PULL);
    _ty = lerp(_ty, y - 30 - VIEW_H * 0.5, CAM_BOSS_PULL);
    _tx = clamp(_tx, _px - VIEW_W + CAM_BOSS_EDGE, _px - CAM_BOSS_EDGE);
    _ty = clamp(_ty, _py - VIEW_H + CAM_BOSS_EDGE, _py - CAM_BOSS_EDGE - 20);
}

cam_x = lerp(cam_x, _tx, CAM_SMOOTH);
cam_y = lerp(cam_y, _ty, CAM_SMOOTH);

// Clamp to the room.
cam_x = clamp(cam_x, 0, max(0, room_width  - VIEW_W));
cam_y = clamp(cam_y, 0, max(0, room_height - VIEW_H));

// Shake (hits, the crash). Applied on top of the clamped position.
var _sx = 0, _sy = 0;
if (shake > 0.3)
{
    _sx = random_range(-shake, shake);
    _sy = random_range(-shake, shake);
    shake *= CAM_SHAKE_DECAY;
}
else shake = 0;
camera_set_view_pos(cam, round(cam_x + _sx), round(cam_y + _sy));
