extends Node
func _ready():
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; get_viewport().transparent_bg = false
	for g in ["m", "w"]: for i in 6:
		var p := Strippenblick.portraet(480, Spiegel.KOEPFE[g][i][1], ""); p.size = Vector2(480, 480); add_child(p)
		for j in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.crop(480, 480); im.resize(192, 192, Image.INTERPOLATE_LANCZOS); im.save_png("res://strippe3d/kopf_%s%d.png" % [g, i]); p.queue_free()
	get_tree().quit()
