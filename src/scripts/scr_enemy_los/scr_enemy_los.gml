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
    // Вычисляем, в какие тайлы упирается наш хитбокс
    var tx1 = floor((_nx - _radius) / COLMAP_TILE_SIZE);
    var tx2 = floor((_nx + _radius) / COLMAP_TILE_SIZE);
    var ty1 = floor((_ny - _radius) / COLMAP_TILE_SIZE);
    var ty2 = floor((_ny + _radius) / COLMAP_TILE_SIZE);

    // Проверяем все тайлы в этом диапазоне
    for (var tx = tx1; tx <= tx2; tx++) {
        for (var ty = ty1; ty <= ty2; ty++) {
            if (tilemap_get(COLMAP_TILEMAP, tx, ty) == 1) {
                return true;
            }
        }
    }
    return false;
}

// Проверяет, свободна ли точка для врага (нет ли там стен или других врагов)
function enemy_can_move_to(_nx, _ny, _radius, _me) {
    // 1. Проверка стен
    if (enemy_check_wall(_nx, _ny, _radius)) return false;
    
    // 2. Проверка других врагов
    for (var i = 0; i < array_length(global.__enemies); i++) {
        var e = global.__enemies[i];
        // Пропускаем самого себя и мертвых врагов
        if (e == _me || !e.alive) continue;
        
        // Если дистанция меньше суммы радиусов (минус 2 пикселя для легкого касания)
        if (point_distance(_nx, _ny, e.x, e.y) < (_radius + e.radius - 2)) {
            return false;
        }
    }
    return true;
}