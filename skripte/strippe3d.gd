class_name Strippe3D extends Node3D
## Das 3D-Modell der Spielfigur. Baut sich aus dem Aussehen (Dictionary) zusammen; steht im Figuren-Builder, laeuft auf der Karte und liefert das Portraet.

const P := "res://strippe3d/"
const WAFFEN := {1: "haken", 2: "stange", 3: "harpune", 4: "pistole", 5: "axt", 7: "nadler"}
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
	_stand["knochen"] = bildtex(D.bewegung[waffe].m)
	_fd = ImageTexture.create_from_image(Image.create_empty(160, 120, false, Image.FORMAT_RGBF)); _fn = ImageTexture.create_from_image(Image.create_empty(160, 120, false, Image.FORMAT_RGBF)); _stand["form_d"] = _fd; _stand["form_n"] = _fn
	_stand["schatten"] = _sv.get_texture(); _stand["schatten_an"] = 1.0
	for n: String in D.netze:
		var art := 3 if n == "auge" else 4 if n.begins_with("braue") else 2 if n.begins_with("haut") else 0 if n.ends_with("_a") else 1
		var r := _teil(n, D.netze[n], art); var ak: bool = D.netze[n].surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM1 != 0
		for i in r:
			var m: ShaderMaterial = i.material_override; m.set_shader_parameter("am_kopf", ak)
			if art == 0: m.set_shader_parameter("bild", tex(g + "_atlas")); m.set_shader_parameter("relief", tex(g + "_normal"))
			elif art == 2: for e in [1, 2, 3]: m.set_shader_parameter("ebene%d" % e, tex("%s_ebene%d" % [g, e]))
			elif art == 4: m.set_shader_parameter("bild", tex(n))
	for h: String in D.haare:
		var x: Dictionary = D.haare[h]; var r := _teil("haar_" + h, D.haarnetz, 5)
		for i in r:
			for k in ["p", "a", "e"]: i.material_override.set_shader_parameter("haar_" + k, bildtex(x[k]))
			i.material_override.set_shader_parameter("haar_n", x.n)

func boden_zeigen() -> void:
	_boden = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(4, 4); _boden.mesh = q; _boden.material_override = _mat(6); _boden.position.y = .002; add_child(_boden)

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

