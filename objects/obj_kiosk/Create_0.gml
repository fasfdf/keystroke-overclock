/// obj_kiosk: the IT Requisition Kiosk, a talking vending machine. Stand on its mat to open
/// it. Spend scrap on one of three keycaps, reroll the offer (the price rises each time), or upgrade an owned
/// keycap one tier. Up / Down to choose, Enter or Space to confirm, Esc to back out. The world waits while open.
depth = -y;
open = false;
stand = 0;          // frames stood on the mat
need_leave = false; // step off the mat before it opens again
sel = 0;
page = "main";      // "main" or "upgrade"
up_sel = 0;
offer = undefined;  // rolled on first open
line = undefined;   // what the kiosk is saying
flash = 0;
t = 0;
on_mat = function()
{
    return instance_exists(obj_player) && abs(obj_player.x - x) <= 12 && obj_player.y > y && obj_player.y <= y + 16;
};
say = function(_moment)
{
    line = dialogue_pick("kiosk", _moment);
};
