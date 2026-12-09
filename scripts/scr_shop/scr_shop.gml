// scr_shop: scrap (paperclips), smashable small props, the IT Requisition Kiosk, the Copier, and the keycap choice
// panels (Win's floor pick, Menu's pickup choice).

// ------------------------------------------------------------------ scrap

/// Scatter _n paperclips at (x, y).
function drop_scrap(_x, _y, _n)
{
    repeat (_n) instance_create_depth(_x + random_range(-4, 4), _y + random_range(-3, 3), -_y, obj_scrap);
}

/// Something hit a solid. Destructibles lose health and break: small props, cubicle walls,
/// water coolers, printers and glass. Desks, servers, tables, whiteboards, fridges, counters and walls stay solid.
function prop_hit(_inst, _damage)
{
    if (!instance_exists(_inst) || !object_is_ancestor(_inst.object_index, obj_prop_parent)) return false;
    if (!_inst.prop_smashable()) return false;
    _inst.prop_hp -= _damage;
    _inst.prop_shake = 6;
    if (_inst.prop_hp <= 0) prop_smash(_inst);
    return true;
}

/// A destructible breaks: its own effect, scrap, sometimes a keycap. The collision is gone this frame.
function prop_smash(_inst)
{
    if (!instance_exists(_inst)) return;
    with (_inst)
    {
        var _cx = (bbox_left + bbox_right) / 2, _cy = bbox_bottom;
        switch (object_index)
        {
            case obj_glass:
                // Shatters: shards fly, the pane opens (sightline and way through).
                repeat (10) instance_create_depth(random_range(bbox_left, bbox_right), random_range(bbox_top, bbox_bottom), DEPTH_FX, obj_fx,
                    { kind : "number", text : choose("/", "\\", "'"), colour : make_colour_rgb(200, 240, 255) });
                instance_create_depth(_cx, (bbox_top + bbox_bottom) / 2, DEPTH_FX, obj_fx, { kind : "ring", radius : 14, colour : make_colour_rgb(190, 235, 255) });
                sfx_play(snd_bell, 0.35, 1.6);
                break;
            case obj_prop_cooler:
                // Spills: a puddle that slows everyone.
                instance_create_depth(_cx, _cy + 4, DEPTH_PUDDLE, obj_puddle, { radius : COOLER_PUDDLE_RADIUS, frames : COOLER_PUDDLE_FRAMES, team : "all" });
                instance_create_depth(_cx, _cy - 8, DEPTH_FX, obj_fx, { kind : "burst", colour : make_colour_rgb(110, 180, 255) });
                break;
            case obj_prop_printer:
                // Bursts into ink: a slowing puddle, and the splash hurts machines nearby.
                instance_create_depth(_cx, _cy + 2, DEPTH_PUDDLE, obj_puddle, { radius : PRINTER_INK_RADIUS, frames : INK_PUDDLE_FRAMES, team : "all" });
                instance_create_depth(_cx, _cy - 8, DEPTH_FX, obj_fx, { kind : "burst", colour : make_colour_rgb(30, 30, 60) });
                with (obj_enemy_parent) if (can_be_hit() && point_distance(x, y, _cx, _cy) <= PRINTER_INK_RADIUS + 6) combat_damage_enemy(id, PRINTER_INK_DAMAGE, 0, 0, false);
                break;
            default:
                instance_create_depth(_cx, _cy - 8, DEPTH_FX, obj_fx, { kind : "burst", colour : make_colour_rgb(190, 170, 140) });
                break;
        }
        drop_scrap(_cx, _cy, irandom_range(SCRAP_PROP_MIN, SCRAP_PROP_MAX));
        if (random(1) < PROP_KEY_CHANCE) drop_keycap(_cx, _cy + 6);
        sfx_play(snd_hurt, 0.4, 1.4);
        instance_destroy();
    }
}

