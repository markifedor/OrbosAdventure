/// @desc Gentle multiply tint that preserves tile contrast, plus an optional additive sky wash
function get_outdoor_daylight_colors(_level) {
    var _outdoor_idx = -1;
    if (_level >= 2 and _level <= 5) {
        _outdoor_idx = _level - 2;
    } else if (_level >= 20 and _level <= 23) {
        _outdoor_idx = 4 + (_level - 20);
    } else {
        return { mult: c_white, add: c_black, add_alpha: 0 };
    }

    var _t = _outdoor_idx / 7.0;

    // 1. Subtle multiply stops (stay high so shadows/dark tiles never turn muddy)
    static _mult_stops = [
        make_color_rgb(232, 240, 255), // Lvl 2:  Crisp cool morning
        make_color_rgb(255, 254, 248), // Lvl 4:  Clean daylight
        make_color_rgb(255, 236, 210), // Lvl 20: Golden hour
        make_color_rgb(255, 205, 185)  // Lvl 23: Sunset
    ];

    // 2. Additive atmospheric wash (adds warmth/coolness to highlights without crushing darks)
    static _add_stops = [
        make_color_rgb(15, 30, 65),    // Lvl 2:  Cool morning haze
        make_color_rgb(10, 10, 5),     // Lvl 4:  Bright sun
        make_color_rgb(55, 30, 5),     // Lvl 20: Golden sunbeams
        make_color_rgb(90, 30, 20)     // Lvl 23: Sunset glow
    ];

    var _segments = array_length(_mult_stops) - 1;
    var _scaled   = _t * _segments;
    var _idx      = min(floor(_scaled), _segments - 1);
    var _local_t  = _scaled - _idx;

    return {
        mult:      merge_color(_mult_stops[_idx], _mult_stops[_idx + 1], _local_t),
        add:       merge_color(_add_stops[_idx],  _add_stops[_idx + 1],  _local_t),
        add_alpha: lerp(0.08, 0.16, _t) // Stronger glow at sunset
    };
}