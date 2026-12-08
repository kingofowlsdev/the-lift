function spawn_enemy_in_leaf(_leaf, _chance = 0.5) {
    if (random(1) > _chance) return;
    var s  = COLMAP_TILE_SIZE;
    var cx = (_leaf.x1 + (_leaf.x2 - _leaf.x1) * 0.5) * s;
    var cy = (_leaf.y1 + (_leaf.y2 - _leaf.y1) * 0.5) * s;
    
    array_push(global.__enemies, new Enemy(
        cx, cy,
        _leaf.x1 * s, _leaf.y1 * s,
        _leaf.x2 * s, _leaf.y2 * s,
        global.__spr_enemy
    ));
}

function enemies_update(_player) {
    // 1. Обновляем врагов
    for (var i = array_length(global.__enemies) - 1; i >= 0; i--) {
        var e = global.__enemies[i];
        if (!e.alive) { array_delete(global.__enemies, i, 1); continue; }
        e.step(_player);
    }

    // 2. Обновляем пули и проверяем попадания
    for (var i = array_length(global.__bullets) - 1; i >= 0; i--) {
        var b = global.__bullets[i];
        if (!b.alive) { array_delete(global.__bullets, i, 1); continue; }

        b.step();
        if (!b.alive) { array_delete(global.__bullets, i, 1); continue; }

        if (b.owner == "enemy") {
            // Пуля врага попала в игрока
            if (instance_exists(_player) && point_distance(b.x, b.y, _player.x, _player.y) < _player.radius + b.radius) {
                // Наносим урон напрямую в объект игрока
                with (_player) {
                    hp -= b.dmg;
                }
                array_delete(global.__bullets, i, 1);
            }
        } else {
            // Пуля игрока попала во врага
            var hit = false;
            for (var j = 0; j < array_length(global.__enemies); j++) {
                var e = global.__enemies[j];
                if (!e.alive) continue;
                if (point_distance(b.x, b.y, e.x, e.y) < e.radius + b.radius) {
                    e.take_damage(b.dmg);
                    hit = true;
                    break;
                }
            }
            if (hit) array_delete(global.__bullets, i, 1);
        }
    }
}

function enemies_draw() {
    for (var i = 0; i < array_length(global.__enemies); i++) global.__enemies[i].draw();
    for (var i = 0; i < array_length(global.__bullets); i++) global.__bullets[i].draw();
}