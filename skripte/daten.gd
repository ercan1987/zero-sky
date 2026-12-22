extends Node
## Alle Spielwerte: Attribute, Fertigkeiten, Gegenstaende, Figuren, Orte.

const ATTRIBUTE := {
	"kraft": ["Kraft", "Lebenspunkte und Schaden im Nahkampf"],
	"flink": ["Flinkheit", "Aktionspunkte, Reihenfolge, Ausweichen, Schleichen"],
	"auge": ["Auge", "Trefferchance und kritische Treffer"],
	"kopf": ["Verstand", "Mechanik, Heilkunde und mehr Punkte pro Stufe"],
	"stimme": ["Stimme", "Reden, Handeln und besondere Antworten"],
}

const FERTIGKEITEN := {
	"schiessen": ["Schießen", "Nagler, Harpunen, Signalpistolen"],
	"nahkampf": ["Nahkampf", "Messer, Bootshaken, Äxte und Fäuste"],
	"reden": ["Reden", "Überzeugen, lügen, beruhigen"],
	"mechanik": ["Mechanik", "Schlösser, Pulte, Pumpen"],
	"heilen": ["Heilen", "Verbände wirken stärker"],
	"schleichen": ["Schleichen", "Gegner bemerken dich später"],
	"handeln": ["Handeln", "Bessere Preise"],
	"seefahrt": ["Seemannschaft", "Mildert Gegenwind, ab 60 kürzere Reisen"],
}

const TALENTE := {
	"windleser": ["Windleser", "Gegenwind schadet deinen Schüssen nicht, Rückenwind zählt doppelt."],
	"salzhaut": ["Salzhaut", "Du nimmst aus jedem Treffer 2 Schaden weniger."],
	"seebeine": ["Seebeine", "Schlick kostet dich keine zusätzlichen Aktionspunkte."],
	"taktgefuehl": ["Taktgefühl", "+15 auf Reden und Handeln."],
	"zaeh": ["Zähes Tau", "+14 Lebenspunkte."],
	"wache": ["Hundswache", "Du handelst im Kampf immer zuerst und hast +1 Aktionspunkt."],
	"kielholer": ["Kielholer", "Nahkampftreffer rauben dem Gegner 1 Aktionspunkt."],
	"feinmech": ["Feinmechanik", "+15 auf Mechanik."],
}

