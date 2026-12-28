class_name Beute extends RefCounted
## Was in Regalen, Schraenken, Autos und Kisten steckt, wem es gehoert und wer dabei zusieht.

# --- Was drin ist ---------------------------------------------------------------------------
## Art -> [leer in %, hoechstens so viele Sorten, verschlossen in %, [[Ding, kleinste, groesste Menge, Gewicht]...]]; "essen" = was es in dieser Stadt gibt
const INHALT := {
	"regal": [52, 1, 0, [["watt", 3, 9, 4], ["draht", 1, 1, 3], ["gewebe", 1, 2, 3], ["schaltung", 1, 1, 2], ["muenze", 1, 1, 1], ["naegel", 3, 8, 3], ["tang", 1, 1, 1], ["essen", 1, 1, 2]]],
	"buecherregal": [60, 1, 0, [["watt", 3, 9, 4], ["gewebe", 1, 1, 2], ["muenze", 1, 1, 2], ["schaltung", 1, 1, 1], ["tang", 1, 1, 1]]],
	"buecher": [60, 1, 0, [["watt", 3, 8, 3], ["muenze", 1, 1, 1], ["gewebe", 1, 1, 2]]],
	"schrank": [28, 2, 30, [["gewebe", 1, 2, 5], ["watt", 5, 16, 4], ["tang", 1, 1, 3], ["keramik", 1, 1, 2], ["leucht", 1, 3, 2], ["oelzeug", 1, 1, 1], ["muenze", 1, 1, 1], ["kapuze", 1, 1, 1], ["gummistiefel", 1, 1, 1], ["seesack", 1, 1, 1], ["brandflasche", 1, 1, 1]]],
	"kueche": [25, 2, 0, [["essen", 1, 2, 8], ["wasser", 1, 1, 3], ["messer", 1, 1, 1], ["watt", 2, 7, 2], ["keramik", 1, 1, 1]]],
	"theke": [30, 2, 12, [["watt", 8, 24, 6], ["essen", 1, 1, 4], ["muenze", 1, 1, 1], ["leucht", 1, 2, 1], ["zelle", 1, 1, 1]]],
	"garkueche": [15, 1, 0, [["essen", 1, 2, 9], ["watt", 5, 14, 3]]],
	"stand": [22, 2, 0, [["essen", 1, 2, 5], ["watt", 5, 15, 4], ["draht", 1, 2, 2], ["zelle", 1, 1, 1], ["naegel", 4, 9, 2], ["gewebe", 1, 1, 2]]],
	"kiste": [24, 2, 22, [["naegel", 4, 12, 4], ["bolzen", 1, 3, 3], ["draht", 1, 2, 3], ["keramik", 1, 1, 3], ["zelle", 1, 1, 2], ["schrott", 1, 1, 2], ["leucht", 1, 3, 2], ["tang", 1, 1, 1], ["wickel", 1, 1, 1], ["helm", 1, 1, 1], ["rauchdose", 1, 1, 1], ["nagelbombe", 1, 1, 1], ["schlagring", 1, 1, 1]]],
	"container": [22, 2, 30, [["keramik", 1, 2, 4], ["draht", 1, 3, 4], ["zelle", 1, 2, 3], ["schrott", 1, 1, 2], ["bolzen", 2, 5, 2], ["gewebe", 1, 2, 3], ["schienen", 1, 1, 1], ["zuender", 1, 1, 1], ["brandflasche", 1, 2, 1]]],
	"fass": [62, 1, 0, [["wasser", 1, 1, 2], ["draht", 1, 1, 2], ["gewebe", 1, 1, 2], ["fisch", 1, 1, 1]]],
	"muell": [38, 1, 0, [["draht", 1, 1, 4], ["gewebe", 1, 1, 4], ["schrott", 1, 1, 1], ["watt", 1, 4, 3], ["naegel", 1, 4, 2]]],
	"haufen": [35, 2, 0, [["draht", 1, 2, 4], ["schaltung", 1, 1, 3], ["schrott", 1, 1, 3], ["keramik", 1, 1, 2], ["zelle", 1, 1, 1]]],
	"truemmer": [66, 1, 0, [["keramik", 1, 1, 4], ["draht", 1, 1, 3], ["watt", 1, 5, 2], ["muenze", 1, 1, 1]]],
	"auto": [38, 1, 35, [["zelle", 1, 1, 4], ["draht", 1, 1, 3], ["keramik", 1, 1, 3], ["schaltung", 1, 1, 2], ["leucht", 1, 2, 1], ["watt", 2, 8, 3]]],
	"bus": [30, 2, 0, [["watt", 2, 9, 3], ["gewebe", 1, 2, 3], ["muenze", 1, 1, 2], ["schaltung", 1, 1, 2]]],
	"bahn": [42, 1, 0, [["watt", 2, 9, 4], ["draht", 1, 2, 3], ["gewebe", 1, 1, 3], ["muenze", 1, 1, 1], ["schaltung", 1, 1, 2]]],
	"karren": [35, 1, 0, [["essen", 1, 1, 3], ["draht", 1, 1, 2], ["watt", 2, 8, 2], ["gewebe", 1, 1, 2]]],
	"bett": [58, 1, 0, [["gewebe", 1, 1, 4], ["watt", 3, 12, 3], ["tang", 1, 1, 1]]], "liege": [45, 1, 0, [["tang", 1, 1, 4], ["gewebe", 1, 2, 3], ["tran", 1, 1, 1]]],
	"sofa": [50, 1, 0, [["watt", 1, 6, 5], ["muenze", 1, 1, 1], ["naegel", 1, 3, 1]]],
	"tisch": [62, 1, 0, [["watt", 2, 8, 3], ["essen", 1, 1, 2], ["naegel", 2, 6, 2], ["schaltung", 1, 1, 1]]], "esstisch": [55, 1, 0, [["essen", 1, 1, 5], ["watt", 1, 5, 2]]],
	"ofen": [60, 1, 0, [["essen", 1, 1, 4], ["keramik", 1, 1, 3]]],
	"pult": [32, 1, 25, [["schaltung", 1, 2, 4], ["zelle", 1, 1, 3], ["draht", 1, 2, 3], ["schrott", 1, 1, 2]]], "kasten": [30, 1, 45, [["schaltung", 1, 1, 4], ["draht", 1, 3, 5], ["zelle", 1, 1, 3]]], "server": [20, 2, 55, [["schaltung", 1, 3, 5], ["schrott", 1, 2, 3], ["zelle", 1, 1, 2], ["schockkugel", 1, 2, 2]]],
	"automat": [20, 1, 100, [["essen", 1, 2, 5], ["wasser", 1, 1, 3], ["watt", 6, 18, 3]]], "spielautomat": [35, 1, 100, [["watt", 4, 20, 5], ["schaltung", 1, 1, 2]]],
	"briefkasten": [45, 1, 60, [["watt", 3, 12, 3], ["muenze", 1, 1, 2]]], "zeitung": [70, 1, 0, [["muenze", 1, 1, 1], ["watt", 1, 3, 2]]], "telefon": [50, 1, 0, [["muenze", 1, 2, 3], ["draht", 1, 1, 2]]],
	"boot": [45, 1, 0, [["fangnetz", 1, 1, 1], ["fisch", 1, 1, 2], ["draht", 1, 1, 2], ["gewebe", 1, 2, 3], ["bolzen", 1, 2, 2], ["watt", 2, 8, 2]]], "wrack": [35, 2, 0, [["gummiharpune", 1, 1, 1], ["bleischuhe", 1, 1, 1], ["keramik", 1, 2, 3], ["draht", 1, 2, 3], ["bolzen", 1, 4, 2], ["muenze", 1, 1, 1]]],
	"zelt": [35, 1, 0, [["tang", 1, 1, 2], ["gewebe", 1, 1, 3], ["essen", 1, 1, 3], ["watt", 2, 9, 3]]], "huette": [28, 2, 15, [["maske", 1, 1, 1], ["tang", 1, 1, 2], ["gewebe", 1, 2, 3], ["essen", 1, 1, 3], ["watt", 3, 12, 3], ["draht", 1, 1, 2]]],
	"roboter": [30, 1, 0, [["knie", 1, 1, 1], ["schaltung", 1, 1, 4], ["zelle", 1, 1, 3], ["keramik", 1, 1, 2]]], "waesche": [40, 1, 0, [["gewebe", 1, 2, 5]]], "korb": [55, 1, 0, [["watt", 1, 3, 3], ["gewebe", 1, 1, 2]]]}

