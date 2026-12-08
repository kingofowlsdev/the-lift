draw_set_color(c_red); 

//BSP_Draw(); 

draw_set_color(c_white); 

enemies_draw();

if (instance_exists(obj_player)) {
    draw_set_color(c_white);
    draw_text(10, 10, "HP: " + string(obj_player.hp));
}