const GEGENSTAENDE := {
	"tropfen": {"n": "Tropfen", "art": "geld", "wert": 1, "txt": "Süßwassermarken. Das Geld des Beckens."},
	"faust": {"n": "Fäuste", "art": "waffe", "s": [2, 5], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 1, "wert": 0, "ton": "treffer"},
	"messer": {"n": "Ausbeinmesser", "art": "waffe", "s": [4, 8], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 1, "wert": 20, "ton": "treffer", "txt": "Schnell und leise. Riecht nach Hering, den es nicht mehr gibt."},
	"haken": {"n": "Bootshaken", "art": "waffe", "s": [6, 12], "ap": 3, "rw": 2, "f": "nahkampf", "spr": 2, "wert": 45, "ton": "treffer", "txt": "Zwei Meter Esche mit Eisenspitze. Trifft auch über ein Feld hinweg."},
	"axt": {"n": "Flensaxt", "art": "waffe", "s": [10, 19], "ap": 4, "rw": 1, "f": "nahkampf", "spr": 5, "wert": 110, "ton": "blech", "txt": "Für Wale gemacht. Wale waren größer als deine Probleme."},
	"nagler": {"n": "Druckluftnagler", "art": "waffe", "s": [5, 10], "ap": 3, "rw": 9, "f": "schiessen", "spr": 7, "mun": "naegel", "wert": 95, "ton": "nagler", "txt": "Werftwerkzeug. Die Sicherung hat jemand mit Tau festgebunden."},
	"harpune": {"n": "Harpunengewehr", "art": "waffe", "s": [15, 26], "ap": 5, "rw": 13, "f": "schiessen", "spr": 3, "mun": "bolzen", "wert": 190, "ton": "harpune", "txt": "Langsam, schwer, endgültig."},
	"pistole": {"n": "Signalpistole", "art": "waffe", "s": [7, 12], "ap": 4, "rw": 8, "f": "schiessen", "spr": 4, "mun": "leucht", "brand": 3, "wert": 130, "ton": "leucht", "txt": "Setzt Ziele drei Runden lang in Brand. Hilfe ruft sie schon lange keine mehr."},
	"naegel": {"n": "Schiffsnägel", "art": "munition", "wert": 1, "txt": "Munition für den Nagler."},
	"bolzen": {"n": "Harpunenbolzen", "art": "munition", "wert": 5, "txt": "Munition für das Harpunengewehr."},
	"leucht": {"n": "Leuchtpatronen", "art": "munition", "wert": 7, "txt": "Munition für die Signalpistole."},
	"tang": {"n": "Tangverband", "art": "heilung", "heil": 16, "wert": 14, "txt": "Heilt 16 Punkte und mehr, je besser du heilen kannst."},
	"tran": {"n": "Lebertran", "art": "heilung", "heil": 34, "wert": 32, "txt": "Heilt 34 Punkte. Schmeckt so, wie er heißt."},
	"fisch": {"n": "Stockfisch", "art": "heilung", "heil": 8, "wert": 6, "txt": "Heilt 8 Punkte. Älter als du."},
	"wasser": {"n": "Süßwasserflasche", "art": "heilung", "heil": 12, "wert": 18, "txt": "Heilt 12 Punkte. Mancherorts mehr wert als ein Wort."},
	"oelzeug": {"n": "Ölzeug", "art": "ruestung", "rs": 1, "wert": 30, "txt": "Schutz 1. Gelb, damit man dich findet."},
	"kette": {"n": "Ankerkettenweste", "art": "ruestung", "rs": 3, "wert": 120, "txt": "Schutz 3. Klirrt bei jedem Schritt."},
	"taucher": {"n": "Taucherpanzer", "art": "ruestung", "rs": 5, "wert": 260, "minus": 1, "txt": "Schutz 5, kostet 1 Aktionspunkt pro Runde."},
	"teer": {"n": "Fass Teer", "art": "quest", "wert": 25, "txt": "Schwarz, zäh und dicht. Onno braucht drei davon."},
	"spule": {"n": "Pumpenspule", "art": "quest", "wert": 90, "txt": "Kupfer, sauber gewickelt. Das Herz einer Sperrwerkspumpe."},
	"logbuch": {"n": "Logbuch von Turm 9", "art": "quest", "wert": 0, "txt": "Vierzig Jahre Pegelstände. Die letzten Seiten steigen."},
	"schluessel": {"n": "Turmschlüssel", "art": "quest", "wert": 0, "txt": "Öffnet Pult und Schott von Turm 9."},
	"schrott": {"n": "Brauchbarer Schrott", "art": "kram", "wert": 12, "txt": "Onno nimmt so etwas immer."},
}

