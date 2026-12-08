// Проверяет, есть ли прямая видимость между двумя точками (не мешают ли стены)
function enemy_has_los(_px1, _py1, _px2, _py2) {
    var x0 = floor(_px1 / COLMAP_TILE_SIZE);
    var y0 = floor(_py1 / COLMAP_TILE_SIZE);
    var x1 = floor(_px2 / COLMAP_TILE_SIZE);
    var y1 = floor(_py2 / COLMAP_TILE_SIZE);

    var dx = abs(x1 - x0);
    var dy = -abs(y1 - y0);
    var sx = (x0 < x1) ? 1 : -1;
    var sy = (y0 < y1) ? 1 : -1;
    var err = dx + dy;

    while (true) {
        if (x0 == x1 && y0 == y1) return true; // Дошли до цели
        if (tilemap_get(COLMAP_TILEMAP, x0, y0) == 1) return false; // Встретили стену

        var e2 = 2 * err;
        if (e2 >= dy) { err += dy; x0 += sx; }
        if (e2 <= dx) { err += dx; y0 += sy; }
    }
}

// Проверяет, упрется ли объект с радиусом _radius в стену, если встанет в точку _nx, _ny
function enemy_check_wall(_nx, _ny, _radius) {
    var l = _nx - _radius;
    var r = _nx + _radius;
    var t = _ny - _radius;
    var b = _ny + _radius;
    
    var tx1 = floor(l / COLMAP_TILE_SIZE);
    var tx2 = floor(r / COLMAP_TILE_SIZE);
    var ty1 = floor(t / COLMAP_TILE_SIZE);
    var ty2 = floor(b / COLMAP_TILE_SIZE);

    return (tilemap_get(COLMAP_TILEMAP, tx1, ty1) == 1 || 
            tilemap_get(COLMAP_TILEMAP, tx2, ty1) == 1 || 
            tilemap_get(COLMAP_TILEMAP, tx1, ty2) == 1 || 
            tilemap_get(COLMAP_TILEMAP, tx2, ty2) == 1);
}