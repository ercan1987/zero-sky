class_name Strippe3D extends Node3D
## Das 3D-Modell der Spielfigur. Baut sich aus dem Aussehen (Dictionary) zusammen; steht im Figuren-Builder, laeuft auf der Karte und liefert das Portraet.

const P := "res://strippe3d/"
const WAFFEN := {0: "faust", 1: "haken", 2: "stange", 3: "harpune", 4: "pistole", 5: "axt", 7: "nadler"}
const TEMPO := [5.0, 15.0, 14.0, 8.0, 12.0]
const BILDER := [6, 10, 8, 3, 8]
const ERSTES := [0, 6, 16, 24, 27]
const LICHT := Vector3(-2.4, 3.4, 2.2)
static var _daten := {}
static var _tex := {}
var aus := {}
var waffe := "haken"
var _g := ""
var D: Strippendaten
var _teile := {}          # Name -> [MeshInstance3D, Schattenbild]
var _mats := []           # alle Materialien
var _haare := {}
var _form := PackedVector3Array()
var _formn := PackedVector3Array()
var _fd: ImageTexture
var _fn: ImageTexture
var _stand := {}
var _sv: SubViewport
var _sk: Camera3D
var _drehung := Node3D.new()
var _boden: MeshInstance3D
var _schatten_neu := true

static func daten(g: String) -> Strippendaten:
	if not _daten.has(g): _daten[g] = load(P + g + ".res")
	return _daten[g]
