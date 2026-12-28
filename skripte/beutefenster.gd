class_name Beutefenster extends Fenster
## Was in einer Kiste, einer Tasche oder einem Regal liegt. Gehoert es jemandem, ist jeder Griff ein Risiko.
var beute: Array
var geld := 0
var schluessel := ""
var moebel := {}
var wem: Figur
var versteck := false
var _v: VBoxContainer
var _r: Label

static func neu(h: Node, titel: String, b: Array, g: int, k: String, m := {}, w: Figur = null, vs := false) -> Beutefenster:
	var f := Beutefenster.new(); f.haupt = h; f.beute = b; f.geld = g; f.schluessel = k; f.moebel = m; f.wem = w; f.versteck = vs
	f.baue(titel, Vector2(560, 0))
	if w: f._r = Stil.text("", 21, Stil.ROT.lightened(.25), null, true); f.inhalt.add_child(f._r)
	f._v = VBoxContainer.new(); f._v.add_theme_constant_override("separation", 8); f.inhalt.add_child(f._v)
	f.inhalt.add_child(Stil.knopf("Alles nehmen" if w == null else "Alles stehlen", f.alles, 26)); f._zeige()
	return f

func _zeige() -> void:
	leere(_v)
	if _r: _r.text = "Gehört: %s. %s." % [wem.anzeigename() if is_instance_valid(wem) else "jemandem", Beute.risikotext(haupt.karte)]
	if geld > 0: _v.add_child(zeile("watt", 1, str(geld), func(): _geld(); _zeige()))
	for b in beute: _v.add_child(zeile(b[0], int(b[1]), "", func(): if _greif(): _nimm(b); _zeige()))
	if beute.is_empty() and geld == 0:
		if schluessel != "": Spiel.kisten[schluessel] = true
		if not moebel.is_empty(): Beute.akte(haupt.karte, moebel, true)["vleer" if versteck else "leer"] = true
		haupt.schliesse()

## Fremdes nehmen: merkt es jemand, ist das Fenster zu und die Sache bleibt liegen
func _greif() -> bool:
	if wem == null or not is_instance_valid(wem): return true
	var k: Karte = haupt.karte; var ok := true
	for e in Beute.zeugen(k): if randi() % 100 < e[1]: ok = false; haupt.schliesse(); Beute.ertappt(k, e[0]); break
	if ok: Spiel.gib_xp(4)
	return ok

func _nimm(b: Array) -> void:
	if b[0] == "watt": Spiel.wirke(["geld:%d" % int(b[1])])
	else: Spiel.gib(b[0], int(b[1])); haupt.karte.erklaere_material(b[0])
	beute.erase(b)

func _geld() -> void:
	Spiel.wirke(["geld:%d" % geld]); geld = 0

func alles() -> void:
	if geld > 0: _geld()
	for b in beute.duplicate():
		if not _greif(): return
		_nimm(b)
	_zeige()
