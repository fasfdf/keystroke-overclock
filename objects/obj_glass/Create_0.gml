/// obj_glass: a glass partition pane between zones. Blocks movement and shots (yours and
/// theirs) until broken; then it shatters and opens the sightline. Dashing through it breaks it. Set on
/// creation: image_xscale / image_yscale (tiles), pane (index in the floor plan).
event_inherited();
depth = -(bbox_bottom + 1);
