/// obj_kernel_core: one of KERNEL-11's shield cores. Rises out of the floor when a phase's segment empties;
/// break them all and the shield drops (obj_kernel). Harmless itself. Set: kernel.
hp_max = KERNEL_CORE_HP;
scales = false;
drops = false;
respawns = false;
knock_mult = 0;
eye_dy = -9;
event_inherited();
death_colour = make_colour_rgb(120, 240, 200);
rise = 0;
on_die = function()
{
    drop_scrap(x, y, 3);
    camera_shake(2);
};
