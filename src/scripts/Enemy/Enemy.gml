function Enemy(_x, _y, _room_x1, _room_y1, _room_x2, _room_y2, _spr = -1) constructor {
    x = _x; y = _y;
    hp = 30;
    max_hp = 30;
    radius = 15; 
    alive = true;
    state = ENEMY_STATE.WANDER;
    damage_flash = 0;

    spr = _spr;
    image_angle = 0;
    sprite_rot_offset = 90;

    room_x1 = _room_x1; room_y1 = _room_y1;
    room_x2 = _room_x2; room_y2 = _room_y2;

    move_speed = 1.2;
    chase_speed = 2.0; 
    wander_dir = irandom(359);
    wander_timer = irandom_range(30, 90);
    wander_interval = 60;

    sight_range = 220;
    lose_timer = 0;
    
    last_seen_x = _x;
    last_seen_y = _y;

    stuck_timer = 0;
    stuck_dir = 0;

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
    };

    static can_see_player = function(_player) {
        if (!instance_exists(_player)) return false;
        if (point_distance(x, y, _player.x, _player.y) > sight_range) return false;
        return enemy_has_los(x, y, _player.x, _player.y);
    };

    static step = function(_player) {
        if (!alive) return;
        if (damage_flash > 0) damage_flash--;

        if (can_see_player(_player)) {
            state = ENEMY_STATE.ALERT;
            lose_timer = 90;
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
    };

    static step_wander = function() {
        var pad = radius + 2;
        var in_room = (x >= room_x1 + pad && x <= room_x2 - pad && y >= room_y1 + pad && y <= room_y2 - pad);
        
        if (!in_room) {
            var room_cx = room_x1 + (room_x2 - room_x1) * 0.5;
            var room_cy = room_y1 + (room_y2 - room_y1) * 0.5;
            var back_dir = point_direction(x, y, room_cx, room_cy);
            
            var nx = x + lengthdir_x(move_speed, back_dir);
            var ny = y + lengthdir_y(move_speed, back_dir);
            
            if (enemy_can_move_to(nx, ny, radius, self)) {
                x = nx; y = ny;
                image_angle = back_dir + sprite_rot_offset;
            }
            return; 
        }

        wander_timer--;
        if (wander_timer <= 0) {
            wander_timer = wander_interval + irandom_range(-15, 15);
            wander_dir = irandom(359);
        }

        var nx = x + lengthdir_x(move_speed, wander_dir);
        var ny = y + lengthdir_y(move_speed, wander_dir);

        // Проверяем и стены, и других врагов
        if (!enemy_can_move_to(nx, ny, radius, self)) {
            wander_dir = irandom(359);
            wander_timer = irandom_range(20, 60);
        } else {
            x = nx; y = ny;
            image_angle = wander_dir + sprite_rot_offset;
        }
    };

    static step_alert = function(_player) {
        var is_visible = can_see_player(_player);
        var target_x = is_visible ? _player.x : last_seen_x;
        var target_y = is_visible ? _player.y : last_seen_y;
        
        var aim_dir = point_direction(x, y, target_x, target_y);
        var dist = point_distance(x, y, target_x, target_y);

        // Стрельба
        if (is_visible) {
            image_angle = aim_dir + sprite_rot_offset;
            if (shoot_cooldown <= 0) {
                var dir = aim_dir + irandom_range(-bullet_spread, bullet_spread);
                array_push(global.__bullets, new Bullet(x, y, dir, bullet_speed, bullet_damage, "enemy", global.__spr_bullet_enemy));
                shoot_cooldown = shoot_interval + irandom_range(-10, 10);
            }
        }

        // Остановка
        if (!is_visible && dist < 20) return; 
        if (is_visible && dist < 100) return;

        // Выталкивание, если застрял в стене
        if (enemy_check_wall(x, y, radius)) {
            var center_x = floor(x / COLMAP_TILE_SIZE) * COLMAP_TILE_SIZE + COLMAP_TILE_SIZE * 0.5;
            var center_y = floor(y / COLMAP_TILE_SIZE) * COLMAP_TILE_SIZE + COLMAP_TILE_SIZE * 0.5;
            x = lerp(x, center_x, 0.2);
            y = lerp(y, center_y, 0.2);
            return;
        }

        var move_spd = min(chase_speed, dist);
        var dx = lengthdir_x(move_spd, aim_dir);
        var dy = lengthdir_y(move_spd, aim_dir);

        // Если путь напрямую свободен (нет стен и врагов) — идем к игроку
        if (enemy_can_move_to(x + dx, y + dy, radius, self)) {
            x += dx; y += dy;
            stuck_timer = 0; 
        } else {
            // Путь заблокирован (стеной или другим врагом). Ищем обход.
            if (stuck_timer <= 0) {
                var best_dir = undefined;
                var check_angles = [45, -45, 90, -90, 135, -135, 180];
                
                for (var i = 0; i < array_length(check_angles); i++) {
                    var test_dir = aim_dir + check_angles[i];
                    var tdx = lengthdir_x(move_spd, test_dir);
                    var tdy = lengthdir_y(move_spd, test_dir);
                    
                    // Проверяем на 1.5 шага вперед
                    if (enemy_can_move_to(x + tdx, y + tdy, radius, self) && 
                        enemy_can_move_to(x + tdx * 1.5, y + tdy * 1.5, radius, self)) {
                        best_dir = test_dir;
                        break;
                    }
                }
                
                if (best_dir != undefined) {
                    stuck_dir = best_dir;
                    stuck_timer = 20;
                } else {
                    stuck_dir = aim_dir + 180;
                    stuck_timer = 10;
                }
            }
            
            // Движение в обход
            if (stuck_timer > 0) {
                stuck_timer--;
                var sdx = lengthdir_x(move_spd, stuck_dir);
                var sdy = lengthdir_y(move_spd, stuck_dir);
                
                if (enemy_can_move_to(x + sdx, y + sdy, radius, self)) {
                    x += sdx; y += sdy;
                    image_angle = stuck_dir + sprite_rot_offset;
                } else {
                    // Врезались в препятствие во время обхода — сбрасываем таймер
                    stuck_timer = 0;
                }
            }
        }
    };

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
    };
}