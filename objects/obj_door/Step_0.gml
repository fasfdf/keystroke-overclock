if (world_paused()) exit;
if (opening > 0)
{
    opening--;
    if (opening <= 0) instance_destroy();
}
