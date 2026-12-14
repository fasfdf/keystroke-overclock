display_set_gui_size(1280, 720);
menu_w = 1280;
menu_h = 720;

cfg = {
    title_text : "KEYSTROKE",
    title_x : 72,
    title_y : 56,
    title_scale : 16,
    title_spacing : 0,
    title_slant : 14,
    title_col_top : make_colour_rgb(245, 248, 255),
    title_col_bot : make_colour_rgb(155, 175, 205),
    title_outline : make_colour_rgb(14, 18, 28),
    title_shadow : make_colour_rgb(10, 13, 22),
    subtitle_text : "OVERCLOCK",
    subtitle_col : make_colour_rgb(140, 235, 255),
    subtitle_scale : 6,

    char_fx : {},

    btn_x : -32,
    btn_y : 248,
    btn_w : 460,
    btn_h : 46,
    btn_gap : 14,
    btn_slant : 28,
    btn_hover_slide : 36,
    btn_text_scale : 4,
    spring_k : 0.22,
    spring_damp : 0.72,

    col_bg_idle : make_colour_rgb(22, 27, 40),
    col_bg_hover : make_colour_rgb(255, 222, 130),
    col_bg_disabled : make_colour_rgb(18, 21, 32),
    col_edge_idle : make_colour_rgb(72, 86, 115),
    col_edge_hover : make_colour_rgb(140, 235, 255),
    col_txt_idle : make_colour_rgb(215, 222, 235),
    col_txt_hover : make_colour_rgb(18, 22, 34),
    col_txt_disabled : make_colour_rgb(86, 94, 114),

    bg_mode : "GRID",
    bg_sprite : noone,
    bg_col_base : make_colour_rgb(15, 19, 30),
    bg_col_grid : make_colour_rgb(32, 40, 58),
    bg_col_accent : make_colour_rgb(140, 235, 255),
};

get_continue_sub = function(_has_save, _floor)
{
    if (!_has_save) return "NO SAVED SESSION";
    if (_floor >= BOSS_FLOOR) return "RESUME TOP FLOOR";
    return "RESUME FLOOR " + string(_floor);
};

refresh_save_state = function()
{
    ini_open(SAVE_FILE);
    tutorial_done = (ini_read_real("tutorial", "floor_done", 0) == 1);
    master_vol = clamp(ini_read_real("settings", "master_vol", 1.0), 0, 1);
    ini_close();

    var _g = instance_find(obj_game, 0);
    has_save = (_g != noone) ? _g.has_saved_run() : false;
    var _saved_fl = (_g != noone) ? _g.saved_run_floor() : 0;

    if (variable_instance_exists(id, "menus") && is_struct(menus) && variable_struct_exists(menus, "main"))
    {
        var _main = menus.main;
        for (var i = 0; i < array_length(_main); i++)
        {
            if (_main[i].label == "NEW GAME")
            {
                _main[i].sub = tutorial_done ? "START NEW RUN (FLOOR 1)" : "START GAME";
            }
            else if (_main[i].label == "CONTINUE")
            {
                _main[i].enabled = has_save;
                _main[i].sub = get_continue_sub(has_save, _saved_fl);
            }
        }
    }
};

ini_open(SAVE_FILE);
has_save = false;
tutorial_done = (ini_read_real("tutorial", "floor_done", 0) == 1);
master_vol = clamp(ini_read_real("settings", "master_vol", 1.0), 0, 1);
ini_close();

audio_group_set_gain(audiogroup_default, master_vol, 0);
audio_master_gain(master_vol);

menu_stack = [];
current_page = "main";
sel = -1;
dragging_slider = false;
hovered_idx = -1;
t = 0;
transition_alpha = 0;
starting_game = false;
target_room = noone;
target_mode = "";

get_slider_layout = function(_item, _off, _is_hi)
{
    var _bx_left = -cfg.btn_slant;
    var _tsc = cfg.btn_text_scale;
    var _tx = 72 + _off;
    var _label_w = string_width(_item.label) * _tsc;
    var _bar_w = 220;
    var _bar_x = _tx + _label_w + 24;
    var _min_w = (_bar_x + _bar_w + 24) - _bx_left;
    var _w = max(cfg.btn_w + (_is_hi ? 16 : 0) + _off, _min_w);

    return {
        bx_left : _bx_left,
        w       : _w,
        bar_x   : _bar_x,
        bar_w   : _bar_w
    };
};

