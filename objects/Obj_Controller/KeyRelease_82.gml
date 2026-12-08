if (room == DefaultRoom){
    room_goto(Room1);
    return;
}
if(!roomFinished){
    room_restart();
}
else {
    reset_pressed_when_finished = true;
}