const ESSEN := {"alex": ["fisch", "brot", "tee"]}
## Womit man es aufmacht, je Art. Sonst "Durchsuchen"
const VERB := {"auto": "Handschuhfach öffnen", "boot": "Bootskasten öffnen", "bett": "Bettzeug durchsuchen", "sofa": "Polster abtasten", "kasten": "Klappe öffnen", "server": "Blende abnehmen", "automat": "Klappe aufhebeln", "spielautomat": "Kasse aufhebeln", "briefkasten": "Leeren", "fass": "Hineinsehen", "muell": "Wühlen", "haufen": "Wühlen", "truemmer": "Wühlen", "waesche": "Abnehmen", "roboter": "Ausschlachten", "ofen": "Klappe öffnen", "esstisch": "Abräumen", "telefon": "Münzfach prüfen", "garkueche": "Zulangen", "stand": "Auslage durchsuchen", "bank": "Darunter sehen"}
## Liegt offen herum und stoert den Weg nicht: ein einfacher Klick oeffnet nur das hier. Alles andere ueber Rechtsklick
const MOEBELSTUECK := ["regal", "buecherregal", "buecher", "schrank", "kueche", "theke", "kiste", "container", "muell", "haufen", "auto", "kasten", "server", "automat", "spielautomat", "briefkasten", "pult", "zeitung", "stand", "garkueche", "fass", "roboter", "wrack", "ofen", "boot", "huette", "zelt", "waesche", "bus", "karren", "telefon"]

