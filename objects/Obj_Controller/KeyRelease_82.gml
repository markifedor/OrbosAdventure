if (room == DefaultRoom){
    room_goto(Room1);
    return;
}
if(!roomFinished){
    room_restart();
}
