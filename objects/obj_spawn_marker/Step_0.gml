if (world_paused()) exit;
t++;
if (t < SPAWN_WARN_FRAMES) exit;
if (instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) < 18) exit;   // never on top of you
var _made = [];
if (what == "ticket")
{
    for (var i = 0; i < TICKET_FLOCK; i++)
    {
        array_push(_made, instance_create_depth(x + lengthdir_x(8, i * 72), y + lengthdir_y(6, i * 72), 0, obj_ticket,
            { respawns : false, elite : elite && i == 0, phase : i * 360 / TICKET_FLOCK }));
    }
}
else array_push(_made, instance_create_depth(x, y, 0, obj, { respawns : false, elite : elite, pack_slot : pack_slot }));
instance_create_depth(x, y - 8, DEPTH_FX, obj_fx, { kind : "ring", radius : 14, colour : make_colour_rgb(255, 60, 60) });
if (instance_exists(encounter))
{
    for (var i = 0; i < array_length(_made); i++) array_push(encounter.members, _made[i]);
    encounter.pending--;
    encounter.wave_size += array_length(_made) - 1;
}
instance_destroy();
