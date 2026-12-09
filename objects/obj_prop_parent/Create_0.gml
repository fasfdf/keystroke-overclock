/// obj_prop_parent: furniture that stands on the floor.
// The sprite's collision box covers the prop's base only, so the player can walk behind tall props.
// Frame (variant or facing) is chosen when placed; props never animate.
image_speed = 0;
depth = -y;     // origin is at the base: sort by it so the player passes in front of and behind props
prop_shake = 0;
vx = 0;         // rolling chairs: velocity (obj_prop_chair Step)
vy = 0;
/// Destructibles (scr_shop prop_hit / prop_smash). 0 = it never breaks: desks, servers, tables,
/// whiteboards, fridges and counters stay solid. Chairs, plants, cabinets and shelves are small props; cubicle
/// walls (partitions) break after a few hits; water coolers spill; printers burst into ink; glass shatters.
prop_hp_max = 0;
switch (object_index)
{
    case obj_prop_chair: case obj_prop_plant: case obj_prop_cabinet: case obj_prop_shelf: prop_hp_max = PROP_HP; break;
    case obj_prop_partition_h: case obj_prop_partition_v: prop_hp_max = CUBICLE_HP; break;
    case obj_prop_cooler: prop_hp_max = COOLER_HP; break;
    case obj_prop_printer: prop_hp_max = PRINTER_PROP_HP; break;
    case obj_glass: prop_hp_max = GLASS_HP; break;
}
prop_hp = prop_hp_max;
prop_smashable = function()
{
    return prop_hp_max > 0;
};
