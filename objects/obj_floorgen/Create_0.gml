/// obj_floorgen: builds this floor of rm_floor from the run's seed (scr_floorgen), then announces it.
/// The difficulty runs (obj_sim) get a plain arena instead of an office.
var _run = obj_game.run;
var _f = max(1, _run.floor_number);
_run.floor_number = _f;
var _kind = instance_exists(obj_sim) ? "arena" : "";
var _seed = floor_seed(_run, _f);
plan = floorgen_plan(_seed, _f, _kind);
_run.floor_seed_used = _seed;
show_debug_message("FLOORGEN | floor " + string(_f) + " | seed " + string(_seed) + " | zones " + string(array_length(plan.zones))
    + " | tries " + string(plan.tries) + " | ok " + string(plan.ok) + (plan.ok ? "" : " | " + plan.why));
floorgen_build(plan);
if (!instance_exists(obj_sim)) obj_game.floor_arrived();
