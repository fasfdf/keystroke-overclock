/// obj_shredder_hound: a paper shredder on castors. A fast, erratic rusher that hunts in
/// packs: zigzags in (pack members flank from different angles), stops, revs with a clear half-second wind-up,
/// then lunges straight, leaving a trail of paper shreds that hurt for a moment. Only the lunge and the shreds hurt.
/// Elite: a radial burst of shreds when the lunge ends.
hp_max = HOUND_HP;
eye_dy = -10;       // the eyes glow inside the shredder slot
eye_gap = 1;
eye_shift = 0;
event_inherited();
death_colour = make_colour_rgb(200, 70, 80);
zig_phase = irandom(1000);
zig_frames = HOUND_ZIGZAG_FRAMES;
lunge_dir = 0;
// Pack members approach from either side, further out the higher their slot (slot 0 comes straight in).
pack_offset = ((pack_slot mod 2 == 1) ? 1 : -1) * ceil(pack_slot / 2) * HOUND_PACK_SPREAD;