## Verborgenes je Art: [Geheimnis, wie oft in %, noetiges Auge]
const VERSTECK := {"kiste": ["boden", 14, 5], "schrank": ["boden", 14, 6], "pult": ["boden", 25, 5], "tisch": ["boden", 14, 5], "bett": ["matratze", 32, 3], "liege": ["matratze", 20, 4], "sofa": ["ritze", 26, 4], "bank": ["ritze", 14, 5], "auto": ["tacho", 20, 5], "statue": ["hohl", 60, 5], "baum": ["hohl", 12, 6], "truemmer": ["hohl", 12, 6], "stuhl": ["ritze", 7, 6], "laterne": ["kabel", 24, 4], "ampel": ["kabel", 50, 4], "mast": ["kabel", 20, 5], "teppich": ["tacho", 18, 5], "puppe": ["hohl", 40, 5], "ofen": ["hohl", 18, 6], "huette": ["boden", 25, 5], "container": ["hohl", 14, 6]}

const MONATE := ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September"]
const ZAHLWORT := ["keine", "eine", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun"]

static func behaelter(m: Dictionary) -> bool: return INHALT.has(m.art)
static func _z(k: Karte, m: Dictionary, salz := 0) -> int: return absi(hash("%s/%d/%d/%d" % [k.ort, m.nr, Spiel.keim, salz]))

## Was sich der Spielstand zu diesem Ding gemerkt hat
static func akte(k: Karte, m: Dictionary, schreiben := false) -> Dictionary:
	if not Spiel.moebel.has(k.ort):
		if not schreiben: return {}
		Spiel.moebel[k.ort] = {}
	var o: Dictionary = Spiel.moebel[k.ort]; var n := str(m.nr)
	if not o.has(n):
		if not schreiben: return {}
		o[n] = {}
	return o[n]

static func leer(k: Karte, m: Dictionary) -> bool: return akte(k, m).get("leer", false)
static func stufe_ort(k: Karte) -> int: return 0 if Spiel.kapitel == 1 else 4 + Spiel.entschieden() * 2

static func _wuerfle(k: Karte, art: String, r: RandomNumberGenerator, sorten: int) -> Array:
	var l: Array = INHALT[art][3]; var raus: Array = []; var summe := 0
	for e in l: summe += int(e[3])
	for i in r.randi_range(1, sorten):
		var x := r.randi_range(0, summe - 1)
		for e in l:
			x -= int(e[3])
			if x >= 0: continue
			var d: String = e[0]; if d == "essen": d = _essen(k, r)
			if not raus.any(func(b): return b[0] == d): raus.append([d, r.randi_range(e[1], e[2])])
			break
	return raus

static func _essen(k: Karte, r: RandomNumberGenerator) -> String:
	var l: Array = ESSEN.get(k.heim, [])
	if l.is_empty():
		var g: Dictionary = Daten.stadt(k.ort).get("GEGENSTAENDE", {}); l = g.keys().filter(func(d): return g[d].get("art", "") == "heilung")
	if l.is_empty(): l = ["fisch", "tee", "brot"]
	return l[r.randi_range(0, l.size() - 1)]

## Inhalt: beim ersten Mal ausgewuerfelt, danach das, was uebrig ist
static func inhalt(k: Karte, m: Dictionary) -> Array:
	var a := akte(k, m)
	if a.has("r"): return a.r
	var r := RandomNumberGenerator.new(); r.seed = _z(k, m, 1); var i: Array = INHALT[m.art]
	var na := Talente.hat("spuernase")
	if r.randi_range(0, 99) < int(i[0]) / (2 if na else 1) and schloss(k, m) == 0: return []
	return _wuerfle(k, m.art, r, int(i[1]) + (1 if schloss(k, m) > 0 and int(i[2]) < 100 else 0) + (1 if na else 0))

static func schloss(k: Karte, m: Dictionary) -> int:
	if akte(k, m).get("auf", false): return 0
	var i: Array = INHALT[m.art]
	if _z(k, m, 2) % 100 >= int(i[2]): return 0
	return 22 + _z(k, m, 3) % 28 + stufe_ort(k)

static func versteck(k: Karte, m: Dictionary) -> String:
	if k.moebel.safes.has(m.nr): return "safe"
	var v: Array = VERSTECK.get(m.art, []); return v[0] if not v.is_empty() and _z(k, m, 4) % 100 < int(v[1]) else ""

static func schatz(k: Karte, m: Dictionary) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = _z(k, m, 5); var g := versteck(k, m)
	if g == "kabel": return [["draht", r.randi_range(2, 4)]]
	if g == "safe":
		var w: Array = [["watt", r.randi_range(45, 90) + stufe_ort(k) * 3]]; w.append([["tran", 2], ["leucht", 8], ["bolzen", 8], ["schaltung", 4], ["zelle", 4]][r.randi_range(0, 4)]); if r.randi_range(0, 99) < 22: w.append(["spiegelkern", 1] if Spiel.kapitel == 2 else ["schaltung", 3])
		w.append([["muenze", 2], ["tang", 2], ["keramik", 3]][r.randi_range(0, 2)])
		if r.randi_range(0, 99) < 12: w.append(["i_" + str(Implantate.WERT.keys()[r.randi_range(0, Implantate.WERT.size() - 1)]), 1])
		return w
	return [[["watt", r.randi_range(14, 32)], ["tang", 1], ["leucht", 4], ["bolzen", 4], ["muenze", 2], ["zelle", 2], ["schaltung", 2]][r.randi_range(0, 6)]]

# --- Wem es gehoert ---------------------------------------------------------------------------
const WIDERRUF := ["laterne", "ampel", "baum", "truemmer", "muell", "haufen", "auto", "mast", "statue", "busch"]
static func mensch(f: Figur) -> bool: return not (f.tot or f.aus or f.phantom or f.feindlich or f.angst or f.flieht or f.ist_strippe or f.ist_begleiter or f.schwindet or not f.visible or f.id in Spiel.team or f.daten.has("fass") or f.id.begins_with("crew") or Crew.PLATZ.values().any(func(p): return p[0] == f.id) or (Wesen.art(f.id) != "mensch" and not f.id in ["puppe", "puppe_chef", "mona", "zehn", "karim", "pagenbot"]))

## Wer etwas dagegen haette. null: niemand
static func besitzer(k: Karte, z: Vector2i, haus: int, art := "") -> Figur:
	if k.kampf.aktiv or art in WIDERRUF: return null
	var best: Figur = null; var bd := 1e9
	for f in k.figuren:
		if not mensch(f) or f.daten.get("kind", false): continue
		var heim_z: Vector2i = k.marken.get(f.marke, f.zelle); var d := Karte.abstand(heim_z, z)
		if haus > 0:
			if k.haus_bei(heim_z) != haus and k.haus_bei(f.zelle) != haus: continue
		elif d > (5.5 if k.stadt else 6.5): continue
		elif k.haus_bei(heim_z) > 0: continue
		if d < bd: bd = d; best = f
	return best

static func kiste_besitz(k: Karte, m: String) -> Figur:
	var d: Dictionary = Daten.KISTEN.get(k.ort + "/" + m, {}); var g = d.get("diebstahl", false)
	if g is bool and not g: return null
	if d.has("ruhig") and Spiel.pruefe(d.ruhig): return null
	if g is bool and (Spiel.f("vesna_freund") or k.ort != "oberbaum"): return null
	for f in k.figuren:
		if f.tot or f.angst or f.aus or f.ist_begleiter: continue
		if (g is String and k.gruppe(f) == g and not Spiel.f(g + "_weg")) or (g is bool and f.id in Karte.HAIE): return f
	return null

# --- Wer zusieht --------------------------------------------------------------------------------
## Wie wahrscheinlich diese Person es merkt, wenn du jetzt zugreifst (0 bis 100). Blickrichtung, Entfernung, Licht, Koennen
static func bemerkt(k: Karte, f: Figur, wo := Vector2i(-1, -1)) -> int:
	var z := k.strippe.zelle if wo.x < 0 else wo; var d := Karte.abstand(f.zelle, z)
	if d > 13 or (k.stadt and k.haus_bei(f.zelle) != k.haus_bei(z) and d > 3) or not k.sicht(f.zelle, z): return 0
	var hin := Vector2(z - f.zelle); var schraeg := absf(angle_difference(hin.angle(), f.richtung * PI / 4)) if hin != Vector2.ZERO else 0.0
	var l := k.lichtfarbe(z); var hell := clampf(l.get_luminance(), .1, 1.1); var s := float(Spiel.fert("schleichen")); var c := 0.0
	if not Spiel.schleicht:
		if schraeg < 1.15: c = 100.0 - maxf(0, d - 8) * 9
		elif schraeg < 1.9: c = 85.0 - d * 6
		else: c = 42.0 - d * 7
	elif schraeg < 1.15: c = 104.0 - s * .5 - d * 4.0 - (1.0 - hell) * 24
	elif schraeg < 1.9: c = 62.0 - s * .55 - d * 4.0 - (1.0 - hell) * 14
	else: c = 22.0 - s * .3 - d * 4.0
	if Spiel.schleicht and schraeg >= 1.9 and Talente.hat("sohlen"): return 0
	if "klettfinger" in Spiel.talente: c -= 14
	return clampi(int(c), 0 if schraeg > 1.9 or d > 8 else 2, 98)

static func zeugen(k: Karte) -> Array:
	var r: Array = []
	for f in k.figuren:
		if not mensch(f): continue
		var c := bemerkt(k, f); if c > 0: r.append([f, c])
	return r

## Gesamtrisiko fuer die Anzeige
static func risiko(k: Karte) -> int:
	var frei := 1.0
	for e in zeugen(k): frei *= 1.0 - e[1] / 100.0
	return int(round((1.0 - frei) * 100))

static func risikotext(k: Karte) -> String:
	var n := zeugen(k).filter(func(e): return e[1] >= 25).size(); var r := risiko(k)
	return "Niemand schaut her" if r < 4 else ("%d %%, dass es jemand merkt" % r if n == 0 else "%s sieht her · %d %%" % ["Jemand", r] if n == 1 else "%d Leute sehen her · %d %%" % [n, r])

## Ein Griff nach fremdem Eigentum. true = niemand hat es gemerkt
static func greife(k: Karte, von: Figur) -> bool:
	if von == null: return true
	for e in zeugen(k):
		if randi() % 100 < e[1]: ertappt(k, e[0]); return false
	Spiel.gib_xp(4); return true

const RUFE := ["He! Leg das zurück!", "Das gehört dir nicht!", "Finger weg da!", "Ich seh dich, du Dieb!", "Sag mal, geht's noch?"]
const RUFE2 := ["Schon wieder du!", "Diesmal kommst du nicht so raus!", "Jetzt reicht's!", "Haltet den Dieb!"]

## Erwischt: beim ersten Mal ein Donnerwetter, beim zweiten Mal Schlaege. Banden warten nicht auf das zweite Mal
static func ertappt(k: Karte, f: Figur) -> void:
	Ton.fx("fehler", -6); f.weg.clear(); f.blicke(k.strippe.zelle); Spiel.schleicht = false
	var g := k.gruppe(f); var wo := "%s/%d" % [k.ort, k.haus_bei(f.zelle)]; Spiel.ertappt[wo] = int(Spiel.ertappt.get(wo, 0)) + 1; var mal: int = Spiel.ertappt[wo]
	if f.daten.get("kind", false):
		k.sage(f, ["Mamaaa! Der klaut!", "Das sag ich!"].pick_random()); Spiel.aendere_ruf(k.heim, -2)
		for e in k.figuren: if mensch(e) and not e.daten.get("kind", false) and Karte.abstand(e.zelle, f.zelle) < 14: e.blicke(k.strippe.zelle)
		return
	Spiel.aendere_ruf(k.heim, -4 * mini(mal, 3)); var bande: bool = g == "haie" or (Daten.FEINDGRUPPEN.has(g) and not Spiel.f(g + "_weg"))
	if bande: k.sage(f, RUFE.pick_random()); k.hinweis.emit("%s hat dich beim Stehlen erwischt." % f.anzeigename()); k.kampf.beginne(g); return
	if mal < 2 or f.daten.get("wer", false) and mal < 3:
		k.sage(f, RUFE.pick_random()); k.hinweis.emit("%s hat dich gesehen. Du legst es zurück. Noch einmal lässt man dir das hier nicht durchgehen." % f.anzeigename()); return
	k.sage(f, RUFE2.pick_random()); k.hinweis.emit("%s hat genug von dir." % f.anzeigename()); k.kampf.wehre_dich(f)

# --- Safes und ihre Zahlen ------------------------------------------------------------------------
static func zahl(k: Karte, n: int) -> String:
	var r := RandomNumberGenerator.new(); r.seed = absi(hash("%s/safe/%d/%d" % [k.ort, n, Spiel.keim])); return "%d%d%d" % [r.randi_range(1, 2), r.randi_range(1, 9), r.randi_range(1, 9)]

## Fuenf Arten, dieselbe Zahl zu verstecken
static func zahltext(c: String, art: int) -> String:
	var a := int(c[0]); var b := int(c[1]); var d := int(c[2])
	match art % 5:
		0: return "Ganz unten hat jemand mit dem Fingernagel drei Ziffern eingeritzt: %s. Daneben, kleiner: »Holger, nicht schon wieder vergessen!«" % c
		1: return "Ein Abreißkalender. Ein Tag ist rot eingekreist: der %d. %s. Daneben steht: »Damit ich es mir merke.« Kein Jahr." % [a * 10 + b, MONATE[d - 1]]
		2: return "Alles hier ist durcheinander, nur eine Ecke nicht. Dort liegen, schnurgerade aufgereiht: %s Muscheln, dann %s Knöpfe, dann %s Zündhölzer. Das hat jemand mit Absicht getan." % [ZAHLWORT[a] if a > 1 else "eine einzige von den", ZAHLWORT[b] if b > 1 else "genau einer der", ZAHLWORT[d] if d > 1 else "ein einzelnes der"]
		3: return "Drei Ziffern, mit Lippenstift geschrieben: %s. Darüber ein Pfeil, der von rechts nach links zeigt." % (c[2] + c[1] + c[0])
	return "Ein Zettel: »Für Notfälle. Es ist immer noch unser Tag minus eins.« Darunter das Datum einer Hochzeit: %d. %s." % _tag_plus(a * 10 + b, d)

static func _tag_plus(t: int, m: int) -> Array: return [t + 1, MONATE[m - 1]]
