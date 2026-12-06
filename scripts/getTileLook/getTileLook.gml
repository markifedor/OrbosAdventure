function getTileLook(tile){
    var look = tile[$ "look"];
    if (is_undefined(look)){
        return undefined;
    }
    
    if (typeof(look) = "number"){
        return look;
    }
    
    if (typeof(look) = "array"){
        return look[random(round(array_length(look)))];
    }
}