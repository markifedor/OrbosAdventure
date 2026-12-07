window_set_caption("Orbo's Vacation");

draw_set_font(TitleScreenFont);
draw_set_halign(fa_center);
draw_set_color(c_black);

flash_interval = game_get_speed(gamespeed_fps) div 2;
off_length = game_get_speed(gamespeed_fps) div 3;

isTextOn = true;

alarm[0] = flash_interval;

audio_play_sound(Ambience_Water, 12, true);
audio_play_sound(Ambience_Canyon, 12, true);