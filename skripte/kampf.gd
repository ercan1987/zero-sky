class_name Kampf extends Node
## Rundenkampf mit Aktionspunkten, Wind und vier Angriffsarten. Jede Person laesst sich angreifen und entscheidet dann selbst.

signal gestartet
signal zug_gewechselt
signal beendet(sieg: bool)
signal zonenwahl(ziel: Figur)

const WIND := ["O", "SO", "S", "SW", "W", "NW", "N", "NO"]
const ARTEN := {"normal": ["Normal", 0, 0], "gezielt": ["Gezielt", 2, 0], "spezial": ["Spezial", 1, -10], "hacken": ["Hacken", 0, 0]}
## Koerperzonen fuer gezielte Angriffe: Name, Aufschlag auf die Trefferchance, Wirkung
const ZONEN := {
	"rumpf": ["Rumpf", 20, "Ein Viertel mehr Schaden"],
	"bein": ["Beine", 6, "Schritte kosten doppelt"],
	"arm": ["Arme", 2, "Trifft schlechter, richtet weniger an"],
	"auge": ["Kopf", -14, "Zwei Runden blind, oft kritisch"]}
const HACK_AP := 4
static func hack_ap() -> int: return HACK_AP - (1 if Talente.hat("hintertuer") else 0)
const HACK_RW := 11

var karte: Karte
var aktiv := false
var beschaeftigt := false
var am_zug: Figur
var reihe: Array[Figur] = []
var reichweite := {}
var _vor := {}
var wegvorschau: Array[Vector2i] = []
var art := "normal"
var wind_r := 0
var wind_s := 0
var duell := false
var gruppe := ""
var runde := 0
var _still := 0   # Runden ohne einen einzigen Angriff
var schnell := false
var zone := ""
## Brennende Felder: {zelle: Runden}
var feuer := {}
## Rauch: {zelle: Runden}
var rauch := {}
var _einmal := {}   # Talente, die nur einmal je Kampf wirken
var _schuesse := 0   # in dieser Runde
var _hinterhalt := false   # Erstschlag aus dem Schleichen
## Was gerade zum Werfen in der Hand liegt
var wurf := ""
## Felder in Laufweite, auf denen Schuetzen dich schlechter treffen
var schutzfelder := {}
var _totmann := false
## Fuer die Testlaeufe: wer in seinem Zug nichts getan hat
static var zuege := 0
static var untaetig: Array = []
var _geschossen := false
var _erst: Figur   # Ziel des Erstschlags
var _erstwurf := ""
var _schreck: Figur  # wer angegriffen wurde; alle anderen brauchen in Runde 1 einen Moment

static func waffe_ap() -> int:
	return int(Waffen.akt().ap)

## Aufschlag der Angriffsart: AP und Trefferchance. Der besondere Angriff haengt an der Waffe
static func aufschlag(a: String) -> Array:
	if a == "spezial": var z := Waffen.zug(); return [(0 if Waffen.fam() == "axt" and Waffen.umbau("a") else z[1]) - (1 if Talente.hat("meister") else 0), z[2]]
	if a == "gezielt" and Waffen.fam() == "harpune" and Waffen.umbau("a"): return [1, 0]
	return [ARTEN[a][1], ARTEN[a][2]]

## Du greifst jemanden an, der dir nichts getan hat
func provoziere(z: Figur) -> void:
	if z.daten.has("fass"): schiesse_fass(z); return
	if z.tot or z.aus or z.daten.get("kind", false): return
	if z.feindlich:
		if aktiv: greife_an(z)
		else: beginne("", z)
		return
	var g := karte.gruppe(z); var kira := karte.kira
	if g == "haus" and not aktiv: beginne("haus"); return
	karte.gefolge_bricht(z, g)
	match g:
		"haie": Spiel.flaggen["bruecke_feind"] = true
		"drohne": Spiel.flaggen["drohnen_sauer" if karte.ort == "teufelsberg" else "kuppel_sauer"] = true
		"horcher", "juno", "krabbe": pass
		"abholer": Spiel.flaggen["abholer_feind"] = true
		_ when Daten.FEINDGRUPPEN.has(g): Spiel.flaggen[g + "_feind"] = true
		_:
			if not Spiel.wut.has(karte.heim): Spiel.wut[karte.heim] = {"seit": Spiel.stunden, "tote": 0}
			Spiel.wut[karte.heim].seit = Spiel.stunden; Spiel.aendere_ruf(karte.heim, -15)
	if kira and (z == kira or g in ["alex", "kuppel", "juno", karte.heim]): _kira_bricht()
	for f in karte.figuren:
		if f == karte.strippe or f.tot or f.aus or f.feindlich or f.ist_begleiter: continue
		if f == z or (karte.gruppe(f) == g and Karte.abstand(f.zelle, z.zelle) < 22):
			karte.empoere(f)
			if aktiv and not f in reihe: reihe.append(f)
	if aktiv: greife_an(z)
	else: beginne(g if g in ["horcher", "abholer"] else "", z)

## Jemand wehrt sich gegen dich, etwa weil du klaust: Er faengt an, nicht du
func wehre_dich(z: Figur) -> void:
	if aktiv or z.tot or z.aus: return
	if not Spiel.wut.has(karte.heim): Spiel.wut[karte.heim] = {"seit": Spiel.stunden, "tote": 0}
	Spiel.wut[karte.heim].seit = Spiel.stunden; var g := karte.gruppe(z)
	for f in karte.figuren.duplicate():
		if f == karte.strippe or f.tot or f.aus or f.feindlich or f.ist_begleiter or f.phantom: continue
		if f == z or (karte.gruppe(f) == g and Karte.abstand(f.zelle, z.zelle) < 14 and karte.sicht(f.zelle, z.zelle)): karte.empoere(f, f != z)
	beginne("")

func _kira_bricht() -> void:
	var k := karte.kira
	Spiel.flaggen.erase("begleiter"); Spiel.flaggen["kira_feind"] = true
	k.ist_begleiter = false; karte.gefolge.erase(k); Spiel.team.erase("kira"); k.hp = maxi(k.hp, 20); karte.empoere(k, false); k.flieht = false
	karte.schwebetext(k.position, "Dafür hab ich nicht geladen!", Stil.KORALLE, 26); karte.hinweis.emit("Kira stellt sich gegen dich.")

## So weit hoert eine Bande ihre Leute rufen (in Feldern)
const WEITE := 30

func beginne(g: String, erst: Figur = null) -> void:
	if aktiv: return
	karte.ziele_an(false); karte._jagd = null; _erst = erst; _schreck = erst
	gruppe = g; duell = g == "duell"
	var bg := Bosse.beginnt(self, g) if Bosse.ist(g) else []
	if g == "haie": Spiel.flaggen["bruecke_feind"] = true; karte.aktualisiere_feinde()
	if g == "abholer": Spiel.flaggen["abholer_feind"] = true; karte.aktualisiere_feinde()
	if Daten.FEINDGRUPPEN.has(g): Spiel.flaggen[g + "_feind"] = true; karte.aktualisiere_feinde()
	for f in karte.figuren:
		if f.id == "vesna" and duell: f.feindlich = true
		if f.id == "horcher" and g == "horcher": f.feindlich = true
	var feinde := karte.figuren.filter(func(f): return f.feindlich and not f.tot)
	if Bosse.ist(g): feinde = bg
	elif g == "": # nur wer in der Naehe ist, kaempft mit
		feinde = feinde.filter(func(f): return f == erst or Karte.abstand(f.zelle, karte.strippe.zelle) < 17)
	elif g == "abholer": feinde = feinde.filter(func(f): return f.id == "abholer")
	elif Daten.FEINDGRUPPEN.has(g):
		feinde = feinde.filter(func(f): return karte.gruppe(f) == g or Karte.abstand(f.zelle, karte.strippe.zelle) < 14)
		if karte.stadt: # in einer grossen Stadt kommt keiner von der anderen Seite gerannt
			var nah := feinde.filter(func(f): return Karte.abstand(f.zelle, karte.strippe.zelle) < WEITE)
			if not nah.is_empty(): feinde = nah
	if feinde.is_empty(): return
	aktiv = true; runde = 0; _still = 0
	if erst == null: art = "normal"
	karte.strippe.weg.clear()
	for f in karte.figuren:
		if f.daten.get("kind", false): continue
		f.weg.clear()
		if not f.tot: f.position = karte.mitte(f.zelle); f._aktualisiere(); f.spiele(0)
	karte.strippe.hp = Spiel.hp; karte.strippe.hp_max = Spiel.max_hp(); karte.strippe.brennt = 0; karte.strippe.gelaehmt = 0
	_hinterhalt = erst != null and Spiel.schleicht; rauch = {}
	Spiel.schleicht = false
	reihe = [karte.strippe]
	for f in karte.gefolge: if not duell and not g.begins_with("ring") and not f.tot: reihe.append(f)
	if g == "abholer": for f in Nacht.helfer(karte): reihe.append(f)
	if Bosse.ist(g): for f in Bosse.helfer(self, g): if not f in reihe: reihe.append(f)
	_totmann = "totmann" in Spiel.talente; zone = ""; _einmal = {}
	for f in feinde: _staerke(f)
	for f in reihe + feinde: f.zonen = {}; f.remove_meta("standhaft")
	if Bosse.ist(g): for f in feinde: if f.has_meta("alt_schlauch"): f.zonen["schlauch"] = true
	for f in feinde: reihe.append(f)
	if g == "abholer" and Spiel.f("n_blind"): for f in feinde: f.zonen["auge"] = 2; f.zonen["lampe"] = true
	var ini := {}
	for f in reihe: ini[f] = (99.0 if "wache" in Spiel.talente or Talente.hat("voraus") else Spiel.attr.flink + randf() * 4) if f == karte.strippe else float(f.daten.get("flink", 4)) + randf() * 4
	if erst or (g == "abholer" and (Spiel.f("n_blind") or Spiel.f("n_hinterhalt"))): ini[karte.strippe] = 999.0
	reihe.sort_custom(func(a, b): return ini[a] > ini[b])
	Ton.musik("kampf"); Ton.fx("kampf_an", -3); gestartet.emit()
	if not duell and not g.begins_with("ring") and not Bosse.ist(g): karte.weicht_aus()
	if not schnell and not feinde.is_empty(): var laut: Figur = feinde[0]; get_tree().create_timer(.45).timeout.connect(func(): if is_instance_valid(laut) and not laut.tot: Ton.stimme(laut, "an"))
	_laufe()

