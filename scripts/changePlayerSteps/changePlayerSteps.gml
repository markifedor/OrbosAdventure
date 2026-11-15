function changePlayerSteps(player, controller, newSteps, instantlyUpdateMeter=false){
    player.steps = newSteps;
    if (newSteps <= 0){ return; } 
    player.radius = floor(3+2.25*power(player.steps-1, 2/3));
    //if (player.radius mod 2 == 0) { player.radius += 1; }
    
    var index = player == controller.copyPlayer;
    if (instantlyUpdateMeter){
        controller.meters[index].steps = newSteps;
    }
}