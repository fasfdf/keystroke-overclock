if (world_paused()) exit;
for (var i = array_length(stamps) - 1; i >= 0; i--)
{
    stamps[i].t++;
    if (stamps[i].t >= STAMP_FRAMES) array_delete(stamps, i, 1);
}
for (var i = array_length(callouts) - 1; i >= 0; i--)
{
    callouts[i].t++;
    if (callouts[i].t >= callouts[i].life) array_delete(callouts, i, 1);
}
if (tape_done > 0)
{
    tape_done--;
    if (tape_done <= 0) tape = [];
}
if (flash_t > 0) flash_t--;