func _laufe() -> void:
	while aktiv:
		runde += 1; _still += 1
		if _still > 5 and not duell and _verlaeuft(): return
		wind_r = posmod(wind_r + randi_range(-2, 2), 8); wind_s = randi_range(0, 3)
		if Bosse.ist(gruppe):
			Bosse.runde(self); if _pruefe_ende(): return
		for q in feuer.keys():
			feuer[q] -= 1; if feuer[q] <= 0: feuer.erase(q)
		for q in rauch.keys():
			rauch[q] -= 1; if rauch[q] <= 0: rauch.erase(q)
		_verstaerkung()
		for f in reihe.duplicate():
			if not aktiv: return
			if not is_instance_valid(f) or f.tot or f.angst: continue
			await _zug(f)
			if _pruefe_ende(): return

## Wer dir feind ist und den Kampf mitbekommt, steht nicht daneben, sondern kommt dazu
func _verstaerkung() -> void:
	if duell or gruppe.begins_with("ring") or Bosse.ist(gruppe) or gruppe == "abholer" or gruppe == "horcher": return
	for f in karte.figuren:
		if not f.feindlich or f.tot or f.aus or f.angst or f in reihe or f.phantom or f.daten.has("fass") or f.daten.has("boss"): continue
		if Karte.abstand(f.zelle, karte.strippe.zelle) > 16 or (karte.stadt and not karte.erreichbar(f.zelle, karte.strippe.zelle)): continue
		reihe.append(f); _staerke(f); f.zonen = {}; f.weg.clear(); f.position = karte.mitte(f.zelle); f._aktualisiere(); karte.hinweis.emit("%s kommt dazu." % f.anzeigename())

func _zug(f: Figur) -> void:
	am_zug = f
	f.ap = Spiel.max_ap() if f == karte.strippe else int(f.daten.ap)
	if _schreck and runde == 1 and f != karte.strippe and not f.ist_begleiter and f != _schreck: f.ap = f.ap / 2
	if f == karte.strippe:
		_schuesse = 0
		if runde == 1 and Talente.hat("antritt"): f.ap += 2
		if Talente.hat("stand"): f.gelaehmt = mini(f.gelaehmt, 1); if f.zonen.has("netz"): f.zonen.netz = 1
		if Talente.hat("feuerfest"): f.brennt = mini(f.brennt, 1)
	elif runde == 1 and f.feindlich and Talente.hat("voraus"): f.ap = maxi(1, f.ap - 2)
	if f.gelaehmt > 0: f.ap = maxi(1, f.ap - f.gelaehmt); f.gelaehmt = 0
	if f.zonen.get("auge", 0) > 0: f.zonen.auge -= 1
	if f.zonen.has("fest"): f.zonen.erase("fest")
	if f.zonen.has("liegt"): f.zonen.erase("liegt"); f.zonen["fest"] = true; karte.schwebetext(f.position, "Rappelt sich auf", Stil.GRAU, 22)
	if f.zonen.has("netz"):
		f.zonen.netz -= 1; if f.zonen.netz <= 0: f.zonen.erase("netz"); karte.schwebetext(f.position, "Befreit sich", Stil.GRAU, 22)
	if f.zonen.has("blut"):
		var bl: Array = f.zonen.blut; bl[0] -= 1; if bl[0] <= 0: f.zonen.erase("blut")
		if not schnell: karte.blut.treffer(f, f.position, .35)
		_schade(f, bl[1], null, false, "Blutung"); await _warte(.3)
		if f.tot or not aktiv: return
	if f == karte.strippe and "nanoblut" in Spiel.talente and Spiel.hp < Spiel.max_hp(): f.hp = mini(f.hp + 3, f.hp_max); Spiel.hp = f.hp; Spiel.geaendert.emit(); karte.schwebetext(f.position, "+3", Stil.WASSER, 24)
	if feuer.has(f.zelle) and not (f == karte.strippe and Tracht.satz("tiefsee")): f.brennt = maxi(f.brennt, 2)
	elif f.brennt > 0 and karte.nass(f.zelle): f.brennt = 0; karte.schwebetext(f.position, "Gelöscht", Stil.WASSER, 24)
	if f.brennt > 0:
		f.brennt -= 1; _schade(f, maxi(1, (6 if feuer.has(f.zelle) else 4) - (Spiel.schutz_gegen("hitze") / 3 if f == karte.strippe else 0)), null, false, "Feuer")
		await _warte(.35)
		if f.tot or not aktiv: return
	if f == karte.strippe:
		beschaeftigt = false; _berechne(); zug_gewechselt.emit()
		karte._folge = true; karte.kamera.position = karte._begrenzt(f.position)
		Ton.fx("zug", -6)
		if _erst:
			var z := _erst; _erst = null
			if _erstwurf != "": var ew := _erstwurf; _erstwurf = ""; wirf(ew, z.zelle)
			elif not z.tot: greife_an(z)
		while aktiv and am_zug == f and not f.tot: await get_tree().process_frame
	else:
		beschaeftigt = true; _geschossen = false; zug_gewechselt.emit()
		if not schnell and not f.flieht: karte.kamera.position = karte._begrenzt(f.position)
		await _warte(.08 if f.flieht else .3)
		var ap0 := f.ap; var z0 := f.zelle; var hp0 := karte.strippe.hp; await _ki(f)
		if is_instance_valid(f) and not f.tot and aktiv: zuege += 1; if f.zelle == z0 and f.ap == ap0 and not _geschossen and karte.strippe.hp == hp0: untaetig.append("%s d%d %s" % [f.id, int(Karte.abstand(f.zelle, karte.strippe.zelle)), "flieht" if f.flieht else ""])

func _warte(s: float) -> void:
	if schnell: await get_tree().process_frame
	else: await get_tree().create_timer(s).timeout

func beende_zug() -> void:
	if aktiv and am_zug == karte.strippe and not beschaeftigt:
		am_zug = null; reichweite = {}; wegvorschau = []; wurf = ""

## Nur noch Fluechtende uebrig: laufen lassen
## Nimmt gerade am Kampf teil und muss deshalb zu sehen sein
func kaempft(f: Figur) -> bool:
	return aktiv and f in reihe and not f.tot and not f.angst

func nur_fluechtende() -> bool:
	return aktiv and reihe.all(func(f): return not is_instance_valid(f) or f.tot or not f.feindlich or f.flieht)

func lass_laufen() -> void:
	if not nur_fluechtende() or am_zug != karte.strippe or beschaeftigt: return
	for f in reihe:
		if f.feindlich and not f.tot: _entkommt(f, false)
	beende_zug()

func kann_ablegen() -> bool:
	return aktiv and not duell and karte.marken.has("exit") and am_zug == karte.strippe and not beschaeftigt and Karte.abstand(karte.strippe.zelle, karte.marken["exit"]) <= 3.0

## Mit dem Boot aus dem Kampf fliehen
func lege_ab() -> void:
	if duell: karte.hinweis.emit("Aus einem Duell läuft man nicht weg. Vesna würde dich bis Hamburg verfolgen."); return
	if not kann_ablegen(): karte.hinweis.emit("Lauf näher an dein Boot, dann kannst du fliehen."); return
	aktiv = false; am_zug = null; reichweite = {}; wegvorschau = []; beschaeftigt = false
	Ton.musik(Daten.ORTE[karte.ort].musik); zug_gewechselt.emit(); karte.ausgang.emit()

# --- Laufweite -----------------------------------------------------------------------
func _felder(f: Figur, ap: int) -> Dictionary:
	var kosten := {f.zelle: 0}; _vor = {}
	if f.zonen.has("netz"): return kosten
	var offen: Array = [[0, f.zelle]]
	var belegt := {}
	for g in karte.figuren:
		if g != f and not g.tot: belegt[g.zelle] = true
	while not offen.is_empty():
		var bi := 0
		for i in range(1, offen.size()):
			if offen[i][0] < offen[bi][0]: bi = i
		var akt: Array = offen[bi]; offen.remove_at(bi)
		var z: Vector2i = akt[1]
		if akt[0] > kosten[z]: continue
		for j in range(-1, 2): for i in range(-1, 2):
			if i == 0 and j == 0: continue
			var n := z + Vector2i(i, j)
			if not karte.begehbar(n) or belegt.has(n): continue
			if i != 0 and j != 0 and not (karte.begehbar(z + Vector2i(i, 0)) and karte.begehbar(z + Vector2i(0, j))): continue
			var k: int = akt[0] + (2 if karte.wert(n) == 2 and not (f == karte.strippe and ("seebeine" in Spiel.talente or Tracht.mod("nass") > 0)) and f.id != "krabbe" else 1) * (2 if f.zonen.has("bein") else 1) + (4 if feuer.has(n) and f != karte.strippe else 0)
			if k > ap: continue
			if not kosten.has(n) or k < kosten[n]: kosten[n] = k; _vor[n] = z; offen.append([k, n])
	return kosten

