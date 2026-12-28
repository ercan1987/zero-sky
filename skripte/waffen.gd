class_name Waffen extends RefCounted
## Waffenarten: Jede kann etwas, das keine andere kann. Dazu Wurfsachen und Umbauten.

## Neue Waffen zwischen den alten: je Art gebastelt, gut, selten
const GEGENSTAENDE := {
	"schlagring": {"n": "Rohrschelle", "art": "waffe", "s": [4, 7], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 0, "wert": 25, "ton": "treffer", "gew": .6, "txt": "Hielt früher ein Wasserrohr an der Wand. Hält jetzt Leute auf."},
	"schockfaust": {"n": "Schockfaust", "art": "waffe", "s": [6, 10], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 0, "wert": 130, "ton": "blitz", "gew": 1.2, "txt": "Ein Handschlag, an den man sich erinnert. Der andere eher nicht."},
	"kolbenfaust": {"n": "Kolbenfaust", "art": "waffe", "s": [10, 16], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 0, "wert": 280, "ton": "blech", "typ": "hieb", "gew": 3.5, "txt": "Der Zylinder stammt aus einem Bus. Er fährt immer noch pünktlich los."},
	"saebel": {"n": "Kettensäbel", "art": "waffe", "s": [6, 11], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 1, "wert": 95, "ton": "treffer", "gew": 1.5, "txt": "Eine Fahrradkette mit Ambitionen."},
	"gabel": {"n": "Stromgabel", "art": "waffe", "s": [9, 16], "ap": 3, "rw": 2, "f": "nahkampf", "spr": 2, "wert": 130, "ton": "blitz", "gew": 3.5, "txt": "Drei Zinken, ein Stromkreis. Der Kreis schließt sich in dir oder im anderen."},
	"hammer": {"n": "Rammhammer", "art": "waffe", "s": [20, 31], "ap": 4, "rw": 1, "f": "nahkampf", "spr": 5, "wert": 180, "ton": "blech", "gew": 7.0, "txt": "Setzt Pfähle in den Grund der Spree. Mit Pfählen ist er zufriedener."},
	"streuer": {"n": "Streunadler", "art": "waffe", "s": [7, 13], "ap": 3, "rw": 8, "f": "schiessen", "spr": 7, "mun": "naegel", "wert": 170, "ton": "nagler", "gew": 4.5, "txt": "Trifft das Ziel, die Wand dahinter und oft auch die Stimmung."},
	"gummiharpune": {"n": "Gummiharpune", "art": "waffe", "s": [11, 18], "ap": 5, "rw": 9, "f": "schiessen", "spr": 3, "mun": "bolzen", "wert": 70, "ton": "harpune", "gew": 4.0, "txt": "Fahrradschlauch, Besenstiel, Hoffnung."},
	"zuender": {"n": "Schweißpistole", "art": "waffe", "s": [7, 12], "ap": 4, "rw": 5, "f": "schiessen", "spr": 4, "mun": "leucht", "brand": 2, "wert": 60, "ton": "leucht", "gew": 1.8, "txt": "Verbindet Metall mit Metall. Bei allem anderen trennt sie eher."},
	# Wurfsachen: f = Umkreis, s = Schaden
	"rauchdose": {"n": "Rauchdose", "art": "wurf", "wert": 14, "f": 2.3, "gew": .4, "txt": "Grau, dicht, riecht nach Schulchemie. Wer darin steht, wird kaum getroffen."},
	"brandflasche": {"n": "Brandflasche", "art": "wurf", "wert": 18, "f": 1.6, "s": [6, 11], "typ": "hitze", "gew": .6, "txt": "Der Docht war einmal ein guter Socken."},
	"schockkugel": {"n": "Schockkugel", "art": "wurf", "wert": 24, "f": 1.6, "s": [7, 12], "typ": "strom", "gew": .4, "txt": "Rollt, piept, entschuldigt sich nicht. Im Wasser reicht sie weiter."},
	"nagelbombe": {"n": "Nadelbüchse", "art": "wurf", "wert": 30, "f": 2.3, "s": [13, 22], "typ": "stich", "gew": .8, "txt": "Eine Konserve, nur andersherum: Der Inhalt will raus."},
	"fangnetz": {"n": "Fangnetz", "art": "wurf", "wert": 16, "f": .6, "gew": .7, "txt": "Für Fische gemacht, für Verfolger bewährt. Tut niemandem weh."},
}
const REICH := 7
const WURF_AP := 3
static func reich() -> int: return REICH + (2 if Talente.hat("werfer") else 0)
static func wurf_ap() -> int: return WURF_AP - (1 if Talente.hat("finger") else 0)
const WURFTEXT := {"rauchdose": "Rauch für drei Runden: Schüsse hinein und heraus treffen kaum", "brandflasche": "Setzt den Boden drei Runden in Brand", "schockkugel": "Raubt 3 Aktionspunkte, läuft durch Wasser weiter", "nagelbombe": "Viel Schaden im Umkreis, schwach gegen Keramik", "fangnetz": "Hält eine Person zwei Runden fest"}
## Selbst bauen an der Werkbank: ergibt zwei Stueck
const REZEPTE := {"rauchdose": {"gewebe": 2, "zelle": 1}, "brandflasche": {"gewebe": 2, "draht": 1}, "schockkugel": {"zelle": 2, "draht": 1}, "nagelbombe": {"keramik": 1, "zelle": 1, "draht": 2}, "fangnetz": {"draht": 3}}

