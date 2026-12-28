extends SceneTree
## Baut je Stadt ein Datenpaket nach docs/staedte. Aufruf: godot --headless --path . -s werkzeuge/pakete.gd
func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/staedte"))
	var summe := 0; var alle := {}; var orte := ["newyork", "london", "paris", "istanbul", "kairo", "dubai", "mumbai", "shanghai", "tokio", "rio"]
	for o in orte: alle.merge(Umland.stadt(o).FIGUREN)
	alle.merge(Folgen.FIGUREN); alle.merge(Alexander.AKTLEUTE); alle["kalle"] = Alexander.FIGUREN.kalle; alle["abholer"] = Alexander.NACHTLEUTE.abholer; alle["intendantin"] = {"bild": "intendantin_0", "por": "intendantin_da"}
	for i in Alexander.CREWORT.values(): alle[i] = {"bild": i + "_0", "por": i}
	for o in orte:
		var c: Dictionary = Umland.stadt(o)
		summe += _paket(o, o, c, c.BESETZUNG, c.DINGE, alle, orte)
		for v: String in c.get("VIERTEL", {}): summe += _paket(v, o, c, c.VIERTEL[v].BESETZUNG, c.VIERTEL[v].DINGE, alle, orte)
	summe += _stimmen("berlin"); summe += _alex(); summe += _sterben(); summe += _kleider()
	summe += _paket("see", "", {"DIALOGDINGE": {}}, {}, {}, alle, orte)
	summe += _paket("hausstille", "", {"DIALOGDINGE": {}}, {}, {}, alle, orte)
	for b in ["pip_0", "zehn_0", "kira_3"]: if not _im_hauptpaket(b): printerr("FEHLT im Hauptpaket: Begleiter ", b)
	print("Pakete zusammen ", summe / 1048576, " MB"); quit()

## Ein Paket je Karte: Bild, Tiefe, alle, die dort stehen oder zu Gast sein koennen, und die Bilder der Dinge
func _paket(v: String, o: String, c: Dictionary, besetzung: Dictionary, dinge: Dictionary, alle: Dictionary, orte: Array) -> int:
		var roh := ["szenen/karten/%s.tscn" % v, "karten/%s.json" % v]; var bilder := ["karten/%s.webp" % v, "karten/%s_tiefe.webp" % v, "karten/%s_dinge.webp" % v]; var leute: Array = []
		for i in besetzung.values(): _dazu(leute, i)
		for a in orte: # Gaeste aus anderen Staedten
			for g in Umland.stadt(a).get("GAST", {}).get(v, {}).values(): _dazu(leute, g[0])
		for g in Folgen.GAST.get(v, {}).values(): _dazu(leute, g[0])
		if Alexander.CREWORT.has(v): _dazu(leute, Alexander.CREWORT[v])
		if v == "hausstille": for g in Alexander.HAUSLEUTE: _dazu(leute, g)
		if v == "see": for g in ["abholer", "abholer_zwei"]: _dazu(leute, g)
		if v == o:
			for m in ["musik", "klang"]: if FileAccess.file_exists("res://audio/%s_%s.ogg.import" % [m, o]): bilder.append("audio/%s_%s.ogg" % [m, o])
		for i: String in leute:
			for b: String in [alle[i].bild, alle[i].get("bildk", "")]:
				if b == "": continue
				if _im_hauptpaket(b): continue
				if FileAccess.file_exists("res://figuren/%s.webp" % b): _dazu(roh, "figuren/%s.json" % b); _dazu(bilder, "figuren/%s.webp" % b)
				elif not FileAccess.file_exists("res://figuren/%s.png" % b): printerr("FEHLT Figur ", b)
			var p: String = alle[i].get("por", "")
			if p != "" and FileAccess.file_exists("res://portraits/%s.webp" % p): _dazu(bilder, "portraits/%s.webp" % p)
		for m in c.DIALOGDINGE: if dinge.has(m) and FileAccess.file_exists("res://portraits/%s.webp" % c.DIALOGDINGE[m]): _dazu(bilder, "portraits/%s.webp" % c.DIALOGDINGE[m])
		if FileAccess.file_exists("res://karten/%s.stadt" % v): roh = roh.filter(func(f): return not "karten/" in f); bilder.erase("karten/%s_dinge.webp" % v) # grosse Stadt aus Kacheln
		var k := PCKPacker.new(); var ziel := ProjectSettings.globalize_path("res://docs/staedte/%s.stadt" % v); k.pck_start(ziel)
		for f: String in roh: _pack(k, "res://" + f)
		for f: String in bilder:
			var im := "res://" + f + ".import"; var cf := ConfigFile.new()
			if cf.load(im) != OK: printerr("FEHLT ", im); continue
			_pack(k, im)
			for d in cf.get_value("deps", "dest_files", []): _pack(k, d)
		if FileAccess.file_exists("res://karten/%s.moebel" % v): _pack(k, "res://karten/%s.moebel" % v)
		if FileAccess.file_exists("res://karten/%s.stadt" % v): _pack(k, "res://karten/%s.stadt" % v)
		k.flush(); var gr := FileAccess.open(ziel, FileAccess.READ).get_length(); print(v, " ", gr / 1024, " KB, ", roh.size() + bilder.size(), " Dateien"); return gr

