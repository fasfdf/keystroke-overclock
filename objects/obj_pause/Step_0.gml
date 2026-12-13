t++;
if (t > 1 && (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_enter))) instance_destroy();
if (t > 1 && keyboard_check_pressed(ord("M"))) ui_return_to_main_menu();

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _mm_label = "M: MAIN MENU";
var _mm_w = ui_text_width(_mm_label);
var _mm_x = GUI_W / 2 - floor(_mm_w / 2);
var _mm_y = GUI_H / 2 + 54;
if (t > 1 && mouse_check_button_pressed(mb_left) && _mx >= _mm_x - 4 && _mx <= _mm_x + _mm_w + 4 && _my >= _mm_y - 2 && _my <= _mm_y + 10)
{
    ui_return_to_main_menu();
}
