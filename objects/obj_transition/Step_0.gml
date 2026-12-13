timer++;

var _w = display_get_gui_width();
var _h = display_get_gui_height();
if (_w <= 0) _w = GUI_W;
if (_h <= 0) _h = GUI_H;

if (phase == "in")
{
    if (timer >= in_frames)
    {
        if (is_callable(on_switch))
        {
            on_switch();
            on_switch = undefined;
        }
        if (target_room != noone && room_exists(target_room))
        {
            var _dest = target_room;
            target_room = noone;
            room_goto(_dest);
        }
        phase = "out";
        timer = 0;
    }
}
else if (phase == "out")
{
    if (timer >= out_frames)
    {
        instance_destroy();
    }
}