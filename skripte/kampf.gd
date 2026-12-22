class_name Kampf extends Node
## Rundenkampf mit Aktionspunkten, Wind und drei Angriffsarten.

signal gestartet
signal zug_gewechselt
signal beendet(sieg: bool)

const WIND := ["O", "SO", "S", "SW", "W", "NW", "N", "NO"]
const ARTEN := {"normal": ["Normal", 0, 0], "gezielt": ["Gezielt", 2, 25], "laehmen": ["Lähmen", 1, -10]}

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
var schnell := false

static func waffe_ap() -> int:
	return int(Daten.GEGENSTAENDE[Spiel.waffe].ap)

func beginne(g: String) -> void:
	if aktiv: return
	gruppe = g; duell = g == "duell"
	if g == "raeuber": Spiel.flaggen["riff_feind"] = true; karte.aktualisiere_feinde()
	for f in karte.figuren:
		if f.id == "rahel" and duell: f.feindlich = true
		if f.id == "waerter" and g == "waerter": f.feindlich = true
	var feinde := karte.figuren.filter(func(f): return f.feindlich and not f.tot)
	if g == "": # nur wer in der Naehe ist, kaempft mit
		feinde = feinde.filter(func(f): return Karte.abstand(f.zelle, karte.lotse.zelle) < 17)
	if feinde.is_empty(): return
	aktiv = true; runde = 0; art = "normal"
	karte.lotse.weg.clear()
	for f in karte.figuren:
		f.weg.clear()
		if not f.tot: f.position = karte.mitte(f.zelle); f._aktualisiere(); f.spiele(0)
	karte.lotse.hp = Spiel.hp; karte.lotse.hp_max = Spiel.max_hp(); karte.lotse.brennt = 0; karte.lotse.gelaehmt = 0
	Spiel.schleicht = false
	reihe = [karte.lotse]
	if karte.grete and not duell and not karte.grete.tot: reihe.append(karte.grete)
	for f in feinde: reihe.append(f)
	var ini := {}
	for f in reihe: ini[f] = (99.0 if "wache" in Spiel.talente else Spiel.attr.flink + randf() * 4) if f == karte.lotse else float(f.daten.get("flink", 4)) + randf() * 4
	reihe.sort_custom(func(a, b): return ini[a] > ini[b])
	Ton.musik("kampf"); gestartet.emit()
	_laufe()

func _laufe() -> void:
	while aktiv:
		runde += 1
		wind_r = posmod(wind_r + randi_range(-2, 2), 8); wind_s = randi_range(0, 3)
		for f in reihe.duplicate():
			if not aktiv: return
			if f.tot or not is_instance_valid(f): continue
			await _zug(f)
			if _pruefe_ende(): return

func _zug(f: Figur) -> void:
	am_zug = f
	f.ap = Spiel.max_ap() if f == karte.lotse else int(f.daten.ap)
	if f.gelaehmt > 0: f.ap = maxi(1, f.ap - f.gelaehmt); f.gelaehmt = 0
	if f.brennt > 0:
		f.brennt -= 1; _schade(f, 4, null, false, "Feuer")
		await _warte(.35)
		if f.tot or not aktiv: return
	if f == karte.lotse:
		beschaeftigt = false; _berechne(); zug_gewechselt.emit()
		karte._folge = true; karte.kamera.position = karte._begrenzt(f.position)
		Ton.fx("zug", -8)
		while aktiv and am_zug == f and not f.tot: await get_tree().process_frame
	else:
		beschaeftigt = true; zug_gewechselt.emit()
		if not schnell: karte.kamera.position = karte._begrenzt(f.position)
		await _warte(.3)
		await _ki(f)

func _warte(s: float) -> void:
	if schnell: await get_tree().process_frame
	else: await get_tree().create_timer(s).timeout

func beende_zug() -> void:
	if aktiv and am_zug == karte.lotse and not beschaeftigt:
		am_zug = null; reichweite = {}; wegvorschau = []

# --- Laufweite -----------------------------------------------------------------------
func _felder(f: Figur, ap: int) -> Dictionary:
	var kosten := {f.zelle: 0}; _vor = {}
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
			var k: int = akt[0] + (2 if karte.wert(n) == 2 and not (f == karte.lotse and "seebeine" in Spiel.talente) and f.id != "krabbe" else 1)
			if k > ap: continue
			if not kosten.has(n) or k < kosten[n]: kosten[n] = k; _vor[n] = z; offen.append([k, n])
	return kosten

