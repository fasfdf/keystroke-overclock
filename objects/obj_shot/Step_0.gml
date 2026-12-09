/// Flight stage.
if (world_paused()) exit;
if (shot == undefined) { instance_destroy(); exit; }
pipeline_flight(id);