start_game = function(_mode) {
    if (starting_game) return;
    refresh_save_state();
    if (_mode == "continue" && !has_save) return;

    starting_game = true;
    target_mode = _mode;

    if (_mode == "tutorial") target_room = rm_tutorial;
    else if (_mode == "continue") target_room = rm_floor;
    else target_room = tutorial_done ? rm_floor : rm_tutorial;

    ui_start_transition(target_room, function() {
        display_set_gui_size(GUI_W, GUI_H);
        var _g = instance_find(obj_game, 0);
        if (_g != noone)
        {
            with (_g)
            {
                world_hold = false;
                world_freeze = 0;
                if (other.target_mode == "continue")
                {
                    if (!load_run_progress())
                    {
                        new_run(1);
                        give_essential_keys();
                    }
                }
                else if (other.target_mode == "tutorial")
                {
                    tut_from_menu = true;
                    tut = undefined;
                    new_run(0);
                }
                else
                {
                    tut_from_menu = false;
                    tut = undefined;
                    clear_saved_run();
                    if (other.target_room == rm_tutorial)
                    {
                        new_run(0);
                    }
                    else
                    {
                        new_run(1);
                        give_essential_keys();
                    }
                }
            }
        }
    });
}

menus = {
    main : [
        {
            label   : "NEW GAME",
            sub     : tutorial_done ? "START NEW RUN (FLOOR 1)" : "START GAME",
            type    : "action",
            enabled : true,
            fn      : function() { obj_main_menu.start_game("new"); }
        },
        {
            label   : "CONTINUE",
            sub     : "NO SAVED SESSION",
            type    : "action",
            enabled : false,
            fn      : function() { obj_main_menu.start_game("continue"); }
        },
        {
            label   : "HOW TO PLAY",
            sub     : "PLAY TUTORIAL FLOOR",
            type    : "action",
            enabled : true,
            fn      : function() { obj_main_menu.start_game("tutorial"); }
        },
        {
            label   : "OPTIONS",
            sub     : "CONFIG MENU",
            type    : "action",
            enabled : true,
            fn      : function() { obj_main_menu.open_page("options"); }
        },
        {
            label   : "QUIT",
            sub     : "TERMINATE PROCESS",
            type    : "action",
            enabled : (os_browser == browser_not_a_browser),
            fn      : function() { game_end(); }
        }
    ],

    options : [
        {
            label     : "MASTER VOLUME",
            type      : "slider",
            enabled   : true,
            step      : 0.1,
            get_val   : function() { return obj_main_menu.master_vol; },
            set_val   : function(_v, _step)
            {
                obj_main_menu.master_vol = clamp(round(_v / _step) * _step, 0, 1);
                audio_group_set_gain(audiogroup_default, obj_main_menu.master_vol, 0);
                audio_master_gain(obj_main_menu.master_vol);
                ini_open(SAVE_FILE);
                ini_write_real("settings", "master_vol", obj_main_menu.master_vol);
                ini_close();
            }
        },
        {
            label   : "BACK",
            sub     : "RETURN TO TITLE",
            type    : "back",
            enabled : true,
            fn      : function() { obj_main_menu.go_back(); }
        }
    ]
};

init_page_springs = function()
{
    var _list = menus[$ current_page];
    var _n = array_length(_list);
    btn_off_x = array_create(_n, 0);
    btn_vel_x = array_create(_n, 0);
    btn_hover = array_create(_n, 0);
    sel = -1;
    dragging_slider = false;
    for (var i = 0; i < _n; i++)
    {
        btn_off_x[i] = 0;
        btn_vel_x[i] = 0;
        btn_hover[i] = 0;
    }
};

open_page = function(_page)
{
    array_push(menu_stack, current_page);
    current_page = _page;
    init_page_springs();
};

go_back = function()
{
    if (array_length(menu_stack) > 0)
    {
        current_page = array_pop(menu_stack);
        init_page_springs();
    }
};

particles = [];
for (var i = 0; i < 40; i++)
{
    array_push(particles, {
        x   : random(menu_w),
        y   : random(menu_h),
        spd : random_range(0.3, 1.1),
        sz  : choose(2, 2, 4),
        a   : random_range(0.15, 0.55),
        ph  : random(360)
    });
}

last_mx = device_mouse_x_to_gui(0);
last_my = device_mouse_y_to_gui(0);
init_page_springs();
refresh_save_state();