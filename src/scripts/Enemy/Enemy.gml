function Enemy(_x, _y, _room_x1, _room_y1, _room_x2, _room_y2, _spr = -1) constructor {
    x = _x; y = _y;
    hp = 30;
    max_hp = 30;
    radius = 8; // Если спрайт 32x32, лучше поставить 16
    alive = true;
    state = ENEMY_STATE.WANDER;
    damage_flash = 0;

    spr = _spr;
    image_angle = 0;
    sprite_rot_offset = 90;

    room_x1 = _room_x1; room_y1 = _room_y1;
    room_x2 = _room_x2; room_y2 = _room_y2;

    move_speed = 1.2;
    chase_speed = 2.0; // Скорость преследования
    wander_dir = irandom(359);
    wander_timer = irandom_range(30, 90);
    wander_interval = 60;

    sight_range = 220;
    lose_timer = 0;
    
    // Память о последней позиции игрока
    last_seen_x = _x;
    last_seen_y = _y;

    shoot_cooldown = 0;
    shoot_interval = 60;
    bullet_speed = 5;
    bullet_damage = 5;
    bullet_spread = 6;

    static take_damage = function(_dmg) {
        if (!alive) return;
        hp -= _dmg;
        damage_flash = 6;
        if (hp <= 0) { hp = 0; alive = false; }
    }

    static can_see_player = function(_player) {
        if (!instance_exists(_player)) return false;
        if (point_distance(x, y, _player.x, _player.y) > sight_range) return false;
        return enemy_has_los(x, y, _player.x, _player.y);
    }

    static step = function(_player) {
        if (!alive) return;
        if (damage_flash > 0) damage_flash--;

        if (can_see_player(_player)) {
            state = ENEMY_STATE.ALERT;
            lose_timer = 90;
            // Запоминаем, где видели игрока
            last_seen_x = _player.x;
            last_seen_y = _player.y;
        } else if (lose_timer > 0) {
            lose_timer--;
            if (lose_timer == 0) state = ENEMY_STATE.WANDER;
        }

        switch (state) {
            case ENEMY_STATE.WANDER: step_wander();       break;
            case ENEMY_STATE.ALERT:  step_alert(_player); break;
        }

        if (shoot_cooldown > 0) shoot_cooldown--;
    }

    static step_wander = function() {
        wander_timer--;
        if (wander_timer <= 0) {
            wander_timer = wander_interval + irandom_range(-15, 15);
            wander_dir = irandom(359);
        }

        var nx = x + lengthdir_x(move_speed, wander_dir);
        var ny = y + lengthdir_y(move_speed, wander_dir);

        var pad = radius + 2;
        var in_room = (nx >= room_x1 + pad && nx <= room_x2 - pad && ny >= room_y1 + pad && ny <= room_y2 - pad);

        if (in_room && !enemy_check_wall(nx, ny, radius)) {
            x = nx; y = ny;
            image_angle = wander_dir + sprite_rot_offset;
        } else {
            wander_dir = irandom(359);
            wander_timer = irandom_range(20, 60);
        }
    }

    static step_alert = function(_player) {
        var visible = can_see_player(_player);
        
        // Если не видим, идем к последней известной точке. Если видим — к игроку.
        var target_x = visible ? _player.x : last_seen_x;
        var target_y = visible ? _player.y : last_seen_y;
        
        var aim_dir = point_direction(x, y, target_x, target_y);

        // Поворот на игрока
        if (visible) {
            image_angle = aim_dir + sprite_rot_offset;
        }

        // Стрельба (только если видим)
        if (visible && shoot_cooldown <= 0) {
            var dir = aim_dir + irandom_range(-bullet_spread, bullet_spread);
            array_push(global.__bullets, new Bullet(x, y, dir, bullet_speed, bullet_damage, "enemy", global.__spr_bullet_enemy));
            shoot_cooldown = shoot_interval + irandom_range(-10, 10);
        }

        // --- Движение (Преследование) ---
        var dist = point_distance(x, y, target_x, target_y);
        
        // Если мы дошли до последней известной точки и не видим игрока — останавливаемся
        if (!visible && dist < 20) return;

        // Если игрок близко (например, 120 пикселей) — стоим и стреляем, не тараним
        if (visible && dist < 120) return;

        // Пытаемся шагнуть в сторону цели
        var nx = x + lengthdir_x(chase_speed, aim_dir);
        var ny = y + lengthdir_y(chase_speed, aim_dir);

        // Обход стен (если впереди стена, пробуем скользить вбок)
        if (enemy_check_wall(nx, ny, radius)) {
            var slide_dir1 = aim_dir + 90;
            var slide_dir2 = aim_dir - 90;
            
            nx = x + lengthdir_x(chase_speed, slide_dir1);
            ny = y + lengthdir_y(chase_speed, slide_dir1);
            
            if (enemy_check_wall(nx, ny, radius)) {
                nx = x + lengthdir_x(chase_speed, slide_dir2);
                ny = y + lengthdir_y(chase_speed, slide_dir2);
                if (enemy_check_wall(nx, ny, radius)) {
                    nx = x; ny = y; // Застряли в углу, стоим
                }
            }
        }

        // Ограничение комнатой (если хотите, чтобы враги не выходили за пределы своей комнаты при погоне)
        var pad = radius + 2;
        var in_room = (nx >= room_x1 + pad && nx <= room_x2 - pad && ny >= room_y1 + pad && ny <= room_y2 - pad);
        
        if (in_room) {
            x = nx; y = ny;
        }
    }

    static draw = function() {
        if (!alive) return;

        if (sprite_exists(spr)) {
            var tint = (damage_flash > 0) ? c_red : c_white;
            draw_sprite_ext(spr, 0, x, y, 1, 1, image_angle, tint, 1);
        } else {
            var col = (state == ENEMY_STATE.ALERT) ? c_red : c_white;
            if (damage_flash > 0) col = c_yellow;
            draw_circle_color(x, y, radius, col, col, false);
        }

        var top = (sprite_exists(spr)) ? (sprite_get_height(spr) * 0.5) : radius;
        var hb_w = 22, hb_h = 3;
        var hb_x = x - hb_w * 0.5;
        var hb_y = y - top - 8;
        
        draw_rectangle_color(hb_x, hb_y, hb_x + hb_w, hb_y + hb_h, c_black, c_black, c_black, c_black, false);
        
        var hp_frac = hp / max_hp;
        draw_rectangle_color(hb_x, hb_y, hb_x + hb_w * hp_frac, hb_y + hb_h, c_lime, c_lime, c_lime, c_lime, false);
    }
}