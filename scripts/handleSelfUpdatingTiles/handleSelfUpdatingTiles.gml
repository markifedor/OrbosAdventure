function handleSelfUpdatingTiles(controller){
    controller.waterCounter += 1;
    if (controller.waterCounter > 3){
        controller.waterCounter = 0;
    } 
    
    show_debug_message($"waterCounter: {controller.waterCounter}");
    
    with(controller){
        for (var i = 0; i < ds_list_size(selfUpdatingTilesCoords); i++){
            var _gx = selfUpdatingTilesCoords[| i][0];
            var _gy = selfUpdatingTilesCoords[| i][1];
            var selfUpdatingTile = tiles[# _gx, _gy];
            var props = selfUpdatingTile[$ "properties"];
            
            var playerExists = player.in_use;
            var copyPlayerExists = copyPlayer.in_use;
            
            if (is_undefined(props)){
                continue;
            }
            
            // Step Conversions
            var stepCount = props[$ "stepCount"];
            if (!is_undefined(stepCount)){
                var playerStepsMatch = player.steps == stepCount;
                var copyPlayerStepsMatch = controller.copyPlayer.steps == stepCount;
                
                var shouldConvert = (playerExists and playerStepsMatch) or (copyPlayerExists and copyPlayerStepsMatch);
                var convertTo = undefined;
                if (!is_undefined(props[$ "convertOnStepCount"])){
                    convertTo = props[$ "convertOnStepCount"];
                }
                else if (!is_undefined(props[$ "convertOnNotStepCount"])) {
                    shouldConvert = !shouldConvert;
                    convertTo = props[$ "convertOnNotStepCount"];
                    
                    if (shouldConvert and playerExists and array_equals(player.targetTilePos, [_gx, _gy])){
                        player.targetTilePos = player.pos_before_move;
                        move_to_tile(controller, player);
                    } else if (shouldConvert and copyPlayerExists and array_equals(copyPlayer.targetTilePos, [_gx, _gy])){
                        copyPlayer.targetTilePos = copyPlayer.pos_before_move;
                        move_to_tile(controller, copyPlayer);
                    }
                }
                
                if (shouldConvert){
                    tiles[# _gx, _gy] = variable_clone(controller._csv_to_tile_struct[$ convertTo]);
                    tiles[# _gx, _gy][$ "properties"][$ "stepCount"] = stepCount;
                    
                    var convertedTile = tiles[# _gx, _gy];
                    var convertedProps = convertedTile[$ "properties"];
                    
                    tilemap_set(_overlay_tilemap_id, getTileIdOfDigit(convertedProps[$ "stepCount"], convertedProps[$ "stepCountVisible"]), _gx, _gy);  
                    tilemap_set(_tilemap_id, getTileLook(convertedTile), _gx, _gy);
                    
                    if (convertTo = "D"){
                        play_room_sfx(DoorRaise, _gx*room_width, _gy*room_height, 1, 1, 30);
                    }
                    
                    if (convertTo = "d"){
                        play_room_sfx(DoorLower, _gx*room_width, _gy*room_height, 1, 1, 30);
                    }
                }    
            }
            
            
            if (controller.waterCounter != 3){
                continue;
            }
            
            if (random(5) < 3){
                continue;
            }
            // Create Water
            var createsWaterDir = props[$ "createsWaterDir"];
            if (!is_undefined(createsWaterDir) and createsWaterDir != ""){
                var _wx = _gx;
                var _wy = _gy;
                switch(createsWaterDir){
                    case "^": _wy -= 1; break;
                    case ">": _wx += 1; break;
                    case "v": _wy += 1; break;
                    case "<": _wx -= 1; break;
                }
                
                if (_wx != _gx or _wy != _gy){
                   var water = variable_clone(controller._csv_to_tile_struct[$ "W"]);
                   if (tiles[#_wx, _wy].name == water.name){
                       continue;
                   }
                   tiles[# _wx, _wy] = water;
                   var convertedTile = tiles[# _wx, _wy];
                   
                   // Clear any overlay on the flooded tile
                   overlayTiles[# _wx, _wy] = undefined;
                   tilemap_set(_overlay_tilemap_id, 0, _wx, _wy);
                   
                   tilemap_set(_tilemap_id, getTileLook(convertedTile), _wx, _wy);
                }
            }
        }
    }
}