func _weg(z: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	while _vor.has(z): r.push_front(z); z = _vor[z]
	return r

func _berechne() -> void:
	if am_zug == karte.strippe and karte.strippe.ap <= 1 and runde > 0 and Talente.hat("atem") and not _einmal.has("atem"): _einmal["atem"] = true; karte.strippe.ap += 4; karte.schwebetext(karte.strippe.position + Vector2(0, -30), "Zweiter Atem +4 AP", Stil.SENF, 26)
	reichweite = _felder(karte.strippe, karte.strippe.ap); reichweite.erase(karte.strippe.zelle); schutzfelder = {}
	var s: Array = reihe.filter(func(g): return is_instance_valid(g) and g.feindlich and not g.tot and not g.flieht and reichweite_von(g) > 2)
	if s.is_empty(): return
	for z: Vector2i in reichweite:
		if s.all(func(g): return deckung(g.zelle, z) or not karte.sicht(g.zelle, z)): schutzfelder[z] = true

func reichweite_von(f: Figur) -> int:
	return int(f.daten.get("rw", Daten.GEGENSTAENDE[f.daten.get("waffe", "faust")].rw))

func maus(z: Vector2i) -> void:
	wegvorschau = []
	if aktiv and am_zug == karte.strippe and not beschaeftigt and reichweite.has(z) and not (karte.schwebt is Figur): wegvorschau = _weg(z)

func klick(z: Vector2i, ziel: Variant) -> void:
	if am_zug != karte.strippe or beschaeftigt: return
	if wurf != "": wirf(wurf, ziel.zelle if ziel is Figur else z); return
	if ziel is Figur and not ziel.tot:
		if ziel.feindlich or ziel.daten.has("fass"): greife_an(ziel)
		else: karte.hinweis.emit(karte.beschreibe(ziel))
		return
	if reichweite.has(z) and wurf == "":
		var k: int = reichweite[z]; var p := _weg(z)
		if p.is_empty(): return
		beschaeftigt = true; wegvorschau = []; karte.strippe.geschw = 5.5; karte._folge = true
		karte.strippe.gehe(p); await karte.strippe.angekommen
		if p.any(func(q): return feuer.has(q)): karte.strippe.brennt = 2; karte.schwebetext(karte.strippe.position, "Du brennst!", Stil.KORALLE, 26)
		if k > 5: Bosse.laut(self, karte.strippe.zelle) # wer rennt, ist zu hoeren
		karte.strippe.ap -= k; beschaeftigt = false; _berechne(); zug_gewechselt.emit()
	elif karte.begehbar(z): karte.hinweis.emit("Zu weit für diese Runde.")

# --- Angriff -----------------------------------------------------------------------------
func windwert(a: Vector2i, b: Vector2i) -> int:
	if wind_s == 0 or a == b: return 0
	var w := Vector2.from_angle(wind_r * PI / 4)
	var bild := karte.mitte(b) - karte.mitte(a); bild.y *= 2
	var s := bild.normalized().dot(w) * wind_s * 5
	if am_zug == karte.strippe:
		if "windleser" in Spiel.talente: s = maxf(s, 0) * 2
	return int(round(s))

func deckung(a: Vector2i, b: Vector2i) -> bool:
	var l := karte.linie(a, b)
	for i in range(maxi(0, l.size() - 2), l.size()):
		if karte.wert(l[i]) == 1: return true
	return false

func angriff_ap() -> int:
	return hack_ap() if art == "hacken" else waffe_ap() + int(aufschlag(art)[0])

func chance(v: Figur, z: Figur) -> int:
	var d := Karte.abstand(v.zelle, z.zelle)
	var c := 0.0; var fern := false
	if v == karte.strippe and art == "hacken":
		return 0 if d > HACK_RW or not karte.sicht(v.zelle, z.zelle) else int(clampf(18 + Spiel.fert("hacken") + (10 if Talente.hat("hintertuer") else 0) + (10 if int(z.daten.get("hack", 0)) == 2 else 0) - d * 2, 5, 95))
	if v == karte.strippe:
		var w := Waffen.akt()
		fern = _fernwaffe(w)
		c = 22 + Spiel.fert(w.f) + int(Spiel.attr.auge) * 2 + int(aufschlag(art)[1]) + (10 if Waffen.fam() == "nadler" and Waffen.umbau("a") else (8 if Waffen.fam() == "axt" and Waffen.umbau("a") else 0)) + 4 * Ausbau.stufe("w_" + Spiel.waffe)
		if art == "gezielt": c += (10 if Talente.hat("ruhig") else 0) + int(zonen_von(z).get(zone if zone != "" else "rumpf", ZONEN.rumpf)[1])
		if d > int(w.rw) + .5: return 0
	else:
		var rw := int(v.daten.get("rw", Daten.GEGENSTAENDE[v.daten.get("waffe", "faust")].rw))
		fern = rw > 2; c = 8 + float(v.daten.fert) - (99 if v.zonen.has("netz") and not fern else 0) - (25 if v.zonen.get("auge", 0) > 0 else 0) - (10 if v.zonen.has("arm") else 0)
		if v.ist_begleiter and Talente.hat("anfuehrer"): c += 12
		if d > rw + .5: return 0
	var ecke := v == karte.strippe and Talente.hat("ecke")
	if fern:
		if not karte.sicht(v.zelle, z.zelle): return 0
		c -= maxf(0, d - 3) * (1.6 if v == karte.strippe and Talente.hat("korn") else 3.2); c += windwert(v.zelle, z.zelle)
		if not ecke and deckung(v.zelle, z.zelle): c -= 18
		if d < 1.6: c -= 12
		if not ecke and im_rauch(v.zelle, z.zelle): c -= 38
	c -= Spiel.ausweichen() if z == karte.strippe else int(z.daten.get("aus", 0))
	if z.zonen.has("liegt") or z.zonen.has("netz"): c += 20
	return int(clampf(c, 5, 95))

static func _fernwaffe(w: Dictionary) -> bool: return w.f == "schiessen"

func im_rauch(a: Vector2i, b: Vector2i) -> bool:
	if rauch.is_empty(): return false
	return rauch.has(a) or rauch.has(b) or karte.linie(a, b).any(func(q): return rauch.has(q))

func warum_nicht(z: Figur) -> String:
	if z.daten.has("fass") and art == "hacken": return "Ein Fass hat kein Netz."
	var w := Waffen.akt()
	if karte.strippe.ap < angriff_ap(): return "Zu wenig Aktionspunkte (%d nötig)." % angriff_ap()
	if art == "hacken": return "" if chance(karte.strippe, z) > 0 else "Kein Signal."
	if w.has("mun") and not Spiel.hat(w.mun, _schuss()): return "Keine Munition: %s." % Daten.GEGENSTAENDE[w.mun].n
	if Karte.abstand(karte.strippe.zelle, z.zelle) > int(w.rw) + .5: return "Außer Reichweite."
	if chance(karte.strippe, z) == 0: return "Keine freie Schusslinie."
	return ""

## Welche Koerperzonen man gerade anvisieren kann
func zonen_von(z: Figur) -> Dictionary: return ZONEN if not z.daten.has("boss") else (Boss.zonen(karte.strippe, z) if z.daten.boss == "abholer" else Bosse.zonen(z))

func greife_an(z: Figur) -> void:
	if z.daten.get("kind", false): karte.hinweis.emit("Nein. Nicht auf ein Kind."); return
	var g := warum_nicht(z)
	if g != "":
		karte.hinweis.emit(g); Ton.fx("leer" if g.begins_with("Keine Mun") else "fehler", -10); return
	if art == "gezielt" and zone == "":
		if schnell or z.daten.has("fass") or z.daten.is_empty(): zone = "rumpf"
		else: zonenwahl.emit(z); return
	var w := Waffen.akt()
	beschaeftigt = true; wegvorschau = []
	karte.strippe.ap -= angriff_ap()
	if art == "hacken":
		await _hacke(z)
		beschaeftigt = false
		if aktiv and not _feinde_da(): am_zug = null; return
		if aktiv: _berechne(); zug_gewechselt.emit()
		return
	if w.has("mun") and not (Talente.hat("sparsam") and randi() % 3 == 0): Spiel.nimm(w.mun, _schuss())
	if _fernwaffe(w): _schuesse += 1
	if art == "spezial" and Waffen.fam() == "nadler": await _dauerfeuer(z); return
	var s := randi_range(w.s[0], w.s[1]) + wucht(w)
	if zone == "rumpf" and art == "gezielt": s = int(s * 1.25)
	var wb := Ausbau.stufe("w_" + Spiel.waffe); s = int(s * (1.0 + .12 * wb)) + wb
	var zo := zone if art == "gezielt" else ""; zone = ""
	await _schlag(karte.strippe, z, chance(karte.strippe, z), s, _fernwaffe(w), w.ton, art == "spezial" and Waffen.fam() == "stange", int(w.get("brand", 0)), 4 + int(Spiel.attr.auge) + (15 if "kaltauge" in Spiel.talente else 0) + (8 if Ausbau.stufe("visier") > 2 else 0) + Tracht.mod("krit") + (28 if zo == "auge" else (10 if zo != "" else 0)), zo, wirkung())
	beschaeftigt = false
	if aktiv and not _feinde_da(): am_zug = null; return
	if aktiv: _berechne(); zug_gewechselt.emit()

func _schlag(v: Figur, z: Figur, c: int, s: int, fern: bool, ton: String, lahm := false, brand := 0, krit := 5, zo := "", wirk := {}) -> void:
	_still = 0; var hinten := 1.0 if fern or z.daten.has("fass") else von_hinten(v, z)
	v.blicke(z.zelle); v.spiele(2)
	await _warte(.22 if not fern else .24)
	if fern:
		if z.id != "pfeife": Bosse.laut(self, v.zelle)
		Ton.fx(SCHUSS.get(ton, "schuss_nagler"), -3, 1.0, v.position)
		if not schnell: await karte.geschoss(v.position + Vector2(0, -78), z.position + Vector2(randf_range(-6, 6), -60), ton)
	else:
		if Wesen.art(v.id) != "mensch" or randi() % 4 == 0: Ton.stimme(v, "an", -5)
		Ton.fx("schwung_schwer" if ton == "blech" else "schwung", -6, 1.0, v.position)
	if z == karte.strippe and fern and "spiegelhaut" in Spiel.talente and randi() % 5 == 0:
		Ton.fx("daneben", -4, 1.0, z.position); karte.schwebetext(z.position, "Abgeprallt", Stil.WASSER, 26); await _warte(.4)
		if v.anim == 2: v.spiele(0)
		return
	if z.daten.has("fass"):
		var sass := randi() % 100 < c
		if z.id == "pfeife" and fern: Bosse.laut(self, z.zelle if sass else v.zelle) # die getroffene Pfeife heult lauter als der Schuss
		if sass: explodiere(z); _hinterhalt = false
		else: Ton.fx("daneben", -4, 1.0, z.position); karte.schwebetext(z.position, "Daneben", Stil.GRAU, 24)
		await _warte(.5)
		if v.anim == 2: v.spiele(0)
		return
	if fern and Bosse.spiegelt(z, zo):
		Ton.fx("daneben", -2, 1.2, z.position); karte.schwebetext(z.position, "Zurückgeworfen!", Stil.SENF, 28); karte.strahl(z.position + Vector2(0, -150), v.position + Vector2(0, -70), Color(1, .95, .7)); await _warte(.35)
		if v.anim == 2: v.spiele(0)
		_schade(v, maxi(2, s / 2 - (Spiel.schutz_gegen(Tracht.art_von(ton, fern, Spiel.waffe)) if v == karte.strippe else 0)), z, false); await _warte(.3)
		if v == karte.strippe and not v.has_meta("spiegelrat"): v.set_meta("spiegelrat", true); karte.hinweis.emit("Was den Spiegel trifft, kommt zurück. Gezielt auf die Beine, oder den Spiegel selbst zerbrechen.")
		return
	if randi() % 100 < c:
		var k := randi() % 100 < krit
		if v == karte.strippe:
			if Talente.hat("erster") and not _einmal.has("erster"): _einmal["erster"] = true; k = true
			if fern and Talente.hat("bolzen") and _schuesse > 1 and v.ap < waffe_ap(): k = true
			if Talente.hat("henker") and z.hp * 3 < z.hp_max: s = int(s * 1.5)
		elif v.ist_begleiter and Talente.hat("anfuehrer"): s = int(s * 1.25)
		if k and z == karte.strippe and randi() % 100 < Tracht.mod("kopfschutz"): k = false; karte.schwebetext(z.position + Vector2(0, 34), "Der Helm hält", Stil.WASSER, 22)
		if k and not (z == karte.strippe and Tracht.satz("schwer")): s = int(s * 1.75)
		var ar := Tracht.art_von(ton, fern, Spiel.waffe if v == karte.strippe else str(v.daten.get("waffe", "")))
		var rs := Spiel.schutz_gegen(ar) if z == karte.strippe else Tracht.panzer(z, ar)
		if z.daten.has("boss"): var sf := Boss.schutz(self, v, z, zo) if z.daten.boss == "abholer" else Bosse.schutz(self, v, z, zo); rs = Tracht.panzer(z, ar, sf[0]) if sf[0] > 0 and sf[0] < 50 else sf[0]; s = int(s * sf[1])
		if fern and ton == "harpune": rs = rs / 2
		if v == karte.strippe and Talente.hat("schwach") and rs < 50: rs = maxi(0, rs - 3)
		if v == karte.strippe and hinten > 1.0 and wirk.get("fam", "") == "klinge": s = int(s * hinten); karte.schwebetext(z.position + Vector2(0, -46), "Aus dem Schatten" if hinten > 2.5 else "Von hinten", Stil.SENF, 24)
		elif v == karte.strippe and _hinterhalt: s = int(s * (2.0 if Talente.hat("nichts") else 1.4))
		s = maxi(1, s - rs)
		if not fern: Ton.fx(_nahklang(v, ton), -3, 1.0, z.position)
		var stoff := Wesen.art(z.id)
		Ton.fx("treffer_blech" if stoff in ["maschine", "falke"] else ("treffer_kaefer" if stoff in ["krabbe", "kaefer"] else "treffer_fleisch"), -4 if fern or k else -8, 1.0, z.position)
		if k and stoff != "maschine": Ton.fx("platsch", -6, 1.0, z.position)
		if lahm: z.gelaehmt = 1 if z == karte.strippe and Tracht.mod("stand") > 0 else (5 if v == karte.strippe and Waffen.umbau("b") else 3); karte.schwebetext(z.position + Vector2(0, 30), "Gelähmt −%d AP" % z.gelaehmt, Stil.WASSER, 22)
		if brand > 0 and not (z == karte.strippe and Tracht.satz("tiefsee")): z.brennt = brand
		if v == karte.strippe and not fern and "kielholer" in Spiel.talente: z.gelaehmt += 1
		if z.daten.has("boss") and zo != "":
			if z.daten.boss == "abholer": Boss.getroffen(self, z, zo)
			else: Bosse.getroffen(self, z, zo)
		elif zo == "bein" or zo == "arm":
			if not z.zonen.has(zo): karte.schwebetext(z.position + Vector2(0, 30), {"bein": "Lahm", "arm": "Arm getroffen"}[zo], Stil.WASSER, 22)
			z.zonen[zo] = true
		elif zo == "auge": z.zonen["auge"] = 2; karte.schwebetext(z.position + Vector2(0, 30), "Geblendet", Stil.WASSER, 22)
		var nass := ton == "blitz" and karte.nass(z.zelle); var stelle := z.zelle
		_wirke(v, z, s, k, wirk)
		_schade(z, s, v, k)
		if v == karte.strippe and not fern and Talente.hat("doppelt") and randi() % 4 == 0 and is_instance_valid(z) and not z.tot and z.feindlich: await _warte(.22); karte.schwebetext(z.position + Vector2(0, -46), "Doppelschlag", Stil.SENF, 24); _schade(z, s, v, false)
		if wirk.has("zieh") and is_instance_valid(z) and not z.tot: await _einholen(v, z)
		if nass: _strom(stelle, maxi(3, s / 2), z)
	else:
		if fern: Ton.fx("daneben", -4, 1.0, z.position)
		karte.schwebetext(z.position, "Daneben", Stil.GRAU, 24)
		if z == karte.strippe and not fern and Talente.hat("gegen") and v.feindlich and not v.tot and Karte.abstand(v.zelle, z.zelle) < 2.3:
			var gw := Waffen.akt(); if gw.f != "nahkampf": gw = Waffen.akt("faust")
			await _warte(.2); z.blicke(v.zelle); karte.schwebetext(z.position + Vector2(0, -40), "Gegenschlag", Stil.SENF, 24); Ton.fx(_nahklang(z, gw.ton), -3, 1.0, v.position)
			_schade(v, maxi(1, randi_range(gw.s[0], gw.s[1]) + wucht(gw) - Tracht.panzer(v, Tracht.art_von(gw.ton, false, Spiel.waffe if gw.f == "nahkampf" else "faust"))), z, false)
	if v == karte.strippe: _hinterhalt = false
	if is_instance_valid(z) and not z.tot and not fern and z.gelaehmt < 4: z.blicke(v.zelle)
	await _warte(.42)
	if v.anim == 2: v.spiele(0)
	if z.anim == 3: z.spiele(0)

const SCHUSS := {"nagler": "schuss_nagler", "harpune": "schuss_harpune", "leucht": "schuss_pistole", "boje": "schuss_drohne", "blitz": "schuss_blitz", "blech": "schuss_drohne"}
## Womit jemand zuschlaegt, hoert man
func _nahklang(v: Figur, ton: String) -> String:
	var a := Wesen.art(v.id)
	if a in ["krabbe", "kaefer"]: return "schere"
	if a in ["hund", "katze", "affe", "molch", "kaiman", "falke"]: return "biss"
	if ton == "blitz": return "hieb_schock"
	if ton == "blech": return "hieb_axt"
	var w: String = Spiel.waffe if v == karte.strippe else str(v.daten.get("waffe", "faust"))
	return "hieb_klinge" if Waffen.FAM.get(w, "") == "klinge" else "hieb_faust"

## Hacken: Drohnen brennen durch, Implantate setzen aus
func _hacke(z: Figur) -> void:
	_still = 0
	var L := karte.strippe
	L.blicke(z.zelle); Ton.fx("funk")
	if not schnell: karte.datenstrahl(L.position + Vector2(0, -95), z.position + Vector2(0, -70))
	await _warte(.45)
	if randi() % 100 < chance(L, z):
		var t := int(z.daten.get("hack", 0))
		var s := randi_range(16, 26) if t == 2 else (randi_range(9, 15) if t == 1 else randi_range(3, 7))
		z.gelaehmt = (3 if t > 0 else 5) if not Talente.hat("kaltstart") else (6 if z.daten.has("boss") else 99)
		Ton.fx("blitz"); karte.schwebetext(z.position + Vector2(0, 30), "Setzt aus" if z.gelaehmt > 9 else "Überlastet −%d AP" % z.gelaehmt, Stil.WASSER, 22)
		_schade(z, s, L, false)
		if Talente.hat("netz") and not z.tot and z.feindlich and not z.daten.has("boss") and Wesen.art(z.id) in ["maschine", "falke"]: _uebernimm(z)
	else: Ton.fx("fehler", -8); karte.schwebetext(z.position, "Blockiert", Stil.GRAU, 24)
	await _warte(.4)
	if z.anim == 3: z.spiele(0)

func _schade(z: Figur, s: int, v: Figur, krit: bool, was := "") -> void:
	if z.daten.get("kind", false): return
	if z == karte.strippe and was != "" and ("eisenlunge" in Spiel.talente or Ausbau.stufe("schirm") > 1): s = maxi(1, s / 2)
	_staerke(z)
	if z == karte.strippe:
		if was in ["Feuer", "Strom im Wasser", "Brandflasche", "Schockkugel"] and Talente.hat("feuerfest"): s = maxi(1, s * 2 / 3)
		if z.hp * 4 < z.hp_max and Talente.hat("unbeugsam"): s = (s + 1) / 2
	z.hp -= s
	if not schnell and was == "" and (not gruppe.begins_with("ring") or krit): karte.blut.treffer(z, v.position if v else z.position, clampf(float(s) / z.hp_max * 1.6 + (.35 if krit else 0.0), .1, 1.4))
	if z == karte.strippe and z.hp <= 0 and _totmann: _totmann = false; z.hp = 1; karte.schwebetext(z.position + Vector2(0, -40), "Totmannschalter!", Stil.SENF, 30)
	if z == karte.strippe and z.hp <= 0 and not gruppe.begins_with("ring") and Talente.hat("aufstehen") and not _einmal.has("aufstehen"): _einmal["aufstehen"] = true; z.hp = z.hp_max / 4; karte.schwebetext(z.position + Vector2(0, -40), "Noch nicht!", Stil.SENF, 30)
	if z == karte.strippe and z.hp <= 0 and gruppe.begins_with("ring"): z.hp = 1; Spiel.hp = 1; _ausgezaehlt(); return
	if z == karte.strippe and krit and randf() < (.12 if Talente.hat("knochen") else .5): Spiel.verwunde(["arm", "bein", "kopf"].pick_random())
	karte.schwebetext(z.position, ("%d!" % s) if krit else str(s), Stil.SENF if krit else (Stil.KORALLE if z == karte.strippe or z.ist_begleiter else Stil.SALZ), 40 if krit else 32)
	if z == karte.strippe: Spiel.hp = maxi(0, z.hp); Spiel.geaendert.emit()
	if z.ist_begleiter and z.id in Spiel.team: Spiel.team_hp[z.id] = maxi(1, z.hp)
	if krit and v: karte.hinweis.emit("Kritischer Treffer: %s nimmt %d Schaden." % [z.anzeigename(), s])
	elif was != "": karte.hinweis.emit("%s verliert %d durch %s." % [z.anzeigename(), s, was])
	if duell and z.id == "vesna" and z.hp <= 14: z.hp = 14; z.feindlich = false; return
	if z.daten.get("boss", "") == "abholer" and z.hp <= z.hp_max * .3: Boss.knie(self, z); return
	if z.daten.has("boss") and z.daten.boss != "abholer" and z.hp <= z.hp_max * .3 and Bosse.knie(self, z): return
	if z.hp <= 0: _stirb(z, v, krit or s >= z.hp_max * .5, was)
	else: z.spiele(3); Ton.stimme(z, "weh")

## Im Ring stirbt keiner: Wer am Boden liegt, hat verloren und steht wieder auf
func _ausgezaehlt() -> void:
	Spiel.flaggen["ring_verloren" if karte.heim == "alex" else "tk_ringer_verloren"] = true; Spiel.flaggen.erase(gruppe + "_feind")
	for f in reihe: if f != karte.strippe and not f.tot: f.hp = f.hp_max; f.feindlich = false; f.weg.clear(); f.spiele(0)
	karte.strippe.spiele(3); karte.hinweis.emit("Du gehst zu Boden. Jupp zählt bis zehn. Er zählt sehr schnell." if karte.heim == "alex" else "Du gehst zu Boden. Der Rote Riese verbeugt sich und holt dir ein Kissen."); Spiel.geaendert.emit()

func _stirb(z: Figur, von: Figur = null, hart := false, was := "") -> void:
	z.sterbe(von, hart, was in ["Feuer", "Brand", "Flammen"] or z.brennt > 0 and was != "")
	if z == karte.strippe: return
	if z.ist_begleiter:
		karte.hinweis.emit("%s geht zu Boden." % z.anzeigename()); return
	if von == karte.strippe and am_zug == von and Talente.hat("rausch"): von.ap += 3; karte.schwebetext(von.position + Vector2(0, -30), "+3 AP", Stil.SENF, 26)
	karte.hinweis.emit("%s ist besiegt." % z.anzeigename()); var stumm := Spiel.stumme()
	Spiel.gib_xp(int(z.daten.get("xp", 20)))
	if gruppe in ["haus", "orchidee"]: return # steht vielleicht wieder auf, und Beute gibt es keine
	if gruppe.begins_with("ring"): return # steht nach dem Kampf wieder auf
	if Spiel.wut.has(karte.heim) and karte.gruppe(z) == karte.heim: Spiel.wut[karte.heim].tote = int(Spiel.wut[karte.heim].tote) + 1; Spiel.aendere_ruf(karte.heim, -20); Spiel.tu(karte.heim + "_blut")
	if Daten.FIGUREN.has(z.marke) or z.id in ["kira", "juno"] or z.daten.get("wer", false): Spiel.person_tot(z.id)
	for b in z.daten.get("beute", []):
		if randf() < b[2]: z.beute.append([b[0], b[1]])
	var kl := Tracht.abgelegt(z); if kl != "": z.beute.append([kl, 1])
	if Spiel.f(z.id + "_tot"): for b in Nachlass.jetzt(z.id): z.beute.append(b.duplicate())
	if Spiel.stumme().size() > stumm.size(): Spiel.pruefe_auftraege(stumm)
	if not Spiel.tote.has(karte.ort): Spiel.tote[karte.ort] = []
	Spiel.tote[karte.ort].append(z.marke)
	if z.id == "horcher": Spiel.flaggen["horcher_tot"] = true; Spiel.flaggen["wissen_himmel"] = true; Spiel.setze_quest("zaehler", 3)

## Findet fuenf Runden lang keiner den anderen, ist der Kampf aus
func _verlaeuft() -> bool:
	for f in reihe: # wer sich in eine Ecke verkrochen hat, schleicht sich davon
		if is_instance_valid(f) and f.flieht and not f.tot and f.feindlich: _entkommt(f, false)
	if not _feinde_da(): return _pruefe_ende()
	aktiv = false; am_zug = null; reichweite = {}; wegvorschau = []; beschaeftigt = false
	karte.hinweis.emit("Keiner findet den anderen."); Ton.musik(Daten.ORTE[karte.ort].musik); karte.kommt_zurueck(); beendet.emit(true); return true

func _feinde_da() -> bool:
	for f in reihe:
		if is_instance_valid(f) and f.feindlich and not f.tot and not f.angst: return true
	return false

func _pruefe_ende() -> bool:
	if not aktiv: return true
	if karte.strippe.tot:
		aktiv = false; am_zug = null; beendet.emit(false); return true
	if not _feinde_da():
		aktiv = false; am_zug = null; reichweite = {}; wegvorschau = []; beschaeftigt = false; Ton.spaeter(1.1, "kampf_aus", null, -6)
		feuer.clear(); _gib_frei()
		if Talente.hat("wuchs") and Spiel.hp > 0 and Spiel.hp < Spiel.max_hp(): Spiel.hp = mini(Spiel.max_hp(), Spiel.hp + Spiel.max_hp() / 4); karte.strippe.hp = Spiel.hp; Spiel.geaendert.emit()
		for b in karte.gefolge:
			if b.tot: b.steh_auf(); b.hp = 8; Spiel.team_hp[b.id] = 8; karte.hinweis.emit("%s rappelt sich wieder auf." % b.anzeigename())
		if duell:
			Spiel.wirke(["set:juno_frei", "set:bruecke_frei", "quest:juno:9", "xp:200"]); karte.hinweis.emit("Vesna senkt die Axt: »Genug. Nimm die Codeleserin. Du hast sie dir verdient.«")
		if Spiel.f("bruecke_feind") and karte.ort == "oberbaum" and karte.figuren.all(func(f): return f.tot or f.angst or not f.id in Karte.HAIE):
			Spiel.flaggen["haie_tot"] = true; Spiel.wirke(["set:juno_frei", "quest:juno:9"])
		_banden_besiegt()
		if gruppe.begins_with("ring"):
			for f in reihe: if f.tot: f.steh_auf(); f.angst = false; f.feindlich = false; f.hp = f.hp_max
		if karte.ort == "kuppel" and Spiel.quest("kuppel") == 1 and karte.figuren.all(func(f): return f.tot or f.id != "drohne"): Spiel.wirke(["quest:kuppel:9"])
		Ton.musik(Daten.ORTE[karte.ort].musik); karte.kommt_zurueck(); beendet.emit(true); return true
	return false

## Ist eine ganze Gruppe erledigt oder verjagt, wirkt ihr Eintrag aus SIEG
func _banden_besiegt() -> void:
	for g: String in Daten.FEINDGRUPPEN:
		if Daten.FEINDGRUPPEN[g] != karte.heim or Spiel.f(g + "_weg") or not karte.figuren.any(func(f): return karte.gruppe(f) == g and (f.tot or f.angst)): continue
		# Liegt der Anfuehrer, geben die auf, die weit weg sind
		var kopf_weg: bool = karte.stadt != null and karte.figuren.any(func(f): return karte.gruppe(f) == g and f.daten.get("wer", false) and (f.tot or f.angst or f.aus))
		if karte.figuren.all(func(f): return karte.gruppe(f) != g or f.tot or f.angst or f.aus or (kopf_weg and Karte.abstand(f.zelle, karte.strippe.zelle) >= WEITE)) and not _anderswo(g): Spiel.flaggen[g + "_weg"] = true; Spiel.wirke(Daten.SIEG.get(g, []))

## Steht im Nachbarviertel noch jemand aus der Gruppe?
func _anderswo(g: String) -> bool:
	for v in Daten.karten(karte.heim):
		if v == karte.ort: continue
		for m in Karte.BESETZUNG[v]:
			var id: String = Karte.BESETZUNG[v][m]
			if Daten.FIGUREN[id].grp == g and not m in Spiel.tote.get(v, []) and not Spiel.f(id + "_tot") and not (Daten.FORT.has(v + "/" + id) and Spiel.pruefe(Daten.FORT[v + "/" + id])): return true
	return false

# --- Flucht -----------------------------------------------------------------------------------
func _ueberlegt(f: Figur) -> void:
	if duell or f.flieht or int(f.daten.get("mut", 999)) >= 999 or not f.feindlich: return
	# Mut verliert man hoechstens einmal, und nicht wegen eines Kratzers
	if f.has_meta("standhaft"): return
	if f.hp >= f.hp_max * .34: return
	f.set_meta("standhaft", true)
	if not karte.entschluss(f):
		f.flieht = true; karte.schwebetext(f.position, Daten.RUFE_FLUCHT.pick_random(), Stil.SENF, 26); karte.hinweis.emit("%s verliert den Mut." % f.anzeigename())

func _entkommt(f: Figur, melden := true) -> void:
	f.feindlich = false; f.flieht = false; f.angst = true; f.saum(Color(0, 0, 0, 0))
	if melden: karte.hinweis.emit("%s rennt davon und kämpft nicht mehr." % f.anzeigename())
	if karte.gruppe(f) == "haie" or Daten.FEINDGRUPPEN.has(karte.gruppe(f)): # die Bande kommt nicht zurueck
		Spiel.gib_xp(int(f.daten.get("xp", 20)) / 2); karte.lass_verschwinden(f)
		if not Spiel.tote.has(karte.ort): Spiel.tote[karte.ort] = []
		Spiel.tote[karte.ort].append(f.marke)
	else: karte.lass_verschwinden(f) # Anwohner laufen weiter, bis sie ausser Sicht sind

func _fliehe(f: Figur) -> void:
	var L := karte.strippe; var felder := _felder(f, f.ap); var bz := f.zelle; var bw := -1e9; var jetzt := 0.0
	for z: Vector2i in felder:
		var w := Karte.abstand(z, L.zelle) + (0.0 if karte.sicht(z, L.zelle) else 5.0)
		for b in karte.gefolge: w = minf(w, Karte.abstand(z, b.zelle) + 2)
		if z == f.zelle: jetzt = w
		if w > bw: bw = w; bz = z
	var w2: Dictionary = Daten.GEGENSTAENDE[f.daten.get("waffe", "faust")]; var kosten := int(f.daten.get("wap", w2.ap))
	if bw < jetzt + 1.0 and Karte.abstand(f.zelle, L.zelle) < 9: # in die Enge getrieben: dann wird gekaempft, bis zum Schluss
		f.flieht = false; f.set_meta("standhaft", true); karte.schwebetext(f.position, ["Dann komm doch!", "Lass mich in Ruhe!", "Nicht mit mir!"].pick_random(), Stil.KORALLE, 26)
		if f.daten.has("bildk"): f.setze_bild(f.daten.bildk)
		await _ki_gewoehnlich(f); return
	if bz != f.zelle:
		var weg := _weg(bz); f.ap = 0
		if schnell: f.zelle = bz; f.position = karte.mitte(bz)
		else:
			f.geschw = 12.0; f.gehe(weg); await f.angekommen
	var d := Karte.abstand(f.zelle, L.zelle)
	if aktiv and bz == f.zelle and f.ap > 0 and d > 8.5: _entkommt(f); return # weiter geht es nicht, aber weit genug weg ist es auch
	if aktiv and (d > 20 or (d > 13 and not karte.sicht(f.zelle, L.zelle))): _entkommt(f)

# --- Gegner und Begleiterin -----------------------------------------------------------------
func _ki(f: Figur) -> void:
	if f.daten.has("boss"):
		if f.daten.boss == "abholer": await Boss.zug(self, f)
		else: await Bosse.zug(self, f)
		return
	await _ki_gewoehnlich(f)

func _ki_gewoehnlich(f: Figur) -> void:
	_ueberlegt(f)
	if f.flieht: await _fliehe(f); return
	var guard := 0
	while aktiv and not f.tot and f.ap > 0 and guard < 8:
		guard += 1
		var ziele: Array = reihe.filter(func(g): return is_instance_valid(g) and not g.tot and not g.angst and ((g.feindlich and not g.flieht and f.ist_begleiter) or (not g.feindlich and f.feindlich)))
		if ziele.is_empty(): return
		ziele.sort_custom(func(a, b): return Karte.abstand(a.zelle, f.zelle) < Karte.abstand(b.zelle, f.zelle))
		var w: Dictionary = Daten.GEGENSTAENDE[f.daten.get("waffe", "faust")]
		var kosten := int(f.daten.get("wap", w.ap)); var sch: Array = f.daten.get("s", w.s); var rw := int(f.daten.get("rw", w.rw))
		if await _rolle(f, ziele): continue
		if await _wirft_was(f, ziele): continue
		if rw > 2 and f.ap >= kosten and not f.ist_begleiter:
			var fa := _lohnendes_fass(f, ziele)
			if fa: f.ap -= kosten; _geschossen = true; await _schlag(f, fa, chance(f, fa), 1, true, f.daten.get("ton", w.ton)); if karte.strippe.tot or not _feinde_da(): return
			if fa: continue
		if f.ap >= kosten:
			var best: Figur = null; var bc := 14 if rw > 2 else 1
			for z in ziele:
				var c := chance(f, z)
				if c > bc: bc = c; best = z
			if best:
				f.ap -= kosten; _geschossen = true
				await _schlag(f, best, bc, int(randi_range(sch[0], sch[1]) * (.6 if f.zonen.has("arm") else 1.0)), rw > 2, f.daten.get("ton", w.ton), false, 0, 9 if f.rolle == "schuetze" else 5)
				if karte.strippe.tot or not _feinde_da(): return
				continue
		if rw > 2 and _geschossen: await _duckt(f, ziele); return
		# naeher heran
		var felder := _felder(f, f.ap); var bz := f.zelle; var bw := 1e9
		for z: Vector2i in felder:
			var d := 1e9
			for t in ziele:
				var a := Karte.abstand(z, t.zelle)
				if rw > 2: a = absf(a - rw * .5) + (0.0 if karte.sicht(z, t.zelle) else 14.0) - (3.5 if deckung(t.zelle, z) else 0.0)
				d = minf(d, a)
			d += felder[z] * .04 + (9.0 if feuer.has(z) else 0.0)
			for fa in karte.faesser: if not fa.tot and Karte.abstand(z, fa.zelle) < 2.3: d += 1.6
			if d < bw - .01: bw = d; bz = z
		# Nahkaempfer und alle ohne Sicht folgen dem echten Weg, sonst bleiben sie hinter Containern haengen
		if rw <= 2 or bz == f.zelle or not karte.sicht(bz, ziele[0].zelle):
			var pz := _naeher(f, ziele, felder)
			if pz != f.zelle: bz = pz
			if bz == f.zelle: # kein Weg: aus der Schusslinie gehen, statt sich abschiessen zu lassen
				if not await _wirft(f, ziele): await _duckt(f, ziele)
				return
		var weg := _weg(bz); f.ap -= int(felder[bz])
		if weg.is_empty(): return
		if schnell: f.zelle = bz; f.position = karte.mitte(bz)
		else:
			f.geschw = 6.0; f.gehe(weg); await f.angekommen
	if f.anim == 1: f.spiele(0)

## Kommt jemand nicht heran, steht er nicht herum, sondern wirft, was gerade daliegt
func _wirft(f: Figur, ziele: Array) -> bool:
	if f.ap < 3 or f.has_meta("geworfen") and int(f.get_meta("geworfen")) == runde or Wesen.art(f.id) != "mensch": return false
	for z: Figur in ziele:
		if Karte.abstand(f.zelle, z.zelle) > 8 or not karte.sicht(f.zelle, z.zelle): continue
		f.set_meta("geworfen", runde); f.ap -= 3; _geschossen = true; karte.schwebetext(f.position, ["Fang!", "Hier, du Mistkerl!", "Ein Stein!"].pick_random(), Stil.SENF, 22)
		await _schlag(f, z, clampi(int(f.daten.get("fert", 40)) - 6 - int(Spiel.ausweichen() * .5 if z == karte.strippe else 0), 15, 70), randi_range(1, 4) + (Spiel.schutz_gegen("hieb") / 2 if z == karte.strippe else 0), true, "wurf"); return true
	return false

## Flutet vom Ziel aus ueber alle begehbaren Felder und nennt das erreichbare Feld, das dem Ziel auf dem echten Weg am naechsten liegt. Andere Kaempfer versperren so niemandem mehr den Weg
func _naeher(f: Figur, ziele: Array, felder: Dictionary) -> Vector2i:
	for t: Figur in ziele.slice(0, 3):
		var weit := {t.zelle: 0.0}; var q: Array = [t.zelle]; var i := 0; var best := f.zelle; var bw := 1e9
		while i < q.size() and i < 4200:
			var z: Vector2i = q[i]; i += 1
			if felder.has(z) and z != t.zelle and weit[z] + felder[z] * .02 < bw: bw = weit[z] + felder[z] * .02; best = z
			if weit[z] > bw + 3.0: break
			for n: Vector2i in [z + Vector2i(1, 0), z + Vector2i(-1, 0), z + Vector2i(0, 1), z + Vector2i(0, -1), z + Vector2i(1, 1), z + Vector2i(-1, 1), z + Vector2i(1, -1), z + Vector2i(-1, -1)]:
				if weit.has(n) or not karte.begehbar(n): continue
				if n.x != z.x and n.y != z.y and not (karte.begehbar(Vector2i(n.x, z.y)) and karte.begehbar(Vector2i(z.x, n.y))): continue
				weit[n] = weit[z] + 1.0; q.append(n)
		if bw < 1e8: return best
	return f.zelle

# --- Rollen ---------------------------------------------------------------------------------
## Sanitaeter flicken, Stoerer funken dazwischen. true, wenn etwas geschehen ist
func _rolle(f: Figur, ziele: Array) -> bool:
	if f.rolle == "sani" and f.ap >= 3:
		var v: Array = reihe.filter(func(g): return is_instance_valid(g) and g.feindlich and not g.tot and not g.angst and g.hp < g.hp_max * .65 and Karte.abstand(g.zelle, f.zelle) < 8 and karte.sicht(f.zelle, g.zelle))
		if not v.is_empty():
			v.sort_custom(func(a, b): return a.hp * b.hp_max < b.hp * a.hp_max); var z: Figur = v[0]; var n := randi_range(10, 16) + Spiel.entschieden() / 2
			f.ap -= 3; f.blicke(z.zelle); f.spiele(2); Ton.fx("heilen", -8)
			if not schnell: karte.strahl(f.position + Vector2(0, -80), z.position + Vector2(0, -60), Color("7dffb0"))
			z.hp = mini(z.hp_max, z.hp + n); z.flieht = false; z.zonen.erase("bein"); karte.schwebetext(z.position, "+%d" % n, Color("7dffb0"), 30); await _warte(.5)
			if f.anim == 2: f.spiele(0)
			return true
	if f.rolle == "hacker" and f.ap >= 4 and karte.strippe in ziele and not _geschossen:
		var L := karte.strippe
		if Karte.abstand(f.zelle, L.zelle) <= 10 and karte.sicht(f.zelle, L.zelle):
			f.ap -= 4; _geschossen = true; _still = 0; f.blicke(L.zelle); f.spiele(2); Ton.fx("funk")
			if not schnell: karte.datenstrahl(f.position + Vector2(0, -90), L.position + Vector2(0, -90))
			await _warte(.45)
			if Ausbau.stufe("schirm") < 3 and randi() % 100 < 78 - Spiel.fert("hacken") / 2: L.gelaehmt = 3; Ton.fx("blitz"); karte.schwebetext(L.position, "Gestört: −3 AP", Stil.KORALLE, 26)
			else: karte.schwebetext(L.position, "Abgewehrt", Stil.WASSER, 24)
			await _warte(.3)
			if f.anim == 2: f.spiele(0)
			return true
	return false

## Nach dem Schuss hinter etwas verschwinden, statt offen stehen zu bleiben
func _duckt(f: Figur, ziele: Array) -> void:
	if f.ap < 1 or ziele.is_empty(): return
	var t: Figur = ziele[0]
	if deckung(t.zelle, f.zelle) or not karte.sicht(t.zelle, f.zelle): return
	var felder := _felder(f, f.ap); var bz := f.zelle; var bw := 99.0
	for z: Vector2i in felder:
		if feuer.has(z) or not (deckung(t.zelle, z) or not karte.sicht(t.zelle, z)): continue
		if felder[z] < bw: bw = felder[z]; bz = z
	if bz == f.zelle: return
	var weg := _weg(bz); f.ap = 0
	if schnell: f.zelle = bz; f.position = karte.mitte(bz)
	else: f.geschw = 7.0; f.gehe(weg); await f.angekommen

# --- Umgebung -------------------------------------------------------------------------------
const KNALL := 2.4

func _lohnendes_fass(f: Figur, ziele: Array) -> Figur:
	for fa in karte.faesser:
		if fa.tot or Karte.abstand(f.zelle, fa.zelle) < 3 or chance(f, fa) < 45: continue
		if not ziele.any(func(z): return Karte.abstand(z.zelle, fa.zelle) < KNALL): continue
		if reihe.any(func(g): return is_instance_valid(g) and g.feindlich and not g.tot and Karte.abstand(g.zelle, fa.zelle) < KNALL): continue
		return fa
	return null

## Schuss auf ein Fass ausserhalb eines Kampfes
func schiesse_fass(z: Figur) -> void:
	if aktiv: greife_an(z); return
	karte.strippe.ap = Spiel.max_ap(); await greife_an(z)

## Ein Oelfass geht hoch: Schaden im Umkreis, brennender Boden, Nachbarfaesser gehen mit
func explodiere(fa: Figur) -> void:
	if fa.tot or Bosse.ding(self, fa): return
	fa.tot = true; fa.visible = false; _still = 0; karte.raeume_fass(fa); Ton.fx("knall", 0, 1.0, fa.position); karte.knall(fa.position); karte.blut.brandfleck(fa.position)
	var opfer: Array = []
	for f in karte.figuren.duplicate():
		if f.tot or f.phantom or not f.visible or f.daten.get("kind", false): continue
		var d := Karte.abstand(f.zelle, fa.zelle)
		if d > KNALL: continue
		if f.daten.has("fass"): get_tree().create_timer(.18).timeout.connect(func(): if is_instance_valid(f): explodiere(f)); continue
		if f == karte.strippe and not aktiv: f.hp = Spiel.hp; f.hp_max = Spiel.max_hp()
		opfer.append(f); f.brennt = 2; _schade(f, maxi(3, int(randi_range(15, 24) * (1.0 - d / 6.0)) - (Spiel.schutz_gegen("hitze") if f == karte.strippe else Tracht.panzer(f, "hitze"))), null, false, "die Explosion")
	for j in range(-2, 3): for i in range(-2, 3):
		var z := fa.zelle + Vector2i(i, j)
		if Vector2(i, j).length() < 2.1 and karte.begehbar(z) and not karte.nass(z) and (absi(i) + absi(j) < 2 or randf() < .65): feuer[z] = 3
	if aktiv: return
	get_tree().create_timer(4.0).timeout.connect(func(): if not aktiv: feuer.clear())
	if karte.strippe.tot: beendet.emit(false); return
	for f in opfer: # wer das ueberlebt, nimmt es persoenlich
		if f != karte.strippe and not f.ist_begleiter: provoziere(f); return

## Strom laeuft durchs Wasser: alles auf zusammenhaengenden nassen Feldern bekommt etwas ab
func _strom(von: Vector2i, s: int, ausser: Figur) -> void:
	var q: Array = [von]; var netz := {von: 0}
	while not q.is_empty():
		var z: Vector2i = q.pop_front()
		if netz[z] >= 4: continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if karte.nass(z + d) and not netz.has(z + d): netz[z + d] = netz[z] + 1; q.append(z + d)
	karte.blitzfeld(netz.keys()); Ton.fx("blitz", -2)
	for f in karte.figuren:
		if f == ausser or f.tot or f.phantom or f.daten.has("fass") or not netz.has(f.zelle) or f.daten.get("kind", false): continue
		if not (f in reihe): continue
		f.gelaehmt = maxi(f.gelaehmt, 1); _schade(f, maxi(1, s - (Spiel.schutz_gegen("strom") if f == karte.strippe else 0)), null, false, "Strom im Wasser")

# --- Mitwachsen ----------------------------------------------------------------------------
## Wie stark die Gegner hier sind. In Berlin endet es bei Stufe 24, in der Welt bei 50
static func gegnerstufe() -> int:
	return maxi(0, clampi(Spiel.stufe, 1, 24) - 3) if Spiel.kapitel == 1 else maxi(0, Spiel.stufe - (22 if Spiel.ort == "hausstille" else 15))

## Wer gegen dich antritt, hat in der Zwischenzeit auch dazugelernt. Einmal je Figur
func _staerke(f: Figur) -> void:
	if f == karte.strippe or f.ist_begleiter or f.has_meta("st") or f.phantom or f.daten.has("fass") or f.daten.is_empty(): return
	f.set_meta("st", true); var n := gegnerstufe(); if n <= 0: return
	f.daten = f.daten.duplicate(true); var boss: bool = f.daten.has("boss"); var teil := float(f.hp) / maxi(1, f.hp_max)
	f.hp_max = int(f.hp_max * (1.0 + (.12 if f.id == "abholer" else (.02 if f.id == "chorist" else (.055 if boss else .036))) * n)); f.hp = maxi(1, int(ceil(f.hp_max * teil)))
	var w: Dictionary = Daten.GEGENSTAENDE.get(f.daten.get("waffe", "faust"), Daten.GEGENSTAENDE.faust); var sch: Array = f.daten.get("s", w.s); var m := 1.0 + ((.13 if Boss.gelernt(self) else .075) if f.id == "abholer" else (.03 if boss or Spiel.kapitel == 1 else .06)) * n
	f.daten.s = [int(sch[0] * m), int(ceil(sch[1] * m))]; f.daten.fert = int(f.daten.get("fert", 40)) + int(n * (.9 if Spiel.kapitel == 2 and not boss else .5)); f.daten.aus = int(f.daten.get("aus", 0)) + n / 3; f.daten.rs = int(f.daten.get("rs", 0)) + n / 12

## Eine gehackte Maschine wechselt bis zum Ende des Kampfes die Seite
func _uebernimm(z: Figur) -> void:
	z.set_meta("netz", true); z.feindlich = false; z.ist_begleiter = true; z.flieht = false; z.gelaehmt = 0; z._aktualisiere(); Ton.fx("funk"); karte.schwebetext(z.position + Vector2(0, -40), "Hört auf dich", Stil.WASSER, 28); karte.hinweis.emit("%s kämpft jetzt für dich." % z.anzeigename())

## Danach brennt sie durch
func _gib_frei() -> void:
	for f in reihe.duplicate():
		if is_instance_valid(f) and f.has_meta("netz") and not f.tot: f.remove_meta("netz"); f.ist_begleiter = false; f.feindlich = true; f.hp = 0; _stirb(f, null, false, "Kurzschluss")

# --- Waffenarten ---------------------------------------------------------------------------
## Muskeln fuer den Nahkampf, ein gutes Auge fuer Schusswaffen
func wucht(w: Dictionary) -> int:
	return Spiel.wert("kraft") / 2 + (4 if "hydraulik" in Spiel.talente else 0) + Tracht.mod("wucht") + Talente.hieb() if w.f == "nahkampf" else int(Spiel.attr.auge) / 2

## So viel Munition braucht der gewaehlte Angriff
func _schuss() -> int:
	if art != "spezial": return 1
	return {"nadler": 4 if Waffen.umbau("b") else 3, "pistole": 2}.get(Waffen.fam(), 1)

## Was der Treffer ausser Schaden noch tut
func wirkung() -> Dictionary:
	var f := Waffen.fam(); var sp := art == "spezial"; var r := {"fam": f}
	match f:
		"faust":
			if sp: r["um"] = true
			r["entw"] = true
			if Waffen.umbau("b"): r["ap"] = 1
		"klinge": if sp: r["blut"] = [4 if Waffen.umbau("a") else 3, 5 if Waffen.umbau("a") else 3]
		"stange": if not sp: r["ap"] = 1
		"axt": r["spalt"] = (3 if sp else 1) * (2 if Waffen.umbau("b") else 1)
		"harpune": if sp: r["zieh"] = true
		"pistole": if sp: r["flamme"] = true
	return r

func _wirke(v: Figur, z: Figur, s: int, krit: bool, w: Dictionary) -> void:
	if w.is_empty(): return
	var gross: bool = z.daten.has("boss"); var wo := z.position + Vector2(0, 30); var a := Wesen.art(z.id)
	if w.has("ap") and z.gelaehmt < 2: z.gelaehmt += int(w.ap)
	if w.has("blut") and a != "maschine" and a != "falke":
		z.zonen["blut"] = [w.blut[0], int(w.blut[1]) + s / 6]; karte.schwebetext(wo, "Blutet", Stil.KORALLE, 22)
	if w.has("spalt") and Tracht.panzer(z, "hieb") > 0:
		z.zonen["spalt"] = mini(int(z.zonen.get("spalt", 0)) + int(w.spalt), 4 if gross else 12); karte.schwebetext(wo, "Rüstung −%d" % int(w.spalt), Stil.SENF, 22)
	if w.has("um") and z.zonen.has("fest"): z.gelaehmt = maxi(z.gelaehmt, 1); karte.schwebetext(wo, "Steht fest", Stil.GRAU, 22)
	elif w.has("um") and not gross: z.gelaehmt = maxi(z.gelaehmt, 4); z.zonen["liegt"] = true; karte.schwebetext(wo, "Am Boden", Stil.WASSER, 24)
	elif w.has("um"): z.gelaehmt = maxi(z.gelaehmt, 2); karte.schwebetext(wo, "Wankt", Stil.WASSER, 24)
	if w.has("entw") and a == "mensch" and not gross and not z.zonen.has("entw") and str(z.daten.get("waffe", "faust")) != "faust" and (krit or w.has("um") and randi() % 2 == 0): _entwaffne(z)
	if w.has("flamme"):
		for j in range(-1, 2): for i in range(-1, 2):
			var q := z.zelle + Vector2i(i, j); if karte.begehbar(q) and not karte.nass(q) and q != v.zelle: feuer[q] = 2

func _entwaffne(z: Figur) -> void:
	z.zonen["entw"] = true; z.daten = z.daten.duplicate(true); var g: Dictionary = Daten.GEGENSTAENDE.faust; var alt: Array = z.daten.get("s", g.s)
	z.daten.waffe = "faust"; z.daten.s = [maxi(1, int(alt[0] * .5)), maxi(3, int(alt[1] * .5))]; z.daten.rw = 1; z.daten.wap = 2; z.daten.ton = "treffer"
	karte.schwebetext(z.position + Vector2(0, 52), "Entwaffnet", Stil.WASSER, 24); Ton.fx("treffer_blech", -10, 1.2, z.position)

## Klingen von hinten: doppelt, als Erstschlag aus dem Schleichen dreifach
func von_hinten(v: Figur, z: Figur) -> float:
	if v != karte.strippe or z.daten.has("boss"): return 1.0
	if _hinterhalt: return 3.0
	var hin := Vector2(v.zelle - z.zelle); if hin == Vector2.ZERO: return 1.0
	return 2.0 if absf(angle_difference(hin.angle(), z.richtung * PI / 4)) > 1.9 or z.zonen.has("liegt") else 1.0

func _dauerfeuer(z: Figur) -> void:
	var w := Waffen.akt(); var n := _schuss(); var L := karte.strippe
	var l: Array = reihe.filter(func(g): return is_instance_valid(g) and g.feindlich and not g.tot and g != z and Karte.abstand(g.zelle, z.zelle) < 3.6 and karte.sicht(L.zelle, g.zelle)); l.push_front(z)
	for i in n:
		if not aktiv or L.tot: break
		l = l.filter(func(g): return is_instance_valid(g) and not g.tot and (g.feindlich or g == z)); if l.is_empty(): break
		var t: Figur = l[i % l.size()]; var wb := Ausbau.stufe("w_" + Spiel.waffe)
		await _schlag(L, t, chance(L, t), int((randi_range(w.s[0], w.s[1]) * (1.0 + .12 * wb) + wucht(w) + wb) * .75), true, w.ton, false, 0, 4 + int(Spiel.attr.auge), "", wirkung())
	beschaeftigt = false
	if aktiv and not _feinde_da(): am_zug = null; return
	if aktiv: _berechne(); zug_gewechselt.emit()

func _einholen(v: Figur, z: Figur) -> void:
	z.gelaehmt = maxi(z.gelaehmt, 2)
	if z.daten.has("boss") or Karte.abstand(v.zelle, z.zelle) < 2.0: return
	var best := z.zelle; var bw := Karte.abstand(v.zelle, z.zelle)
	for q in karte.linie(z.zelle, v.zelle):
		if q == z.zelle or q == v.zelle: continue
		if not karte.begehbar(q) or karte.figur_auf(q) != null: break
		if Karte.abstand(q, v.zelle) < bw: bw = Karte.abstand(q, v.zelle); best = q
	if best == z.zelle: return
	z.zelle = best; z.weg.clear(); Ton.fx("schwung_schwer", -6, 1.0, z.position)
	if schnell: z.position = karte.mitte(best)
	else: var tw := z.create_tween(); tw.tween_property(z, "position", karte.mitte(best), .28).set_ease(Tween.EASE_IN); await tw.finished
	z._aktualisiere()

# --- Wurfsachen ----------------------------------------------------------------------------
func wurf_reicht(z: Vector2i) -> bool: return Karte.abstand(karte.strippe.zelle, z) <= Waffen.reich() + .5 and karte.sicht(karte.strippe.zelle, z)

func wurffeld(d: String, z: Vector2i) -> Array:
	var r: float = Waffen.GEGENSTAENDE[d].f; var l: Array = []; var n := int(ceil(r))
	for j in range(-n, n + 1): for i in range(-n, n + 1): if Vector2(i, j).length() <= r and karte.wert(z + Vector2i(i, j)) != 1: l.append(z + Vector2i(i, j))
	return l

func wirf(d: String, z: Vector2i) -> void:
	var L := karte.strippe; wurf = ""
	if not aktiv or am_zug != L or beschaeftigt or not Spiel.hat(d): return
	if L.ap < Waffen.wurf_ap(): karte.hinweis.emit("Zu wenig Aktionspunkte (%d nötig)." % Waffen.wurf_ap()); return
	if not wurf_reicht(z): karte.hinweis.emit("So weit wirfst du nicht." if Karte.abstand(L.zelle, z) > Waffen.reich() else "Da ist etwas im Weg."); return
	beschaeftigt = true; wegvorschau = []; L.ap -= Waffen.wurf_ap(); Spiel.nimm(d, 1); L.blicke(z); L.spiele(2)
	var gut := 58 + int(Spiel.attr.flink) * 3 + int(Spiel.attr.auge) * 2 + Spiel.fert("schiessen") / 4 - int(Karte.abstand(L.zelle, z) * 2)
	if randi() % 100 >= gut: # verspringt um ein Feld
		var q := z + Vector2i(randi_range(-1, 1), randi_range(-1, 1)); if q != z and karte.wert(q) != 1 and q != L.zelle: z = q; karte.hinweis.emit("Es springt auf und rollt ein Stück weiter.")
	await _fliegt(d, L, z)
	if L.anim == 2: L.spiele(0)
	beschaeftigt = false; _hinterhalt = false
	if aktiv and not _feinde_da(): am_zug = null; return
	if aktiv: _berechne(); zug_gewechselt.emit()

func _fliegt(d: String, v: Figur, z: Vector2i) -> void:
	_still = 0; Ton.fx("schwung", -4, 1.0, v.position)
	if not schnell: await karte.wurfbahn(v.position + Vector2(0, -90), karte.mitte(z), Daten.icon(d))
	platzt(d, v, z); await _warte(.45)

func platzt(d: String, v: Figur, z: Vector2i) -> void:
	var g: Dictionary = Waffen.GEGENSTAENDE[d]; var feld := wurffeld(d, z); var wo := karte.mitte(z)
	match d:
		"rauchdose": Ton.fx("sprueh" if Ton.kennt("sprueh") else "daneben", -2, .7, wo); for q in feld: rauch[q] = 4
		"brandflasche": Ton.fx("knall", -8, 1.5, wo); for q in feld: if karte.begehbar(q) and not karte.nass(q): feuer[q] = 4
		"schockkugel": Ton.fx("blitz", 0, 1.0, wo); karte.blitzfeld(feld)
		"nagelbombe": Ton.fx("knall", -2, 1.2, wo); karte.knall(wo)
		"fangnetz": Ton.fx("daneben", -2, .8, wo)
	if d == "schockkugel" and karte.nass(z): _strom(z, int(g.s[0]), null)
	for f: Figur in karte.figuren.duplicate():
		if f.tot or f.phantom or not f.visible or not f.zelle in feld or f.daten.get("kind", false): continue
		if f.daten.has("fass"):
			if d in ["brandflasche", "nagelbombe"]: explodiere(f)
			continue
		if d == "rauchdose": continue
		if v == karte.strippe and f != v and not f.feindlich and not f.ist_begleiter: karte.empoere(f); if not f in reihe: reihe.append(f)
		if d == "fangnetz":
			if f.daten.has("boss"): f.gelaehmt = maxi(f.gelaehmt, 2); karte.schwebetext(f.position, "Zerreißt das Netz", Stil.GRAU, 24)
			else: f.zonen["netz"] = 2; f.gelaehmt = maxi(f.gelaehmt, 2); karte.schwebetext(f.position, "Gefangen", Stil.WASSER, 26)
			continue
		if d == "schockkugel": f.gelaehmt = maxi(f.gelaehmt, 3)
		if d == "brandflasche" and not (f == karte.strippe and Tracht.satz("tiefsee")): f.brennt = maxi(f.brennt, 3)
		var s := int(randi_range(g.s[0], g.s[1]) * (1.0 - .10 * Karte.abstand(f.zelle, z))) + (Spiel.entschieden() if v == karte.strippe else 0)
		if v == karte.strippe and Talente.hat("werfer"): s = int(s * 1.5)
		_schade(f, maxi(1, s - (Spiel.schutz_gegen(g.typ) if f == karte.strippe else Tracht.panzer(f, g.typ))), v if f != v else null, false, g.n)

## Leute mit Erfahrung haben auch etwas dabei, aber jeder nur einmal
func _wirft_was(f: Figur, ziele: Array) -> bool:
	if f.ist_begleiter or f.ap < Waffen.WURF_AP or f.has_meta("wurf_" + str(gruppe)) or Wesen.art(f.id) != "mensch" or f.daten.has("boss") or gruppe.begins_with("ring") or duell: return false
	if int(f.daten.get("rs", 0)) < 2 and Spiel.kapitel == 1: return false
	var z: Figur = ziele[0]; var d := Karte.abstand(f.zelle, z.zelle)
	if d < 3.0 or d > Waffen.REICH or not karte.sicht(f.zelle, z.zelle) or randf() > .16: return false
	var ding: String = ["brandflasche", "schockkugel", "rauchdose"].pick_random() if Spiel.kapitel == 1 else ["brandflasche", "schockkugel", "nagelbombe", "fangnetz"].pick_random()
	if ding == "rauchdose": z = f
	elif reihe.any(func(g): return is_instance_valid(g) and g.feindlich and not g.tot and Karte.abstand(g.zelle, z.zelle) < 2.4): return false
	f.set_meta("wurf_" + str(gruppe), true); f.ap -= Waffen.WURF_AP; _geschossen = true; f.blicke(z.zelle); f.spiele(2); karte.schwebetext(f.position + Vector2(0, -30), Daten.GEGENSTAENDE[ding].n + "!", Stil.SENF, 24)
	await _fliegt(ding, f, z.zelle)
	if is_instance_valid(f) and f.anim == 2: f.spiele(0)
	return true

func heile_im_kampf(ding: String) -> void:
	if am_zug != karte.strippe or beschaeftigt: return
	var n := 1 if Talente.hat("feldarzt") else 2
	if karte.strippe.ap < n: karte.hinweis.emit("Zu wenig Aktionspunkte (%d nötig)." % n); return
	if n == 1: karte.strippe.zonen.erase("blut"); karte.strippe.brennt = 0
	karte.strippe.ap -= n; Spiel.heile(ding); karte.strippe.hp = Spiel.hp; _berechne(); zug_gewechselt.emit()

func waffenwechsel() -> void:
	if am_zug == karte.strippe: karte.strippe.ap = maxi(0, karte.strippe.ap - (0 if Talente.hat("finger") else 1)); _berechne(); zug_gewechselt.emit()
