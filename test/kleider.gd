extends Node
## Schaubilder der Kleidung: kleider.tscn -- blatt | symbole
const S := [["kapuze", "maske", "oelzeug", "wickel", "gummistiefel", "seesack"], ["helm", "zielvisier", "kette", "schienen", "knie", "rueckenakku"], ["exohelm", "", "taucher", "exofaust", "exobeine", "gestell"], ["kupferhelm", "", "tauchanzug", "wickel", "bleischuhe", ""], ["geisterkapuze", "nachtauge", "mantel", "tastfinger", "sprungsohlen", "tarnumhang"], ["exohelm", "", "bastion", "exofaust", "exobeine", ""], ["kupferhelm", "", "panzer3", "schienen", "bleischuhe", ""]]
func _ready():
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; var a := OS.get_cmdline_user_args(); var P := Tracht.PLAETZE.keys(); var K = Spiegel.KOEPFE
	if a.size() > 0 and a[0] == "symbole": await symbole(); get_tree().quit(); return
	if a.size() > 0 and a[0] == "waffen": await waffen(a[1] if a.size() > 1 else "m"); get_tree().quit(); return
	if a.size() > 0 and a[0] == "waffensymbole": await waffensymbole(); get_tree().quit(); return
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

## Jede neue Waffe in der Hand: stehend und beim Zuschlagen
func waffen(g: String) -> void:
	for t in range(int(OS.get_cmdline_user_args()[3]), int(OS.get_cmdline_user_args()[3]) + 1):
		var c := Control.new(); c.size = Vector2(1920, 900); add_child(c); var h := ColorRect.new(); h.color = Color("39424d"); h.size = c.size; c.add_child(h); var l := Strippe3D.EIGENE.slice(t * 4, t * 4 + 4)
		for i in l.size(): for b in [int(OS.get_cmdline_user_args()[2])]:
			var s := Strippenblick.new(); s.still = true; s.drehbar = false; s.m.trage({}); s.m.zeige(Spiegel.KOEPFE[g][0][1], ""); s.m.setze_waffe(Strippe3D.WAFFEN[int(Daten.GEGENSTAENDE[l[i]].spr)], l[i]); s._dreh = -.75 if b == 0 else .55; s.nah(0.0); s.mindestbreite = .9; s.position = Vector2(480 * i, 0); s.size = Vector2(480, 900); c.add_child(s); s.set_meta("b", b)
		for j in 12: await get_tree().process_frame; print("bild ", j)
		for s in c.get_children(): if s is Strippenblick and s.get_meta("b") == 1: s.m.setze_bild(Strippe3D.ERSTES[2] + 3)
		for j in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("/tmp/k_w%s%d_%s.jpg" % [g, t, OS.get_cmdline_user_args()[2]], .9); print("BILD w", t); c.queue_free(); await get_tree().process_frame

## Waffen und Wurfsachen einzeln, die lange Seite schraeg im Bild: /tmp/sym/<ding>.png
func waffensymbole() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/sym"); var v := SubViewport.new(); v.size = Vector2i(1000, 1000); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var m := Strippe3D.new(); v.add_child(m); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.cull_mask = 1; c.near = .05; c.far = 9; v.add_child(c); m.zeige(Spiegel.KOEPFE.m[0][1], ""); m.setze_waffe("haken", "messer"); m.setze_bild(0)
	var nur: Array = Implantate.WERT.keys().map(func(t): return "i_" + t).filter(func(d): return ResourceLoader.exists("res://strippe3d/t/m_w_%s.res" % d)) if OS.get_cmdline_user_args().size() > 1 else Strippe3D.EIGENE + Waffen.REZEPTE.keys() + ["haken", "axt", "nagler", "harpune", "pistole"]
	for d: String in nur:
		var tn := "tr_w_" + d if d in Strippe3D.EIGENE or d in Waffen.REZEPTE or d.begins_with("i_") else "waffe_%s_v" % Strippe3D.WAFFEN[int(Daten.GEGENSTAENDE[d].spr)]
		if tn.begins_with("tr_") and not m._lade_tracht("w_" + d): print("ERROR fehlt ", d); continue
		for n in m._teile: for i in m._teile[n]: i.visible = n == tn
		m._teile[tn][0].material_override.set_shader_parameter("verschleiss", .5); m.setze("knochen", m.bildtex(m.D.bewegung["haken"].m)); m.drehe(0)
		# Lage der Waffe im ersten Bild des Griffs: Netzpunkte ueber das Handgelenk mitnehmen
		var w: String = {"faust": "haken"}.get(Strippe3D.WAFFEN.get(int(Daten.GEGENSTAENDE[d].get("spr", 1)), "haken"), Strippe3D.WAFFEN.get(int(Daten.GEGENSTAENDE[d].get("spr", 1)), "haken")); m.setze("knochen", m.bildtex(m.D.bewegung[w].m)); var f: PackedFloat32Array = m.D.bewegung[w].m.get_data().to_float32_array(); var o: int = m.D.namen.find("wrist.R") * 12
		var K := Transform3D(Vector3(f[o], f[o + 4], f[o + 8]), Vector3(f[o + 1], f[o + 5], f[o + 9]), Vector3(f[o + 2], f[o + 6], f[o + 10]), Vector3(f[o + 3], f[o + 7], f[o + 11])); var P: PackedVector3Array = m._teile[tn][0].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]; var mi := Vector3.ZERO; var Q := []
		for p in P: var q := K * p; Q.append(Vector3(q.x, q.z, -q.y)); mi += Q[-1]
		mi /= P.size(); var a := Vector3(1, .3, .2).normalized()
		for r in 40: # laengste Richtung
			var s := Vector3.ZERO
			for i in range(0, Q.size(), 5): s += (Q[i] - mi) * (Q[i] - mi).dot(a)
			a = s.normalized()
		var b := Vector3(.2, .9, .4); b = (b - a * a.dot(b)).normalized()
		for r in 40:
			var s := Vector3.ZERO
			for i in range(0, Q.size(), 5): var e: Vector3 = Q[i] - mi; e -= a * a.dot(e); s += e * e.dot(b)
			b = s.normalized()
		if (a.y < 0) != (d in ["brandflasche", "rauchdose", "nagelbombe", "schockkugel"]): a = -a
		var blick := a.cross(b).normalized(); if d in Waffen.REZEPTE or d.begins_with("i_") or d in ["schlagring", "schockfaust", "kolbenfaust"]: blick = (blick + b * .5 + a * .35).normalized()
		if blick.dot(Vector3(0, 0, 1)) < 0 and not d in Waffen.REZEPTE: blick = -blick
		var auf := (a + b * (1.0 if b.y > 0 else -1.0) * (.8 if not d in Waffen.REZEPTE else .25)).normalized(); auf = (auf - blick * blick.dot(auf)).normalized(); var weit := 0.0; var re := auf.cross(blick)
		var lo := Vector2(9, 9); var hi := -lo
		for q: Vector3 in Q: var x := Vector2((q - mi).dot(re), (q - mi).dot(auf)); lo = lo.min(x); hi = hi.max(x)
		mi += re * (lo.x + hi.x) / 2 + auf * (lo.y + hi.y) / 2; weit = maxf(hi.x - lo.x, hi.y - lo.y); c.size = weit * 1.7; c.global_transform = Transform3D(Basis(re, auf, blick), mi + blick * 3)
		for j in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; v.get_texture().get_image().save_png("/tmp/sym/%s.png" % d)
	print("BILD waffensymbole")
