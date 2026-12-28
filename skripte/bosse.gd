class_name Bosse extends RefCounted
## Die grossen Kaempfe nach dem ersten Abholer. Jeder hat eine Regel, die man herausfinden muss:
## grossmutter  Der Spiegel wirft Schuesse zurueck. Beine brechen, dann kippt sie.
## kiel         Die Bruecke brennt und wird jede Runde kuerzer. Bei halber Kraft zieht er einem seiner Leute die Batterie.
## orchidee     Ida darf man nicht treffen. Drei Lampen wecken die Drohnen immer wieder auf.
## abholer2     Er hat gelernt: Er dreht sich nach jedem Treffer in den Ruecken um und entlaedt den Anzug. Beides steht in boss.gd.
## chor         Nur wer gerade allein singt, ist verwundbar.
## haus         Leere Anzuege. Sie sehen nichts, sie hoeren. Wer schiesst oder rennt, lockt sie an. Eine getroffene Pfeife heult und lockt sie zu sich.

const GRUPPEN := {"grossmutter": ["grossmutter"], "kiel": ["kiel", "kielhai"], "orchidee": ["ida", "drohne_ida"], "abholer2": ["abholer", "abholer_zwei"], "chor": ["chorist", "drohne_chor"], "haus": ["anzug", "abholer_zwei"]}
const ZIELE := {"orchidee": "lampe", "haus": "pfeife"}
const MERKER := {"grossmutter": "gm_feind", "kiel": "kiel_feind", "orchidee": "ida_feind", "abholer2": "abholer_feind", "chor": "chor_feind", "haus": "haus_alarm"}
static func ist(g: String) -> bool: return GRUPPEN.has(g)

static func stelle(k: Karte, id: String, wo: Vector2i, m := "") -> Figur:
	for f in k.figuren: if f.id == id and m == "" and not f.tot and not id in ["chorist", "kielhai", "drohne_ida", "drohne_chor", "anzug", "lampe", "pfeife"]: return f
	var f := k._neu(id, k.freie_zelle(wo, k.strippe.zelle), m if m != "" else id)
	if Daten.FIGUREN[id].has("gross"): f.scale = Vector2.ONE * float(Daten.FIGUREN[id].gross)
	f.blicke(k.strippe.zelle); f._aktualisiere(); return f

static func raeume(k: Karte, g: String) -> void:
	for f in k.figuren.duplicate():
		if f.id in GRUPPEN[g] or f.id == ZIELE.get(g, "-"): k.figuren.erase(f); f.queue_free()

## Stellt auf, wer kaempft, und gibt die Gegner zurueck
static func beginnt(kampf: Kampf, g: String) -> Array:
	var k := kampf.karte; var L := k.strippe; var r: Array = []; Spiel.flaggen[MERKER[g]] = true
	if g == "haus": raeume(k, g)
	match g:
		"grossmutter": r.append(stelle(k, "grossmutter", k.marken.get("quadriga", L.zelle + Vector2i(-6, -4)) + Vector2i(-3, 3)))
		"kiel":
			r.append(stelle(k, "kiel", L.zelle + Vector2i(-4, -3)))
			for i in 4: r.append(stelle(k, "kielhai", L.zelle + [Vector2i(-6, -1), Vector2i(-2, -6), Vector2i(-7, -5), Vector2i(-5, 2)][i], "kielhai%d" % i))
			for f in k.figuren: if f.id in Karte.HAIE and not f.tot: f.feindlich = false
			_brand_messen(kampf)
		"orchidee":
			r.append(stelle(k, "ida", k.marken.get("beet", L.zelle)))
			for i in 3: r.append(stelle(k, "drohne_ida", r[0].zelle + [Vector2i(4, 1), Vector2i(1, 5), Vector2i(-4, 3)][i], "drohne_ida%d" % i))
			for i in 3: stelle(k, "lampe", r[0].zelle + [Vector2i(6, -3), Vector2i(-3, 5), Vector2i(4, 4)][i], "lampe%d" % i)
			k.hinweis.emit("Drei Lampen speisen das Nest. Solange eine brennt, stehen die Drohnen wieder auf.")
		"abholer2":
			for f in k.figuren: if f.id in ["abholer", "abholer_zwei"] and not f.tot: r.append(f)
			if r.is_empty(): r.append(stelle(k, "abholer_zwei" if Spiel.f("lore_tot") else "abholer", L.zelle + Vector2i(4, -4)))
			for z in ["schlauch", "bein"]: if Spiel.f("abh_" + z) and not Spiel.f("lore_tot"): r[0].set_meta("alt_" + z, true)
		"chor":
			for f in k.figuren: if f.id == "chorist" and not f.tot: r.append(f)
			if r.is_empty(): for i in 8: r.append(stelle(k, "chorist", L.zelle + Vector2i(roundi(5.5 * cos(i * PI / 4)), roundi(5.5 * sin(i * PI / 4))), "chorist%d" % i))
			k.hinweis.emit("Sie halten einander. Nur wer gerade allein singt, ist verwundbar.")
		"haus":
			for i in 4: r.append(stelle(k, "anzug", [Vector2i(-6, -6), Vector2i(6, -6), Vector2i(-6, 6), Vector2i(7, 4), Vector2i(0, 8)][i] + k.marken.get("mitte", L.zelle), "anzug%d" % i))
			if not Spiel.f("lore_frei") and not Spiel.f("ab2_besiegt"): r.append(stelle(k, "abholer_zwei", k.marken.get("mitte", L.zelle) + Vector2i(0, -5)))
			for i in 3: stelle(k, "pfeife", [Vector2i(-9, -5), Vector2i(-5, -9), Vector2i(9, -4)][i] + k.marken.get("mitte", L.zelle), "pfeife%d" % i)
			kampf.set_meta("laerm", L.zelle); k.hinweis.emit("Die Anzüge sehen nichts. Sie hören. Wer schießt oder rennt, lockt sie an. Drei Orgelpfeifen halten sie aufrecht, und eine getroffene Pfeife heult lauter als jeder Schuss.")
	for f: Figur in r: f.feindlich = true; f.angst = false; f.aus = false
	return r

