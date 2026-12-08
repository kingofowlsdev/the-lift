randomize(); 

level_generate(); 

global.__enemies = [];
global.__bullets = [];

// Спавн врагов
for (var i = 0; i < array_length(global.__bsp_array); i++) {
    var node = global.__bsp_array[i];
    if (node.left_node == undefined && node.right_node == undefined) {
        spawn_enemy_in_leaf(node, 0.2); 
    }
}