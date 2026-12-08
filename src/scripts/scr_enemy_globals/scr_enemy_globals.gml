global.__enemies = [];
global.__bullets = [];

enum ENEMY_STATE {
    WANDER,
    ALERT
}

// Сюда впишите названия ваших спрайтов. Если нет — оставьте -1 (будут кружочки).
global.__spr_enemy         = spr_enemy; 
global.__spr_bullet_enemy  = spr_bullet; 
global.__spr_bullet_player = spr_bullet; 