## Wer dir hilft
static func helfer(kampf: Kampf, g: String) -> Array:
	var k := kampf.karte; var L := k.strippe; var wer: Array = []
	match g:
		"kiel":
			if Spiel.f("kiel_vesna") and not Spiel.f("vesna_tot"):
				for f in k.figuren: if f.id == "vesna" and not f.tot: f.weg.clear(); f.zelle = k.freie_zelle(L.zelle + Vector2i(1, 2), L.zelle); f.position = k.mitte(f.zelle); f.ist_begleiter = true; return [f]
				wer.append("vesna")
		"abholer2": if Spiel.f("vierzehn_alex") or Spiel.f("vierzehn_neu"): wer.append("kielhai")
		"chor":
			if Spiel.f("vesna_freund") and not Spiel.f("vesna_tot"): wer.append("vesna")
			if Spiel.f("kiel_bleibt"): wer.append("kiel")
		"haus": wer = Haus.helfer()
	var r: Array = []
	for i: String in wer.slice(0, 5):
		var schon: Array = k.figuren.filter(func(g): return g.id == i and not g.tot and not g.ist_begleiter)
		if not schon.is_empty(): # steht schon da: kommt mit nach vorn
			var s: Figur = schon[0]; s.weg.clear(); s.zelle = k.freie_zelle(L.zelle + Vector2i(randi_range(-3, 3), randi_range(0, 3)), L.zelle); s.position = k.mitte(s.zelle); s.ist_begleiter = true; s.feindlich = false; s.angst = false; r.append(s); continue
		var f := k._neu(i, k.freie_zelle(L.zelle + Vector2i(randi_range(-4, 4), randi_range(1, 5)), L.zelle), i + "_hilft"); f.ist_begleiter = true; f.feindlich = false; r.append(f)
	return r

# --- Trefferregeln ---------------------------------------------------------------------------
const ZONEN := {
	"grossmutter": {"bein": ["Beine", 4, "Nach dem dritten Bein kippt sie"], "spiegel": ["Spiegel", -8, "Zerbrochen wirft er nichts mehr zurück"], "rumpf": ["Panzer", 18, "Prallt meistens ab"]},
	"ida": {"rumpf": ["Ida", 0, "Lass das"]},
	"chorist": {"rumpf": ["Rumpf", 10, "Nur wer allein singt"], "auge": ["Kabel im Nacken", -12, "Verstummt für zwei Runden"]},
	"anzug": {"rumpf": ["Rumpf", 14, "Von hinten weich"], "bein": ["Motoren", 4, "Schritte kosten doppelt"]}}

