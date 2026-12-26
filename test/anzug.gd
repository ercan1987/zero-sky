extends Node
## Schaubilder der Hauptfigur fuer Konzept und Pruefung: Koerper, Ruecken, Haltungen, Kleidung
func _ready():
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; var K = Spiegel.KOEPFE
	var h := func(i): return Aussehen.HALTUNGEN[i][1]
	await blatt("figuren", 1800, 900, [[K.m[0][1], -.35], [K.m[0][1], 2.75], [K.w[0][1], .35], [K.w[0][1], -2.6]], 0.0)
	var l := []
	for i in 5: var a: Dictionary = K.w[2][1].duplicate(true) if i % 2 else K.m[3][1].duplicate(true); a.haltung = h.call(i); l.append([a, -1.0 if i != 4 else -.3])
	await blatt("haltung", 1800, 800, l, 0.0)
	await blatt("koepfe", 1800, 640, [[K.m[4][1], -.3], [K.w[1][1], .3], [K.m[1][1], -.3], [K.w[3][1], .3], [K.m[5][1], -.3], [K.w[5][1], .3]], .97)
	var e: Dictionary = Spiel.ALTES_AUSSEHEN.duplicate(true); await blatt("vergleich", 1500, 900, [[K.m[0][1], -.3], [K.m[0][1].merged({"kleidung": "erde", "dreck": .7}), -.3], [e, -.3]], 0.0)
	get_tree().quit()
func blatt(n: String, b: int, hh: int, l: Array, nah: float) -> void:
	var c := Control.new(); c.size = Vector2(b, hh); add_child(c); var g := TextureRect.new(); g.texture = load("res://strippe3d/hinten.png"); g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.size = c.size; g.modulate = Color(.5, .55, .62); c.add_child(g)
	for i in l.size():
		var s := Strippenblick.new(); s.still = nah > .5; s.drehbar = false; s.m.zeige(l[i][0], ""); s._dreh = l[i][1]; s.nah(nah); s.mindestbreite = .36; s.position = Vector2(b / l.size() * i, 0); s.size = Vector2(b / l.size(), hh); c.add_child(s)
	for j in 12: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.crop(b, hh); im.save_png("/tmp/a_%s.png" % n); print("BILD ", n); c.queue_free(); await get_tree().process_frame