/// Shove a rolling chair (shots, knockback, the dash). Other props ignore it.
function prop_shove(_inst, _dir, _force)
{
    if (!instance_exists(_inst) || _inst.object_index != obj_prop_chair) return;
    _inst.vx += lengthdir_x(_force, _dir);
    _inst.vy += lengthdir_y(_force, _dir);
}

// ------------------------------------------------------------------ jammed copies

/// An encounter was cleared: every jammed Copier copy works again.
function board_unjam()
{
    if (!instance_exists(obj_game)) return;
    var _b = board_state();
    var _n = 0;
    for (var i = 0; i < array_length(_b); i++) if (slot_jammed(_b[i])) { _b[i].jammed = false; _n++; }
    var _s = stash_state();
    for (var i = 0; i < array_length(_s); i++) if (_s[i][$ "jammed"] ?? false) { _s[i].jammed = false; _n++; }
    if (_n > 0) world_callout("JAM CLEARED", "effect");
}

// ------------------------------------------------------------------ choices (Win, Menu)

/// _n different keycap ids for a choice, keys you do not own first (owned ones would only tier up), never
/// _exclude. Rail keys included: the rail is part of the board.
function choice_roll_keys(_n, _exclude)
{
    var _all = keycap_list();
    var _fresh = [], _owned = [];
    for (var i = 0; i < array_length(_all); i++)
    {
        var _id = _all[i].id;
        if (_id == _exclude) continue;
        if (run_has_key(_id)) array_push(_owned, _id); else array_push(_fresh, _id);
    }
    _fresh = array_shuffle(_fresh);
    _owned = array_shuffle(_owned);
    var _out = [];
    for (var i = 0; i < array_length(_fresh) && array_length(_out) < _n; i++) array_push(_out, _fresh[i]);
    for (var i = 0; i < array_length(_owned) && array_length(_out) < _n; i++) array_push(_out, _owned[i]);
    return _out;
}

/// Is a kiosk or copier panel open?
function station_open()
{
    var _open = false;
    with (obj_kiosk) if (open) _open = true;
    with (obj_copier) if (open) _open = true;
    return _open;
}

// ------------------------------------------------------------------ the IT Requisition Kiosk

function kiosk_price(_tier)
{
    return KIOSK_PRICE_BASE + KIOSK_PRICE_TIER * (_tier - 1);
}
function kiosk_reroll_price()
{
    return KIOSK_REROLL_BASE + KIOSK_REROLL_STEP * obj_game.run.kiosk_rerolls;
}
function kiosk_upgrade_price(_tier)
{
    return KIOSK_UPGRADE_BASE + KIOSK_UPGRADE_TIER * (_tier - 1);
}

/// Three keycaps for sale: { key, tier, sold }.
function kiosk_roll_offer()
{
    var _keys = choice_roll_keys(3, "");
    var _out = [];
    for (var i = 0; i < array_length(_keys); i++) array_push(_out, { key : _keys[i], tier : (random(1) < 0.25) ? 2 : 1, sold : false });
    return _out;
}

/// Buy one: returns the collect result, or undefined if it cannot be paid for.
function kiosk_buy(_offer)
{
    var _price = kiosk_price(_offer.tier);
    if (_offer.sold || obj_game.run.scrap < _price) return undefined;
    obj_game.run.scrap -= _price;
    _offer.sold = true;
    return keycap_collect(_offer.key, _offer.tier);
}

/// Reroll the offer for a rising price. Returns the new offer, or undefined.
function kiosk_reroll()
{
    var _price = kiosk_reroll_price();
    if (obj_game.run.scrap < _price) return undefined;
    obj_game.run.scrap -= _price;
    obj_game.run.kiosk_rerolls++;
    return kiosk_roll_offer();
}

/// Owned keycaps that can go up a tier: [{ where : "board"|"stash", index, key, tier }].
function kiosk_upgradable()
{
    var _out = [];
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++)
        if (_b[i].key != "" && _b[i].tier < TIER_MAX) array_push(_out, { where : "board", index : i, key : _b[i].key, tier : _b[i].tier });
    var _s = stash_state();
    for (var i = 0; i < array_length(_s); i++)
        if (_s[i].tier < TIER_MAX) array_push(_out, { where : "stash", index : i, key : _s[i].key, tier : _s[i].tier });
    return _out;
}