static func zonen(z: Figur) -> Dictionary:
	var a: Dictionary = ZONEN.get(z.daten.boss, Kampf.ZONEN).duplicate()
	if z.zonen.has("kipp"): a = {"rumpf": ["Bauch", 24, "Weich und ungeschützt"]}
	elif z.zonen.has("spiegel"): a.erase("spiegel")
	return a

## [Schutz, Faktor]
static func schutz(k: Kampf, v: Figur, z: Figur, zo: String) -> Array:
	match z.daten.boss:
		"grossmutter":
			if z.zonen.has("kipp"): return [0, 1.8]
			return [2, .7] if zo == "bein" else ([3, .8] if zo == "spiegel" else [9, .8])
		"ida": k.karte.schwebetext(z.position + Vector2(0, 34), "Nicht sie!", Stil.KORALLE, 24); return [99, .1]
		"chorist":
			if z.get_meta("solo", false) or z.zonen.get("auge", 0) > 0: return [0, 1.2]
			k.karte.schwebetext(z.position + Vector2(0, 34), "Sie halten ihn", Stil.GRAU, 22); return [6, .35]
		"anzug": return [0, 1.7] if Boss.hinten(v, z) else [5, .8]
	return [int(z.daten.get("rs", 0)), 1.0]

## Wirft der Spiegel den Schuss zurueck?
static func spiegelt(z: Figur, zo: String) -> bool:
	return z.daten.get("boss", "") == "grossmutter" and not z.zonen.has("spiegel") and not z.zonen.has("kipp") and not zo in ["bein", "spiegel"]

static func getroffen(k: Kampf, z: Figur, zo: String) -> void:
	match [z.daten.boss, zo]:
		["grossmutter", "bein"]:
			var n := int(z.get_meta("beine", 0)) + 1; z.set_meta("beine", n); k.karte.schwebetext(z.position + Vector2(0, 30), "Bein %d von 3" % n, Stil.WASSER, 24)
			if n >= 3: z.zonen["kipp"] = true; z.zonen["spiegel"] = true; z.gelaehmt = 6; z.set_meta("kippt", k.runde); Ton.fx("sturz_blech", -2, 1.0, z.position); k.karte.hinweis.emit("Sie kippt. Der Spiegel zeigt zum Himmel, und darunter ist sie weich.")
		["grossmutter", "spiegel"]:
			var n := int(z.get_meta("spiegel", 0)) + 1; z.set_meta("spiegel", n)
			if n >= 2: z.zonen["spiegel"] = true; Ton.fx("treffer_blech", 0, 1.0, z.position); k.karte.hinweis.emit("Der Spiegel zerspringt. Zurück kommt jetzt nichts mehr.")
			else: k.karte.hinweis.emit("Ein Sprung läuft durch den Spiegel.")
		["chorist", "auge"]: z.zonen["auge"] = 2
		["anzug", "bein"]: z.zonen["bein"] = true

## Am Ende der Kraft: Manche gehen in die Knie, andere schlafen ein. true, wenn der Fall hier erledigt ist
static func knie(k: Kampf, z: Figur) -> bool:
	match z.daten.boss:
		"grossmutter": z.hp = maxi(1, z.hp); z.feindlich = false; z.spiele(3); k.karte.hinweis.emit("Großmutter zieht die Beine an."); return true
		"kiel":
			if z.hp > z.hp_max * .22: return false
			z.hp = maxi(1, z.hp); z.feindlich = false; z.spiele(3); k.karte.hinweis.emit("Kiel lässt die Axt fallen.")
			for f in k.reihe: if f.id == "kielhai" and not f.tot: f.feindlich = false; f.angst = true
			return true
		"ida": z.hp = z.hp_max; return true
		"chorist":
			if z.hp > z.hp_max * .15: return false
			var weg := [z]; for f in k.reihe: if f != z and f.id == "chorist" and f.feindlich and not f.tot and weg.size() < 2 and k.karte.abstand(f.zelle, z.zelle) < 9: weg.append(f)
			for f: Figur in weg: f.hp = 1; f.feindlich = false; f.angst = true; f.set_meta("solo", false); f.spiele(4)
			k.karte.hinweis.emit("Er verstummt, und mit ihm der neben ihm."); return true
		"anzug":
			if z.hp > 0: return false
			return false
	return false

