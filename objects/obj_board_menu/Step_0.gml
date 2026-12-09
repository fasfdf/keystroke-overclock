/// The menu runs every frame (only the world is slowed).
mx = device_mouse_x_to_gui(0) / 2;
my = device_mouse_y_to_gui(0) / 2;
if (shake_t > 0) shake_t--;

// A crash while the menu is open: get out of the way of the crash screen.
if (instance_exists(obj_crash)) { instance_destroy(); exit; }

if (!opened && drag == undefined && (obj_game.board_key || keyboard_check_pressed(vk_escape)))
{
    close();
    exit;
}
opened = false;

// Stash scrolling and sorting
var _n = array_length(stash_state());
if (in_stash_panel(mx, my))
{
    if (mouse_wheel_up()) stash_scroll--;
    if (mouse_wheel_down()) stash_scroll++;
}
stash_scroll = clamp(stash_scroll, 0, max(0, _n - items_visible));

if (mouse_check_button_pressed(mb_left))
{
    var _b = sort_button;
    if (mx >= _b[0] && mx < _b[0] + _b[2] && my >= _b[1] && my < _b[1] + _b[3])
    {
        sort_mode = 1 - sort_mode;
        sfx_play(snd_key_2, 0.4, 1.2);
    }
    else if (in_rect(test_button)) test_fire();
    else if (in_rect(order_tab) || in_rect(sc_tab))
    {
        panel = in_rect(order_tab) ? "order" : "shortcuts";
        sfx_play(snd_key_2, 0.4, 1.2);
    }
    else if (in_rect(callout_button))
    {
        with (obj_game) set_reduced_callouts(!reduced_callouts);
        sfx_play(snd_key_2, 0.4, 1.2);
    }
    else
    {
        var _s = socket_at(mx, my);
        if (_s >= 0 && board_is_filled(_s))
        {
            drag = { key : board_slot(_s).key, tier : board_slot(_s).tier, from : "socket", index : _s };
        }
        else
        {
            var _i = stash_item_at(mx, my);
            if (_i >= 0) drag = { key : stash_state()[_i].key, tier : stash_state()[_i].tier, from : "stash", index : _i };
        }
        if (drag != undefined) sfx_play(snd_key_1, 0.4, 1.1);
    }
}

if (drag != undefined && !mouse_check_button(mb_left))
{
    drop();
    drag = undefined;
}

if (drag == undefined) sort_stash();

// Test fire playback (menu frames, so it runs at full speed while the world crawls)
if (test != undefined)
{
    test.t++;
    if (test.t >= (array_length(test.beats) + 2) * TEST_FIRE_BEAT_FRAMES) test = undefined;
}   // never while a stash item is held (its index must stay put)
