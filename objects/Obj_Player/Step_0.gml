if (!in_use){ return; }

if (steps <= 0) {
    if (radius <= 0){
        handleSlimingIn(controller, id);
        if (in_use == true){
            audio_play_sound(Death, 100, false, 1, 0, random_range(0.9, 1.1));
        }
        in_use = false;
        if (!other_player.in_use){
            controller.roomFailed = true;
            audio_stop_sound(LevelFailed);
            audio_play_sound(LevelFailed, 255, false);
        }
        return;
    }
    radius -= 1;
}

if (is_dying) {
    changePlayerSteps(id, controller, steps-2);
}

// Proccess inputs and add to buffer
if (ds_queue_size(moveBuffer) < 2 and !controller.roomFinished and !controller.roomFailed) {
    if (keyboard_check_released(ord("D")) or keyboard_check_released(vk_right)) {
        ds_queue_enqueue(moveBuffer, [1, 0]);
    }
    
    if (keyboard_check_released(ord("A")) or keyboard_check_released(vk_left)) {
        ds_queue_enqueue(moveBuffer, [-1, 0]);
    }
    
    if (keyboard_check_released(ord("W")) or keyboard_check_released(vk_up)) {
        ds_queue_enqueue(moveBuffer, [0, -1]);
    }
    
    if (keyboard_check_released(ord("S")) or keyboard_check_released(vk_down)) {
        ds_queue_enqueue(moveBuffer, [0, 1]);
    }
}

var currentTile = controller.tiles[# pos[0], pos[1]];
var props = currentTile[$ "properties"];

// Update move animation
if (is_moving){
    update_tile_movement(controller, id);
    if (!is_moving and !array_equals(pos, pos_before_move)){
        // Re-fetch currentTile AFTER pos has updated!
        var landedTile  = controller.tiles[# pos[0], pos[1]];
        var landedProps = landedTile[$ "properties"];

        // Only update pos_before_move if tile you're on is safe
        if (is_undefined(landedProps[$ "convertOnNotStepCount"]) and is_undefined(landedProps[$ "convertOnStepCount"])){
            pos_before_move = pos;
        }
        was_fiery_before_move = is_fiery;
    }
    
    return;
}

if (id == controller.player and other_player.in_use) {
    if (steps > 0 and other_player.steps > 0 and array_equals(other_player.pos, pos)) {
        audio_play_sound(Combine, 100, false);
        changePlayerSteps(id, controller, steps + other_player.steps);
        is_fiery = is_fiery or other_player.is_fiery;
        was_fiery_before_move = is_fiery;
        other_player.in_use = false;
        targetTilePos = pos;
        handleSelfUpdatingTiles(controller);
    }
}

// Use buffered inputs
if (!is_slipping and !controller.roomFinished and !controller.roomFailed) { 
    dir = [0, 0];
    if (ds_queue_size(moveBuffer) > 0){
        dir = ds_queue_dequeue(moveBuffer);
        targetTilePos = [pos[0]+dir[0], pos[1]+dir[1]];
        if(!canMoveToTargetTile(controller, id)) {
            is_wall_bumping = true;
            
            //if (dir[1] > 0) sprite_index = spr_player_walk_down;
            //if (dir[1] < 0) sprite_index = spr_player_walk_up;
            //if (dir[0] > 0) sprite_index = spr_player_walk_right;
            //if (dir[0] < 0) sprite_index = spr_player_walk_left;
        }
        move_to_tile(controller, id);
    }
}
