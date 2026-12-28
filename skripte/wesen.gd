class_name Wesen extends RefCounted
## Was jemand ist: Danach richten sich Blut, Schmerzlaute und Schritte.
const TIERE := {"grossmutter": "krabbe", "nebelhund": "hund", "jaguar": "katze", "affe": "affe", "krabbe": "krabbe", "kaikrabbe": "krabbe", "hofkrabbe": "krabbe", "skorpion": "kaefer", "assel": "kaefer", "grille": "kaefer", "molch": "molch", "kaiman": "kaiman", "goldfalke": "falke"}
const MASCHINEN := ["abholer", "abholer_zwei", "anzug", "drohne_ida", "drohne_chor", "lampe", "pfeife", "drohne", "tempeldrohne", "ringer3", "karim", "pagenbot", "mona", "zehn", "riese", "puppe", "puppe_chef"]
## Farbe des Blutes: Kern und duenner Rand
const BLUT := {
	"mensch": [Color(.17, .004, .004), Color(.44, .018, .012)],
	"krabbe": [Color(.03, .07, .10), Color(.10, .24, .30)],
	"kaefer": [Color(.12, .12, .015), Color(.42, .40, .08)],
	"maschine": [Color(.012, .011, .010), Color(.055, .046, .034)],
}
const FRAUEN := ["hatice", "ida", "lore", "intendantin", "cass", "sanne", "nuri", "ragna", "wen", "linh", "kira", "frau", "juno", "edda", "schuetze", "vesna", "maeve", "dot", "opal", "ruth", "halima", "florence", "priya", "dachlaeufer", "mieterin", "imogen", "marsh", "winnie", "mabel", "amara", "constance", "enid", "schlicker", "schirmdame", "odile", "pariserin", "solange", "hofgast", "zizi", "yvette", "celeste", "arnaud", "hortense", "berthe", "agnes", "colette", "ada", "taenzer", "defne", "oksana", "perihan", "nesrin", "zeynep", "mihrimah", "asli", "safiye", "ece", "haendlerin", "drehende", "samira", "layla", "hagedorn", "nura", "mariam", "salma", "kairenerin", "noura", "solberg", "eisleute", "latifa", "moza", "amal", "ibtisam", "kunde", "anaya", "meera", "bootsfrau", "bootsfrau_gast", "vasanti", "gauri", "fatima", "lata", "devika", "razia", "leela", "shen", "lin", "ruan", "meijing", "fuyu", "nainai", "liu", "qiu", "tante", "emi", "hisa", "michiko", "rika", "nozomi", "nachtlaeufer", "fumiko", "yuki", "sumi", "kaede", "tanuma", "chiyo", "bastler", "luana", "onca", "taenzerin", "ivone", "waldleute", "rosangela", "iracema", "nazare", "dalva", "helena", "piratin", "oyelaran", "rosa", "addo", "nour", "wanda", "muhme", "goere", "spaeher2"]

static func art(id: String) -> String:
	if TIERE.has(id): return TIERE[id]
	return "maschine" if id in MASCHINEN else "mensch"

static func blut(id: String) -> Array:
	var a := art(id)
	if a == "falke": return BLUT.maschine
	return BLUT.get(a, BLUT.mensch)

static func frau(id: String) -> bool:
	return id in FRAUEN or (id == "strippe" and Spiel.aussehen.get("g", "m") == "w")
