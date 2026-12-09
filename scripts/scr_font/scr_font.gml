// scr_font: glyph data cut from Kenney Input Prompts Pixel key labels (CC0).
// Frame i of spr_font_key is character i of ui_font_map(); ui_font_advance() is its width plus 1.

function ui_font_map()
{
    static map = "1234567890-+=_QWERTYUIOP[]{}\\ASDFGHJKL'\":;ZXCVBNM?/.,!()~%`*><";
    return map;
}

function ui_font_advance()
{
    static advance = [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 6, 6, 6, 6, 4, 6, 4, 4, 4, 4, 4, 4, 4, 4, 3, 3, 4, 4, 6, 4, 4, 4, 4, 4, 4, 4, 4, 4, 2, 4, 2, 2, 4, 4, 4, 4, 4, 4, 6, 4, 6, 2, 2, 2, 3, 3, 6, 4, 3, 4, 4, 4];
    return advance;
}