## bild: Atlasname, w: Waffen-Set, gruppe: feindliche Gruppe
const FIGUREN := {
	"wiebke": {"n": "Wiebke Harms", "u": "Hafenmeisterin", "bild": "wiebke_0", "por": "wiebke"},
	"onno": {"n": "Onno Teerhand", "u": "Schiffbauer und Händler", "bild": "onno_0", "por": "onno"},
	"suder": {"n": "Dr. Amara Süder", "u": "Ärztin", "bild": "suder_0", "por": "suder"},
	"grete": {"n": "Grete Lührs", "u": "Harpunierin", "bild": "grete_3", "por": "grete", "hp": 46, "ap": 8, "waffe": "harpune", "fert": 66, "aus": 6, "rs": 2, "flink": 6},
	"pelle": {"n": "Pelle", "u": "Junge aus dem Containerviertel", "bild": "pelle_0", "por": "pelle"},
	"hauke": {"n": "Hauke", "u": "Torwache", "bild": "hauke_2", "por": "hauke"},
	"mirko": {"n": "Mirko", "u": "Brennmeister am Wasserkessel", "bild": "mirko_0", "por": "mirko"},
	"brod": {"n": "Kapitän Brod", "u": "Kapitän ohne Meer", "bild": "brod_6", "por": "brod"},
	"frau": {"n": "Bewohnerin", "u": "Kielholm", "bild": "frau_0", "por": "frau"},
	"mann": {"n": "Bewohner", "u": "Kielholm", "bild": "mann_0", "por": "mann"},
	"ida": {"n": "Ida Lührs", "u": "Funkerin", "bild": "ida_0", "por": "ida"},
	"krabbe": {"n": "Stelzkrabbe", "u": "Ausgehungert", "bild": "krabbe_0", "hp": 27, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 58, "aus": 8, "rs": 1, "flink": 5, "xp": 45, "ton": "krabbe", "beute": [["fisch", 1, .5]]},
	"pirat": {"n": "Strandräuber", "u": "Rahels Leute", "bild": "pirat_5", "por": "pirat", "hp": 36, "ap": 7, "waffe": "axt", "s": [7, 13], "wap": 4, "rw": 1, "fert": 60, "aus": 6, "rs": 2, "flink": 4, "xp": 60, "ton": "blech", "beute": [["tang", 1, .5], ["fisch", 1, .5], ["schrott", 1, .4]]},
	"messerfrau": {"n": "Strandräuber", "u": "Rahels Leute", "bild": "pirat_1", "por": "pirat", "hp": 30, "ap": 8, "waffe": "messer", "s": [5, 9], "wap": 3, "rw": 1, "fert": 64, "aus": 10, "rs": 1, "flink": 6, "xp": 50, "ton": "treffer", "beute": [["messer", 1, .4], ["naegel", 8, .5]]},
	"schuetze": {"n": "Riffschützin", "u": "Rahels Leute", "bild": "schuetze_7", "por": "schuetze", "hp": 27, "ap": 7, "waffe": "nagler", "s": [5, 9], "wap": 3, "rw": 9, "fert": 62, "aus": 8, "rs": 0, "flink": 5, "xp": 60, "ton": "nagler", "beute": [["naegel", 14, 1], ["nagler", 1, .5]]},
	"rahel": {"n": "Rahel Rippenbrecherin", "u": "Anführerin der Strandräuber", "bild": "rahel_5", "por": "rahel", "hp": 74, "ap": 9, "waffe": "axt", "s": [9, 17], "wap": 4, "rw": 1, "fert": 76, "aus": 12, "rs": 3, "flink": 7, "xp": 180, "ton": "blech", "beute": [["axt", 1, 1], ["kette", 1, 1], ["tran", 1, 1]]},
	"wachboje": {"n": "Wachboje", "u": "Automatischer Turmschutz", "bild": "wachboje_0", "hp": 48, "ap": 7, "s": [6, 11], "wap": 3, "rw": 9, "fert": 60, "aus": 0, "rs": 4, "flink": 3, "xp": 90, "ton": "boje", "blech": true, "beute": [["schrott", 2, 1], ["leucht", 4, .5]]},
	"waerter": {"n": "Der Wärter", "u": "Besatzung Turm 9", "bild": "waerter_2", "por": "waerter", "hp": 95, "ap": 8, "waffe": "haken", "s": [9, 16], "wap": 4, "rw": 2, "fert": 72, "aus": 4, "rs": 5, "flink": 4, "xp": 220, "ton": "blech", "beute": [["taucher", 1, 1], ["logbuch", 1, 1], ["schluessel", 1, 1]]},
}

const ORTE := {
	"kielholm": {"n": "Kielholm", "u": "Siedlung am Frachter Henrike", "pos": Vector2(470, 590), "musik": "stadt",
		"sonne": Color(1.05, 1.0, .92), "schatten": Color(.72, .79, .86)},
	"walfriedhof": {"n": "Walfriedhof", "u": "Knochenfeld in der Senke", "pos": Vector2(820, 690), "musik": "wildnis",
		"sonne": Color(1.03, 1.02, .98), "schatten": Color(.78, .84, .87)},
	"riff": {"n": "Rippenriff", "u": "Lager der Strandräuber", "pos": Vector2(900, 360), "musik": "wildnis",
		"sonne": Color(1.05, .90, .80), "schatten": Color(.68, .68, .82)},
	"turm": {"n": "Turm 9", "u": "Sperrwerk am Rand des Beckens", "pos": Vector2(1260, 250), "musik": "wildnis",
		"sonne": Color(.98, .82, .82), "schatten": Color(.66, .68, .84)},
}
## Reisetage zwischen Orten
const WEGE := {"kielholm-walfriedhof": 1, "kielholm-riff": 1, "riff-walfriedhof": 1, "kielholm-turm": 2, "turm-walfriedhof": 2, "riff-turm": 1}