/// Upgrade one owned keycap by one tier. Returns the result for the card, or undefined.
function kiosk_upgrade(_u)
{
    var _price = kiosk_upgrade_price(_u.tier);
    if (obj_game.run.scrap < _price) return undefined;
    var _slot = (_u.where == "board") ? board_slot(_u.index) : stash_state()[_u.index];
    if (_slot.key != _u.key || _slot.tier >= TIER_MAX) return undefined;
    obj_game.run.scrap -= _price;
    var _old = _slot.tier;
    _slot.tier++;
    return { key : _u.key, tier : _slot.tier, old_tier : _old, is_new : false, on_board : _u.where == "board" };
}

// ------------------------------------------------------------------ the Copier

/// Equipped keycaps the Copier can duplicate: on the board, not a copy, and not already copied.
/// [{ socket, key, tier }].
function copier_candidates()
{
    var _out = [];
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++)
    {
        if (_b[i].key == "" || (_b[i][$ "copy"] ?? false)) continue;
        if (copier_has_copy(_b[i].key)) continue;
        array_push(_out, { socket : i, key : _b[i].key, tier : _b[i].tier });
    }
    return _out;
}
function copier_has_copy(_id)
{
    var _b = board_state();
    for (var i = 0; i < array_length(_b); i++) if (_b[i].key == _id && (_b[i][$ "copy"] ?? false)) return true;
    var _s = stash_state();
    for (var i = 0; i < array_length(_s); i++) if (_s[i].key == _id && (_s[i][$ "copy"] ?? false)) return true;
    return false;
}

/// The next copy's price in scrap: it rises with every copy made this run.
function copier_price()
{
    return COPIER_PRICE_BASE + COPIER_PRICE_STEP * (obj_game.run[$ "copier_uses"] ?? 0);
}

/// Pay for a copy and make it. Returns the copy_copy result, or undefined when you cannot afford it.
function copier_buy(_cand, _roll)
{
    var _price = copier_price();
    if (obj_game.run.scrap < _price) return undefined;
    obj_game.run.scrap -= _price;
    return copier_copy(_cand, _roll);
}

/// Copy a keycap. The copy goes to the stash (same tier), from where it can go on the board beside the original.
/// _roll: 0..1 (random(1) in play; the self-test passes a fixed value). Returns { key, tier, jammed }.
function copier_copy(_cand, _roll)
{
    var _jam = (_roll < COPIER_JAM_CHANCE);
    obj_game.run.copier_uses = (obj_game.run[$ "copier_uses"] ?? 0) + 1;
    array_push(stash_state(), { key : _cand.key, tier : _cand.tier, copy : true, jammed : _jam });
    return { key : _cand.key, tier : _cand.tier, jammed : _jam };
}

/// The kiosk's sticker face (original placeholder art): two eyes and a grin, at a scale. _talk opens the mouth.
function kiosk_face(_x, _y, _s, _talk)
{
    draw_set_colour(make_colour_rgb(255, 240, 120));
    draw_circle(_x, _y, 4 * _s, false);
    draw_set_colour(c_black);
    draw_rectangle(_x - 2 * _s, _y - 2 * _s, _x - 1 * _s, _y - 1 * _s, false);
    draw_rectangle(_x + 1 * _s, _y - 2 * _s, _x + 2 * _s, _y - 1 * _s, false);
    if (_talk) draw_rectangle(_x - 2 * _s, _y + 1 * _s, _x + 2 * _s, _y + 2 * _s, false);
    else draw_line_width(_x - 2 * _s, _y + 1 * _s, _x + 2 * _s, _y + 1 * _s, max(1, _s * 0.7));
    draw_set_colour(c_white);
}
