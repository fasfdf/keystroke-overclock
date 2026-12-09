/// obj_vault: the Keycap Vault. A locked safe in a zone with a tougher encounter; clear the
/// zone and it opens: a guaranteed keycap one tier above this floor's normal drops, preferring a key you do
/// not own yet.
depth = -y;
opened = false;
t = 0;
encounter = noone;
with (obj_encounter) if (other.x >= zone[0] && other.x <= zone[2] && other.y >= zone[1] && other.y <= zone[3]) other.encounter = id;

/// The vault's keycap: an unowned key if there is one, else any key below the top tier.
roll_key = function()
{
    var _all = keycap_list();
    var _fresh = [], _any = [];
    for (var i = 0; i < array_length(_all); i++)
    {
        var _id = _all[i].id;
        if (!run_has_key(_id)) array_push(_fresh, _id);
        else array_push(_any, _id);
    }
    if (array_length(_fresh) > 0) return _fresh[irandom(array_length(_fresh) - 1)];
    return (array_length(_any) > 0) ? _any[irandom(array_length(_any) - 1)] : "KEY_P";
};
open_vault = function()
{
    opened = true;
    var _tier = min(TIER_MAX, drop_base_tier() + 1);
    instance_create_depth(x, y + 14, 0, obj_pickup_keycap, { key : roll_key(), tier : _tier });
    instance_create_depth(x, y - 10, DEPTH_FX, obj_fx, { kind : "ring", radius : 22, colour : make_colour_rgb(255, 210, 90) });
    drop_scrap(x, y + 10, 6);
    sfx_play(snd_bell, 0.6, 0.9);
    world_callout("VAULT OPEN", "boost");
};
