if (world_paused()) exit;
t++;
if (!opened && instance_exists(encounter) && encounter.state == ENCOUNTER_STATE.CLEARED) open_vault();
