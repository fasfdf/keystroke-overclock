if (world_paused()) exit;
t++;
switch (state)
{
    case "idle":
        if (in_car())
        {
            state = "holdout";
            enc = instance_create_depth(0, 0, 0, obj_encounter, { zone : zone, pool : pool, holdout : true, entries : entries });
            obj_game.callout = "HOLD THE ELEVATOR";
            obj_game.callout_sub = "SURVIVE UNTIL THE DOORS CAN CLOSE";
            obj_game.callout_timer = CALLOUT_FRAMES;
            sfx_play(snd_bell, 0.6, 0.7);
        }
        break;
    case "holdout":
        if (in_zone()) held++;
        if (held >= need)
        {
            state = "closing";
            if (instance_exists(enc)) enc.holdout_stop = true;
            world_callout("GET IN!", "boost");
        }
        break;
    case "closing":
        if (in_car())
        {
            state = "gone";
            doors = 0;
            with (obj_enemy_bullet) instance_destroy();
            sfx_play(snd_menu_close, 0.7, 0.8);
            instance_create_depth(0, 0, -7900, obj_ride);
        }
        break;
}