# --- Jede Runde ------------------------------------------------------------------------------
static func runde(k: Kampf) -> void:
	match k.gruppe:
		"grossmutter":
			for z in k.reihe:
				if is_instance_valid(z) and z.id == "grossmutter" and z.zonen.has("kipp") and k.runde - int(z.get_meta("kippt", 0)) >= 2:
					z.zonen.erase("kipp"); z.set_meta("beine", 0); z.gelaehmt = 0; Ton.fx("krabbeln", -2, .7, z.position); k.karte.hinweis.emit("Sie stemmt sich wieder hoch. Der Spiegel bleibt zerbrochen, aber der Panzer ist wieder zu.")
		"kiel": _brand(k)
		"orchidee":
			var an := _ziele(k, "lampe")
			if an == 0: _ende(k); return
			if k.runde % 2 == 0:
				for f in k.karte.figuren:
					if f.id == "drohne_ida" and f.tot:
						f.steh_auf(); f.hp = f.hp_max * 2 / 3; f.feindlich = true; f.angst = false
						if not f in k.reihe: k.reihe.append(f)
						k.karte.schwebetext(f.position, "Steht wieder auf", Color("c070ff"), 24); break
		"chor":
			var l: Array = k.reihe.filter(func(f): return is_instance_valid(f) and f.id == "chorist" and f.feindlich and not f.tot)
			if l.size() <= 1: _ende(k); return
			for f in l: f.set_meta("solo", false)
			l.sort_custom(func(a, b): return Karte.abstand(a.zelle, k.karte.strippe.zelle) < Karte.abstand(b.zelle, k.karte.strippe.zelle)) # sie wenden sich dem zu, der stoert
			var s: Figur = l[k.runde / 2 % mini(3, l.size())]; if k.has_meta("solist") and is_instance_valid(k.get_meta("solist")) and k.get_meta("solist") in l and k.runde % 2 == 1: s = k.get_meta("solist") # jeder singt zwei Runden allein
			k.set_meta("solist", s); s.set_meta("solo", true); s.saum(Color(1, .8, .3, .9)); k.karte.schwebetext(s.position + Vector2(0, -30), "♪ allein", Stil.SENF, 30)
			for f in l: if f != s: f.saum(Color(1, .3, .3, .35))
			var L := k.karte.strippe; var ton := maxi(1, l.size() / 3)
			if Spiel.hat("daempfer"): ton = ton / 2
			if ton > 0 and L.hp > ton + 3: k._schade(L, ton, null, false, "den Gesang")
			if l.size() > 4 and k.runde > 1 and not Spiel.hat("daempfer"): L.gelaehmt = maxi(L.gelaehmt, 1)
			if l.size() <= 4 and not k.has_meta("drohnen"):
				k.set_meta("drohnen", true); k.karte.hinweis.emit("Der Schwarm hört sie leiser werden. Zwei Drohnen kommen nachsehen.")
				for i in 2: var d := stelle(k.karte, "drohne_chor", L.zelle + Vector2i(-6 + 12 * i, -5), "drohne_chor%d" % i); d.feindlich = true; k.reihe.append(d)
		"haus":
			if _ziele(k, "pfeife") == 0: _ende(k); return
			for f in k.karte.figuren:
				if f.id == "anzug" and f.tot and k.runde % 2 == 1:
					f.steh_auf(); f.hp = f.hp_max / 2; f.feindlich = true; f.angst = false
					if not f in k.reihe: k.reihe.append(f)
					k.karte.schwebetext(f.position, "Das Haus hebt ihn auf", Stil.WASSER, 24); break

static func _ziele(k: Kampf, id: String) -> int: return k.karte.figuren.filter(func(f): return f.id == id and not f.tot).size()

static func _ende(k: Kampf) -> void:
	for f in k.reihe: if is_instance_valid(f) and f.feindlich: f.feindlich = false; f.angst = true; f.spiele(0)

## Lampen, Orgelpfeifen: kein Fass, sondern ein Schalter. true, wenn hier behandelt
static func ding(k: Kampf, z: Figur) -> bool:
	if not z.id in ["lampe", "pfeife"]: return false
	z.hp -= 1; Ton.fx("treffer_blech", -2, 1.0, z.position)
	if z.hp > 0: k.karte.schwebetext(z.position, "Noch %d" % z.hp, Stil.SENF, 26); return true
	z.tot = true; z.anim = 3; z.queue_redraw(); Ton.fx("blitz", -4, 1.0, z.position); k.karte.blitzfeld([z.zelle])
	var n := _ziele(k, z.id); k.karte.hinweis.emit(("Eine Lampe weniger. Oben fallen Blätter. " if z.id == "lampe" else "Die Pfeife verstummt. ") + ("Noch %d." % n if n > 0 else "Das war die letzte."))
	if n == 0: _ende(k)
	return true

