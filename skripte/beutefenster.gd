class_name Beutefenster extends Fenster
var beute: Array
var geld := 0
var schluessel := ""
var _v: VBoxContainer

static func neu(h: Node, titel: String, b: Array, g: int, k: String) -> Beutefenster:
	var f := Beutefenster.new(); f.haupt = h; f.beute = b; f.geld = g; f.schluessel = k
	f.baue(titel, Vector2(560, 0))
	f._v = VBoxContainer.new(); f._v.add_theme_constant_override("separation", 8); f.inhalt.add_child(f._v)
	f.inhalt.add_child(Stil.knopf("Alles nehmen", f.alles, 26)); f._zeige()
	return f

func _zeige() -> void:
	leere(_v)
	if geld > 0: _v.add_child(zeile("tropfen", 1, str(geld), func(): _geld(); _zeige()))
	for b in beute: _v.add_child(zeile(b[0], b[1], "", func(): Spiel.gib(b[0], b[1]); beute.erase(b); _zeige()))
	if beute.is_empty() and geld == 0:
		if schluessel != "": Spiel.kisten[schluessel] = true
		haupt.schliesse()

func _geld() -> void:
	Spiel.wirke(["geld:%d" % geld]); geld = 0

func alles() -> void:
	if geld > 0: _geld()
	for b in beute: Spiel.gib(b[0], b[1])
	beute.clear(); _zeige()