## Der grosse Alexanderplatz mit allen, die nur dort leben
func _alex() -> int:
	var k := PCKPacker.new(); var ziel := ProjectSettings.globalize_path("res://docs/staedte/alex.stadt"); k.pck_start(ziel)
	var bilder: Array = []
	var alle := Alexander.FIGUREN.merged(Alexander.NACHTLEUTE).merged(Alexander.AKTLEUTE)
	for i: String in alle:
		var d: Dictionary = alle[i]
		if not _im_hauptpaket(d.bild): _dazu(bilder, "figuren/%s.webp" % d.bild)
		if FileAccess.file_exists("res://portraits/%s.webp" % d.get("por", "-")): _dazu(bilder, "portraits/%s.webp" % d.por)
	for p in ["lore", "intendantin"]: _dazu(bilder, "portraits/%s.webp" % p)
	for f: String in bilder:
		if f.begins_with("figuren/"): _pack(k, "res://" + f.replace(".webp", ".json"))
		var cf := ConfigFile.new(); if cf.load("res://" + f + ".import") != OK: printerr("FEHLT ", f); continue
		_pack(k, "res://" + f + ".import"); for d in cf.get_value("deps", "dest_files", []): _pack(k, d)
	_pack(k, "res://karten/alex.stadt") # zuletzt: seine Anwesenheit heisst, dass alles da ist
	k.flush(); var gr := FileAccess.open(ziel, FileAccess.READ).get_length(); print("alex ", gr / 1024, " KB, ", bilder.size(), " Bilder"); return gr

## Alle Sterbebilder (figuren/*_t) in einem Paket, das im Hintergrund kommt
func _sterben() -> int:
	var k := PCKPacker.new(); var ziel := ProjectSettings.globalize_path("res://docs/staedte/sterben.stadt"); k.pck_start(ziel); var n := 0
	for f in DirAccess.get_files_at("res://figuren"):
		if not f.ends_with("_t.webp"): continue
		var cf := ConfigFile.new(); if cf.load("res://figuren/" + f + ".import") != OK: printerr("FEHLT ", f); continue
		_pack(k, "res://figuren/" + f.replace(".webp", ".json")); _pack(k, "res://figuren/" + f + ".import"); n += 1
		for d in cf.get_value("deps", "dest_files", []): _pack(k, d)
	k.flush(); var gr := FileAccess.open(ziel, FileAccess.READ).get_length(); print("Sterben ", gr / 1024, " KB, ", n, " Figuren"); return gr

## Alles zum Anziehen als 3D-Modell
func _kleider() -> int:
	var k := PCKPacker.new(); var ziel := ProjectSettings.globalize_path("res://docs/staedte/kleider.stadt"); k.pck_start(ziel); var n := 0
	for f in DirAccess.get_files_at("res://strippe3d/t"): _pack(k, "res://strippe3d/t/" + f); n += 1
	k.flush(); var gr := FileAccess.open(ziel, FileAccess.READ).get_length(); print("Kleider ", gr / 1024, " KB, ", n, " Dateien"); return gr

## Alle Aufnahmen einer Stadt in einem Paket
func _stimmen(o: String) -> int:
	var k := PCKPacker.new(); var ziel := ProjectSettings.globalize_path("res://docs/staedte/stimmen_%s.stadt" % o); k.pck_start(ziel); var n := 0
	for f in DirAccess.get_files_at("res://stimmen/" + o): _pack(k, "res://stimmen/%s/%s" % [o, f]); n += 1
	k.flush(); var gr := FileAccess.open(ziel, FileAccess.READ).get_length(); print("Stimmen ", o, " ", gr / 1024, " KB, ", n, " Dateien"); return gr

func _dazu(l: Array, f: String) -> void: if not f in l: l.append(f)
func _pack(k: PCKPacker, f: String) -> void:
	if not FileAccess.file_exists(f): printerr("FEHLT ", f); return
	k.add_file(f, ProjectSettings.globalize_path(f))

## Berliner und Begleiter liegen im Hauptpaket: alles, was die Exportregeln nicht ausnehmen
func _im_hauptpaket(b: String) -> bool:
	if FileAccess.file_exists("res://figuren/%s.png" % b): return true
	return FileAccess.file_exists("res://figuren/%s.webp" % b) and not FileAccess.get_file_as_string("res://export_presets.cfg").contains("figuren/%s.webp" % b)