# --- Die Bruecke brennt ------------------------------------------------------------------------
static func _brand_messen(k: Kampf) -> void:
	var karte := k.karte; var q: Array = [karte.freie_zelle(karte.marken["exit"], karte.strippe.zelle)]; var d := {q[0]: 0}; var i := 0
	while i < q.size():
		var z: Vector2i = q[i]; i += 1
		for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if not d.has(z + v) and karte.begehbar(z + v): d[z + v] = d[z] + 1; q.append(z + v)
	var m := 0; for z in d: m = maxi(m, d[z])
	k.set_meta("weit", d); k.set_meta("front", m + 1); k.set_meta("schritt", maxi(3, int(m / 11.0)))

static func _brand(k: Kampf) -> void:
	var d: Dictionary = k.get_meta("weit"); var f: int = maxi(5, int(k.get_meta("front")) - int(k.get_meta("schritt"))); k.set_meta("front", f)
	for z: Vector2i in d:
		if d[z] >= f and d[z] < f + 4: k.feuer[z] = 2
		elif d[z] >= f + 4 and k.karte.begehbar(z) and k.karte.figur_auf(z) == null: k.karte.raster[z.y * k.karte.N + z.x] = 1; k.karte.astar.set_point_solid(z); k.feuer.erase(z)
	if k.runde == 1: k.karte.hinweis.emit("Die Brücke brennt. Jede Runde wird sie kürzer. Bleib auf der Seite, auf der dein Boot liegt.")
	elif k.runde % 3 == 0: Ton.fx("knall", -8); k.karte.hinweis.emit("Ein Waggon bricht durch und verschwindet zischend im Wasser.")

# --- Wie sie kaempfen ---------------------------------------------------------------------------
static func zug(k: Kampf, f: Figur) -> void:
	match f.daten.boss:
		"grossmutter": await _oma(k, f)
		"kiel": await _kiel(k, f)
		"ida": k.karte.schwebetext(f.position, ["Bitte nicht.", "Sie meinen es nicht so.", "Es wird so laut."].pick_random(), Color("d8c0ff"), 24); await k._warte(.4)
		"chorist": await _chorist(k, f)
		"anzug": await _anzug(k, f)

static func _naechster(k: Kampf, f: Figur) -> Figur:
	var l: Array = k.reihe.filter(func(g): return is_instance_valid(g) and not g.tot and not g.angst and not g.feindlich)
	l.sort_custom(func(a, b): return Karte.abstand(a.zelle, f.zelle) < Karte.abstand(b.zelle, f.zelle)); return l[0] if not l.is_empty() else null

static func _oma(k: Kampf, f: Figur) -> void:
	var L := k.karte.strippe; var karte := k.karte
	if f.has_meta("ziel"):
		var wo: Vector2i = f.get_meta("ziel"); f.remove_meta("ziel"); f.ap = 0; f.blicke(wo); f.spiele(2); Ton.fx("strom", -2)
		if not k.schnell: karte.strahl(f.position + Vector2(0, -190), karte.mitte(wo), Color(1, .95, .7))
		await k._warte(.4); karte.blitzfeld([wo])
		for j in range(-1, 2): for i in range(-1, 2): if karte.begehbar(wo + Vector2i(i, j)): k.feuer[wo + Vector2i(i, j)] = 3
		for g in k.reihe.duplicate(): if is_instance_valid(g) and not g.tot and g != f and Karte.abstand(g.zelle, wo) < 1.6: g.brennt = 2; k._schade(g, randi_range(12, 18), f, false, "gebündeltes Licht")
		f.spiele(0); return
	if not f.zonen.has("spiegel") and k.runde % 3 == 0:
		f.set_meta("ziel", L.zelle); karte.blitzfeld([L.zelle]); karte.hinweis.emit("Der Spiegel dreht sich und wird sehr hell. Dort, wo du gerade stehst, solltest du nicht stehen bleiben."); f.ap = 3
	var n := 0
	while k.aktiv and f.ap > 0 and n < 6 and not f.tot:
		n += 1; var z := _naechster(k, f); if z == null: return
		if Karte.abstand(f.zelle, z.zelle) <= 3.2:
			if f.ap < 4: break
			f.ap -= 4; await k._schlag(f, z, k.chance(f, z), randi_range(f.daten.s[0], f.daten.s[1]), false, "krabbe")
			if L.tot: return
			continue
		if f.zonen.has("kipp") or not await Boss._geh(k, f, z): break
	if f.anim == 1: f.spiele(0)

