// scr_input: the gameplay keys go through here, so a scripted player (the difficulty runs, obj_sim) can press
// them. With no scripted player these are plain keyboard reads. Menus and panels read the keyboard directly.

/// Is the key held? (keyboard, or the scripted player's held set)
function input_check(_key)
{
    var _b = instance_exists(obj_game) ? obj_game.bot : undefined;
    if (_b != undefined) return _b.held[$ string(_key)] ?? false;
    return keyboard_check(_key);
}

/// Was the key pressed this frame?
function input_pressed(_key)
{
    var _b = instance_exists(obj_game) ? obj_game.bot : undefined;
    if (_b != undefined) return _b.pressed[$ string(_key)] ?? false;
    return keyboard_check_pressed(_key);
}
