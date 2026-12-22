extends SceneTree
## Baut je Stadt ein Datenpaket nach docs/staedte. Aufruf: godot --headless --path . -s werkzeuge/pakete.gd
func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/staedte"))
	var summe := 0
	for o in ["newyork", "london", "paris", "istanbul", "kairo", "dubai", "mumbai", "shanghai", "tokio", "rio"]:
		var c: Dictionary = (load("res://skripte/staedte/%s.gd" % o) as GDScript).get_script_constant_map()
		var roh := ["szenen/karten/%s.tscn" % o, "karten/%s.json" % o]; var bilder := ["karten/%s.webp" % o, "karten/%s_tiefe.webp" % o, "karten/%s_dinge.webp" % o]
		for i: String in c.FIGUREN:
			var b: String = c.FIGUREN[i].bild
			if FileAccess.file_exists("res://figuren/%s.webp" % b): _dazu(roh, "figuren/%s.json" % b); _dazu(bilder, "figuren/%s.webp" % b)
			elif not FileAccess.file_exists("res://figuren/%s.png" % b): printerr("FEHLT Figur ", b)
			var p: String = c.FIGUREN[i].get("por", "")
			if p != "": _dazu(bilder, "portraits/%s.webp" % p)
		for d in c.DIALOGDINGE.values(): if FileAccess.file_exists("res://portraits/%s.webp" % d): _dazu(bilder, "portraits/%s.webp" % d)
		var k := PCKPacker.new(); var ziel := ProjectSettings.globalize_path("res://docs/staedte/%s.stadt" % o); k.pck_start(ziel)
		for f: String in roh: _pack(k, "res://" + f)
		for f: String in bilder:
			var im := "res://" + f + ".import"; var cf := ConfigFile.new()
			if cf.load(im) != OK: printerr("FEHLT ", im); continue
			_pack(k, im)
			for d in cf.get_value("deps", "dest_files", []): _pack(k, d)
		k.flush(); var gr := FileAccess.open(ziel, FileAccess.READ).get_length(); summe += gr; print(o, " ", gr / 1024, " KB, ", roh.size() + bilder.size(), " Dateien")
	print("Pakete zusammen ", summe / 1048576, " MB"); quit()

func _dazu(l: Array, f: String) -> void: if not f in l: l.append(f)
func _pack(k: PCKPacker, f: String) -> void:
	if not FileAccess.file_exists(f): printerr("FEHLT ", f); return
	k.add_file(f, ProjectSettings.globalize_path(f))
