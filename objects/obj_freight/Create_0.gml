/// obj_freight: the Freight Elevator, at the far end of the floor. Step into the car: a holdout
/// starts, waves pour in through the zone's doorways, and a timer runs while you stay in the zone. When it runs
/// out the doors wait for you; get in and they close, and the ride to the next floor begins (obj_ride).
/// Set on creation (scr_floorgen): zone (the elevator zone, room pixels), entries (doorway spots), pool.
/// x is the middle of the doors, y the foot of the wall; the car is the striped floor in front.
depth = -y + 4;
state = "idle";         // idle, holdout, closing, gone
t = 0;
held = 0;               // holdout frames done
need = floor_diff(HOLDOUT_FRAMES);
enc = noone;
doors = 1;              // 1 open, 0 shut (drawn)
car = [x - 20, y + 2, x + 20, y + 30];

in_car = function()
{
    if (!instance_exists(obj_player)) return false;
    var _p = obj_player;
    return _p.x >= car[0] && _p.x <= car[2] && _p.y >= car[1] && _p.y <= car[3];
};
in_zone = function()
{
    if (!instance_exists(obj_player)) return false;
    var _p = obj_player;
    return _p.x >= zone[0] && _p.x <= zone[2] && _p.y >= zone[1] && _p.y <= zone[3];
};
