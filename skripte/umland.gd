class_name Umland extends RefCounted
## Das Umland der Staedte: je Stadt eine weitere Datei in skripte/umland, die ueber die Stadtdatei gelegt wird.
## Zusaetzliche Eintraege dort: FRAGEN (neue Antworten fuer Leute, die schon da waren), MEINUNG (was die Begleiter sagen), NACHKLANG (Nachsatz im Ende)

static var _merk := {}

static func stadt(o: String) -> Dictionary:
	if _merk.has(o): return _merk[o]
	var c: Dictionary = (load("res://skripte/staedte/%s.gd" % o) as GDScript).get_script_constant_map().duplicate()
	var p := "res://skripte/umland/%s.gd" % o
	if ResourceLoader.exists(p):
		var u: Dictionary = (load(p) as GDScript).get_script_constant_map()
		for k: String in u:
			if u[k] is Array: c[k] = u[k]; continue
			var m: Dictionary = c.get(k, {}).duplicate(); c[k] = m
			for i in u[k]:
				match k:
					"SPRUECHE": m[i] = u[k][i] + m.get(i, [])
					"START": m[i] = u[k][i] + m.get(i, [])
					_: m[i] = u[k][i]
	_merk[o] = c; return c
