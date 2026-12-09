/// obj_door: a tutorial gate (solid) in a doorway. Set on creation: index (it opens when step `index` is done),
/// image_xscale / image_yscale (its size in 16 px tiles; the mask is spr_wall).
opening = 0;
open = function()
{
    if (opening > 0) return;
    opening = DOOR_OPEN_FRAMES;
    sfx_play(snd_menu_open, 0.6, 0.8);
};