const HUETE := {"muetze": .088, "kapitaen": .088, "kopftuch": .080}
## Aussehen anwenden: nur was sich aendert, wird neu gerechnet
func zeige(a: Dictionary, impl: Variant = "") -> void:
	aus = Aussehen.voll(a); _lade(aus.g)
	for k: String in Aussehen.GESICHT_ALLE: _regler(k, float(aus.gesicht.get(k, 0.0)))
	_regler("alter", clampf((float(aus.alter) - 41.0) / (33.0 if aus.alter > 41 else 19.0), -1, 1)); _regler("afrika", 1.0 if aus.herkunft == "af" else 0.0); _regler("asien", 1.0 if aus.herkunft == "as" else 0.0)
	_fd.update(Image.create_from_data(160, 120, false, Image.FORMAT_RGBF, _form.to_byte_array())); _fn.update(Image.create_from_data(160, 120, false, Image.FORMAT_RGBF, _formn.to_byte_array()))
	setze("statur", float(aus.statur)); setze("groesse", lerpf(.945, 1.055, float(aus.groesse)))
	var hut: String = aus.hut; var an := ["hose_a", "mantel_a", "fransen_v", "schuhe_a", "schuhe_v", "handschuh_a", "zeug_a", "zeug_v", "haut_0", "haut_1", "auge", "braue%d" % int(aus.braue)]
	if aus.flicken: an += ["flicken_a", "flicken_v"]
	if aus.schal: an.append("schal_a")
	if hut != "": an += [hut + "_a", hut + "_v"]
	for v: String in aus.verband: an.append(v + "_v")
	for x in (impl if impl is Array else [impl]): an.append("impl_%s_v" % x)
	an.append("waffe_%s_v" % waffe)
	var fr := int(aus.frisur); var glatze := fr == 0
	if not glatze: an += ["haar_kurz", "haar_frisur%d" % fr]
	if fr == 5: an.append("frisur5_v")
	if int(aus.bart) > 0: an.append("haar_bart%d" % int(aus.bart))
	for n: String in _teile: for i in _teile[n]: i.visible = n in an
	var hf: Color = Color(Aussehen.HAARFARBEN[int(aus.haarfarbe)][1]).srgb_to_linear(); setze("haarfarbe", Vector3(hf.r, hf.g, hf.b))
	# Gefaerbt wird nur, was lang genug ist: Brauen und Stoppeln bleiben, wie sie wachsen
	var natur := hf if int(aus.haarfarbe) < 8 else Color(Aussehen.HAARFARBEN[1][1]).srgb_to_linear(); var nv := Vector3(natur.r, natur.g, natur.b); setze("brauenfarbe", nv); setze("bartfarbe", nv if int(aus.bart) == 1 else Vector3(hf.r, hf.g, hf.b))
	if _teile.has("haar_bart1"): for i in _teile["haar_bart1"]: i.material_override.set_shader_parameter("haarfarbe", nv)
	setze("grau", clampf((float(aus.alter) - 38) / 60.0, 0, .55) if int(aus.haarfarbe) < 6 else 0.0)
	setze("haar_hut", HUETE.get(hut, 9.0)); setze("haarboden", 0.0 if glatze else (.72 if fr < 3 else .90)); setze("haar_dicke", 1.75 if fr > 2 else 1.35); setze("bartboden", [0.0, .42, .5, .12, .12, .5][int(aus.bart)])
	var jung: bool = aus.alter < 41; var h := "%s_haut_%s_" % [aus.g, aus.herkunft]; var ht: Array = Aussehen.HAUT[aus.herkunft][int(aus.ton)]
	for n in ["haut_0", "haut_1"]: for i in _teile[n]:
		var m: ShaderMaterial = i.material_override; m.set_shader_parameter("bild", tex(h + "m")); m.set_shader_parameter("bild2", tex(h + ("y" if jung else "o"))); m.set_shader_parameter("bild_misch", clampf((41.0 - aus.alter) / 16.0 if jung else (aus.alter - 41.0) / 24.0, 0, 1)); m.set_shader_parameter("hautton", Vector3(ht[0], ht[1], ht[2]))
	setze("dreck", float(aus.dreck)); setze("brand", Vector3(1 if 1 in aus.brand else 0, 1 if 2 in aus.brand else 0, .9 if aus.hut == "brille" or aus.dreck > .5 else .35)); setze("narben", Vector3(1 if 1 in aus.narben else 0, 1 if 2 in aus.narben else 0, 1 if 3 in aus.narben else 0))
	for i in _teile["auge"]: i.material_override.set_shader_parameter("bild", tex("auge_" + Aussehen.AUGEN[int(aus.auge)][0]))
	_faerbe(["mantel_a", "fransen_v"], Aussehen.MANTEL[int(aus.mantel)][1]); _faerbe(["hose_a"], Aussehen.HOSE[int(aus.hose)][1]); _faerbe(["schal_a", "muetze_a", "muetze_v", "kopftuch_a", "kapitaen_a"], Aussehen.SCHAL[int(aus.tuch)][1])
	neu_schatten()

func _faerbe(l: Array, f: String) -> void:
	var c := Color(f).srgb_to_linear() if f != "" else Color.WHITE; var m := maxf(c.r, maxf(c.g, c.b)); var v := Vector4(c.r / m, c.g / m, c.b / m, .82 if f != "" else 0.0) if f != "" else Vector4(1, 1, 1, 0)
	if f != "": var h := Color(f).v; var k := lerpf(.55, 1.15, h); v.x *= k; v.y *= k; v.z *= k
	for n in l: if _teile.has(n): for i in _teile[n]: i.material_override.set_shader_parameter("ton", v)

func setze_waffe(w: String) -> void:
	if w == waffe: return
	var alt := waffe; waffe = w
	if D == null: return
	setze("knochen", bildtex(D.bewegung[w].m))
	for x in [[alt, false], [w, true]]: if _teile.has("waffe_%s_v" % x[0]): for i in _teile["waffe_%s_v" % x[0]]: i.visible = x[1]
	neu_schatten()

func setze_bild(a: float, b := -1.0, f := 0.0) -> void:
	setze("bild_a", a); setze("bild_b", a if b < 0 else b); setze("misch", f if b >= 0 else 0.0)
	var B: Dictionary = D.bewegung[waffe]; var feuer: bool = B.mund != Vector3.ZERO and int(a) == ERSTES[2] + 3; var m: Vector3 = B.mund; var w := _drehung.basis * Vector3(m.x, m.z, -m.y) * float(_stand.get("groesse", 1.0)); muendung = w if feuer else Vector3.INF
	setze("blitz", Vector4(w.x, w.y, w.z, 1.1) if feuer else Vector4.ZERO); setze("blitzfarbe", Vector3(B.farbe.r, B.farbe.g, B.farbe.b)); neu_schatten()
var muendung := Vector3.INF

func drehe(w: float) -> void:
	_drehung.rotation.y = w; neu_schatten()
