/// obj_field: a patch on the floor left by a key. Set on creation: kind ("burn" Highlighter line, "corrode"
/// Corrosive Coffee puddle, "vacuum" Vacuum pull), radius, frames.
if (!variable_instance_exists(id, "kind")) kind = "burn";
if (!variable_instance_exists(id, "radius")) radius = 6;
if (!variable_instance_exists(id, "frames")) frames = 60;
life = frames;
t = 0;
