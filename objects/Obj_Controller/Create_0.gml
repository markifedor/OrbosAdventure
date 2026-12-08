gpu_set_texfilter(false);
draw_set_font(DebugFont);
draw_set_halign(fa_center);

font_enable_effects(SlimeNumberFont, true, {
    outlineEnable: true,
    outlineDistance: 5,
    outlineColour: #A5A5A5
});

font_enable_effects(EndFont, true, {
    outlineEnable: true,
    outlineDistance: 2,
    outlineColour: #000000
    
});

roomNum = -1;
if (room != DefaultRoom){
    roomNum = int64(string_digits(room_get_name(room)));
    roomNumOnes = roomNum mod 10;
    roomNumTens = roomNum div 10;
}

lastRoomNum = int64(string_digits(room_get_name(room_previous(room_last))));
_lighting = get_outdoor_daylight_colors(roomNum);

// Public Variables
maxRoomWidth = 16;
maxRoomHeight = 16;
tiles = ds_grid_create(maxRoomWidth, maxRoomHeight);
ds_grid_clear(tiles, undefined);

overlayTiles = ds_grid_create(maxRoomWidth, maxRoomHeight);
_csv_to_tile_struct = undefined;

var _tile_layer_id = layer_get_id("Tiles");
_tilemap_id = layer_tilemap_get_id(_tile_layer_id);
tileset_id = tilemap_get_tileset(_tilemap_id);
tileset_name = tileset_get_name(tileset_id);
tileset_sprite = asset_get_index("spr_" + $"{tileset_name}");

var _overlayTiles_layer_id = layer_get_id("OverlayTiles");
_overlay_tilemap_id = layer_tilemap_get_id(_overlayTiles_layer_id);

var _backgroundTiles_layer_id = layer_get_id("BackgroundTiles");
_background_tilemap_id = layer_tilemap_get_id(_backgroundTiles_layer_id);

var _borderTiles_layer_id = layer_get_id("BorderTiles");
_border_tilemap_id = layer_tilemap_get_id(_borderTiles_layer_id);

TILE_HEIGHT = tilemap_get_tile_height(_tilemap_id);

is_cave_room = tileset_name = "tileset_cave";
fire_present = false;
sea_present = false;

player = noone;
copyPlayer = noone;
lastPlayerInUse = noone;
meters = [];

meterUpdateTimeLength = game_get_speed(gamespeed_fps) div 6;

meterAnimationTimeLength = game_get_speed(gamespeed_fps) div 4;

roomFinished = false;
roomFailed = false;

selfUpdatingTilesCoords = ds_list_create();
waterCounter = 0;

roomLabelTileCoords = undefined;

// Debug
room_jump_debug_on = false;
room_jump_input_buffer = "";

reset_pressed_when_finished = false;

if (room == DefaultRoom){
    return;
}

// CSV code to Tile object Map
var _buffer = buffer_load("csvToTile.json");
var _json_string = buffer_read(_buffer, buffer_string);
buffer_delete(_buffer);

_csv_to_tile_struct = json_parse(_json_string);

// Tile Building

var _csv_grid = load_csv("rooms/Rooms - " + room_get_name(room) + ".csv");

var _width = ds_grid_width(_csv_grid);
var _height = ds_grid_height(_csv_grid);

for (var _gx = 0; _gx < _width; _gx++){
    for (var _gy = 0; _gy < _height; _gy++){
        var _tile_csv = string_trim(_csv_grid[# _gx, _gy]);
        readInCSVTile(id, _tile_csv, _gx, _gy);
    }
}

delete _csv_grid

for (var _gx = 0; _gx < _width; _gx++){
    for (var _gy = 0; _gy < _height; _gy++){
        pretifyTile(id, _gx, _gy);
    }
}    


meters = [
    { owner: player,     steps: player.steps, growing: false, shrinking: false, diff: 0},
    { owner: copyPlayer, steps: copyPlayer.steps, growing: false, shrinking: false, diff: 0 }
];
player.ready = true

// Set water creation alarm
waterCreateInterval = game_get_speed(gamespeed_fps)*5;


audio_master_gain(2.5);

// Create the reverb effect and attach it to the main audio bus
cave_reverb = audio_effect_create(AudioEffectType.Reverb1);
cave_reverb.size = 0.75;   // 0.0 to 1.0 (room/cave size)
cave_reverb.damp = 0.4;    // 0.0 to 1.0 (high-frequency damping)
cave_reverb.mix  = 0.35;   // 0.0 (dry) to 1.0 (100% wet)
cave_reverb.gain = 0.8;

audio_bus_main.effects[0] = cave_reverb;

// Create a separate dry bus + emitter for Ambience_Cave so it bypasses reverb
dry_bus     = audio_bus_create();
dry_emitter = audio_emitter_create();
audio_emitter_bus(dry_emitter, dry_bus);

// Enable reverb on audio_bus_main ONLY when in a cave room
cave_reverb.bypass = !is_cave_room;

if (is_cave_room) {
    audio_stop_sound(Ambience_Canyon);
    if (!audio_is_playing(Ambience_Cave)) {
        audio_play_sound_on(dry_emitter, Ambience_Cave, true, 10);
    }
}
else {
    audio_stop_sound(Ambience_Cave);
    if (!audio_is_playing(Ambience_Canyon)) {
        audio_play_sound(Ambience_Canyon, 10, true);
    }
}

if (fire_present) {
    if (!audio_is_playing(Ambience_Fire)) {
        audio_play_sound(Ambience_Fire, 15, true);
    }
}
else {
    audio_stop_sound(Ambience_Fire);
}

if (sea_present) {
    if (!audio_is_playing(Ambience_Water)) {
        audio_play_sound(Ambience_Water, 12, true);
    }
}
else {
    audio_stop_sound(Ambience_Water);
}