func _weg(z: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	while _vor.has(z): r.push_front(z); z = _vor[z]
	return r

func _berechne() -> void:
	reichweite = _felder(karte.lotse, karte.lotse.ap); reichweite.erase(karte.lotse.zelle)

func maus(z: Vector2i) -> void:
	wegvorschau = []
	if aktiv and am_zug == karte.lotse and not beschaeftigt and reichweite.has(z) and not (karte.schwebt is Figur): wegvorschau = _weg(z)

func klick(z: Vector2i, ziel: Variant) -> void:
	if am_zug != karte.lotse or beschaeftigt: return
	if ziel is Figur and not ziel.tot:
		if ziel.feindlich: greife_an(ziel)
		else: karte.hinweis.emit(karte.beschreibe(ziel))
		return
	if reichweite.has(z):
		var k: int = reichweite[z]; var p := _weg(z)
		beschaeftigt = true; wegvorschau = []; karte.lotse.geschw = 5.5; karte._folge = true
		karte.lotse.gehe(p); await karte.lotse.angekommen
		karte.lotse.ap -= k; beschaeftigt = false; _berechne(); zug_gewechselt.emit()
	elif karte.begehbar(z): karte.hinweis.emit("Zu weit für diese Runde.")

# --- Angriff -----------------------------------------------------------------------------
func windwert(a: Vector2i, b: Vector2i) -> int:
	if wind_s == 0 or a == b: return 0
	var w := Vector2.from_angle(wind_r * PI / 4)
	var bild := karte.mitte(b) - karte.mitte(a); bild.y *= 2
	var s := bild.normalized().dot(w) * wind_s * 5
	if am_zug == karte.lotse:
		if s < 0: s *= 1.0 - minf(Spiel.fert("seefahrt"), 100) / 140.0
		if "windleser" in Spiel.talente: s = maxf(s, 0) * 2
	return int(round(s))

func deckung(a: Vector2i, b: Vector2i) -> bool:
	var l := karte.linie(a, b)
	for i in range(maxi(0, l.size() - 2), l.size()):
		if karte.wert(l[i]) == 1: return true
	return false

func angriff_ap() -> int:
	return waffe_ap() + int(ARTEN[art][1])

func chance(v: Figur, z: Figur) -> int:
	var d := Karte.abstand(v.zelle, z.zelle)
	var c := 0.0; var fern := false
	if v == karte.lotse:
		var w: Dictionary = Daten.GEGENSTAENDE[Spiel.waffe]
		fern = int(w.rw) > 2
		c = 22 + Spiel.fert(w.f) + int(Spiel.attr.auge) * 2 + int(ARTEN[art][2])
		if d > int(w.rw) + .5: return 0
	else:
		var rw := int(v.daten.get("rw", Daten.GEGENSTAENDE[v.daten.get("waffe", "faust")].rw))
		fern = rw > 2; c = 8 + float(v.daten.fert)
		if d > rw + .5: return 0
	if fern:
		if not karte.sicht(v.zelle, z.zelle): return 0
		c -= maxf(0, d - 3) * 3.2; c += windwert(v.zelle, z.zelle)
		if deckung(v.zelle, z.zelle): c -= 18
		if d < 1.6: c -= 12
	c -= Spiel.ausweichen() if z == karte.lotse else int(z.daten.get("aus", 0))
	return int(clampf(c, 5, 95))

func warum_nicht(z: Figur) -> String:
	var w: Dictionary = Daten.GEGENSTAENDE[Spiel.waffe]
	if karte.lotse.ap < angriff_ap(): return "Zu wenig Aktionspunkte (%d nötig)." % angriff_ap()
	if w.has("mun") and not Spiel.hat(w.mun): return "Keine Munition: %s." % Daten.GEGENSTAENDE[w.mun].n
	if Karte.abstand(karte.lotse.zelle, z.zelle) > int(w.rw) + .5: return "Außer Reichweite."
	if chance(karte.lotse, z) == 0: return "Keine freie Schusslinie."
	return ""

func greife_an(z: Figur) -> void:
	var g := warum_nicht(z)
	if g != "":
		karte.hinweis.emit(g); Ton.fx("fehler", -10); return
	var w: Dictionary = Daten.GEGENSTAENDE[Spiel.waffe]
	beschaeftigt = true; wegvorschau = []
	karte.lotse.ap -= angriff_ap()
	if w.has("mun"): Spiel.nimm(w.mun, 1)
	var s := randi_range(w.s[0], w.s[1])
	if w.f == "nahkampf": s += int(Spiel.attr.kraft) / 2
	await _schlag(karte.lotse, z, chance(karte.lotse, z), s, int(w.rw) > 2, w.ton, art == "laehmen", int(w.get("brand", 0)), 4 + int(Spiel.attr.auge) + (10 if art == "gezielt" else 0))
	beschaeftigt = false
	if aktiv and not _feinde_da(): am_zug = null; return
	if aktiv: _berechne(); zug_gewechselt.emit()

func _schlag(v: Figur, z: Figur, c: int, s: int, fern: bool, ton: String, lahm := false, brand := 0, krit := 5) -> void:
	v.blicke(z.zelle); v.spiele(2)
	await _warte(.22 if not fern else .24)
	if fern:
		Ton.fx(ton)
		if not schnell: await karte.geschoss(v.position + Vector2(0, -78), z.position + Vector2(randf_range(-6, 6), -60), ton)
	else: Ton.fx("hieb")
	if randi() % 100 < c:
		var k := randi() % 100 < krit
		if k: s = int(s * 1.75)
		var rs := Spiel.schutz() if z == karte.lotse else int(z.daten.get("rs", 0))
		if fern and ton == "harpune": rs = rs / 2
		s = maxi(1, s - rs)
		if not fern: Ton.fx(ton)
		elif z.daten.get("blech", false): Ton.fx("blech")
		else: Ton.fx("treffer")
		if lahm: z.gelaehmt = 3; karte.schwebetext(z.position + Vector2(0, 30), "Gelähmt −3 AP", Stil.WASSER, 22)
		if brand > 0: z.brennt = brand
		if v == karte.lotse and not fern and "kielholer" in Spiel.talente: z.gelaehmt += 1
		_schade(z, s, v, k)
	else:
		Ton.fx("daneben"); karte.schwebetext(z.position, "Daneben", Stil.GRAU, 24)
	await _warte(.42)
	if v.anim == 2: v.spiele(0)
	if z.anim == 3: z.spiele(0)

func _schade(z: Figur, s: int, v: Figur, krit: bool, was := "") -> void:
	z.hp -= s
	karte.schwebetext(z.position, ("%d!" % s) if krit else str(s), Stil.SENF if krit else (Stil.KORALLE if z == karte.lotse or z == karte.grete else Stil.SALZ), 40 if krit else 32)
	if z == karte.lotse: Spiel.hp = maxi(0, z.hp); Spiel.geaendert.emit()
	if z == karte.grete: Spiel.grete_hp = maxi(1, z.hp)
	if krit and v: karte.hinweis.emit("Kritischer Treffer: %s nimmt %d Schaden." % [z.anzeigename(), s])
	elif was != "": karte.hinweis.emit("%s verliert %d durch %s." % [z.anzeigename(), s, was])
	if duell and z.id == "rahel" and z.hp <= 14: z.hp = 14; z.feindlich = false; return
	if z.hp <= 0: _stirb(z)
	else: z.spiele(3)

func _stirb(z: Figur) -> void:
	z.sterbe()
	if z == karte.lotse: return
	if z == karte.grete:
		karte.hinweis.emit("Grete geht zu Boden."); return
	karte.hinweis.emit("%s ist besiegt." % z.anzeigename())
	Spiel.gib_xp(int(z.daten.get("xp", 20)))
	for b in z.daten.get("beute", []):
		if randf() < b[2]: z.beute.append([b[0], b[1]])
	if not Spiel.tote.has(karte.ort): Spiel.tote[karte.ort] = []
	Spiel.tote[karte.ort].append(z.marke)
	if z.id == "waerter": Spiel.flaggen["waerter_tot"] = true; Spiel.flaggen["wissen_flut"] = true; Spiel.setze_quest("blinken", 3)

func _feinde_da() -> bool:
	for f in reihe:
		if is_instance_valid(f) and f.feindlich and not f.tot: return true
	return false

func _pruefe_ende() -> bool:
	if not aktiv: return true
	if karte.lotse.tot:
		aktiv = false; am_zug = null; beendet.emit(false); return true
	if not _feinde_da():
		aktiv = false; am_zug = null; reichweite = {}; wegvorschau = []; beschaeftigt = false
		if karte.grete and karte.grete.tot:
			karte.grete.tot = false; karte.grete.z_index = 0; karte.grete.hp = 8; Spiel.grete_hp = 8; karte.grete.spiele(0); karte.hinweis.emit("Grete rappelt sich wieder auf.")
		if duell:
			Spiel.wirke(["set:ida_frei", "set:riff_frei", "quest:funkerin:9", "xp:200"]); karte.hinweis.emit("Rahel senkt die Axt: »Genug. Nimm die Funkerin. Du hast sie dir verdient.«")
		if Spiel.f("riff_feind") and karte.ort == "riff" and karte.figuren.all(func(f): return f.tot or not f.id in ["pirat", "messerfrau", "schuetze", "rahel"]):
			Spiel.flaggen["raeuber_tot"] = true; Spiel.wirke(["set:ida_frei", "quest:funkerin:9"])
		Ton.musik(Daten.ORTE[karte.ort].musik); beendet.emit(true); return true
	return false

# --- Gegner und Begleiterin -----------------------------------------------------------------
func _ki(f: Figur) -> void:
	var guard := 0
	while aktiv and not f.tot and f.ap > 0 and guard < 8:
		guard += 1
		var ziele: Array = reihe.filter(func(g): return is_instance_valid(g) and not g.tot and ((g.feindlich and f == karte.grete) or (not g.feindlich and f.feindlich)))
		if ziele.is_empty(): return
		ziele.sort_custom(func(a, b): return Karte.abstand(a.zelle, f.zelle) < Karte.abstand(b.zelle, f.zelle))
		var w: Dictionary = Daten.GEGENSTAENDE[f.daten.get("waffe", "faust")]
		var kosten := int(f.daten.get("wap", w.ap)); var sch: Array = f.daten.get("s", w.s); var rw := int(f.daten.get("rw", w.rw))
		if f.ap >= kosten:
			var best: Figur = null; var bc := 14 if rw > 2 else 1
			for z in ziele:
				var c := chance(f, z)
				if c > bc: bc = c; best = z
			if best:
				f.ap -= kosten
				await _schlag(f, best, bc, randi_range(sch[0], sch[1]), rw > 2, f.daten.get("ton", w.ton))
				if karte.lotse.tot or not _feinde_da(): return
				continue
		# naeher heran
		var felder := _felder(f, f.ap); var bz := f.zelle; var bw := 1e9
		for z: Vector2i in felder:
			var d := 1e9
			for t in ziele:
				var a := Karte.abstand(z, t.zelle)
				if rw > 2: a = absf(a - rw * .5) + (0.0 if karte.sicht(z, t.zelle) else 14.0)
				d = minf(d, a)
			d += felder[z] * .04
			if d < bw - .01: bw = d; bz = z
		if bz == f.zelle:
			var p := karte.astar.get_id_path(f.zelle, ziele[0].zelle)
			for q in p:
				if felder.has(q): bz = q
			if bz == f.zelle: return
		var weg := _weg(bz); f.ap -= int(felder[bz])
		if weg.is_empty(): return
		if schnell: f.zelle = bz; f.position = karte.mitte(bz)
		else:
			f.geschw = 6.0; f.gehe(weg); await f.angekommen
	if f.anim == 1: f.spiele(0)

func heile_im_kampf(ding: String) -> void:
	if am_zug != karte.lotse or beschaeftigt: return
	if karte.lotse.ap < 2: karte.hinweis.emit("Zu wenig Aktionspunkte (2 nötig)."); return
	karte.lotse.ap -= 2; Spiel.heile(ding); karte.lotse.hp = Spiel.hp; _berechne(); zug_gewechselt.emit()

func waffenwechsel() -> void:
	if am_zug == karte.lotse: karte.lotse.ap = maxi(0, karte.lotse.ap - 1); _berechne(); zug_gewechselt.emit()
