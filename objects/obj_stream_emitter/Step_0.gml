if (world_paused()) exit;
t++;
if (t mod TUT_STREAM_EVERY == 0 && on_screen(x, y, 0)) bullet_fire(x, y + 4, 270, 1);   // only while you can see it
