t++;
if (array_length(options) == 0) { instance_destroy(); exit; }
var _n = array_length(options);
if (keyboard_check_pressed(vk_left)) sel = (sel + _n - 1) mod _n;
if (keyboard_check_pressed(vk_right)) sel = (sel + 1) mod _n;
for (var i = 0; i < _n; i++) if (keyboard_check_pressed(ord(string(i + 1)))) sel = i;
if (t > 10 && (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space))) take(sel);
