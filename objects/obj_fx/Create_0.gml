/// obj_fx: short-lived effects. Set on creation: kind, plus what it needs:
//   "ring"   radius, colour        "number" text, colour
//   "bolt"   points [[x, y], ...], colour (chain lightning)
//   "burst"  colour (death burst)
t = 0;
if (!variable_instance_exists(id, "colour")) colour = c_white;
if (!variable_instance_exists(id, "radius")) radius = 8;
if (!variable_instance_exists(id, "text")) text = "";
if (!variable_instance_exists(id, "points")) points = [];
bits = [];
if (kind == "burst")
{
    for (var i = 0; i < DEATH_BURST_BITS; i++)
    {
        var _a = i / DEATH_BURST_BITS * 360 + random(30);
        var _s = random_range(0.8, 2.2);
        array_push(bits, { dx : lengthdir_x(_s, _a), dy : lengthdir_y(_s, _a) - 1 });
    }
}
