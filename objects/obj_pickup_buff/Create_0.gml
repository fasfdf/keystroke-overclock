/// obj_pickup_buff: dropped by Ctrl+X's cuts. kind "coolant" (vents Heat: the temporary health)
/// or "caffeine" (a short fire-rate boost).
if (!variable_instance_exists(id, "kind")) kind = "coolant";
life = BUFF_PICKUP_FRAMES;
bob = random(100);
depth = -y;
