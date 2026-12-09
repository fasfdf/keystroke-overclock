blink++;
if (array_length(card_queue) > 0)
{
    if (card_t == 0 && instance_exists(obj_player))
    {
        // Pick the edge clear of the player: top right, unless the player stands under it.
        var _cam = view_camera[0];
        var _px = (obj_player.x - camera_get_view_x(_cam)) * GUI_W / VIEW_W;
        var _py = (obj_player.y - camera_get_view_y(_cam)) * GUI_H / VIEW_H;
        card_left = (_px > GUI_W - UI_CARD_W - 40 && _py < 150);
    }
    card_t++;
    if (card_t >= CARD_FRAMES) { array_delete(card_queue, 0, 1); card_t = 0; }
}
