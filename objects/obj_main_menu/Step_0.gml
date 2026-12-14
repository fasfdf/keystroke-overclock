t++;

var _g = instance_find(obj_game, 0);
if (_g != noone && !_g.heard_input && (keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_any)))
{
    _g.heard_input = true;
}

if (starting_game)
{
    exit;
}

var _list = menus[$ current_page];
var _n = array_length(_list);

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _mouse_moved = (point_distance(_mx, _my, last_mx, last_my) > 0.5);
var _mouse_click = mouse_check_button_pressed(mb_left);
var _mouse_held  = mouse_check_button(mb_left);
last_mx = _mx;
last_my = _my;

if (!_mouse_held)
{
    dragging_slider = false;
}

var _hovered_idx = -1;
for (var i = 0; i < _n; i++)
{
    var _item_i = _list[i];
    var _off = (i < array_length(btn_off_x)) ? round(btn_off_x[i]) : 0;
    var _is_sel_i = (i == sel && _item_i.enabled && _item_i.type != "slider");
    var _w_i = cfg.btn_w + (_is_sel_i ? 16 : 0) + _off;
    if (_item_i.type == "slider")
    {
        _off = 0;
        var _lay_i = get_slider_layout(_item_i, 0, false);
        _w_i = _lay_i.w;
    }

    var _bx1 = 0;
    var _by1 = cfg.btn_y + i * (cfg.btn_h + cfg.btn_gap);
    var _bx2 = max(0, -cfg.btn_slant + _w_i + cfg.btn_slant + 16 + max(0, _off) + cfg.btn_hover_slide);
    var _by2 = _by1 + cfg.btn_h;

    if (_mx >= _bx1 && _mx <= _bx2 && _my >= _by1 && _my <= _by2)
    {
        _hovered_idx = i;
        if (_item_i.type != "slider" && (_mouse_moved || _mouse_click) && sel != i && !dragging_slider)
        {
            sel = i;
            if (_g != noone && _g.heard_input && asset_get_type("snd_click") == asset_sound)
            {
                sfx_play(snd_click, 0.5, 1.1);
            }
        }
        break;
    }
}

hovered_idx = _hovered_idx;

if (_hovered_idx == -1 && _mouse_moved && !dragging_slider)
{
    sel = -1;
}

var _nav = (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")))
         - (keyboard_check_pressed(vk_up)   || keyboard_check_pressed(ord("W")));

if (_nav != 0 && _n > 0)
{
    dragging_slider = false;
    var _base_sel = (sel >= 0 && sel < _n) ? sel : ((_nav > 0) ? _n - 1 : 0);
    var _try_sel = _base_sel;
    for (var _step = 0; _step < _n; _step++)
    {
        _try_sel = (_try_sel + _nav + _n) mod _n;
        if (_list[_try_sel].enabled)
        {
            sel = _try_sel;
            break;
        }
    }
}

if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace))
{
    if (array_length(menu_stack) > 0) go_back();
}

var _cur = (sel >= 0 && sel < _n) ? _list[sel] : undefined;
if (_cur != undefined && _cur.enabled)
{
    if (_cur.type == "slider")
    {
        var _dir = (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")))
                 - (keyboard_check_pressed(vk_left)  || keyboard_check_pressed(ord("A")));
        if (_dir != 0) _cur.set_val(_cur.get_val() + _dir * _cur.step, 0.1);


    }
    else
    {
        var _activate = keyboard_check_pressed(vk_enter)
                     || keyboard_check_pressed(vk_space)
                     || (_mouse_click && _hovered_idx == sel);

        if (_activate && _cur.fn != undefined) _cur.fn();
    }
}

if (_mouse_click && _hovered_idx >= 0 && _list[_hovered_idx].type == "slider")
{
    var _hover_lay = get_slider_layout(_list[_hovered_idx], 0, false);
    var _hover_y = cfg.btn_y + _hovered_idx * (cfg.btn_h + cfg.btn_gap);
    if (_mx >= _hover_lay.bar_x - 8 && _mx <= _hover_lay.bar_x + _hover_lay.bar_w + 8 && _my >= _hover_y && _my <= _hover_y + cfg.btn_h)
    {
        dragging_slider = true;
    }
}

if (dragging_slider && _mouse_held && current_page == "options")
{
    var _slider_item = menus[$ current_page][0];
    var _slider_lay = get_slider_layout(_slider_item, 0, false);
    _slider_item.set_val(clamp((_mx - (_slider_lay.bar_x + 4)) / (_slider_lay.bar_w - 8), 0, 1), 0.01);
}

_list = menus[$ current_page];
_n = min(array_length(_list), array_length(btn_off_x));

for (var i = 0; i < _n; i++)
{
    var _is_sel = (i == sel && _list[i].enabled && _list[i].type != "slider");
    var _target_x = _is_sel ? cfg.btn_hover_slide : 0;

    btn_off_x[i] = lerp(btn_off_x[i], _target_x, 0.36);
    btn_vel_x[i] = 0;
    btn_hover[i] = lerp(btn_hover[i], _is_sel ? 1 : 0, 0.42);
}

for (var i = 0; i < array_length(particles); i++)
{
    var _m = particles[i];
    _m.y -= _m.spd;
    _m.x += sin((t + _m.ph) * 0.03) * 0.3;
    if (_m.y < -8)
    {
        _m.y = menu_h + 8;
        _m.x = random(menu_w);
    }
}