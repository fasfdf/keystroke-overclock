/// obj_camera: follows the player with smoothing, leans in the aim direction, and shakes.
cam = view_camera[0];
camera_set_view_size(cam, VIEW_W, VIEW_H);

cam_x = 0;      // unrounded top-left of the view
cam_y = 0;

// Start centred on the player so the first frame doesn't swoop in.
if (instance_exists(obj_player))
{
    cam_x = clamp(obj_player.x - VIEW_W * 0.5, 0, max(0, room_width  - VIEW_W));
    cam_y = clamp(obj_player.y - VIEW_H * 0.5, 0, max(0, room_height - VIEW_H));
}
camera_set_view_pos(cam, round(cam_x), round(cam_y));
shake = 0;      // screen shake strength in pixels (camera_shake)
