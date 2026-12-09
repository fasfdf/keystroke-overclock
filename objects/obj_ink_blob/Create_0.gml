/// obj_ink_blob: the Jamming Printer's spit. Flies in an arc from (sx, sy) to (ex, ey), set on creation.
/// Where it lands: a Heat hit if you are standing there, and a puddle of ink that slows you.
/// An enemy projectile, so Backspace's eraser (and later Space) deletes it in flight.
event_inherited();
if (!variable_instance_exists(id, "burst")) burst = false;   // an elite printer's blob bursts into bullets where it lands
t = 0;
x = sx;
y = sy;
z = 0;
