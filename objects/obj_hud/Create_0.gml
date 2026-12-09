/// obj_hud: the board strip, Heat feedback, prompts, pickup cards and callouts, drawn in the GUI layer.
// The GUI is 640 x 360: half a game pixel per GUI pixel, so the strip stays small.
display_set_gui_size(GUI_W, GUI_H);
blink = 0;
card_queue = [];     // pickup results waiting to be shown (hud_card_push)
card_t = 0;          // frames the front card has been showing
card_left = false;   // the front card sits on the left edge (the player is under the right one)
