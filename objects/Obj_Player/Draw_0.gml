if (!in_use) { return; }

var _target_fps = game_get_speed(gamespeed_fps);

if (steps < 2) {
    face_sprite = spr_face_smol;
}
else if (is_dying or is_wall_bumping) {
    face_sprite = spr_face_pain;
}
else if (is_slipping or steps > 16) {
    face_sprite = spr_face_joyous;   
}
else if (is_fiery) {
    face_sprite = spr_face_devilish;
}
else {
    face_sprite = spr_face_neutral;
}

squish_counter++;
if (!is_moving and steps > 1) {
    if (squish_counter mod 5 == 0) {
        var squish_amount = squishiness * cos(squish_counter * (2 * pi) / _target_fps);
        
        _xScale = 1 + squishiness + squish_amount;
        _yScale = 1 - squishiness - squish_amount;
    }
    _y_offset = 0;
}
_draw_y = y + _y_offset;

var outlineSize;
if (radius <= 6) { outlineSize = 1; }
else if (radius <= 12) { outlineSize = 2; }
else if (radius <= 15) { outlineSize = 3; }
else { outlineSize = 4; }

var _max_scale = 1 + (squishiness * 2);
var _max_radius = ceil((radius + outlineSize) * _max_scale);

// Measure the face sprite dimensions
var _face_w = sprite_get_width(face_sprite);
var _face_h = sprite_get_height(face_sprite);

// Ensure surface size provides ample margin so rotated face bounds never clip
var _calculated_size = max(_max_radius * 2, _face_w, _face_h) + 24;
var _raw_size = max(32, _calculated_size);

// Force surf_size to be an even integer
var _surf_size = (_raw_size mod 2 == 0) ? _raw_size : _raw_size + 1;
var _center_x = _surf_size div 2;

if (!surface_exists(slime_surf) || surface_get_width(slime_surf) < _surf_size) {
    if (surface_exists(slime_surf)) {
        surface_free(slime_surf);
    }
    slime_surf = surface_create(_surf_size, _surf_size);
}

// 1. Target Surface Rendering (Body + Outline + Face ONLY)
surface_set_target(slime_surf);
draw_clear_alpha(c_black, 0);
gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);

var orboColors = getOrboColors(id);
var draw_outline_color = orboColors[0];
var draw_main_color    = orboColors[1];
var draw_outer_color   = orboColors[2];

// Anchored bottom floor line
var _bottom_y = _surf_size - outlineSize - 4;
var _circle_y = _bottom_y - radius;

var _prec = (radius > 16) ? radius : 16;
if (_prec > 300) { _prec = 300; }

// Draw Body
draw_circle_gradient_alpha(_center_x, _circle_y, radius, draw_main_color, 0.95, draw_outer_color, 0.8, true, 0.3, _prec);
var highlight_color = color_shift_hsv(draw_main_color, -10, -100, 100);
draw_circle_gradient_alpha(_center_x, _circle_y-radius*4/5, radius/4, highlight_color, 0.6, highlight_color, 0, false, .2, _prec);

gpu_set_blendmode(bm_normal);

// Draw outline ring
draw_set_alpha(0.8);
draw_set_colour(draw_outline_color);
draw_circle_ring(_center_x, _circle_y, radius-(outlineSize div 2), radius + outlineSize, _prec);

draw_set_alpha(1);
draw_set_circle_precision(16);

if (array_equals(dir, [ 1, 0])) { face_rot = 90;  }
if (array_equals(dir, [ 0, 1])) { face_rot = 0;   }
if (array_equals(dir, [-1, 0])) { face_rot = 270; }
if (array_equals(dir, [ 0,-1])) { face_rot = 180; }

// Integer Y anchor for face sprite
var face_y = _bottom_y - (radius * 2 div 3);
if (radius < 8){
    face_y = _bottom_y - radius;
}

draw_sprite_ext(face_sprite, 0, _center_x, face_y, 1, 1, face_rot, c_white, 1);

surface_reset_target();

// 2. Exaggeration & Transform Values
var _exaggeration = power(avgRadius / max(radius, 1), 0.45);
var _draw_xScale  = 1 + (_xScale - 1) * _exaggeration;
var _draw_yScale  = 1 + (_yScale - 1) * _exaggeration;
var _draw_rot     = _rotation * _exaggeration;

// 3. Draw Floor Shadow in World Space (Before Matrix Transform)
var _shadow_rx = radius * _draw_xScale;
var _shadow_ry = radius * 0.28;

// Match the horizontal swing of the slime's center of mass (located `radius` pixels above the pivot)
var _lean_offset_x = -radius * dsin(_draw_rot);
var _shadow_x = x + _lean_offset_x;

draw_set_alpha(1/radius+0.05);
draw_set_color(shadow_color);
draw_ellipse(_shadow_x - _shadow_rx, _draw_y - _shadow_ry, _shadow_x + _shadow_rx, _draw_y + _shadow_ry, false);
draw_set_alpha(1);
draw_set_color(c_white);

// 4. GPU Matrix World Transform (Slime Body)
var _matrix_transform = matrix_build(x, _draw_y, 0, 0, 0, _draw_rot, _draw_xScale, _draw_yScale, 1);
var _matrix_prev = matrix_get(matrix_world);
matrix_set(matrix_world, _matrix_transform);

draw_surface(slime_surf, -_center_x, -_bottom_y);

matrix_set(matrix_world, _matrix_prev);