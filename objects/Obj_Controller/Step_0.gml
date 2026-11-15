// 1. Define your normal target frame rate
    var _normal_fps = 60;
    var _slow_fps = 15; // 15 FPS = 4x slowdown (draws on 4s)
    
    // 2. Check if your debug key is held (e.g., TAB or CONTROL)
    if (keyboard_check(vk_tab)) {
        // Slow down game execution
        game_set_speed(_slow_fps, gamespeed_fps);
    } else {
        // Restore normal execution speed
        game_set_speed(_normal_fps, gamespeed_fps);
    }