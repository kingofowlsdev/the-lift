function Bullet(_x, _y, _dir, _speed, _dmg, _owner, _spr = -1) constructor {
    x = _x; y = _y;
    dir = _dir;
    speed = _speed;
    dmg = _dmg;
    owner = _owner; // "enemy" или "player"
    alive = true;
    radius = 3;
    spr = _spr;
    color = (owner == "player") ? c_aqua : c_yellow;

    static step = function() {
        if (!alive) return;

        var nx = x + lengthdir_x(speed, dir);
        var ny = y + lengthdir_y(speed, dir);

        var tx = floor(nx / COLMAP_TILE_SIZE);
        var ty = floor(ny / COLMAP_TILE_SIZE);

        if (tx < 0 || ty < 0 || tx >= COLMAP_WIDTH || ty >= COLMAP_HEIGHT) {
            alive = false; return;
        }
        if (tilemap_get(COLMAP_TILEMAP, tx, ty) == 1) {
            alive = false; return;
        }

        x = nx; y = ny;
    }

    static draw = function() {
        if (!alive) return;

        if (sprite_exists(spr)) {
            draw_sprite_ext(spr, 0, x, y, 1, 1, dir, c_white, 1);
        } else {
            draw_circle_color(x, y, radius, color, color, false);
        }
    }
}