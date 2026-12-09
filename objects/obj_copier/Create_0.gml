/// obj_copier: the Copier. Stand on its mat to open it. Pick a keycap on your board; a copy
/// goes to your stash so two can be on the board. The jam chance is shown before you commit: a jammed copy does
/// nothing until the next encounter is cleared. One copy per keycap. Up / Down, Enter or Space, Esc.
depth = -y;
open = false;
stand = 0;
need_leave = false;
sel = 0;
confirm = false;    // the "are you sure" step, with the odds
result = undefined; // the last copy made
line = undefined;
t = 0;
on_mat = function()
{
    return instance_exists(obj_player) && abs(obj_player.x - x) <= 12 && obj_player.y > y && obj_player.y <= y + 16;
};
