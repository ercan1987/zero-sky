class_name Boss extends RefCounted
## Eigene Regeln fuer grosse Gegner. Figuren mit "boss" in den Daten laufen hier durch.

const ZONEN := {"abholer": {
	"flasche": ["Luftflasche", 4, "Nur von hinten. Fast ungeschützt"],
	"schlauch": ["Schlauch", -2, "Gekappt kann er dich nicht mehr ziehen"],
	"lampe": ["Helmlampe", -12, "Zwei Runden blind"],
	"bein": ["Beine", 6, "Schritte kosten doppelt"],
	"rumpf": ["Rumpf", 20, "Prallt meistens ab"]}}

## Steht v im Ruecken von z?
static func hinten(v: Figur, z: Figur) -> bool:
	var d := v.zelle - z.zelle; if d == Vector2i.ZERO: return false
	var r := posmod(int(round(atan2(d.y, d.x) / (PI / 4))), 8); var u := absi(r - z.richtung); return mini(u, 8 - u) >= 3

static func zonen(v: Figur, z: Figur) -> Dictionary:
	var a: Dictionary = ZONEN[z.daten.boss].duplicate()
	if not hinten(v, z): a.erase("flasche")
	if z.zonen.has("schlauch"): a.erase("schlauch")
	return a

## Beim zweiten Treffen kennt er deine Tricks
static func gelernt(k: Kampf) -> bool: return k.gruppe == "abholer2"

## Unter zwei Dritteln der Kraft laedt er den Anzug auf und entlaedt ihn einen Zug spaeter. true, wenn sein Zug damit vorbei ist
static func _entladung(k: Kampf, f: Figur) -> bool:
	var ring: Array = []; for j in range(-3, 4): for i in range(-3, 4): var q := f.zelle + Vector2i(i, j); if Karte.abstand(q, f.zelle) <= 3.2 and k.karte.begehbar(q): ring.append(q)
	if f.has_meta("lad"):
		f.remove_meta("lad"); f.set_meta("entlud", k.runde); f.ap = 0; f.spiele(2); Ton.fx("strom", 0, .8, f.position); k.karte.blitzfeld(ring); await k._warte(.4)
		for g in k.reihe.duplicate():
			if is_instance_valid(g) and not g.tot and g != f and not g.feindlich and Karte.abstand(g.zelle, f.zelle) <= 3.2: g.gelaehmt = maxi(g.gelaehmt, 2); k._schade(g, randi_range(28, 38), f, false, "die Entladung")
		await k._warte(.3); if is_instance_valid(f) and f.anim == 2: f.spiele(0)
		return true
	if f.hp > f.hp_max * .66 or (f.has_meta("entlud") and k.runde - int(f.get_meta("entlud")) < 2): return false
	f.set_meta("lad", true); k.karte.blitzfeld(ring); Ton.fx("sonar", -2, .7, f.position); k.karte.schwebetext(f.position + Vector2(0, -40), "Lädt sich auf", Stil.KORALLE, 30); k.karte.hinweis.emit("Der Anzug summt, und das Wasser um ihn herum steht auf. Geh mindestens vier Felder weg, bevor er wieder dran ist."); f.ap = mini(f.ap, 4); await k._warte(.6)
	return false

## [Schutz, Faktor] fuer einen Treffer
static func schutz(k: Kampf, v: Figur, z: Figur, zo: String) -> Array:
	var blind: bool = z.zonen.get("auge", 0) > 0
	if hinten(v, z):
		if v == k.karte.strippe: k.karte.schwebetext(z.position + Vector2(0, 34), "Rücken", Stil.SENF, 22)
		if gelernt(k) and not blind and not z.tot:
			z.blicke(v.zelle) # der Zweite laesst sich nur einmal ueberraschen, dann dreht er sich um
			if not z.has_meta("dreh"): z.set_meta("dreh", true); k.karte.hinweis.emit("Er dreht sich sofort zu dir um. Das hat er gelernt. Kappe ihm das Licht, dann findet er dich nicht so schnell.")
		return [0, 1.75 if zo == "flasche" else 1.4]
	if zo == "schlauch": return [2, .6]
	if v == k.karte.strippe and not z.has_meta("rat"): z.set_meta("rat", true); k.karte.hinweis.emit("Von vorn prallt fast alles ab. Auf dem Rücken trägt er zwei rote Flaschen, ganz ohne Schutz.")
	return [4 if blind or zo == "lampe" else 9, 1.0]

static func getroffen(k: Kampf, z: Figur, zo: String) -> void:
	match zo:
		"schlauch": z.zonen["schlauch"] = true; Ton.fx("schlauch", -2, 1.0, z.position); k.karte.hinweis.emit("Der Schlauch reißt ab. Es zischt. Ziehen kann er dich jetzt nicht mehr.")
		"lampe": z.zonen["auge"] = 2; z.zonen["lampe"] = true; k.karte.hinweis.emit("Die Lampe flackert. Er dreht den Kopf und findet dich nicht.")
		"bein": z.zonen["bein"] = true

