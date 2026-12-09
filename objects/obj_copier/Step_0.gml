t++;
if (!open)
{
    if (world_paused()) exit;
    if (!on_mat()) { stand = 0; need_leave = false; exit; }
    if (need_leave) exit;
    stand++;
    if (stand >= STATION_STAND_FRAMES)
    {
        open = true; sel = 0; confirm = false; result = undefined;
        line = dialogue_pick("copier", "hello");
        sfx_play(snd_menu_open, 0.5);
    }
    exit;
}
var _list = copier_candidates();
var _n = array_length(_list) + 1;     // + leave
sel = min(sel, _n - 1);
var _ok = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
var _back = keyboard_check_pressed(vk_escape);
if (confirm)
{
    if (_back) { confirm = false; exit; }
    if (_ok)
    {
        confirm = false;
        var _r = copier_buy(_list[sel], random(1));
        if (_r == undefined) { line = dialogue_pick("copier", "broke"); sfx_play(snd_error, 0.5); exit; }
        result = _r;
        line = dialogue_pick("copier", result.jammed ? "jammed" : "copied");
        sfx_play(result.jammed ? snd_error : snd_key_3, 0.6);
        if (result.jammed) camera_shake(2);
    }
    exit;
}
if (keyboard_check_pressed(vk_up)) sel = (sel + _n - 1) mod _n;
if (keyboard_check_pressed(vk_down)) sel = (sel + 1) mod _n;
if (_back || (_ok && sel == _n - 1)) { open = false; need_leave = true; stand = 0; sfx_play(snd_menu_close, 0.5); exit; }
if (_ok) confirm = true;
