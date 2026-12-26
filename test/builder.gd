extends Node
var H
func bild(n: String, w := 8) -> void:
	for j in w: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/b_%s.png" % n); print("BILD ", n)
func _ready():
	H = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate(); add_child(H)
	for j in 5: await get_tree().process_frame
	Spiel.aussehen = {}; H.erstelle(); H.blende.color.a = 0
	var s: Spiegel = H.fenster; await bild("1person")
	for t in ["Gesicht", "Haare", "Haltung", "Narben"]:
		s._oeffne(t); s.blick.nah(s.REITER[t], true)
		if t == "Haare": s._setze("frisur", 7); s._setze("haarfarbe", 8)
		if t == "Narben": s._setze("narben", [1, 3])
		if t == "Haltung": s._setze("haltung", Aussehen.HALTUNGEN[2][1].duplicate())
		await bild("2" + t)
		if t == "Narben": s._oeffne("Person"); s._nimm(Spiegel.KOEPFE["w"][2][1]); s._oeffne("Haare"); s.blick.nah(.9, true); await bild("2Frau")
	Spiel.aussehen = s.a.duplicate(true); H.werte(); var e = H.fenster; e._vor({"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, ["schiessen", "schleichen"], "windleser"); e._blick.nah(.72, true); await bild("3werte"); e._start()
	for j in 200:
		await get_tree().process_frame
		if H.fenster is Schlussbilder: break
	H._raeume(); H.reise_an("alex"); H.blende.color.a = 0; await bild("4karte", 30)
	H.karte.strippe.richtung = 1; Spiel.inv["nagler"] = 1; Spiel.waffe = "nagler"; H.karte.kleide_an(); H.karte.strippe.spiele(2); await bild("5schuss", 4)
	H.oeffne(Bogen.neu(H)); await bild("6bogen", 10)
	get_tree().quit()
