/// @desc Plays a sound panned by room X and depth-scaled by room Y
function play_room_sfx(_sound, _x = undefined, _y = undefined, _gain = 1.0, _pitch = 1.0, _priority = 10, _is_player_sound=true) {
    static _last_played = ds_map_create();
    var _now = current_time;
    if (ds_map_exists(_last_played, _sound) and (_now - _last_played[? _sound]) < 45) {
        return -1;
    }
    _last_played[? _sound] = _now;

    var _pan = 0;
    var _z   = 1;
    var _final_gain = _gain;

    // Multi-slime volume balance
    var _active_count = instance_number(Obj_Player);
    if (_is_player_sound and !is_undefined(_x) and _active_count > 1) {
        _final_gain *= 0.6;
    }

    // Horizontal stereo pan from room X
    if (!is_undefined(_x)) {
        var _norm_x = clamp(_x / room_width, 0, 1);
        _pan = lerp(-0.75, 0.75, _norm_x);
    }

    // Front-to-back depth from room Y (0 = top/far, room_height = bottom/close)
    if (!is_undefined(_y)) {
        var _norm_y = clamp(_y / room_height, 0, 1);
        
        // Further back (top of screen) -> larger Z and slightly softer volume
        _z = lerp(2.0, 0.5, _norm_y);
        _final_gain *= lerp(0.82, 1.0, _norm_y);
    }

    return audio_play_sound_at(_sound, _pan, 0, _z, 100, 300, 1, false, _priority, _final_gain, 0, _pitch);
}