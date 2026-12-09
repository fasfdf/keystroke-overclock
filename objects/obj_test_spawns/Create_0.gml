/// obj_test_spawns: the test office's keycap pickups: Enter near the start, then P, then the rest further on.
// Coordinates match the room (the void margin included). Each one comes back after a crash restart.
var _spawns = [
    ["KEY_ENTER", 232, 976],
    ["KEY_P", 232, 800],
    ["KEY_B", 248, 478],
    ["KEY_LSHIFT", 158, 458],
    ["KEY_W", 378, 608],
    ["KEY_A", 248, 648],
    ["KEY_S", 608, 348],
    ["KEY_D", 808, 348],
    ["KEY_E", 468, 608],
    ["KEY_COMMA", 668, 568],
    ["KEY_1", 400, 712],
    ["KEY_2", 464, 712],
    ["KEY_3", 528, 712],
    ["KEY_4", 592, 712],
    ["KEY_5", 656, 712],
    ["KEY_6", 400, 760],
    ["KEY_7", 464, 760],
    ["KEY_8", 528, 760],
    ["KEY_9", 592, 760],
    ["KEY_0", 656, 760],
    ["KEY_MINUS", 400, 808],
    ["KEY_EQUALS", 464, 808],
    ["KEY_TAB", 528, 808],
    ["KEY_LBRACKET", 592, 808],
    ["KEY_RBRACKET", 656, 808],
    ["KEY_SEMICOLON", 400, 856],
    ["KEY_QUOTE", 464, 856],
    ["KEY_BACKSPACE", 528, 856],
    ["KEY_E", 592, 856],
    ["KEY_COMMA", 656, 856],
    ["KEY_PERIOD", 400, 904],
    ["KEY_LSHIFT", 464, 904],
    ["KEY_RSHIFT", 528, 904],
    ["KEY_ENTER", 592, 904],
    ["KEY_J", 656, 904],
];
for (var i = 0; i < array_length(_spawns); i++)
{
    var _s = _spawns[i];
    instance_create_layer(_s[1], _s[2], "Instances", obj_pickup_keycap, { key : _s[0], tier : 1 });
}
// Encounter zones: entering one starts waves of machines (obj_encounter); each re-arms after a while away.
instance_create_layer(0, 0, "Instances", obj_encounter, { zone : [64, 96, 400, 656], pool : ["hound", "ticket", "printer"], rearm_after : true });
instance_create_layer(0, 0, "Instances", obj_encounter, { zone : [416, 96, 992, 352], pool : ["riot", "printer", "hound"], rearm_after : true });
instance_create_layer(0, 0, "Instances", obj_encounter, { zone : [416, 384, 720, 672], pool : ["printer", "fan", "ticket"], rearm_after : true });
instance_create_layer(0, 0, "Instances", obj_encounter, { zone : [736, 384, 992, 672], pool : ["fan", "riot", "hound"], rearm_after : true });
