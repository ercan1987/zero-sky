class_name Umland extends RefCounted
## Je Stadt bis zu drei Dateien uebereinander: skripte/staedte (die alte Geschichte), skripte/umland (die Nebenkarten) und skripte/gross (die grosse Stadt).
## Zusaetzliche Eintraege in den oberen Lagen: FRAGEN (neue Antworten fuer Leute, die schon da waren), MEINUNG (was die Begleiter sagen), NACHKLANG (Nachsatz im Ende)

static var _merk := {}

static func stadt(o: String) -> Dictionary:
	if _merk.has(o): return _merk[o]
	var c: Dictionary = (load("res://skripte/staedte/%s.gd" % o) as GDScript).get_script_constant_map().duplicate()
	for lage in ["umland", "gross"]:
		var p := "res://skripte/%s/%s.gd" % [lage, o]
		if ResourceLoader.exists(p): _darueber(c, (load(p) as GDScript).get_script_constant_map())
	_merk[o] = c; return c

static func _darueber(c: Dictionary, u: Dictionary) -> void:
	for k: String in u:
		if u[k] is Array: c[k] = c.get(k, []) + u[k] if k in ["NACHKLANG", "WEGWEISER"] else u[k]; continue
		var m: Dictionary = c.get(k, {}).duplicate(); c[k] = m
		for i in u[k]:
			match k:
				"SPRUECHE", "START": m[i] = u[k][i] + m.get(i, [])
				"FRAGEN":
					var alt: Dictionary = m.get(i, {}); var an: Dictionary = alt.get("an", {}).duplicate(); var neu: Dictionary = alt.get("neu", {}).duplicate()
					for n in u[k][i].get("an", {}): an[n] = an.get(n, []) + u[k][i].an[n]
					neu.merge(u[k][i].get("neu", {}), true); m[i] = {"an": an, "neu": neu}
				_: m[i] = u[k][i]
