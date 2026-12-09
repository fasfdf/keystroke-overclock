t++;
if (t > 90 && keyboard_check_pressed(vk_enter))
{
    with (obj_game)
    {
        new_run(1);
        give_essential_keys();
        world_hold = false;
    }
    room_goto(rm_floor);
}
