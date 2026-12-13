global.sprite_fonts = {
	pixel: font_add_sprite_ext(spr_font_key, ui_font_map(), true, 1),
}

enum TEXT_TYPERS {
	NORMAL,
}

global.text_typer = TEXT_TYPERS.NORMAL;

global.text_data = {
	typer: {
		font: global.sprite_fonts.pixel,
		color: c_white,
		text_sound: snd_txt_normal,
		
		char_space: 8,
		line_space: 18,
		line_length: 33,
		line_width: 264,
		monospaced: true,
		
		use_asterisks: false,
		
		can_skip: true,
		delay: 1,
	},

	portrait: {
		char: -1,
		emotion: -1,
		
		x_off: 0,
		y_off: 0,
	}
}

function scr_set_text_typer() {	
	switch (global.text_typer) {
		case TEXT_TYPERS.NORMAL:
			global.text_data.typer.text_sound = snd_txt_normal;
			global.text_data.typer.char = -1;
			global.text_data.typer.emotion = -1;
			global.text_data.portrait.x_off = 0;
			global.text_data.portrait.y_off = 0;
		break;
		
		// add more typers here, just change variables as needed
	}
}

function typewriter(_text) constructor {
	static set_vars = function() {
		scr_set_text_typer();
		
		font = global.text_data.typer.font;
		color = global.text_data.typer.color;
		text_sound = global.text_data.typer.text_sound;
	
		char_space = global.text_data.typer.char_space;
		line_space = global.text_data.typer.line_space;
		line_length = global.text_data.typer.line_length;
		line_width = global.text_data.typer.line_width;
		monospaced = global.text_data.typer.monospaced;
	
		use_asterisks = global.text_data.typer.use_asterisks;
	
		can_skip = global.text_data.typer.can_skip;
	
		portrait_char = global.text_data.portrait.char;
		portrait_emotion = global.text_data.portrait.emotion;
		portrait_x_off = global.text_data.portrait.x_off;
		portrait_y_off = global.text_data.portrait.y_off;
	
		text_delay = global.text_data.typer.delay;
	}
	
	set_vars();
	
	text = _text;
	text_length = string_length(text);
	text_progress = 0;
	text_timer = text_delay;
	
	skip_buffer = 1;
	
	static apply_tag = function(_full_tag, _ref = self) {
		var _tag = string_split(_full_tag, ",");
		var _len = array_length(_tag);
		if (_len == 0) {
			show_debug_message("[TEXT TAG ERROR] Empty tag.");
			return;
		}
		
		var _tag_name = _tag[0];
		switch (_tag_name) {
			case "p":
			case "pause":
				if (_len > 1) {
					var _val = real(_tag[1]);
					if (is_real(_val)) {
						_ref.text_timer = _val;
					}
					else {
						show_debug_message("[TEXT TAG ERROR] Invalid pause value '" + string(_tag[1]) + "'.");
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for pause tag.");
				}
			break;
			
			case "portrait":
				if (_len > 2) {
					_ref.portrait_char = _tag[1];
					_ref.portrait_emotion = _tag[2];
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Insufficient arguments for portrait tag.");
				}
			break;
			
			case "typer":
				if (_ref == self) break;
				if (_len > 1) {
					switch (_tag[1]) {
						case "normal": global.text_typer = TEXT_TYPERS.NORMAL; break;
						default: show_debug_message("[TEXT TAG ERROR] Unknown typer '" + string(_tag[1]) + "'."); break;
					}
					set_vars();
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for typer tag.");
				}
			break;
			
			case "c":
			case "color":
				if (_ref == self) break;
				if (_len > 1) {
					switch(_tag[1]) {
						case "blue": _ref.color = c_blue; break;
						case "aqua": _ref.color = c_aqua; break;
						case "yellow": _ref.color = c_yellow; break;
						case "red": _ref.color = c_red; break;
						case "fuchsia": _ref.color = c_fuchsia; break;
						case "white": _ref.color = c_white; break;
						case "black": _ref.color = c_black; break;
						default: 
							show_debug_message("[TEXT TAG ERROR] Unknown color '" + string(_tag[1]) + "'.");
						break;
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for color tag.");
				}
			break;
			
			case "font":
				if (_ref == self) break;
				if (_len > 1) {
					switch (_tag[1]) {
						case "normal": case "pixel": _ref.font = global.sprite_fonts.pixel; break;
						default: 
							show_debug_message("[TEXT TAG ERROR] Unknown font '" + string(_tag[1]) + "'.");
						break;
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for font tag.");
				}
			break;
			
			case "monospaced":
				if (_ref == self) break;
				if (_len > 1) {
					_ref.monospaced = (_tag[1] == "true");
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for monospaced tag.");
				}
			break;
			
			case "charspace":
			case "char_space":
				if (_ref == self) break;
				if (_len > 1) {
					var _cs = real(_tag[1]);
					if (is_real(_cs)) {
						_ref.char_space = _cs;
					} else {
						show_debug_message("[TEXT TAG ERROR] Invalid charspace value '" + string(_tag[1]) + "'.");
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for charspace tag.");
				}
			break;
			
			case "linespace":
			case "line_space":
				if (_ref == self) break;
				if (_len > 1) {
					var _ls = real(_tag[1]);
					if (is_real(_ls)) {
						_ref.line_space = _ls;
					}
					else {
						show_debug_message("[TEXT TAG ERROR] Invalid linespace value '" + string(_tag[1]) + "'.");
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for linespace tag.");
				}
			break;
			
			case "delay":
				if (_len > 1) {
					var _dl = real(_tag[1]);
					if (is_real(_dl)) {
						_ref.text_delay = _dl;
					}
					else {
						show_debug_message("[TEXT TAG ERROR] Invalid delay value '" + string(_tag[1]) + "'.");
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for delay tag.");
				}
			break;
			
			case "sound":
			case "text_sound":
				if (_len > 1) {
					var _snd = asset_get_index(_tag[1]);
					if (_snd != -1) {
						_ref.text_sound = _snd;
					}
					else {
						show_debug_message("[TEXT TAG ERROR] Invalid sound asset '" + string(_tag[1]) + "'.");
					}
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for sound tag.");
				}
			break;
			
			case "asterisks":
				if (_ref == self) break;
				if (_len > 1) {
					_ref.use_asterisks = (_tag[1] == "true");
				}
				else {
					show_debug_message("[TEXT TAG ERROR] Missing argument for asterisks tag.");
				}
			break;
			
			default:
				show_debug_message("[TEXT TAG ERROR] Unknown tag '" + string(_tag_name) + "'.");
			break;
		}
	}

	static parse_tags = function(_progress) {
		var _check = _progress + 2;
		while (_check <= text_length && string_char_at(text, _check) != "}") {
			_check++;
		}
		
		var _full_tag = string_copy(text, _progress + 2, _check - (_progress + 2));
		apply_tag(_full_tag);
		
		_progress = _check;
		return _progress;
	}
	
	static setup_text = function() {
		var _text = text;
		
		var _has_portrait = (portrait_char != -1 && portrait_emotion != -1);
		if (!_has_portrait) {
			var _portrait_check = 1;
			var _text_length = string_length(_text);
			while (_portrait_check <= _text_length) {
				if (string_char_at(_text, _portrait_check) == "{") {
					var _end = _portrait_check + 1;
					while (_end <= _text_length && string_char_at(_text, _end) != "}") {
						_end++;
					}
					var _tag = string_copy(_text, _portrait_check + 1, _end - (_portrait_check + 1));
					var _tags = string_split(_tag, ",");
					if (array_length(_tags) > 0 && (_tags[0] == "portrait")) {
						_has_portrait = true;
						break;
					}
					_portrait_check = _end;
				}
				_portrait_check++;
			}
		}
		
		var _line_width = _has_portrait ? (26 * 8) : line_width;
		
		var _index = 1;
		var _length = string_length(_text);
		while (_index <= _length) {
			if (string_char_at(_text, _index) == "{") {
				var _end = _index + 1;
				while (_end <= _length && string_char_at(_text, _end) != "}") {
					_end++;
				}
				_index = _end + 1;
			}
			else {
				break;
			}
		}
		
		var _cur_asterisks = use_asterisks;
		var _asterisk_check = 1;
		var _text_length = string_length(_text);
			while (_asterisk_check <= _text_length) {
				if (string_char_at(_text, _asterisk_check) == "{") {
					var _end = _asterisk_check + 1;
					while (_end <= _text_length && string_char_at(_text, _end) != "}") {
						_end++;
					}
					var _tag = string_copy(_text, _asterisk_check + 1, _end - (_asterisk_check + 1));
					var _tags = string_split(_tag, ",");
					if (array_length(_tags) > 0 && (_tags[0] == "asterisks")) {
						_cur_asterisks = _tags[1] == "true" ? true : false;
						break;
					}
					_asterisk_check = _end;
				}
				_asterisk_check++;
			}
		
		if (_cur_asterisks && _index <= _length) {
			if (string_copy(_text, _index, 2) != "* ") {
				_text = string_insert("* ", _text, _index);
				_length = string_length(_text);
			}
		}
		
		var _cur_font = font;
		var _cur_monospaced = monospaced;
		var _cur_char_space = char_space;
		var _current_line_width = 0;
		var _last_space_pos = -1;
		
		var _setup_ref = {
			font: font,
			color: color,
			text_sound: text_sound,
			char_space: char_space,
			line_space: line_space,
			line_length: line_length,
			line_width: line_width,
			monospaced: monospaced,
			use_asterisks: use_asterisks,
			can_skip: can_skip,
			portrait_char: portrait_char,
			portrait_emotion: portrait_emotion,
			portrait_x_off: portrait_x_off,
			portrait_y_off: portrait_y_off,
			text_delay: text_delay
		};
		
		var i = 1;
		while (i <= string_length(_text)) {
			var _char = string_char_at(_text, i);
			
			if (_char == "{") {
				var _check = i + 1;
				var _full_tag = "";
				while (_check <= string_length(_text) && string_char_at(_text, _check) != "}") {
					_full_tag += string_char_at(_text, _check);
					_check++;
				}
				
				apply_tag(_full_tag, _setup_ref);
				_cur_font = _setup_ref.font;
				_cur_monospaced = _setup_ref.monospaced;
				_cur_char_space = _setup_ref.char_space;
				
				i = _check + 1;
			}
			else if (_char == "\\") {
				if (string_copy(_text, i, 2) == "\\n") {
					_current_line_width = 0;
					_last_space_pos = -1;
					
					var _insert_string = _cur_asterisks ? "\n  " : "\n";
					_text = string_delete(_text, i, 2);
					_text = string_insert(_insert_string, _text, i);
					
					i += string_length(_insert_string);
				}
				else {
					i++;
				}
			}
			else if (_char == "\n") {
				if (i > 1 && string_char_at(_text, i - 1) == "\\") {
					_text = string_delete(_text, i - 1, 1);
					i--; 
					
					_current_line_width = 0;
					_last_space_pos = -1;
					i++;
				}
				else {
					_current_line_width = 0;
					_last_space_pos = -1;
					
					if (_cur_asterisks) {
						if (string_copy(_text, i + 1, 2) != "* ") {
							_text = string_insert("* ", _text, i + 1);
							i += 2;
						}
					}
					i++;
				}
			}
			else {
				var _char_w = 0;
				if (_cur_monospaced) {
					_char_w = _cur_char_space;
				}
				else {
					var _font_info = font_get_info(_cur_font);
					if (_font_info != undefined && _font_info.glyphs[$ _char] != undefined) {
						_char_w = _font_info.glyphs[$ _char].shift;
						if (_cur_font == fnt_sans && _char == " ") {
							_char_w += 2;
						}
					}
					else {
						_char_w = _cur_char_space;
					}
				}
				
				if (_char == " ") {
					_last_space_pos = i;
				}
				
				if (_current_line_width + _char_w > _line_width) {
					if (_last_space_pos != -1) {
						_text = string_delete(_text, _last_space_pos, 1);
						var _insert_string = _cur_asterisks ? "\n  " : "\n";
						_text = string_insert(_insert_string, _text, _last_space_pos);
						
						i = _last_space_pos + string_length(_insert_string);
						_current_line_width = 0;
						_last_space_pos = -1;
						continue;
					}
					else {
						var _insert_string = _cur_asterisks ? "\n  " : "\n";
						_text = string_insert(_insert_string, _text, i);
						i += string_length(_insert_string);
						_current_line_width = 0;
						_last_space_pos = -1;
						continue;
					}
				}
				
				_current_line_width += _char_w;
				
				i++;
			}
		}
		
		text = _text;
	}
	
	setup_text();
	
	static step = function() {
		text_length = string_length(text);
		
		if (can_skip && skip_buffer <= 0 && (keyboard_check(ord("X")))) {
			while (text_progress < text_length) {
				if (string_char_at(text, text_progress + 1) == "{") {
					text_progress = parse_tags(text_progress);
				}
				else {
					text_progress++;
				}
			}
			exit;
		}
		
		skip_buffer--;
		
		if (text_progress < text_length) {
			while (string_char_at(text, text_progress + 1) == "{" && text_progress < text_length) {
				text_progress = parse_tags(text_progress);
			}
			
			if (text_progress < text_length) {
				text_timer--;
				
				if (text_timer <= 0) {
					text_progress++;
					
					if (text_progress <= text_length && (string_char_at(text, text_progress) == " " || string_char_at(text, text_progress) == "\n")) {
						var _check = text_progress + 1;
						while (_check <= text_length) {
							var _c = string_char_at(text, _check);
							if (_c == " " || ord(_c) == 160 || _c == "\n") {
								_check++;
							}
							else {
								break;
							}
						}
						if (_check > text_progress + 1) {
							text_progress = _check - 1;
						}
					}
					
					text_timer = text_delay;
				
					var _cur_char = string_char_at(text, text_progress);
					
					var _silent_chars = ["!", "?", ".", ",", ":", ";", " ", ""];
					var _is_silent = false;

					for (var i = 0; i < array_length(_silent_chars); i++) {
						if (_cur_char == _silent_chars[i]) {
							_is_silent = true;
							break;
						}
					}
				
					if (!_is_silent) {
						audio_stop_sound(text_sound);
						audio_play_sound(text_sound, 1, false);
					}
				}
			}
		}
	}
	
	static draw = function(_x, _y) {
		var _portrait_sprite = asset_get_index("spr_Portrait_" + string(portrait_char) + "_" + string(portrait_emotion));
		
		var _show_portrait = (portrait_char != -1 && portrait_emotion != -1) && sprite_exists(_portrait_sprite);
		
		var _portrait = _show_portrait ? _portrait_sprite : -1;
		
		if (_show_portrait) {
			var _x_off = portrait_x_off;
			var _y_off = portrait_y_off;
			
			draw_sprite_ext(_portrait, 0, _x + 28 + _x_off, _y + 28 + _y_off, 1, 1, 0, c_white, 1);
		}
		
		var _draw_ref = {
			font: font,
			color: color,
			text_sound: text_sound,
			char_space: char_space,
			line_space: line_space,
			line_length: line_length,
			line_width: line_width,
			monospaced: monospaced,
			use_asterisks: use_asterisks,
			can_skip: can_skip,
			portrait_char: portrait_char,
			portrait_emotion: portrait_emotion,
			portrait_x_off: portrait_x_off,
			portrait_y_off: portrait_y_off,
			text_delay: text_delay
		};
		
		draw_set_font(_draw_ref.font);
		draw_set_color(_draw_ref.color);
		
		var _final_string = string_copy(text, 0, text_progress);
		
		var _cur_x = _x + (_show_portrait * 58);
		var _cur_y = _y;
		
		var _str_len = string_length(_final_string);
		var i = 1;
		
		while (i <= _str_len) {
			var _char = string_char_at(_final_string, i);
			
			if (_char == "{") {
				var _check = i + 1;
				var _full_tag = "";
				while (_check <= _str_len && string_char_at(_final_string, _check) != "}") {
					_full_tag += string_char_at(_final_string, _check);
					_check++;
				}
				
				apply_tag(_full_tag, _draw_ref);
				draw_set_font(_draw_ref.font);
				draw_set_color(_draw_ref.color);
				
				i = _check + 1;
			}
			else {
				draw_text(_cur_x, _cur_y, _char);
				
				if (_draw_ref.monospaced) {
					_cur_x += _draw_ref.char_space;
				}
				else {
					if (font_get_info(draw_get_font()).glyphs[$ _char] != undefined) {
						_cur_x += font_get_info(draw_get_font()).glyphs[$ _char].shift;
					}
				}
				
				if (_char == "\n") {
					_cur_y += _draw_ref.line_space;
					_cur_x = _x + (_show_portrait * 58);
				}
				
				i++;
			}
		}
	}
}