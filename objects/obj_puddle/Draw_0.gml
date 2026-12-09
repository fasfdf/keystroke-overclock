var _a = min(1, life / 30) * 0.55;
draw_set_alpha(_a);
var _ink = (team == "enemy");
var _water = (team == "all");      // a smashed water cooler: slows everyone
draw_set_colour(_water ? make_colour_rgb(70, 140, 220) : (_ink ? make_colour_rgb(32, 30, 64) : make_colour_rgb(255, 120, 190)));
draw_ellipse(x - radius, y - radius * 0.6, x + radius, y + radius * 0.6, false);
draw_set_alpha(_a * 0.8);
draw_set_colour(_water ? make_colour_rgb(170, 220, 255) : (_ink ? make_colour_rgb(90, 84, 180) : make_colour_rgb(255, 200, 225)));
draw_ellipse(x - radius * 0.5, y - radius * 0.35, x + radius * 0.3, y - radius * 0.05, false);
draw_set_alpha(1);
draw_set_colour(c_white);