static func tex(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load(P + n + ".png")
	return _tex[n]
static func bildtex(i: Image) -> ImageTexture:
	if not _tex.has(i): _tex[i] = ImageTexture.create_from_image(i)
	return _tex[i]

func _init() -> void:
	add_child(_drehung)
	_sv = SubViewport.new(); _sv.size = Vector2i(1024, 1024); _sv.transparent_bg = true; _sv.render_target_update_mode = SubViewport.UPDATE_DISABLED; _sv.msaa_3d = Viewport.MSAA_DISABLED; _sv.positional_shadow_atlas_size = 0
	_sk = Camera3D.new(); _sk.projection = Camera3D.PROJECTION_ORTHOGONAL; _sk.cull_mask = 2; _sk.near = .1; _sk.far = 6.1; _sv.add_child(_sk); add_child(_sv)

func _ready() -> void:
	schattenfeld(Vector3(0, .95, 0), 2.5)

## Ausschnitt der Schattenkarte: fuer Nahaufnahmen enger und damit schaerfer
func schattenfeld(mitte: Vector3, gr: float) -> void:
	var l := LICHT.normalized(); _sk.size = gr; _sk.transform = Transform3D(Basis(), mitte + l * 3.0).looking_at(mitte, Vector3.UP)
	var pr := Projection(Vector4(2 / gr, 0, 0, 0), Vector4(0, 2 / gr, 0, 0), Vector4(0, 0, -1.0 / 6.0, 0), Vector4(0, 0, -.1 / 6.0, 1))
	var m := pr * Projection(_sk.transform.affine_inverse())
	for x in _mats: x.set_shader_parameter("schatten_m", m); x.set_shader_parameter("schatten_weich", .020 / gr); x.set_shader_parameter("bias_", gr / 6.0 * .9)
	_stand["schatten_m"] = m; _stand["schatten_weich"] = .020 / gr; _stand["bias_"] = gr / 6.0 * .9; neu_schatten()

func neu_schatten() -> void:
	_sv.render_target_update_mode = SubViewport.UPDATE_ONCE

func _mat(art: int, tiefe := false) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shader/strippe3d%s.gdshader" % ("_boden" if art == 6 else "")); m.set_shader_parameter("art", art); m.set_shader_parameter("nur_tiefe", tiefe); m.set_meta("art", art); _mats.append(m)
	for k in _stand: if not (tiefe and k == "schatten"): m.set_shader_parameter(k, _stand[k])   # WebGL: nie aus dem Bild lesen, in das man gerade zeichnet
	return m
func setze(k: String, v: Variant) -> void:
	_stand[k] = v
	for m in _mats: m.set_shader_parameter(k, v)

func _teil(n: String, netz: Mesh, art: int) -> Array:
	var r := []
	for t in 2:
		var i := MeshInstance3D.new(); i.mesh = netz; i.layers = 2 if t == 1 else 1; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.material_override = _mat(art, t == 1); i.extra_cull_margin = 5; _drehung.add_child(i); r.append(i)
	_teile[n] = r; return r

func _lade(g: String) -> void:
	if g == _g: return
	_g = g; D = daten(g); _mats.clear(); _teile.clear(); _haare.clear()
	for c in _drehung.get_children(): c.queue_free()
	for k in ["kopf", "kopfknochen"]: _stand[k] = D.get(k)
	_form.resize(19200); _formn.resize(19200); _form.fill(Vector3.ZERO); _formn.fill(Vector3.ZERO); _alt = {}
	_hbild = {}; _stand["knochen"] = _knochen(waffe)
	_fd = ImageTexture.create_from_image(Image.create_empty(160, 120, false, Image.FORMAT_RGBF)); _fn = ImageTexture.create_from_image(Image.create_empty(160, 120, false, Image.FORMAT_RGBF)); _stand["form_d"] = _fd; _stand["form_n"] = _fn
	_stand["schatten"] = _sv.get_texture(); _stand["schatten_an"] = 1.0
	for n: String in D.netze:
		var art := 3 if n == "auge" else 4 if n.begins_with("braue") else 2 if n.begins_with("haut") else 0 if n.ends_with("_a") else 1
		var r := _teil(n, D.netze[n], art); var ak: bool = D.netze[n].surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM1 != 0
		for i in r:
			var m: ShaderMaterial = i.material_override; m.set_shader_parameter("am_kopf", ak)
			if art == 0: var at := g + ("_mars" if n.begins_with("mars") else ""); m.set_shader_parameter("bild", tex(at + "_atlas")); m.set_shader_parameter("relief", tex(at + "_normal"))
			elif art == 2: for e in [1, 2, 3]: m.set_shader_parameter("ebene%d" % e, tex("%s_ebene%d" % [g, e]))
			elif art == 4: m.set_shader_parameter("bild", tex(n))
	for h: String in D.haare:
		var x: Dictionary = D.haare[h]; var r := _teil("haar_" + h, D.haarnetz, 5)
		for i in r:
			for k in ["p", "a", "e"]: i.material_override.set_shader_parameter("haar_" + k, bildtex(x[k]))
			i.material_override.set_shader_parameter("haar_n", x.n)

func boden_zeigen() -> void:
	_boden = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(4, 4); _boden.mesh = q; _boden.material_override = _mat(6); _boden.position.y = .002; add_child(_boden)

## Faeuste: dieselbe geschlossene Hand wie beim Messer, nur leer
static func _griff(w: String) -> String: return "haken" if w == "faust" else w
const SOHLE := .022     # so weit steht die Stiefelsohle des Anzugs unter der Fusssohle
var _haltung := {}
var _hbild := {}
## Koerperhaltung: dreht Wirbelsaeule, Hals und Schultern in allen Bewegungsbildern. Die Arme drehen gegen, damit Griffe und Zielrichtung bleiben.
func _knochen(w: String) -> ImageTexture:
	var r := float(_haltung.get("ruecken", 0)); var k := float(_haltung.get("kopf", 0)); var s := float(_haltung.get("stand", 0))
	if D.namen.is_empty() or (absf(r) < .01 and absf(k) < .01 and absf(s) < .01): return bildtex(D.bewegung[_griff(w)].m)
	if _hbild.has(w): return _hbild[w]
	var im: Image = D.bewegung[_griff(w)].m.duplicate(); var f: PackedFloat32Array = im.get_data().to_float32_array(); var n := D.knochen; var hoch := im.get_height(); var br := im.get_width() * 4
	var dreh := {"spine03": Vector3(-r * 7, 0, s * 5), "spine02": Vector3(-r * 5, 0, s * 3), "spine01": Vector3(-r * 5, 0, 0), "neck01": Vector3(r * 7 - k * 8, 0, -s * 4), "head": Vector3(r * 5 - k * 8, 0, -s * 3)}
	var gegen := Basis(Vector3.RIGHT, deg_to_rad(r * 17)); var folge: Array = range(n); var tiefe := func(b: int) -> int:
		var t := 0
		while D.eltern[b] >= 0: b = D.eltern[b]; t += 1
		return t
	folge.sort_custom(func(a, b): return tiefe.call(a) < tiefe.call(b))
	for z in hoch:
		var Q := []; Q.resize(n); var rs := z * br + D.namen.find("spine03") * 12; var R := Basis(Vector3(f[rs], f[rs + 4], f[rs + 8]), Vector3(f[rs + 1], f[rs + 5], f[rs + 9]), Vector3(f[rs + 2], f[rs + 6], f[rs + 10])).orthonormalized()
		for b: int in folge:
			var o := z * br + b * 12; var M := Transform3D(Vector3(f[o], f[o + 4], f[o + 8]), Vector3(f[o + 1], f[o + 5], f[o + 9]), Vector3(f[o + 2], f[o + 6], f[o + 10]), Vector3(f[o + 3], f[o + 7], f[o + 11]))
			var q: Transform3D = Q[D.eltern[b]] if D.eltern[b] >= 0 else Transform3D.IDENTITY; var na := D.namen[b]; var B: Basis; var an := false
			if dreh.has(na): var v: Vector3 = dreh[na]; B = Basis(Vector3.RIGHT, deg_to_rad(v.x)) * Basis(Vector3.UP, deg_to_rad(v.z)); an = true
			elif na.begins_with("upperarm01"): B = gegen; an = true
			if an: # Drehung in den Achsen des Koerpers, um das Gelenk in der jetzigen Lage
				var g := M * D.gelenke[b]; var S := R * B * R.transposed(); q = q * Transform3D(S, g - S * g)
			Q[b] = q; M = q * M
			for a in 3: f[o + a * 4] = M.basis.x[a]; f[o + a * 4 + 1] = M.basis.y[a]; f[o + a * 4 + 2] = M.basis.z[a]; f[o + a * 4 + 3] = M.origin[a]
	_hbild[w] = ImageTexture.create_from_image(Image.create_from_data(im.get_width(), hoch, false, Image.FORMAT_RGBAF, f.to_byte_array())); return _hbild[w]

var _alt := {}
func _regler(k: String, w: float) -> void:
	var v: float = _alt.get(k, 0.0)
	if is_equal_approx(v, w): return
	_alt[k] = w
	for s in ["-", "+"]:
		var a := maxf(0, -v if s == "-" else v); var b := maxf(0, -w if s == "-" else w)
		if a == b or not D.regler.has(k + s): continue
		var r: Dictionary = D.regler[k + s]; var I: PackedInt32Array = r.i; var d: PackedVector3Array = r.d; var n: PackedVector3Array = r.n; var f := b - a
		for i in I.size(): var j := I[i]; _form[j] += d[i] * f; _formn[j] += n[i] * f

const ZU := ["kupferhelm", "exohelm"]     # darunter sieht man vom Kopf nichts mehr
## So viel weiter hinten sitzt der Rucksack ueber dicken Panzern
const DICK := {"taucher": .035, "bastion": .045, "panzer3": .055, "kette": .02, "tauchanzug": .014, "oelzeug": .012, "mantel": .012}
static var _netze := {}
func _lade_tracht(d: String) -> bool:
	if _teile.has("tr_" + d): return true
	var pf := "res://strippe3d/t/%s_%s.res" % [_g, d]
	if not _netze.has(pf):
		if not ResourceLoader.exists(pf): return false # Paket noch unterwegs
		_netze[pf] = load(pf)
	for i in _teil("tr_" + d, _netze[pf], 1): i.material_override.set_shader_parameter("verschleiss", 1.0)
	return true

const HUETE := {"muetze": .088, "kapitaen": .088, "kopftuch": .080}
## Aussehen anwenden: nur was sich aendert, wird neu gerechnet
var _impl: Variant = ""
func zeige(a: Dictionary, impl: Variant = "") -> void:
	_impl = impl
	aus = Aussehen.voll(a); _lade(aus.g)
	for k: String in Aussehen.GESICHT_ALLE: _regler(k, float(aus.gesicht.get(k, 0.0)))
	_regler("alter", clampf((float(aus.alter) - 41.0) / (33.0 if aus.alter > 41 else 19.0), -1, 1)); _regler("afrika", 1.0 if aus.herkunft == "af" else 0.0); _regler("asien", 1.0 if aus.herkunft == "as" else 0.0)
	_fd.update(Image.create_from_data(160, 120, false, Image.FORMAT_RGBF, _form.to_byte_array())); _fn.update(Image.create_from_data(160, 120, false, Image.FORMAT_RGBF, _formn.to_byte_array()))
	setze("statur", float(aus.statur)); setze("groesse", lerpf(.945, 1.055, float(aus.groesse)))
	var anzug: bool = aus.kleidung == "anzug" or _tracht.values().any(func(x): return x != ""); var hut: String = "" if anzug else aus.hut; var an := ["haut_0", "haut_1", "auge", "braue%d" % int(aus.braue)]
	if anzug: an += ["mars_a", "mars_v"]
	else: an += ["hose_a", "mantel_a", "fransen_v", "schuhe_a", "schuhe_v", "handschuh_a", "zeug_a", "zeug_v"]
	if aus.flicken and not anzug: an += ["flicken_a", "flicken_v"]
	if aus.schal and not anzug: an.append("schal_a")
	_drehung.position.y = SOHLE if anzug else 0.0
	if _haltung != aus.haltung: _haltung = aus.haltung.duplicate(); _hbild = {}; setze("knochen", _knochen(waffe))
	var zu := false; var kap := false; var ohne := false # Flaschen und Taschen auf dem Ruecken steckten sonst durch den Stoff
	if anzug:
		var ko: String = _tracht.get("kopf", ""); zu = ko in ZU; ohne = _tracht.get("koerper", "") != "" or _tracht.get("ruecken", "") != ""
		kap = ko != "" and not zu; var dick: String = _tracht.get("koerper", "")
		for p: String in _tracht:
			var d: String = _tracht[p]
			if d == "" or (p == "gesicht" and zu): continue
			if _lade_tracht(d): an.append("tr_" + d)
			if p == "ruecken" and _teile.has("tr_" + d): for i in _teile["tr_" + d]: i.material_override.set_shader_parameter("versatz", Vector3(0, float(DICK.get(dick, 0.0)), 0))
	if ohne: an.erase("mars_v")
	for i in _teile.get("mars_a", []): i.material_override.set_shader_parameter("ohne_tank", ({"m": .114, "w": .082}[_g]) if ohne else 9.0)
	if hut != "": an += [hut + "_a", hut + "_v"]
	for v: String in aus.verband: if not (anzug and v == "verbandarm"): an.append(v + "_v")
	for x in (impl if impl is Array else [impl]): an.append("impl_%s_v" % x)
	an.append_array(_in_hand())
	var fr := 0 if zu else int(aus.frisur); var glatze := fr == 0
	if not glatze: an += ["haar_kurz", "haar_frisur%d" % fr]
	if fr == 5: an.append("frisur5_v")
	if int(aus.bart) > 0 and not zu: an.append("haar_bart%d" % int(aus.bart))
	for n: String in _teile: for i in _teile[n]: i.visible = n in an
	var hf: Color = Color(Aussehen.HAARFARBEN[int(aus.haarfarbe)][1]).srgb_to_linear(); setze("haarfarbe", Vector3(hf.r, hf.g, hf.b))
	# Gefaerbt wird nur, was lang genug ist: Brauen und Stoppeln bleiben, wie sie wachsen
	var natur := hf if int(aus.haarfarbe) < 8 else Color(Aussehen.HAARFARBEN[1][1]).srgb_to_linear(); var nv := Vector3(natur.r, natur.g, natur.b); setze("brauenfarbe", nv); setze("bartfarbe", nv if int(aus.bart) == 1 else Vector3(hf.r, hf.g, hf.b))
	if _teile.has("haar_bart1"): for i in _teile["haar_bart1"]: i.material_override.set_shader_parameter("haarfarbe", nv)
	setze("grau", clampf((float(aus.alter) - 38) / 60.0, 0, .55) if int(aus.haarfarbe) < 6 else 0.0)
	setze("haar_hut", .035 if kap else HUETE.get(hut, 9.0)); setze("haarboden", 0.0 if glatze else (.72 if fr < 3 else .90)); setze("haar_dicke", 1.75 if fr > 2 else 1.35); setze("bartboden", [0.0, .42, .5, .12, .12, .5][int(aus.bart)])
	var jung: bool = aus.alter < 41; var h := "%s_haut_%s_" % [aus.g, aus.herkunft]; var ht: Array = Aussehen.HAUT[aus.herkunft][int(aus.ton)]
	for n in ["haut_0", "haut_1"]: for i in _teile[n]:
		var m: ShaderMaterial = i.material_override; m.set_shader_parameter("bild", tex(h + "m")); m.set_shader_parameter("bild2", tex(h + ("y" if jung else "o"))); m.set_shader_parameter("bild_misch", clampf((41.0 - aus.alter) / 16.0 if jung else (aus.alter - 41.0) / 24.0, 0, 1)); m.set_shader_parameter("hautton", Vector3(ht[0], ht[1], ht[2]))
	setze("dreck", float(aus.dreck)); setze("rotton", lerpf(.08, .35, clampf(float(aus.dreck), 0, 1))); setze("brand", Vector3(1 if 1 in aus.brand else 0, 1 if 2 in aus.brand else 0, .9 if hut == "brille" or aus.dreck > .5 else .35)); setze("narben", Vector3(1 if 1 in aus.narben else 0, 1 if 2 in aus.narben else 0, 1 if 3 in aus.narben else 0))
	for i in _teile["auge"]: i.material_override.set_shader_parameter("bild", tex("auge_" + Aussehen.AUGEN[int(aus.auge)][0]))
	_faerbe(["mantel_a", "fransen_v"], Aussehen.MANTEL[int(aus.mantel)][1]); _faerbe(["hose_a"], Aussehen.HOSE[int(aus.hose)][1]); _faerbe(["schal_a", "muetze_a", "muetze_v", "kopftuch_a", "kapitaen_a"], Aussehen.SCHAL[int(aus.tuch)][1])
	neu_schatten()

## Was die Figur ueber dem Anzug traegt. Die Teile liegen in einer eigenen Datei und werden erst geladen, wenn etwas davon an ist
var _tracht := {}
func trage(t: Dictionary) -> void:
	if t == _tracht: return
	_tracht = t.duplicate()
	if D: zeige(aus, _impl)

func _faerbe(l: Array, f: String) -> void:
	var c := Color(f).srgb_to_linear() if f != "" else Color.WHITE; var m := maxf(c.r, maxf(c.g, c.b)); var v := Vector4(c.r / m, c.g / m, c.b / m, .82 if f != "" else 0.0) if f != "" else Vector4(1, 1, 1, 0)
	if f != "": var h := Color(f).v; var k := lerpf(.55, 1.15, h); v.x *= k; v.y *= k; v.z *= k
	for n in l: if _teile.has(n): for i in _teile[n]: i.material_override.set_shader_parameter("ton", v)

## Eigene Modelle in der Hand: liegen wie die Kleidung im Nachladepaket. Bis es da ist, sieht man die Grundform
const EIGENE := ["schlagring", "schockfaust", "kolbenfaust", "messer", "saebel", "klinge2", "gabel", "haken2", "hammer", "beil2", "streuer", "nagler2", "gummiharpune", "harpune2", "zuender", "pistole2"]
var ding := ""
func _in_hand() -> Array:
	return ["tr_w_" + ding] if ding in EIGENE and _lade_tracht("w_" + ding) else ["waffe_%s_v" % waffe]

func setze_waffe(w: String, was := "") -> void:
	if w == waffe and was == ding: return
	waffe = w; ding = was
	if D == null: return
	setze("knochen", _knochen(w))
	var da := _in_hand()
	for n: String in _teile: if n.begins_with("waffe_") or n.begins_with("tr_w_"): for i in _teile[n]: i.visible = n in da
	neu_schatten()

func setze_bild(a: float, b := -1.0, f := 0.0) -> void:
	setze("bild_a", a); setze("bild_b", a if b < 0 else b); setze("misch", f if b >= 0 else 0.0)
	var B: Dictionary = D.bewegung[_griff(waffe)]; var feuer: bool = B.mund != Vector3.ZERO and int(a) == ERSTES[2] + 3; var m: Vector3 = B.mund; var w := _drehung.basis * Vector3(m.x, m.z, -m.y) * float(_stand.get("groesse", 1.0)); muendung = w if feuer else Vector3.INF
	setze("blitz", Vector4(w.x, w.y, w.z, 1.1) if feuer else Vector4.ZERO); setze("blitzfarbe", Vector3(B.farbe.r, B.farbe.g, B.farbe.b)); neu_schatten()
var muendung := Vector3.INF

func drehe(w: float) -> void:
	_drehung.rotation.y = w; neu_schatten()
