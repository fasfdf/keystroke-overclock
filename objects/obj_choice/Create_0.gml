/// obj_choice: pick one keycap. mode "win" (Start Menu: one of three free keycaps at the start of a floor) or
/// "menu" (Context Menu: a pickup offers a choice of two). Set on creation: mode, options (keycap ids), tier.
/// Left / Right (or 1, 2, 3) to choose, Enter or Space to take it. The world waits.
if (!variable_instance_exists(id, "tier")) tier = 1;
sel = 0;
t = 0;
display_set_gui_size(GUI_W, GUI_H);
take = function(_i)
{
    var _res = keycap_collect(options[_i], tier);
    hud_card_push(_res);
    sfx_pickup(_res.tier);
    instance_destroy();
};
