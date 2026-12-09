// scr_audio: sound helpers. Nothing plays until the player has pressed a key or button (obj_game.heard_input),
// so the web build's "audio only after first input" rule holds even if an enemy reaches you first.

function sfx_allowed()
{
    return instance_exists(obj_game) && obj_game.heard_input;
}

/// One key click, picked at random, with a slight random pitch that rises with Heat.
function sfx_key_click(_heat = 0)
{
    if (!sfx_allowed()) return;
    static clicks = [snd_key_1, snd_key_2, snd_key_3, snd_key_4, snd_key_5, snd_key_6];
    var _snd = clicks[irandom(array_length(clicks) - 1)];
    var _rise = SFX_HEAT_PITCH * clamp(_heat / HEAT_OVERCLOCK, 0, 1.5);
    audio_play_sound(_snd, 1, false, SFX_CLICK_GAIN, 0, random_range(SFX_CLICK_PITCH_MIN, SFX_CLICK_PITCH_MAX) + _rise);
}

/// The plain shot: a soft bare switch click.
function sfx_plain_click(_heat = 0)
{
    if (!sfx_allowed()) return;
    var _rise = SFX_HEAT_PITCH * clamp(_heat / HEAT_OVERCLOCK, 0, 1.5);
    audio_play_sound(snd_plain_click, 1, false, SFX_PLAIN_GAIN, 0, random_range(0.95, 1.05) + _rise);
}

/// Keycap pickup, pitched up for higher tiers.
function sfx_pickup(_tier)
{
    if (!sfx_allowed()) return;
    audio_play_sound(snd_pickup, 2, false, 0.7, 0, 1 + SFX_PICKUP_PITCH_STEP * (_tier - 1));
}

function sfx_play(_snd, _gain = 0.7, _pitch = 1)
{
    if (!sfx_allowed()) return;
    audio_play_sound(_snd, 2, false, _gain, 0, _pitch);
}

/// The typewriter bell on a Carriage Return.
function sfx_bell()
{
    if (!sfx_allowed()) return;
    audio_play_sound(snd_bell, 2, false, SFX_BELL_GAIN);
}
