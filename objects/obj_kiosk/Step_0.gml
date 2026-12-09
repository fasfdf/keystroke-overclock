t++;
if (flash > 0) flash--;
if (!open)
{
    if (world_paused()) exit;
    if (!on_mat()) { stand = 0; need_leave = false; exit; }
    if (need_leave) exit;
    stand++;
    if (stand >= STATION_STAND_FRAMES)
    {
        open = true;
        sel = 0; page = "main";
        if (offer == undefined) offer = kiosk_roll_offer();
        say("hello");
        sfx_play(snd_menu_open, 0.5);
    }
    exit;
}
var _up = keyboard_check_pressed(vk_up), _down = keyboard_check_pressed(vk_down);
var _ok = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
var _back = keyboard_check_pressed(vk_escape);
if (page == "main")
{
    var _n = 6;     // three keycaps, reroll, upgrade, leave
    if (_up) sel = (sel + _n - 1) mod _n;
    if (_down) sel = (sel + 1) mod _n;
    if (_back || (_ok && sel == 5)) { open = false; need_leave = true; stand = 0; say("bye"); sfx_play(snd_menu_close, 0.5); exit; }
    if (_ok)
    {
        if (sel <= 2)
        {
            var _res = kiosk_buy(offer[sel]);
            if (_res == undefined) { say(offer[sel].sold ? "bye" : "broke"); sfx_play(snd_error, 0.5); }
            else { hud_card_push(_res); sfx_pickup(_res.tier); say("buy"); flash = 10; }
        }
        else if (sel == 3)
        {
            var _new = kiosk_reroll();
            if (_new == undefined) { say("broke"); sfx_play(snd_error, 0.5); }
            else { offer = _new; say("reroll"); flash = 10; }
        }
        else if (sel == 4) { page = "upgrade"; up_sel = 0; }
    }
}
else
{
    var _list = kiosk_upgradable();
    var _n = array_length(_list) + 1;   // + back
    if (_up) up_sel = (up_sel + _n - 1) mod _n;
    if (_down) up_sel = (up_sel + 1) mod _n;
    if (_back || (_ok && up_sel == _n - 1)) { page = "main"; exit; }
    if (_ok)
    {
        var _res = kiosk_upgrade(_list[up_sel]);
        if (_res == undefined) { say("broke"); sfx_play(snd_error, 0.5); }
        else { hud_card_push(_res); sfx_pickup(_res.tier); say("upgrade"); flash = 10; }
    }
}