const FAM := {"faust": "faust", "schlagring": "faust", "schockfaust": "faust", "kolbenfaust": "faust", "messer": "klinge", "saebel": "klinge", "klinge2": "klinge", "haken": "stange", "gabel": "stange", "haken2": "stange", "axt": "axt", "hammer": "axt", "beil2": "axt",
	"nagler": "nadler", "streuer": "nadler", "nagler2": "nadler", "gummiharpune": "harpune", "harpune": "harpune", "harpune2": "harpune", "zuender": "pistole", "pistole": "pistole", "pistole2": "pistole"}
## zug = besonderer Angriff: Name, Aufschlag AP, Aufschlag Treffer, was er tut. immer = was die Waffe von selbst tut
const ART := {
	"faust": {"n": "Fäuste", "zug": ["Umwerfen", 1, -5, "Wirft das Ziel um: −4 AP, und bis es steht, trifft jeder besser. Leute verlieren dabei oft ihre Waffe. Danach steht es eine Runde lang fest"], "immer": "Leise und schnell. Kritische Treffer entwaffnen"},
	"klinge": {"n": "Klinge", "zug": ["Schlitzen", 1, -5, "Das Ziel blutet drei Runden. Rüstung hilft nicht dagegen, Maschinen bluten nicht"], "immer": "Von hinten doppelter Schaden, aus dem Schleichen dreifacher"},
	"stange": {"n": "Stange", "zug": ["Lähmen", 1, -10, "Das Ziel verliert 3 AP"], "immer": "Reicht zwei Felder weit, jeder Treffer raubt 1 AP, höchstens 2 je Runde"},
	"axt": {"n": "Axt", "zug": ["Spalten", 1, -10, "Schlägt 3 Punkte Rüstung weg, für den ganzen Kampf"], "immer": "Jeder Treffer kostet das Ziel 1 Punkt Rüstung"},
	"nadler": {"n": "Nadler", "zug": ["Salve", 2, -12, "Drei Schüsse auf das Ziel und wer daneben steht, je drei Viertel Schaden. Braucht 3 Nadeln"], "immer": "Schnell und billig, schwach gegen Keramik"},
	"harpune": {"n": "Harpune", "zug": ["Einholen", 1, -5, "Zieht das Ziel zu dir heran. Es verliert 2 AP"], "immer": "Größte Reichweite, halbiert jede Rüstung"},
	"pistole": {"n": "Pistole", "zug": ["Flammen", 2, 0, "Setzt das Ziel und den Boden ringsum in Brand. Braucht 2 Patronen"], "immer": "Setzt in Brand"},
}
const UMBAU := {
	"faust": {"a": ["Bleikern", "+2 Schaden"], "b": ["Kontakte", "Schaden wird zu Strom, jeder Treffer raubt 1 AP"]},
	"klinge": {"a": ["Zahnung", "Wunden bluten eine Runde länger und stärker"], "b": ["Schalldämmung", "+8 Schleichen, solange du sie in der Hand hast"]},
	"stange": {"a": ["Verlängerung", "Reicht ein Feld weiter"], "b": ["Kondensator", "Lähmen raubt 2 AP mehr"]},
	"axt": {"a": ["Gegengewicht", "+8 % Treffer, Spalten kostet keine AP zusätzlich"], "b": ["Keilkopf", "Schlägt doppelt so viel Rüstung weg"]},
	"nadler": {"a": ["Gezogener Lauf", "+10 % Treffer"], "b": ["Trommelmagazin", "Die Salve hat einen Schuss mehr"]},
	"harpune": {"a": ["Zielrohr", "Gezielte Schüsse kosten 1 AP weniger"], "b": ["Zweite Spule", "+20 % Schaden, −2 Reichweite"]},
	"pistole": {"a": ["Lange Düse", "+3 Reichweite"], "b": ["Nachbrenner", "Brennt zwei Runden länger"]},
}
const UMBAUPREIS := {"schaltung": 2, "draht": 3, "keramik": 2}

