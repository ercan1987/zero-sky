class_name Moebel extends Node2D
## Alles, was auf der Karte steht: Regale, Autos, Laternen, Betten. Man kann es ansehen, und in vieles hineinsehen.
## Die Datei karten/<ort>.moebel entsteht mit werkzeuge/moebel (aus demselben Bauplan wie das Bild).

var karte: Karte
var d: Array = []           # je Moebel ein Dictionary
var _b: PackedByteArray
var _bilder := {}
var safes := {}             # nr -> true
var hinweise := {}          # nr -> nr des Safes, dessen Zahl hier steht
var merk := {}              # nr -> Eintrag aus Merkwuerdig
var _an := {}               # nr -> MeshInstance/Sprite

static func da(o: String) -> bool: return FileAccess.file_exists("res://karten/%s.moebel" % o)

func lade(k: Karte) -> void:
	karte = k; z_index = 0
	if not da(k.ort): return
	var r := FileAccess.get_file_as_bytes("res://karten/%s.moebel" % k.ort).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var l := r.decode_u32(0); var j: Dictionary = JSON.parse_string(r.slice(4, 4 + l).get_string_from_utf8()); _b = r.slice(4 + l)
	for e: Array in j.d:
		var z := Vector2i(floori(e[1]), floori(e[2])); var m := {"nr": d.size(), "art": str(j.arten[int(e[0])]), "zelle": z, "z0": float(e[3]), "z1": float(e[4]), "px": Rect2i(e[5], e[6], e[7], e[8]), "ab": int(e[9]), "innen": int(e[10]) == 1, "gr": maxf(e[11], e[12])}
		m["r"] = Rect2(m.px.position * 4, m.px.size * 4); m["haus"] = _haus(z, Vector2(e[1], e[2]))
		d.append(m)
	# Gleiche Dinge nebeneinander sollen Verschiedenes erzaehlen
	var je := {}
	for m: Dictionary in d: je.get_or_add(m.art, []).append(m)
	for a: String in je:
		var li: Array = je[a]; li.sort_custom(func(x, y): return hash(str(x.nr * 7919) + karte.ort) < hash(str(y.nr * 7919) + karte.ort))
		for i in li.size(): li[i]["folge"] = i

## Erst wenn die Leute und Dinge stehen: Safes, ihre Zahlen und die Merkwuerdigkeiten
func richte_ein() -> void:
	var r := RandomNumberGenerator.new(); r.seed = absi(hash("safes%s%d" % [karte.ort, Spiel.keim]))
	if karte.stadt:
		var l: Array = d.filter(func(m): return m.art in ["regal", "buecherregal", "schrank", "gemaelde"] and m.haus > 0 and m.z0 < 2.0 and erreichbar(m)); var belegt := {}
		for i in 60:
			if safes.size() >= (6 if karte.ort == "alex" else 4) or l.is_empty(): break
			var m: Dictionary = l[r.randi_range(0, l.size() - 1)]
			if safes.has(m.nr) or belegt.has(m.haus): continue
			var wo: Array = d.filter(func(x): return x.haus == m.haus and x.nr != m.nr and not safes.has(x.nr) and not hinweise.has(x.nr) and x.z0 < 2.0 and not x.art in ["leuchtschrift", "katze", "feuer", "antenne", "schuessel", "gemaelde"] and erreichbar(x))
			if wo.size() < 2: continue
			safes[m.nr] = true; belegt[m.haus] = true; hinweise[wo[r.randi_range(0, wo.size() - 1)].nr] = m.nr
	merk = Merkwuerdig.verteile(self)

## Wo man sich hinstellt: das naechste freie Feld auf der richtigen Seite der Wand
func platz(m: Dictionary, frei := false) -> Vector2i:
	if m.has("platz") and not frei: return m.platz
	var best := Vector2i(-1, -1); var bd := 1e9; var w := ceili(weite(m))
	for j in range(-w, w + 1): for i in range(-w, w + 1):
		var z: Vector2i = (m.zelle as Vector2i) + Vector2i(i, j); var a := Vector2(i, j).length()
		if a > weite(m) or not karte.begehbar(z) or (karte.stadt and karte.haus_bei(z) != m.haus) or (frei and karte.figur_auf(z, karte.strippe) != null): continue
		a += Karte.abstand(z, karte.strippe.zelle) * .05 if frei else 0.0
		if a < bd and karte.erreichbar(karte.strippe.zelle, z): bd = a; best = z
	if not frei: m["platz"] = best
	return best

