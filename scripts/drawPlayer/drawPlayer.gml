function draw_circle_ring(_x, _y, _inner_r, _outer_r, _precision = 32) {
    var _in = max(_inner_r, 0);
    var _out = max(_outer_r, 0);
    var _step = 360 / _precision;

    draw_primitive_begin(pr_trianglestrip);
    for (var i = 0; i <= _precision; i++) {
        var _ang = i * _step;
        var _cos = dcos(_ang);
        var _sin = -dsin(_ang);
        draw_vertex(_x + _cos * _out, _y + _sin * _out);
        draw_vertex(_x + _cos * _in,  _y + _sin * _in);
    }
    draw_primitive_end();
}

function draw_circle_gradient_alpha(_x, _y, _r, _col_center, _alpha_center, _col_outer, _alpha_outer, _core_ratio = 0.45, _precision = 32) {
    var _step = 360 / _precision;
    var _core_r = _r * clamp(_core_ratio, 0, 0.99);

    // 1. Uniform dense core
    if (_core_r > 0) {
        draw_primitive_begin(pr_trianglefan);
        draw_vertex_color(_x, _y, _col_center, _alpha_center);
        for (var i = 0; i <= _precision; i++) {
            var _ang = i * _step;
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
        draw_vertex_color(_x + _cos * _r, _y + _sin * _r, _col_outer, _alpha_outer);
        draw_vertex_color(_x + _cos * _core_r, _y + _sin * _core_r, _col_center, _alpha_center);
    }
    draw_primitive_end();
}