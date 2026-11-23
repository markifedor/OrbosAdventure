function canMoveToTargetTile(controller, player, ingorePosTargetTileEquivalence=false){
    with (player){
        if (!ingorePosTargetTileEquivalence and array_equals(targetTilePos, pos)){
            return false;
        }
        
        var targetTile = controller.tiles[# targetTilePos[0], targetTilePos[1]]
        if (typeof(targetTile) != "struct"){
            return false;
        }
        
        if (targetTile[$ "properties"][$ "blockMovement"] == true){
            return false;
        }
        
        var directionAllowSplit = targetTile[$ "properties"][$ "directionAllowSplit"];
        show_debug_message(directionAllowSplit);
        if (!is_undefined(directionAllowSplit)){
            
            switch(directionAllowSplit){
                case "^":
                    return array_equals(dir, [0, 1]);
                case ">":
                    return array_equals(dir, [-1, 0]);
                case "v":
                    return array_equals(dir, [0, -1]);
                case "<":
                    return array_equals(dir, [1, 0]);
            }
        }
    }
    return true;
}

function handleTargetTile(controller, player, ingorePosTargetTileEquivalence=false){
    with (player) {
        if (!canMoveToTargetTile(controller, player, ingorePosTargetTileEquivalence)){
            return;
        }
        
        // Obtain Tile
        
        var tileVars = getTile(controller, player.targetTilePos);
        var targetTile = tileVars[0];
        var props = tileVars[1];
        var overlayExists = tileVars[2];
        var targetOverlayTile = tileVars[3];
        var overlayProps = tileVars[4];
        
        var ignoreSteps = getTileProperty("ignoreSteps", targetTile, overlayExists, targetOverlayTile);
        
        var ignoreStepsFiery = getTileProperty("ignoreStepsFiery", targetTile, overlayExists, targetOverlayTile);
        
        if (is_fiery and !is_undefined((ignoreStepsFiery))){
            ignoreSteps = ignoreStepsFiery;
        }
        
        var killsOnIn = getTileProperty("killsOnIn", targetTile, overlayExists, targetOverlayTile);
        if (!is_undefined(killsOnIn) and killsOnIn){
            is_dying = true;
        }
        
        var splitsOnIn = props[$ "splitsOnIn"];
        if (!is_undefined(splitsOnIn) and splitsOnIn){
            var directionAllowSplit = props[$ "directionAllowSplit"];
            if (is_undefined(directionAllowSplit)){
                show_error($"Mirror shard at {targetTilePos} does not have a direction.", true);
            }
            
            copyAllPlayerProperties(player, other_player);
            
            changePlayerSteps(other_player, controller, steps div 2, true);
            if (steps mod 2 == 0){
                changePlayerSteps(player, controller, steps div 2, true);
            } else {
                changePlayerSteps(player, controller, steps div 2 + 1, true);
            }
            
            switch(directionAllowSplit){
                case "^":
                    player.other_player.targetTilePos[0] -= 1;
                    player.targetTilePos[0] += 1;
                    break;
                case ">":
                    player.other_player.targetTilePos[1] -= 1;
                    player.targetTilePos[1] += 1;
                    break;
                case "v":
                    player.other_player.targetTilePos[0] += 1;
                    player.targetTilePos[0] -= 1;
                    break;
                case "<":
                    player.other_player.targetTilePos[1] += 1;
                    player.targetTilePos[1] -= 1;
                    break;
            }
            player.other_player.changedTarget = true;
            changedTarget = true;
            handleTargetTile(controller, player);
            handleTargetTile(controller, player.other_player);
            return;
        }
        
        var ignoreConvertOnIn = false; 
        var causesFieryEffect = getTileProperty("causesFieryEffect", targetTile, overlayExists, targetOverlayTile);
        if (!is_undefined(causesFieryEffect) and causesFieryEffect){
            if (player.is_fiery){
                ignoreConvertOnIn = true;
            }
            else{
                player.is_fiery = true;
            }
        }
        
        var convertOnInFiery = getTileProperty("convertOnInFiery", targetTile, overlayExists, targetOverlayTile);
        var doNotRemoveFiery = getTileProperty("doNotRemoveFiery", targetTile, overlayExists, targetOverlayTile);
        if (!is_undefined(convertOnInFiery) and player.is_fiery){
            if (is_undefined(doNotRemoveFiery) or !doNotRemoveFiery){
                player.is_fiery = false;
            }
            readInCSVTile(controller, convertOnInFiery, targetTilePos[0], targetTilePos[1]);
            handleTargetTile(controller, player);
            return;
        }
        
        var stepsIn = getTileProperty("stepsIn", targetTile, overlayExists, targetOverlayTile, true);
        if (!is_undefined(stepsIn) and !ignoreSteps){
            changePlayerSteps(player, controller, player.steps + stepsIn);
        }
        
        // Handle Level Finish
        if (player.steps > 0 and overlayExists and !is_undefined(overlayProps[$ "finish"]) and overlayProps[$ "finish"]){
            controller.roomFinished = true;
            targetTile = variable_clone(targetTile);
            props[$ "convertOnIn"] = overlayProps[$ "convertOnIn"]
        }
        
        var convertOnIn = getTileProperty("convertOnIn", targetTile, overlayExists, targetOverlayTile);
        if (!is_undefined(convertOnIn) and !ignoreConvertOnIn){
            readInCSVTile(controller, convertOnIn, targetTilePos[0], targetTilePos[1]);
            tileVars = getTile(controller, player.targetTilePos);
        }
        
        return true;
    }
}

function handleSlimingIn(controller, player){
    with (player) {
        var targetTile = controller.tiles[# targetTilePos[0], targetTilePos[1]];
        var targetOverlayTile = controller.overlayTiles[# targetTilePos[0], targetTilePos[1]];
        var overlayExists = false;
        if (typeof(targetOverlayTile) == "struct"){
            overlayExists = true;
        }
        
        var slimedIn;
        if (was_fiery_before_move){
            slimedIn = getTileProperty("slimedInFiery", targetTile, overlayExists, targetOverlayTile);
        }
        else{
            slimedIn = getTileProperty("slimedIn", targetTile, overlayExists, targetOverlayTile);
        }
        
        var newOverlayTile = "L";
        if (is_fiery){
            newOverlayTile = "B";
        }
        
        if(!is_undefined(slimedIn) and slimedIn){
            controller.overlayTiles[# targetTilePos[0], targetTilePos[1]] = controller._csv_to_tile_struct[$ newOverlayTile];
            currentOverlayTile = controller.overlayTiles[# targetTilePos[0], targetTilePos[1]];
            tilemap_set(controller._overlay_tilemap_id, currentOverlayTile[$ "look"], targetTilePos[0], targetTilePos[1]);
            
            // If this tile just caught fire while other_player is standing/bumping on it, trigger tile entry on them
            if (newOverlayTile == "B" and other_player.in_use and !other_player.is_travelling and array_equals(other_player.pos, targetTilePos)){
                var _prevTarget = other_player.targetTilePos;
                other_player.targetTilePos = targetTilePos;
                handleTargetTile(controller, other_player, true);
                other_player.targetTilePos = _prevTarget;
            }
        }
    }
}