## Kommt man nah genug heran? Grosse Dinge zaehlen mit ihrer halben Breite
func weite(m: Dictionary) -> float: return 2.4 + m.gr * .5
func erreichbar(m: Dictionary) -> bool:
	if m.has("err"): return m.err
	m["err"] = platz(m).x >= 0; return m.err


## Moebel stehen an der Wand, ihr Mittelpunkt kann schon in der Mauer liegen
func _haus(z: Vector2i, _p: Vector2) -> int:
	for v: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
		var h := karte.haus_bei(z + v)
		if h > 0: return h
	return 0

func punkt(m: Dictionary, p: Vector2) -> bool:
	var q := Vector2i((p / 4.0).floor()) - (m.px as Rect2i).position; var g: Vector2i = m.px.size
	if q.x < 0 or q.y < 0 or q.x >= g.x or q.y >= g.y: return false
	var i := q.y * g.x + q.x; return _b[m.ab + (i >> 3)] >> (i & 7) & 1 == 1

## Ist es gerade zu sehen? Was drinnen steht, nur bei offenem Dach
func sichtbar(m: Dictionary) -> bool:
	if karte.stadt == null: return true
	if not m.innen: return true
	return m.haus > 0 and (m.haus == karte.stadt.haus or m.haus == karte.stadt.zweit)

func bei(p: Vector2, nur_behaelter := false) -> int:
	var best := -1; var bw := 1e9
	for m: Dictionary in d:
		if not m.r.grow(6).has_point(p) or not sichtbar(m) or (nur_behaelter and not Beute.behaelter(m)): continue
		var gut := punkt(m, p)
		if not gut and m.px.size.x * m.px.size.y < 260: gut = punkt(m, p + Vector2(5, 0)) or punkt(m, p - Vector2(5, 0)) or punkt(m, p + Vector2(0, 5)) or punkt(m, p - Vector2(0, 5))
		if not gut: continue
		var w: float = m.px.size.x * m.px.size.y # Kleines liegt auf Grossem
		if w < bw: bw = w; best = m.nr
	return best

func oben(m: Dictionary) -> Vector2: return Vector2(m.r.get_center().x, m.r.position.y - 4)

func _bild(m: Dictionary) -> ImageTexture:
	if _bilder.has(m.nr): return _bilder[m.nr]
	var g: Vector2i = m.px.size; var b := PackedByteArray(); b.resize((g.x + 4) * (g.y + 4))
	for y in g.y: for x in g.x:
		var i := y * g.x + x
		if _b[m.ab + (i >> 3)] >> (i & 7) & 1: b[(y + 2) * (g.x + 4) + x + 2] = 255
	var t := ImageTexture.create_from_image(Image.create_from_data(g.x + 4, g.y + 4, false, Image.FORMAT_L8, b)); _bilder[m.nr] = t; return t

## Umrisse zeigen: {nr: [Farbe, Staerke, Fuellung]}
func zeige(w: Dictionary) -> void:
	for n: int in _an.keys():
		if not w.has(n): _an[n].queue_free(); _an.erase(n)
	for n: int in w:
		var s: Sprite2D
		if _an.has(n): s = _an[n]
		else:
			s = Sprite2D.new(); s.texture = _bild(d[n]); s.centered = false; s.scale = Vector2(4, 4); s.position = d[n].r.position - Vector2(8, 8); s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			var mt := ShaderMaterial.new(); mt.shader = load("res://shader/moebel.gdshader"); mt.set_shader_parameter("maske", s.texture); s.material = mt; add_child(s); _an[n] = s
		var x: ShaderMaterial = s.material; x.set_shader_parameter("farbe", w[n][0]); x.set_shader_parameter("staerke", w[n][1]); x.set_shader_parameter("fuellung", w[n][2])
