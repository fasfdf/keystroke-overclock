/// obj_puddle: a puddle that slows whoever stands in it. Set on creation: radius, frames, and team:
/// "player" (from a player shot: slows enemies), "enemy" (Jamming Printer ink: slows the player) or "all"
/// (a smashed water cooler or printer: slows everyone).
if (!variable_instance_exists(id, "team")) team = "player";
life = frames;
