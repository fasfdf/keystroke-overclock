/// obj_delete_zone: KERNEL-11's Delete (phase 2+). A square is marked (warn: a flashing outline that fills in)
/// for KERNEL_DELETE_WARN frames, then erased for KERNEL_DELETE_FRAMES: a hole in the floor that hurts anything
/// standing on it (you take a hit, machines take damage, props on it are deleted). Set: size.
state = "warn";
t = 0;
h = size / 2;
hit_cd = 0;