const LADEN := {
	"onno": [["haken", 1], ["nagler", 1], ["harpune", 1], ["naegel", 60], ["bolzen", 16], ["leucht", 10], ["pistole", 1], ["oelzeug", 1], ["kette", 1], ["spule", 1]],
	"suder": [["tang", 8], ["tran", 4], ["wasser", 4], ["fisch", 5]],
}

const KISTEN := {
	"kielholm/kiste_a": {"n": "Werkzeugkiste", "drin": [["naegel", 12], ["schrott", 1]]},
	"kielholm/kiste_b": {"n": "Verschlossene Seekiste", "schloss": 35, "drin": [["leucht", 4], ["tang", 2]], "geld": 25},
	"kielholm/kiste_c": {"n": "Kiste am Rumpf", "drin": [["fisch", 2], ["schrott", 1]]},
	"walfriedhof/teer": {"n": "Teerfässer im Wrack", "drin": [["teer", 2]]},
	"walfriedhof/kiste_a": {"n": "Angespülte Kiste", "drin": [["bolzen", 6], ["tran", 1]], "geld": 20},
	"walfriedhof/kiste_b": {"n": "Seekiste mit Schloss", "schloss": 45, "drin": [["pistole", 1], ["leucht", 6]], "geld": 30},
	"riff/kiste_a": {"n": "Beutekisten", "drin": [["naegel", 20], ["wasser", 2]], "geld": 45, "diebstahl": true},
	"riff/kiste_b": {"n": "Vorratskiste", "drin": [["tang", 3], ["fisch", 2]], "diebstahl": true},
	"riff/kiste_c": {"n": "Geteerte Kiste", "schloss": 50, "drin": [["spule", 1], ["bolzen", 6]], "diebstahl": true},
	"riff/teer": {"n": "Teerfass der Räuber", "drin": [["teer", 1]], "diebstahl": true},
	"turm/kiste_a": {"n": "Wartungskiste", "drin": [["tran", 2], ["bolzen", 5], ["naegel", 15]]},
	"turm/kiste_b": {"n": "Spind im Container", "schloss": 40, "drin": [["taucher", 1], ["wasser", 2]]},
}

const QUESTS := {
	"blinken": ["Das Blinken", {
		1: "Turm 9 blinkt wieder, zum ersten Mal seit vierzig Jahren. Hafenmeisterin Wiebke will wissen, warum. Funkerin Ida könnte den Code lesen, aber sie sitzt im Rippenriff fest.",
		2: "Ida hat den Code gelesen: TORE ÖFFNEN. Das Sperrwerk hält das Meer zurück, und jemand will es aufmachen. Der Turm ist das Ziel.",
		3: "Der Wärter von Turm 9 hat es bestätigt: Das Meer ist nicht verschwunden. Es steht hinter den Toren. Nun liegt die Entscheidung bei dir.",
		9: "Entschieden."}],
	"funkerin": ["Die Funkerin", {
		1: "Rahels Strandräuber halten Ida im Rippenriff gefangen. Freikaufen, überreden, befreien: Hauptsache, sie kommt heim.",
		9: "Ida ist frei."}],
	"rumpf": ["Ein dichter Rumpf", {
		1: "Onno könnte den Frachter Henrike abdichten, falls das Wasser je zurückkommt. Er braucht drei Fässer Teer. Im Walfriedhof und im Rippenriff soll welcher liegen.",
		9: "Die Henrike ist dicht. Sie könnte wieder schwimmen."}],
	"wasserdieb": ["Wer trinkt nachts?", {
		1: "Am Wasserkessel fehlen jede Nacht zehn Liter. Mirko will den Dieb. Hinter dem Kessel könnte es Spuren geben.",
		2: "Kleine Fußspuren führen vom Kessel weg, daneben eine Schleifspur. Pelle spielt dort oft.",
		3: "Pelle versorgt heimlich einen jungen Seehund. Ein Seehund, wo es seit vierzig Jahren kein Meer gibt. Was sagst du Mirko?",
		9: "Erledigt."}],
	"warnung": ["Alle Mann an Bord", {
		1: "Wenn die Tore aufgehen, läuft das Becken voll, und Kielholm liegt auf dem Grund. Überzeuge Wiebke, die Leute auf die Henrike zu bringen.",
		9: "Kielholm zieht auf die Henrike."}],
}
