function getTileIdOfDigit(digit, isTopHalf=false, isFiery){
    digit = int64(digit) mod 10;
    if isTopHalf{ digit +=  11; }
    var zeroIndex = 32;
    if (isFiery) zeroIndex *= 6;
    return zeroIndex + digit;
}