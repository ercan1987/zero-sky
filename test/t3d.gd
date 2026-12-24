extends Node
func _ready():
	var m := Strippe3D.new(); add_child(m); var c := Camera3D.new(); add_child(c); c.fov = 18; c.cull_mask = 1; get_viewport().msaa_3d = Viewport.MSAA_4X; get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.2, .25, .3); add_child(e); m.zeige({}); m.boden_zeigen()
	var s := Spiegel.new(); s.a = Aussehen.voll({}); s._rechts = VBoxContainer.new(); s._rechts.visible = false; add_child(s._rechts); seed(5)
	var hu := ["kopftuch", "muetze", "kapitaen", "", "kopftuch", "muetze", "kapitaen", "brille"]
	for i in 8:
		var a: Dictionary
		if i < 8: a = Aussehen.voll({"g": "m", "hut": hu[i], "frisur": [3, 4, 6, 1, 7, 6, 5, 2][i], "bart": [1, 2, 3, 4, 5, 2, 3, 1][i], "haarfarbe": [11, 9, 4, 0, 8, 10, 6, 5][i], "verband": ["augenklappe"] if i in [2, 6] else [], "herkunft": ["ca", "as", "af", "af"][i % 4], "auge": [4, 5, 2, 4][i % 4], "schal": i % 3 != 0})
		else: s.a.g = "m" if i % 2 == 0 else "w"; s._wuerfle(); a = s.a
		m.zeige(a); var z := Vector3(0, 1.62, 0); c.look_at_from_position(Vector3([.2, .75, -.5, .2][i / 2 % 4], 1.72, 1.55), z); m.schattenfeld(z, .9)
		for j in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/t_%02d.png" % i)
	get_tree().quit()
