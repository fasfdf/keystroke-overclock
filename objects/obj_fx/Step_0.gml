if (world_paused()) exit;
t++;
switch (kind)
{
    case "ring":   if (t >= 14) instance_destroy(); break;
    case "number": y -= 0.35; if (t >= DAMAGE_NUMBER_FRAMES) instance_destroy(); break;
    case "bolt":   if (t >= 16) instance_destroy(); break;
    case "burst":  if (t >= 24) instance_destroy(); break;
    default:       instance_destroy(); break;
}
