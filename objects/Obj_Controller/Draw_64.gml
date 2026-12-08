if (room != DefaultRoom){ 
    var _active = [];
    for (var i = 0; i < array_length(meters); i++) {
        if (meters[i].owner.in_use) {
            array_push(_active, meters[i]);
            lastPlayerInUse = i;
        }
        
    }
    
    var _count = array_length(_active);
    if (_count > 0) {
        var _has_other = (_count > 1);
        
        for (var i = 0; i < _count; i++) {
            var _m = _active[i];
            var _is_left = _has_other ? i == 0 : false;
            var _showDiff = !_m.owner.is_dying;
            var _doingDiff = _m.diff;
            
            drawSlimeMeter(_m.owner, _has_other, _is_left, _m.steps, 1-alarm[i]/meterAnimationTimeLength, _doingDiff, _showDiff);
            
            if (alarm[i] <= 0 || _m.owner.is_dying) {
                _m.steps += _m.diff;
                var _diff = _m.owner.steps - _m.steps;
                
                if (alarm[i] <= 0 and _diff != 0) {
                    alarm_set(i, meterAnimationTimeLength);
                }
                
                var compareDiff = abs(_diff);
                
                if (compareDiff > 2) { _doingDiff = _diff div 2;}
                else { _doingDiff = _diff; }
                
                _m.diff = _doingDiff;
            }
            
        }
        
    } else {
        // Dead meter
        var usedMeter = meters[lastPlayerInUse];
        
        if (alarm[lastPlayerInUse] <= 0 and usedMeter.diff >= 0){
            alarm_set(lastPlayerInUse, meterAnimationTimeLength);
            usedMeter.diff -= 1;
        }
        
        drawSlimeMeter(usedMeter.owner, false, false, 0, 1-alarm[lastPlayerInUse]/meterAnimationTimeLength, usedMeter.diff);
    }
    
    if (room == Room1) {
        draw_text(view_wport/2, 200, "Move with WASD or Arrow Keys");
    }
    if (room == Room5) {
        draw_text(view_wport/2, 200, "Press R to restart the level at any time");
    }
    if (room == Room23) {
        draw_set_font(EndFont);
        draw_text(view_wport/2, 200, "You won the game! \n Press H to return to the home menu at any time!");
        draw_set_font(DebugFont);
    }
    
    if (roomNum != 23){
        if (roomNum >= 1) {
            draw_set_halign(fa_left);
            draw_text(view_wport-170, 60, "Move: WASD");
            draw_set_halign(fa_center);
        }
    
       if (roomNum >= 5) {
           draw_set_halign(fa_left);
           draw_text(view_wport-170, 90, "Restart: R");
           draw_set_halign(fa_center);
       }
    
       if (roomNum < 10){
           tilemap_set(_overlay_tilemap_id, getTileIdOfDigit(roomNumOnes, false, player.is_fiery or copyPlayer.is_fiery), roomLabelTileCoords[0], roomLabelTileCoords[1]);
       }
       else { 
            draw_sprite_part_ext(
                  tileset_sprite, 0, 
                  roomNumTens*TILE_HEIGHT, TILE_HEIGHT, TILE_HEIGHT, TILE_HEIGHT, 
                  roomLabelTileCoords[0]*TILE_HEIGHT + (TILE_HEIGHT * 1 / 2), roomLabelTileCoords[1]*TILE_HEIGHT + TILE_HEIGHT,
                  2, 2, c_white, 1
            );
            draw_sprite_part_ext(
                  tileset_sprite, 0, 
                  roomNumOnes*TILE_HEIGHT, TILE_HEIGHT, TILE_HEIGHT, TILE_HEIGHT, 
                  roomLabelTileCoords[0]*TILE_HEIGHT + (TILE_HEIGHT * 3 / 2), roomLabelTileCoords[1]*TILE_HEIGHT + TILE_HEIGHT,
                  2, 2, c_white, 1
            );
        }
    }
    
    if (roomFailed) {
        displayTextWithOverlay("Failure. Press R to restart.");
    }
    
    if (roomFinished) {
        var finishedText = "Success! Press F to continue.";
        if (reset_pressed_when_finished){
            finishedText += "\n Press Y if you really want to restart the level."
        }
        displayTextWithOverlay(finishedText);
    }
}
else {
    displayTextWithOverlay("You beat all the levels in this beta! Thanks for playing! \n\n Press R to go to level 1. \n\n Press B and input a room number to go to any level");
}

if (room_jump_debug_on) {
    // Only keep numeric digits typed by the user
    room_jump_input_buffer = string_digits(keyboard_string)
    var preview_text = room_jump_input_buffer
    if (preview_text = ""){ // Hate that but '=' not '=='
        preview_text = "_"
    }
    
    draw_set_halign(fa_left);
    draw_text(5, view_hport-100, preview_text);
    draw_set_halign(fa_center);
    
    // Press Enter to submit
    if (keyboard_check_pressed(vk_enter) or alarm_get(2) <= 0) {
        if (room_jump_input_buffer != "") {
            var _room_num = real(room_jump_input_buffer)
            var _target_room = asset_get_index("Room" + string(_room_num))
            
            if (room_exists(_target_room)) {
                room_goto(_target_room)
            }
            
            keyboard_string = ""
            alarm_set(2, game_get_speed(gamespeed_fps)*1)
        }
    }
    
    // Cancel with Escape
    if (keyboard_check_pressed(vk_escape)) {
        room_jump_debug_on = false
    }
}