static func _kiel(k: Kampf, f: Figur) -> void:
	if f.hp < f.hp_max * .5 and not f.has_meta("batterie"):
		var o: Array = k.reihe.filter(func(g): return is_instance_valid(g) and g.id == "kielhai" and not g.tot and g.feindlich)
		if not o.is_empty():
			f.set_meta("batterie", true); var z: Figur = o[0]; f.ap = maxi(0, f.ap - 4); f.hp = mini(f.hp_max, f.hp + 45); k.karte.schwebetext(f.position, "+45", Color("7dffb0"), 32); z.feindlich = false; z.angst = true; z.spiele(3)
			k.karte.hinweis.emit("Kiel zieht seinem eigenen Mann die Batterie aus der Brust. Die anderen sehen es."); Ton.fx("strom", -3); await k._warte(.9)
			for g in o.slice(1): if randf() < .5: g.feindlich = false; g.angst = true; k.karte.schwebetext(g.position, "Ohne mich.", Stil.SENF, 26)
			return
	await k._ki_gewoehnlich(f)

static func _chorist(k: Kampf, f: Figur) -> void:
	if not f.get_meta("solo", false): return
	var z := _naechster(k, f); if z == null: return
	f.blicke(z.zelle); f.spiele(2); Ton.fx("sonar", -6, 1.3)
	if not k.schnell: k.karte.strahl(f.position + Vector2(0, -110), z.position + Vector2(0, -70), Color(1, .75, .35))
	await k._warte(.35); k._still = 0
	if Karte.abstand(f.zelle, z.zelle) < 15 and randi() % 100 < 78: k._schade(z, randi_range(5, 9), f, false)
	else: k.karte.schwebetext(z.position, "Daneben", Stil.GRAU, 24)
	await k._warte(.3); if f.anim == 2: f.spiele(0)

## Blind: geht dorthin, wo zuletzt etwas zu hoeren war, und greift, was dort steht
static func _anzug(k: Kampf, f: Figur) -> void:
	var wo: Vector2i = k.get_meta("laerm"); var n := 0
	while k.aktiv and f.ap > 0 and n < 6 and not f.tot:
		n += 1; var nah: Figur = null
		for g in k.reihe: if is_instance_valid(g) and not g.tot and not g.feindlich and not g.angst and Karte.abstand(g.zelle, f.zelle) <= 1.9: nah = g
		if nah:
			if f.ap < 4: break
			f.ap -= 4; await k._schlag(f, nah, k.chance(f, nah), randi_range(f.daten.s[0], f.daten.s[1]), false, "blech")
			if k.karte.strippe.tot: return
			continue
		if Karte.abstand(f.zelle, wo) < 1.6: k.karte.schwebetext(f.position, "…", Stil.WASSER, 28); break
		var ziel := Figur.new(); ziel.zelle = wo; var ging := await Boss._geh(k, f, ziel); ziel.free()
		if not ging: break
	if f.anim == 1: f.spiele(0)

## Laut ist: schiessen, sprengen, rennen
static func laut(k: Kampf, wo: Vector2i) -> void:
	if k.gruppe == "haus": k.set_meta("laerm", wo); k.karte.schwebetext(k.karte.mitte(wo) + Vector2(0, 26), "laut", Stil.KORALLE, 22)

static func nach_kampf(h: Node, g: String, sieg: bool) -> void:
	if not is_instance_valid(h.karte): return
	h.karte.gesperrt = false; h.karte.kampf.feuer.clear(); Spiel.flaggen.erase(MERKER[g])
	for f in h.karte.figuren.duplicate(): if str(f.marke).ends_with("_hilft"): h.karte.figuren.erase(f); f.queue_free()
	for f in h.karte.figuren:
		if not f.ist_begleiter or f in h.karte.gefolge: continue
		if f.tot: f.steh_auf(); f.hp = 8 # wer dir geholfen hat, rappelt sich auf
		f.ist_begleiter = false; f._aktualisiere()
	match g:
		"grossmutter", "kiel", "orchidee": await Akt2.nach_kampf(h, g, sieg)
		"abholer2": await Akt3.nach_kampf(h, sieg)
		"chor": await Akt4.nach_kampf(h, sieg)
		"haus": await Haus.nach_kampf(h, sieg)
