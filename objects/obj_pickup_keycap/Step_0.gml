if (world_paused()) exit;
bob += 1;
if (!instance_exists(obj_player)) exit;
var _p = obj_player;
var _d = point_distance(x, y, _p.x, _p.y);

// A short magnet pull, or a long yank after a chain-lightning Return.
if (pulled || _d < PICKUP_MAGNET_RADIUS)
{
    var _sp = pulled ? PICKUP_PULL_SPEED : PICKUP_MAGNET_SPEED * (1 - _d / (PICKUP_MAGNET_RADIUS + 1)) + 0.5;
    var _a = point_direction(x, y, _p.x, _p.y);
    x += lengthdir_x(min(_sp, _d), _a);
    y += lengthdir_y(min(_sp, _d), _a);
    _d = point_distance(x, y, _p.x, _p.y);
}

if (_d < PICKUP_RADIUS && board_has_tag("PICKUP_CHOICE_2") && !instance_exists(obj_choice))
{
    // Context Menu: every keycap pickup offers a choice of two (this one, or another at the same tier).
    var _other = choice_roll_keys(MENU_CHOICES - 1, key);
    var _opts = [key];
    for (var i = 0; i < array_length(_other); i++) array_push(_opts, _other[i]);
    instance_create_depth(0, 0, -8500, obj_choice, { mode : "menu", options : _opts, tier : tier });
    instance_destroy();
    exit;
}
if (_d < PICKUP_RADIUS)
{
    var _res = keycap_collect(key, tier);
    hud_card_push(_res);
    sfx_pickup(_res.tier);
    instance_create_depth(x, y - 8, DEPTH_FX, obj_fx, { kind : "ring", radius : 12, colour : tier_colour(_res.tier) });
    instance_destroy();
}
depth = -y;
