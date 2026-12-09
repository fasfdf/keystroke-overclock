/// obj_tut_spawns: everything on the tutorial floor that is not a wall. Coordinates match rm_tutorial
/// (the void margin included); keep them in step if the room changes.
// Doors: one per doorway, opened by obj_tut_floor when that step is done.
instance_create_layer(320, 144, "Instances", obj_door, { index : 0, image_yscale : 3 });
instance_create_layer(592, 144, "Instances", obj_door, { index : 1, image_yscale : 3 });
instance_create_layer(864, 144, "Instances", obj_door, { index : 2, image_yscale : 3 });
instance_create_layer(1136, 144, "Instances", obj_door, { index : 3, image_yscale : 3 });
instance_create_layer(1408, 144, "Instances", obj_door, { index : 4, image_yscale : 3 });
instance_create_layer(1680, 144, "Instances", obj_door, { index : 5, image_yscale : 3 });
instance_create_layer(1952, 144, "Instances", obj_door, { index : 6, image_yscale : 3 });
instance_create_layer(2224, 144, "Instances", obj_door, { index : 7, image_yscale : 3 });
// 1: a filing cabinet in front of the door (fire)
var _cab = instance_create_layer(536, 178, "Instances", obj_filing_cabinet, { hp_override : TUT_CABINET_HP, respawns : false, drops : false });
// 2, 3, 5: the essential keys on the floor
instance_create_layer(736, 168, "Instances", obj_pickup_keycap, { key : "KEY_ENTER", tier : 1 });
instance_create_layer(1008, 168, "Instances", obj_pickup_keycap, { key : "KEY_P", tier : 1 });
instance_create_layer(1472, 168, "Instances", obj_pickup_keycap, { key : "KEY_LSHIFT", tier : 1 });
// 5: a bullet stream from the ceiling across the way to the door (dash through it)
instance_create_layer(1592, 98, "Instances", obj_stream_emitter);
// 6: the first fight, two Shredder Hounds and one Jamming Printer
var _fight = instance_create_layer(0, 0, "Instances", obj_encounter, { zone : [1696, 96, 1952, 240], fixed : ["hound", "hound", "printer"] });
// 7: hot server exhaust
instance_create_layer(2064, 144, "Instances", obj_heat_pad, { w : 64, h : 48 });
// 8: the elevator up to Floor 1
instance_create_layer(2368, 126, "Instances", obj_elevator);
// The controller
instance_create_layer(0, 0, "Instances", obj_tut_floor, {
    rooms : [
        { x0 : 64, x1 : 320, sx : 96, sy : 176 },
        { x0 : 336, x1 : 592, sx : 368, sy : 176 },
        { x0 : 608, x1 : 864, sx : 640, sy : 176 },
        { x0 : 880, x1 : 1136, sx : 912, sy : 176 },
        { x0 : 1152, x1 : 1408, sx : 1184, sy : 176 },
        { x0 : 1424, x1 : 1680, sx : 1456, sy : 176 },
        { x0 : 1696, x1 : 1952, sx : 1728, sy : 176 },
        { x0 : 1968, x1 : 2224, sx : 2000, sy : 176 },
        { x0 : 2240, x1 : 2496, sx : 2272, sy : 176 },
    ],
    gate_cabinet : _cab,
    fight : _fight,
});
