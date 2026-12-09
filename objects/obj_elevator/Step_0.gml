if (world_paused()) exit;
t++;
var _f = instance_find(obj_tut_floor, 0);
if (_f == noone || !instance_exists(obj_player)) exit;
if (_f.step >= array_length(_f.steps) - 1 && abs(obj_player.x - x) < 12 && obj_player.y > y - 6 && obj_player.y < y + 14) _f.finish();
