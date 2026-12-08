function draw_circle_ring(_x, _y, _inner_r, _outer_r, _shade_circle=false, _precision = 32) {
    var _in = max(_inner_r, 0);
    var _out = max(_outer_r, 0);
    var _step = 360 / _precision;

    draw_primitive_begin(pr_trianglestrip);
    for (var i = 0; i <= _precision; i++) {
        var _ang = i * _step;
        var _cos = dcos(_ang);
        var _sin = -dsin(_ang);
        var color = draw_get_color();
        if (_shade_circle){
            draw_set_colour(color_shift_hsv(color, _sin*10, -_sin*5, -_sin*70));
        }
            
        draw_vertex(_x + _cos * _out, _y + _sin * _out);
        draw_vertex(_x + _cos * _in,  _y + _sin * _in);
        draw_set_color(color);
    }
    draw_primitive_end();
}

function draw_circle_gradient_alpha(_x, _y, _r, _col_center, _alpha_center, _col_outer, _alpha_outer, _shade_circle=false, _core_ratio = 0.45, _precision = 32) {
    var _step = 360 / _precision;
    var _core_r = _r * clamp(_core_ratio, 0, 0.99);

    // 1. Uniform dense core
    if (_core_r > 0) {
        draw_primitive_begin(pr_trianglefan);
        draw_vertex_color(_x, _y, _col_center, _alpha_center);
        for (var i = 0; i <= _precision; i++) {
            var _ang = i * _step;
            var _sin = -dsin(_ang);
            draw_vertex_color(_x + dcos(_ang) * _core_r, _y - dsin(_ang) * _core_r, _col_center, _alpha_center);
        }
        draw_primitive_end();
    }

    // 2. Outer gradient ring fading from _core_r to _r
    draw_primitive_begin(pr_trianglestrip);
    for (var i = 0; i <= _precision; i++) {
        var _ang = i * _step;
        var _cos = dcos(_ang);
        var _sin = -dsin(_ang);
        if (_shade_circle){
            draw_vertex_color(_x + _cos * _r, _y + _sin * _r, color_shift_hsv(_col_outer, _sin*10, -_sin*5, -_sin*60), _alpha_outer);
        } else{
            draw_vertex_color(_x + _cos * _r, _y + _sin * _r, _col_outer, _alpha_outer);
        }
        draw_vertex_color(_x + _cos * _core_r, _y + _sin * _core_r, _col_center, _alpha_center);
    }
    draw_primitive_end();
}