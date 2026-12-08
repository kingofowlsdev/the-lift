// Передаем id игрока в менеджер врагов
if (instance_exists(obj_player)) {
    enemies_update(obj_player);
}