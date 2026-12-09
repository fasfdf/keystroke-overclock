/// obj_ride: the Freight Elevator ride between floors. Full pause (obj_game holds the world); the board menu
/// opens here as usual (` or B). Heat drains to 0 on the way up. Enter steps out onto the next floor.
t = 0;
from = obj_game.run.floor_number;
to = (from >= FLOOR_LAST) ? BOSS_FLOOR : from + 1;
heat0 = instance_exists(obj_player) ? obj_player.heat : 0;