## Geht in die Knie statt zu sterben
static func knie(k: Kampf, z: Figur) -> void:
	z.hp = maxi(1, z.hp); z.feindlich = false; Spiel.flaggen.erase("abholer_feind"); z.spiele(3); Ton.fx("sturz_blech", -3, 1.0, z.position); k.karte.hinweis.emit("Der Abholer geht in die Knie.")

static func zug(k: Kampf, f: Figur) -> void:
	var L := k.karte.strippe; var ziele: Array = k.reihe.filter(func(g): return is_instance_valid(g) and not g.tot and not g.angst and not g.feindlich)
	if ziele.is_empty(): return
	ziele.sort_custom(func(a, b): return Karte.abstand(a.zelle, f.zelle) - (.8 if a == L else 0.0) < Karte.abstand(b.zelle, f.zelle) - (.8 if b == L else 0.0))
	var z: Figur = ziele[0]
	if f.zonen.get("auge", 0) > 0:
		k.karte.schwebetext(f.position, "Sieht nichts", Stil.WASSER, 26); await k._warte(.5)
		if Karte.abstand(f.zelle, z.zelle) <= 2.5 and randi() % 100 < 40: await k._schlag(f, z, k.chance(f, z), randi_range(f.daten.s[0], f.daten.s[1]), false, "blitz")
		return
	if gelernt(k):
		if await _entladung(k, f): return
	var gezogen: bool = f.has_meta("lad"); var n := 0
	while k.aktiv and not f.tot and f.feindlich and f.ap > 0 and n < 6:
		n += 1; var d := Karte.abstand(f.zelle, z.zelle)
		if z.tot: break
		if d <= 2.5 and f.ap >= 4:
			f.ap -= 4; await k._schlag(f, z, k.chance(f, z), randi_range(f.daten.s[0], f.daten.s[1]), false, "blitz")
			if L.tot: return
			continue
		if z == L and not gezogen and not f.zonen.has("schlauch") and d > 2.5 and d <= 9 and f.ap >= 4 and k.karte.sicht(f.zelle, L.zelle):
			gezogen = true; f.ap -= 4; await _zieh(k, f)
			if not k.aktiv: return
			continue
		if not await _geh(k, f, z): break
	if k.aktiv and not z.tot: f.blicke(z.zelle)
	if f.anim == 1: f.spiele(0)

static func _geh(k: Kampf, f: Figur, z: Figur) -> bool:
	var felder := k._felder(f, f.ap); var bz := f.zelle
	for q in k.karte.astar.get_id_path(f.zelle, z.zelle): if felder.has(q): bz = q
	if bz == f.zelle:
		var bw := Karte.abstand(f.zelle, z.zelle)
		for q: Vector2i in felder: if Karte.abstand(q, z.zelle) < bw - .5: bw = Karte.abstand(q, z.zelle); bz = q
	if bz == f.zelle: return false
	var weg := k._weg(bz); f.ap -= int(felder[bz])
	if weg.is_empty(): return false
	if k.schnell: f.zelle = bz; f.position = k.karte.mitte(bz)
	else: f.geschw = 4.2; f.gehe(weg); await f.angekommen
	return true

## Der Fanghaken: drei Felder zu ihm hin. Beim dritten Mal nimmt er dich mit
static func _zieh(k: Kampf, f: Figur) -> void:
	var L := k.karte.strippe; k._still = 0; f.blicke(L.zelle); f.spiele(2); Ton.fx("schuss_harpune", -4, .8, f.position); await k._warte(.25)
	if not k.schnell: k.karte.strahl(f.position + Vector2(0, -90), L.position + Vector2(0, -60), Color("e8e6da"))
	var c := clampi(92 - Spiel.ausweichen() - Spiel.wert("kraft") * 3, 25, 85)
	if randi() % 100 >= c: k.karte.schwebetext(L.position, "Losgerissen", Stil.WASSER, 26); await k._warte(.4); f.spiele(0); return
	var weg := k.karte.linie(L.zelle, f.zelle); var ziel := L.zelle; var m := 0
	for q: Vector2i in weg:
		if q == L.zelle: continue
		if m >= 3 or not k.karte.begehbar(q) or (k.karte.figur_auf(q) != null and q != L.zelle) or Karte.abstand(q, f.zelle) < 1.3: break
		ziel = q; m += 1
	L.zelle = ziel; L.spiele(3); Ton.fx("schlauch", -8, 1.1, L.position)
	if k.schnell: L.position = k.karte.mitte(ziel)
	else: await L.create_tween().tween_property(L, "position", k.karte.mitte(ziel), .35).set_trans(Tween.TRANS_QUAD).finished
	L._aktualisiere(); var g := int(f.get_meta("griffe", 0)) + 1; f.set_meta("griffe", g)
	k.karte.schwebetext(L.position + Vector2(0, -40), "Gepackt! %d von 3" % g, Stil.KORALLE, 30)
	if g == 1: k.karte.hinweis.emit("Er zieht dich zum Wasser. Beim dritten Mal nimmt er dich mit. Der Schlauch lässt sich kappen.")
	await k._warte(.4); L.spiele(0); f.spiele(0)
	if g >= 3: k.karte.hinweis.emit("Der Ring schließt sich um deinen Knöchel. Dann nur noch Wasser."); k.aktiv = false; k.am_zug = null; k.beendet.emit(false)
