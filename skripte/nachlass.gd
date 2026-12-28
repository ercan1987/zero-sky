class_name Nachlass extends RefCounted
## Was jemand bei sich traegt, der stirbt: Schluesseldinge, die man sonst im Gespraech bekommen haette.
## Dadurch bleibt vieles moeglich, nur ist es dann kein Geschenk mehr.

const GEGENSTAENDE := {
	"dienstplan": {"n": "Dienstplan, Linie 100", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Heinz Krause, Spätdienst. Am Rand mit Bleistift: »Sonderfahrt Teufelsberg, nachts. Am Tor ansagen: Nächster Halt Morgenrot.«"},
	"bootsschluessel": {"n": "Schlüssel vom Südsteg", "art": "quest", "wert": 0, "ico": "chip", "txt": "Hing an Hatices Gürtel, zwischen zehn anderen. Zu diesem gibt es noch ein Schloss."}}
## Von Hand: was nicht in den Gespraechen steht
const DAZU := {"krause": [["dienstplan", 1]], "hatice": [["bootsschluessel", 1]]}
## Nicht an der Leiche: ergibt dort keinen Sinn oder nuetzt niemandem
const NICHT := ["suppe", "handschuh", "zusage", "telefon"]
## Was man weiss, sobald man es in der Hand hat
const WISSEN := {"dienstplan": ["set:losung"], "bootsschluessel": ["set:boot_frei"], "erde": ["quest:erde:9"]}
## Was allein durch einen Tod gilt
const FOLGE := {"intendantin": ["set:haus_frei", "quest:haus:3"], "horcher": ["set:wissen_himmel", "quest:zaehler:3"]}

static var _merk := {}
static func von(id: String) -> Array:
	if _merk.has(id): return _merk[id]
	var r := {}
	if Dialoge.D.has(id) and not Daten.FIGUREN.get(id, {}).get("kind", false):
		for k in Dialoge.D[id]:
			var l: Array = Dialoge.D[id][k].get("do", []).duplicate()
			for a in Dialoge.D[id][k].a: l.append_array(a.get("do", []))
			for w: String in l:
				var t := w.split(":"); if t[0] == "einmal": t = t.slice(2)
				if t[0] == "gib" and not t[1] in NICHT and Daten.GEGENSTAENDE[t[1]].get("art", "") == "quest": r[t[1]] = int(t[2])
	var l2: Array = []
	for d in r: l2.append([d, r[d]])
	_merk[id] = l2 + DAZU.get(id, []); return _merk[id]

## Nur was du noch nie in der Hand hattest
static func jetzt(id: String) -> Array: return von(id).filter(func(b): return not Spiel.f("hatte_" + b[0]) and not Spiel.hat(b[0]))

# --- Abspann: Tote kommen darin nicht vor, als lebten sie noch --------------------------------
const KEINE_NAMEN := ["Frau", "Herr", "Oper", "Opa", "Bruder", "Schwester", "Baba", "Tante", "Miss", "Madame", "Doktor", "Monsieur", "Nummer", "zehn", "Mutter", "Vater", "Der", "Die"]
static func nennt_tote(satz: String) -> bool:
	satz = satz.replace("Lore Krause", "")
	for f: String in Spiel.flaggen:
		if not f.ends_with("_tot") or not Spiel.f(f): continue
		var id := f.trim_suffix("_tot"); if not Daten.FIGUREN.has(id): continue
		if id == "zehn" and satz.contains("Nummer zehn"): return true
		for w in str(Daten.FIGUREN[id].n).split(" "):
			if w.length() < 3 or w in KEINE_NAMEN or w[0] != w[0].to_upper(): continue
			var re := RegEx.create_from_string("(^|[^\\p{L}])" + w + "s?($|[^\\p{L}])"); if re.search(satz): return true
	return false
