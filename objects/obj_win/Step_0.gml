t++;
if (returning_menu) exit;

if (t > 90 && (keyboard_check_pressed(ord("M")) || keyboard_check_pressed(vk_escape)))
{
    returning_menu = true;
    ui_return_to_main_menu();
    exit;
}

if (t > 90 && keyboard_check_pressed(vk_enter))
{
    ui_start_transition(rm_floor, function() {
        if (instance_exists(obj_game))
        {
            with (obj_game)
            {
                new_run(1);
                give_essential_keys();
                world_hold = false;
                world_freeze = 0;
            }
        }
    });
}