extends Node
## Schaubilder der Kleidung: kleider.tscn -- blatt | symbole
const S := [["kapuze", "maske", "oelzeug", "wickel", "gummistiefel", "seesack"], ["helm", "zielvisier", "kette", "schienen", "knie", "rueckenakku"], ["exohelm", "", "taucher", "exofaust", "exobeine", "gestell"], ["kupferhelm", "", "tauchanzug", "wickel", "bleischuhe", ""], ["geisterkapuze", "nachtauge", "mantel", "tastfinger", "sprungsohlen", "tarnumhang"], ["exohelm", "", "bastion", "exofaust", "exobeine", ""], ["kupferhelm", "", "panzer3", "schienen", "bleischuhe", ""]]
func _ready():
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; var a := OS.get_cmdline_user_args(); var P := Tracht.PLAETZE.keys(); var K = Spiegel.KOEPFE
	if a.size() > 0 and a[0] == "symbole": await symbole(); get_tree().quit(); return
	var g: String = a[1] if a.size() > 1 else "m"
	for r in ([0, 1] if a.size() < 3 else [int(a[2])]):
		var l := []
		for i in ([0, 1, 2, 3] if r == 0 else [4, 5, 6]):
			var t := {}; for j in 6: t[P[j]] = S[i][j]
			l.append([t, -.45]); l.append([t, 2.6])
		await blatt("%s%d" % [g, r], 1920, 860, l, 0.0, K[g][0][1])
		var n := []; for e in l: if e[1] < 0: n.append([e[0], -.5]); n.append([e[0], 1.2])
		await blatt("%s%d_kopf" % [g, r], 1920, 420, n, .9, K[g][1][1])
	get_tree().quit()
func blatt(n: String, b: int, hh: int, l: Array, nah: float, kopf: Dictionary) -> void:
	var c := Control.new(); c.size = Vector2(b, hh); add_child(c); var g := TextureRect.new(); g.texture = load("res://strippe3d/hinten.png"); g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.size = c.size; g.modulate = Color(.5, .55, .62); c.add_child(g)
	for i in l.size():
		var s := Strippenblick.new(); s.still = true; s.drehbar = false; s.m.trage(l[i][0]); s.m.zeige(kopf, ""); s._dreh = l[i][1]; s.nah(nah); s.mindestbreite = .5; s.position = Vector2(b / l.size() * i, 0); s.size = Vector2(b / l.size(), hh); c.add_child(s)
	for j in 12: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.crop(b, hh); im.save_jpg("/tmp/k_%s.jpg" % n, .9); print("BILD ", n); c.queue_free(); await get_tree().process_frame
## Jedes Stueck einzeln, freigestellt: /tmp/sym/<teil>.png, danach werkzeuge/symbole.py
func symbole() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/sym"); var v := SubViewport.new(); v.size = Vector2i(1400, 1400); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var m := Strippe3D.new(); v.add_child(m); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.cull_mask = 1; v.add_child(c)
	for d: String in Tracht.GEGENSTAENDE:
		var p: String = Tracht.GEGENSTAENDE[d].platz; m.trage({p: d}); m.zeige(Spiegel.KOEPFE.m[0][1], "")
		for n in m._teile: for i in m._teile[n]: i.visible = n == "tr_" + d
		m.setze_bild(0); m.drehe({"ruecken": 2.62, "beine": -.7, "arme": -.35}.get(p, -.5)); var y: float = {"kopf": 1.66, "gesicht": 1.66, "koerper": 1.15, "arme": 1.02, "beine": .42, "ruecken": 1.15}[p]; c.size = {"kopf": .75, "gesicht": .5}.get(p, 1.7); var z := Vector3(0, y, 0); c.look_at_from_position(z + Vector3(0, .7, 3), z); m.schattenfeld(z, c.size * 1.3); m.setze("schatten_an", 1.0)
		for j in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; v.get_texture().get_image().save_png("/tmp/sym/%s.png" % d)
	print("BILD symbole")