static func fam(d := "") -> String: return FAM.get(Spiel.waffe if d == "" else d, "faust")
static func umbau(u: String, d := "") -> bool: return Spiel.ausbau.get("u_" + (Spiel.waffe if d == "" else d), "") == u
static func zug() -> Array: return ART[fam()].zug

## Die Waffe in der Hand mit allem, was Umbauten daran aendern
static func akt(d := "") -> Dictionary:
	if d == "": d = Spiel.waffe
	var w: Dictionary = Daten.GEGENSTAENDE[d].duplicate(); var u: String = Spiel.ausbau.get("u_" + d, "")
	if u == "": return w
	w.s = w.s.duplicate()
	match fam(d) + u:
		"fausta": w.s = [w.s[0] + 2, w.s[1] + 2]
		"faustb": w.typ = "strom"
		"stangea": w.rw += 1
		"harpuneb": w.rw -= 2; w.s = [int(w.s[0] * 1.2), int(w.s[1] * 1.2)]
		"pistolea": w.rw += 3
		"pistoleb": w.brand = int(w.get("brand", 0)) + 2
	return w

## Schaden mit Ausbau, wie ihn die Leiste zeigt
static func schaden(d := "") -> Array:
	if d == "": d = Spiel.waffe
	var w := akt(d); var s := Ausbau.stufe("w_" + d); var mal := 1.0 + .12 * s; return [int(w.s[0] * mal) + s, int(w.s[1] * mal) + s]

static func umbaubar(d: String, u: String) -> bool: return d != "faust" and not umbau(u, d) and UMBAUPREIS.keys().all(func(m): return Spiel.hat(m, UMBAUPREIS[m]))
static func baue_um(d: String, u: String) -> void:
	if not umbaubar(d, u): return
	for m in UMBAUPREIS: Spiel.nimm(m, UMBAUPREIS[m])
	Spiel.ausbau["u_" + d] = u; Ton.fx("schloss_auf"); Ton.spaeter(.35, "stufe"); Spiel.geaendert.emit()

static func baubar(d: String) -> bool: return REZEPTE[d].keys().all(func(m): return Spiel.hat(m, REZEPTE[d][m]))
static func bastle(d: String) -> void:
	if not baubar(d): return
	for m in REZEPTE[d]: Spiel.nimm(m, REZEPTE[d][m])
	Spiel.gib(d, 2); Ton.fx("schloss_auf")

const WARE := {"zange": ["saebel", "hammer", "streuer", "zuender", "brandflasche:3", "nagelbombe:2"], "mettke": ["gummiharpune", "fangnetz:4"], "kalle": ["fangnetz:2"], "rosa": ["schlagring", "rauchdose:3"], "edda": ["schockkugel:3", "rauchdose:2"], 
	"haruto": ["schockfaust", "gabel", "schockkugel:4"], "maeve": ["kolbenfaust", "hammer", "nagelbombe:4"], "imogen": ["gabel", "fangnetz:4"], "fenn": ["gummiharpune", "rauchdose:4"], "bastien": ["saebel", "rauchdose:4"], "teemann": ["brandflasche:3"], "samira": ["zuender", "brandflasche:3"], "krempel": ["streuer", "schlagring", "nagelbombe:3"], "noura": ["schockfaust", "nagelbombe:3"], "gold": ["kolbenfaust"], "anaya": ["hammer", "brandflasche:4"], "wei": ["schockfaust", "gabel", "schockkugel:4"], "luana": ["streuer", "rauchdose:4"], "oyelaran": ["fangnetz:3", "gummiharpune"], "yunus_fern": ["nagelbombe:4", "schockkugel:3"]}
static func fuelle(laden: Dictionary) -> void:
	for w: String in WARE:
		if not laden.has(w): continue
		laden[w] = laden[w].duplicate(true)
		for e: String in WARE[w]:
			var t := e.split(":"); if not laden[w].any(func(x): return x[0] == t[0]): laden[w].append([t[0], int(t[1]) if t.size() > 1 else 1])
