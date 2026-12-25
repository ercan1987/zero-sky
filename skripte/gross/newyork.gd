extends RefCounted
## Die grosse Stadt New York: neue Leute, Haeuser, Auftraege und Entdeckungen zwischen Bruecke und Reihe 34. Liegt ueber skripte/staedte/newyork.gd und skripte/umland/newyork.gd.

## Was beim ersten Betreten unter dem Hausnamen steht
const HAEUSER := {
	"Blaue Stunde": "Spielt bis morgens. Morgens gibt es hier nicht", "Taucherhalle": "Wer hier arbeitet, hält die Stadt von unten fest", "Eiskeller unter der Brücke": "Das Kälteste, was man noch kaufen kann",
	"Morgenausgabe": "Erscheint, sobald wieder Morgen ist", "Börse": "Gehandelt wird, was oben ist", "Turm der Obergeschoss AG": "Der Fahrstuhl fährt nur für Aktionäre", "Station Rathaus": "Linie 6, Abfahrt: sobald frei",
	"Alte Bank": "Hier war der sicherste Ort der Stadt, für vier Tage", "Deli Rund um die Uhr": "Die Uhr ist stehen geblieben, der Laden nicht", "Diner zur Ebbe": "Kaffee, bis man geht", "Wasserwerk": "Von hier aus klettert das Wasser aufs Dach",
	"Theater Majestät": "Heute keine Vorstellung. Seit achtundvierzig Jahren heute", "Reihe 34, Haus zwei": "Elf Grad Neigung, Murmeln verboten", "Bibliothek": "Bitte leise. Die Bücher haben viel durchgemacht",
	"Schlafhaus Trocken": "Elf Betten, ein Dach, zwei Regeln", "Pfandhaus Katz": "Alles hat seinen Preis und seine Geschichte", "Taxizentrale": "Die Uhr läuft weiter", "Pizza zum letzten Stück": "Es gibt immer noch eins"}

## Fuer den Stadtplan
const ZIELE := {"Blaue Stunde": "jazz1", "Taucherhalle": "maeve", "Eiskeller unter der Brücke": "eisblock", "Morgenausgabe": "opal", "Börse": "sterling", "Turm der Obergeschoss AG": "modell", "Station Rathaus": "gus", "Alte Bank": "tresor", "Deli Rund um die Uhr": "kaffee", "Diner zur Ebbe": "lou", "Wasserwerk": "halima",
	"Theater Majestät": "florence", "Reihe 34, Haus zwei": "reihe1", "Bibliothek": "ruth", "Schlafhaus Trocken": "wirt34", "Pfandhaus Katz": "benny", "Taxizentrale": "priya", "Pizza zum letzten Stück": "pizza1"}
const PLAETZE := {"Die Fackel, Station 1": "station", "Löwenplatz": "loewe", "Basketballplatz": "korb2", "Rathauspark": "park1", "Broadway": "weg3", "Reihe 34": "reihe", "Steg nach Coney Island": "zum_coney", "Hafen": "start", "Fernrohr": "fernrohr"}
const KURZ := {"Turm der Obergeschoss AG": "Obergeschoss AG", "Eiskeller unter der Brücke": "Eiskeller", "Deli Rund um die Uhr": "Deli", "Diner zur Ebbe": "Diner", "Reihe 34, Haus zwei": "Haus zwei", "Theater Majestät": "Theater", "Schlafhaus Trocken": "Schlafhaus", "Pfandhaus Katz": "Pfandhaus", "Pizza zum letzten Stück": "Pizza"}
const WEGWEISER := [
	[["quest:newyork:1"], "Börse"], [["quest:newyork:1"], "Taucherhalle"], [["quest:newyork:1", "maeve_getroffen", "!hat:kassenbuch:1"], "Turm der Obergeschoss AG"], [["quest:newyork:2"], "Die Fackel, Station 1"],
	[["quest:ny_bahn:1"], "Steg nach Coney Island"], [["quest:ny_bahn:2"], "Taucherhalle"], [["quest:ny_zweit:1"], "Taxizentrale"], [["quest:ny_zweit:2"], "Löwenplatz"], [["quest:ny_zweit:3"], "Theater Majestät"],
	[["quest:ny_extra:1"], "Pizza zum letzten Stück"], [["quest:ny_extra:2"], "Morgenausgabe"], [["quest:ny_linie6:1", "!kaimane_weg"], "Reihe 34"], [["quest:ny_linie6:1", "kaimane_weg"], "Station Rathaus"], [["quest:ny_linie6:2"], "Station Rathaus"],
	[["quest:ny_leih:1", "!ny_leih_a"], "Diner zur Ebbe"], [["quest:ny_leih:1", "!ny_leih_b"], "Pfandhaus Katz"], [["quest:ny_leih:1", "!ny_leih_c"], "Wasserwerk"], [["quest:ny_leih:1", "ny_leih_a", "ny_leih_b", "ny_leih_c"], "Bibliothek"],
	[["quest:ny_wasser:1"], "Wasserwerk"], [["quest:ny_blau:1"], "Pfandhaus Katz"], [["quest:ny_blau:2"], "Blaue Stunde"]]

const FIGUREN := {
	"sterling": {"n": "Sterling Vance", "u": "Obergeschoss AG, Vorstand", "wer": true, "bild": "sterling_0", "por": "sterling", "grp": "makler", "feind": ["makler_feind"], "mut": 60, "hp": 58, "ap": 8, "waffe": "pistole", "s": [9, 15], "wap": 4, "rw": 8, "fert": 68, "aus": 10, "rs": 2, "flink": 6, "xp": 160, "ton": "leucht", "beute": [["pistole2", 1, 1], ["leucht", 8, 1]]},
	"maeve": {"n": "Maeve Okoro", "u": "Sprecherin der Taucher", "wer": true, "bild": "maeve_0", "por": "maeve", "grp": "newyork", "mut": 80, "hp": 60, "ap": 8, "waffe": "haken", "s": [8, 14], "wap": 3, "rw": 2, "fert": 66, "aus": 8, "rs": 2, "flink": 5, "xp": 60, "ton": "blitz", "beute": [["haken", 1, 1], ["tran", 1, 1]]},
	"bieter": {"n": "Bieter", "u": "Sucht ein Stockwerk", "bild": "bieter_0", "por": "bieter", "grp": "newyork", "bummelt": true, "mut": 30, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 5, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 1, .5]]},
	"eintreiber": {"n": "Eintreiber", "u": "Obergeschoss AG", "bild": "eintreiber_0", "por": "eintreiber", "grp": "makler", "feind": ["makler_feind"], "mut": 70, "hp": 46, "ap": 7, "waffe": "axt", "s": [8, 14], "wap": 4, "rw": 1, "fert": 65, "aus": 6, "rs": 3, "flink": 4, "xp": 75, "ton": "blech", "beute": [["tang", 1, .6], ["schrott", 1, .5]]},
	"raeumer": {"n": "Räumer", "u": "Obergeschoss AG, Außendienst", "bild": "eintreiber_0", "por": "eintreiber", "grp": "raeumer", "feind": ["raeumer_feind"], "mut": 60, "hp": 44, "ap": 7, "waffe": "axt", "s": [8, 14], "wap": 4, "rw": 1, "fert": 64, "aus": 6, "rs": 2, "flink": 4, "xp": 75, "ton": "blech", "beute": [["tang", 1, .6], ["schrott", 1, .5]]},
	"lou": {"n": "Lou Marchetti", "u": "Diner zur Ebbe, schenkt nach", "wer": true, "bild": "lou_0", "por": "lou", "grp": "newyork", "mut": 60, "hp": 46, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 56, "aus": 2, "rs": 0, "flink": 3, "xp": 20, "beute": [["wurst", 2, 1]]},
	"opal": {"n": "Opal Reyes", "u": "Herausgeberin, Reporterin, Austrägerin", "wer": true, "bild": "opal_0", "por": "opal", "grp": "newyork", "mut": 66, "hp": 36, "ap": 8, "s": [4, 8], "wap": 3, "rw": 1, "fert": 54, "aus": 8, "rs": 0, "flink": 6, "xp": 20, "beute": [["muenze", 1, 1]]},
	"benny": {"n": "Benny Katz", "u": "Pfandleiher, nimmt alles, gibt manches zurück", "wer": true, "bild": "benny_0", "por": "benny", "grp": "newyork", "mut": 24, "hp": 34, "ap": 7, "s": [3, 6], "wap": 3, "rw": 1, "fert": 46, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 5, 1]]},
	"gus": {"n": "Gus Lindqvist", "u": "Stationsvorsteher, Linie 6", "wer": true, "bild": "gus_0", "por": "gus", "grp": "newyork", "mut": 48, "hp": 36, "ap": 6, "s": [4, 8], "wap": 3, "rw": 1, "fert": 48, "aus": 2, "rs": 1, "flink": 3, "xp": 15, "beute": [["wasser", 1, 1]]},
	"ruth": {"n": "Ruth Abernathy", "u": "Bibliothekarin, einundachtzig, flüstert", "wer": true, "bild": "ruth_0", "por": "ruth", "grp": "newyork", "mut": 88, "hp": 24, "ap": 5, "s": [2, 5], "wap": 3, "rw": 1, "fert": 44, "aus": 0, "rs": 0, "flink": 2, "xp": 10, "beute": [["tee", 1, 1]]},
	"halima": {"n": "Halima Brandt", "u": "Wasserwerk, zuständig für alles, was tropft", "wer": true, "bild": "halima_0", "por": "halima", "grp": "newyork", "mut": 72, "hp": 48, "ap": 7, "s": [6, 11], "wap": 3, "rw": 1, "fert": 58, "aus": 4, "rs": 1, "flink": 4, "xp": 25, "beute": [["wasser", 3, 1]]},
	"florence": {"n": "Florence Dupree", "u": "Zweitbesetzung seit 2049", "wer": true, "bild": "florence_0", "por": "florence", "grp": "newyork", "mut": 54, "hp": 32, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 1, 1]]},
	"earl": {"n": "Earl Whitlock", "u": "Trompeter ohne Trompete", "wer": true, "bild": "earl_0", "por": "earl", "grp": "newyork", "mut": 50, "hp": 34, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 1, 1]]},
	"priya": {"n": "Priya Nair", "u": "Fährt Taxi. Steht meistens", "wer": true, "bild": "priya_0", "por": "priya", "grp": "newyork", "mut": 62, "hp": 40, "ap": 8, "s": [5, 10], "wap": 3, "rw": 1, "fert": 56, "aus": 8, "rs": 1, "flink": 6, "xp": 20, "beute": [["schrott", 2, 1]]},
	"stavros": {"n": "Stavros", "u": "Die besten Würste zwischen Wasser und Wolke", "wer": true, "bild": "stavros_0", "por": "stavros", "grp": "newyork", "mut": 58, "hp": 44, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 54, "aus": 2, "rs": 0, "flink": 4, "xp": 20, "beute": [["wurst", 4, 1]]},
	"dez": {"n": "Dez", "u": "Zeitungsjunge ohne Zeitung", "wer": true, "kind": true, "bild": "dez_0", "por": "dez", "grp": "newyork", "bummelt": true, "mut": 40, "hp": 20, "ap": 8, "s": [1, 3], "wap": 3, "rw": 1, "fert": 40, "aus": 14, "rs": 0, "flink": 8, "xp": 0, "beute": []},
	"brueckler": {"n": "Brückenbauer", "u": "Hält etwas zusammen, das länger hält als er", "bild": "brueckler_0", "por": "brueckler", "grp": "newyork", "bummelt": true, "mut": 64, "hp": 46, "ap": 7, "s": [6, 11], "wap": 3, "rw": 1, "fert": 56, "aus": 4, "rs": 1, "flink": 4, "xp": 20, "beute": [["schrott", 1, .7]]},
	"dachlaeufer": {"n": "Dachläuferin", "u": "Bringt Wasser nach oben, über die Feuerleitern", "bild": "dachlaeufer_0", "por": "dachlaeufer", "grp": "newyork", "bummelt": true, "mut": 40, "hp": 32, "ap": 9, "s": [4, 8], "wap": 3, "rw": 1, "fert": 52, "aus": 14, "rs": 0, "flink": 8, "xp": 15, "beute": [["wasser", 1, .7]]},
	"mieterin": {"n": "Mieterin", "u": "Sucht das Zimmer, das sie bezahlt hat", "bild": "mieterin_0", "por": "mieterin", "grp": "newyork", "bummelt": true, "mut": 28, "hp": 32, "ap": 6, "s": [3, 6], "wap": 3, "rw": 1, "fert": 46, "aus": 2, "rs": 0, "flink": 3, "xp": 10, "beute": [["muenze", 1, .5]]},
	"nytaucher": {"n": "Fundamenttaucher", "u": "Zieht unten die Schrauben nach", "bild": "taucher_0", "por": "taucher", "grp": "newyork", "bummelt": true, "mut": 60, "hp": 44, "ap": 7, "waffe": "haken", "s": [6, 10], "wap": 3, "rw": 2, "fert": 54, "aus": 4, "rs": 1, "flink": 4, "xp": 20, "ton": "treffer", "beute": [["schrott", 1, .6]]},
	"kaiman": {"n": "Kanalkaiman", "u": "Kam als Haustier. Blieb als Nachbar", "bild": "kaiman_0", "por": "kaiman", "grp": "kaimane", "feind": ["kaimane_feind"], "mut": 999, "hp": 48, "ap": 7, "s": [9, 15], "wap": 4, "rw": 1, "fert": 62, "aus": 2, "rs": 3, "flink": 4, "xp": 85, "ton": "krabbe", "beute": [["fisch", 1, .6], ["muenze", 1, .4]]}}

const BESETZUNG := {
	"sterling": "sterling", "maeve": "maeve", "lou": "lou", "opal": "opal", "benny": "benny", "gus": "gus", "ruth": "ruth", "halima": "halima", "florence": "florence", "jazz2": "earl", "priya": "priya", "stavros": "stavros", "weg8": "dez",
	"wache1": "eintreiber", "wache2": "eintreiber", "bieter4": "eintreiber", "bieter1": "bieter", "bieter2": "bieter", "bieter3": "bieter", "ag1": "bieter", "ag2": "mieterin", "ag3": "bieter", "ag4": "mieterin",
	"jazz1": "brueckler", "jazz3": "dachlaeufer", "jazz4": "nytaucher", "tauch1": "nytaucher", "tauch2": "nytaucher", "tauch3": "brueckler", "eis1": "mieterin", "eis2": "nytaucher", "water1": "brueckler", "water2": "brueckler", "water3": "bieter",
	"druck1": "dachlaeufer", "park1": "mieterin", "park2": "bieter", "bahn1": "mieterin", "bahn2": "brueckler", "bahn3": "dachlaeufer", "bank1": "bieter", "bank2": "mieterin", "deli1": "mieterin", "deli2": "dachlaeufer", "diner1": "brueckler", "diner2": "nytaucher",
	"theater1": "mieterin", "theater2": "dachlaeufer", "reihe1": "mieterin", "reihe2": "mieterin", "reihe": "brueckler", "lese1": "dachlaeufer", "lese2": "bieter", "platz1": "bieter", "platz2": "dachlaeufer", "korb1": "dachlaeufer", "korb2": "brueckler", "korb3": "dachlaeufer",
	"wirt34": "mieterin", "schlaf1": "brueckler", "schlaf2": "nytaucher", "pfand1": "bieter", "taxi1": "brueckler", "pizza1": "brueckler", "pizza2": "dachlaeufer", "wurst2": "mieterin", "weg2": "bieter", "weg3": "dachlaeufer", "weg4": "mieterin", "weg5": "mieterin", "weg6": "nytaucher", "weg7": "bieter", "weg9": "bieter", "weg10": "brueckler",
	"kai1": "nytaucher", "kai2": "mieterin", "kai4": "bieter", "info": "dachlaeufer", "ratte1": "kaiman", "ratte2": "kaiman", "ratte3": "kaiman"}
## Alte Spielstaende: wo was hingekommen ist
const ALT := {"newyork": {"p1": "sterling", "p4": "maeve", "p2": "bieter1", "p3": "bieter2", "p5": "bieter3", "g1": "wache1", "g2": "wache2", "g3": "bieter4", "kiste_b": "kiste_akte"}}
## Personen oder Marken, die nach einer Entscheidung leer bleiben
const FORT := {"newyork/kaiman": ["kaimane_weg"], "newyork/reihe1": ["coney_bahn"], "newyork/reihe2": ["coney_bahn"]}
const GAST := {"newyork": {"water3": ["ezra", ["coney_turm"]], "reihe1": ["dot", ["coney_stahl"]]}}

const DINGE := {"trommel": "Schlagzeug", "anzug": "Taucheranzüge", "becken": "Tauchbecken", "eisblock": "Eisblock Nummer 9", "presse": "Die große Presse", "modell": "Modell von Turm Fünf", "wagen6": "Wagen der Linie 6", "tunnel": "Vernagelter Tunnel", "fahrplan": "Streckentafel", "tresor": "Tresortür", "kaffee": "Theke des Deli", "katze": "Die Katze vom Deli",
	"musikbox": "Musikbox", "ventile": "Ventile und Tanks", "fernrohr": "Münzfernrohr", "thron": "Bühnenthron", "souffleur": "Souffleurkasten", "loewe": "Steinerner Löwe", "kartei": "Zettelkasten", "ball": "Basketball", "bett": "Freies Bett", "trompete": "Trompete im Pfand", "werkbank": "Fahrtenbücher", "ofen": "Pizzaofen", "fahrgast": "Taxi mit laufender Uhr", "wal": "Wal auf der Avenue"}
const DIALOGDINGE := {"trommel": "nd_trommel", "becken": "nd_becken", "eisblock": "nd_eis", "presse": "nd_presse", "modell": "nd_modell", "wagen6": "nd_wagen", "tunnel": "nd_tunnel", "tresor": "nd_tresor", "kaffee": "nd_deli", "katze": "nd_katze", "musikbox": "nd_box", "ventile": "nd_ventile", "fernrohr": "nd_fernrohr", "thron": "nd_thron", "souffleur": "nd_souffleur", "loewe": "nd_loewe", "kartei": "nd_kartei", "ball": "nd_ball", "bett": "nd_bett", "trompete": "nd_trompete", "werkbank": "nd_werkbank", "ofen": "nd_ofen", "fahrgast": "nd_fahrgast", "wal": "nd_wal"}
const WICHTIG := {"werkbank": ["quest:ny_zweit:1"], "fahrgast": ["quest:ny_zweit:2"], "ofen": ["quest:ny_extra:1"], "presse": ["quest:ny_extra:2"], "tunnel": ["quest:ny_linie6:1", "kaimane_weg"], "ventile": ["quest:ny_wasser:1"], "trompete": ["quest:ny_blau:1"], "tresor": ["quest:newyork:2"]}
const HINWEISE := {"anzug": "Vier Anzüge am Haken. In jedem Stiefel steckt ein Zettel mit einem Namen. Beim vierten steht nur: frei.", "fahrplan": "Alle Stationen der Linie 6. Neben jeder klebt ein Zettel: trocken, nass, sehr nass. Neben der letzten steht: ruft nicht zurück."}

const KISTEN := {
	"newyork/kiste_a": {"n": "Taucherkoffer", "drin": [["tran", 1], ["naegel", 20]]},
	"newyork/kiste_akte": {"n": "Aktenkoffer von Sterling Vance", "schloss": 55, "diebstahl": "makler", "drin": [["kassenbuch", 1]], "geld": 60},
	"newyork/kiste_b": {"n": "Kiste unter der Brücke", "drin": [["schrott", 2], ["muenze", 1]]},
	"newyork/kiste_c": {"n": "Koffer am Anleger", "drin": [["bolzen", 6], ["wasser", 2]]},
	"newyork/kiste_jazz": {"n": "Notenkiste", "schloss": 45, "drin": [["muenze", 3], ["tee", 1]], "geld": 25},
	"newyork/kiste_eis": {"n": "Kühlkiste, beschriftet: LUNCH", "drin": [["fisch", 3], ["wurst", 1]]},
	"newyork/kiste_druck": {"n": "Kiste mit Bleilettern", "drin": [["schrott", 2], ["naegel", 30]]},
	"newyork/kiste_boerse": {"n": "Spendenkasse für notleidende Makler", "schloss": 60, "diebstahl": "makler", "drin": [["muenze", 1]], "geld": 140},
	"newyork/kiste_bahn": {"n": "Fundbüro der Linie 6", "drin": [["mantel", 1], ["muenze", 1]]},
	"newyork/kiste_bank": {"n": "Schließfach 2049", "schloss": 64, "drin": [["pistole2", 1], ["leucht", 12]], "geld": 90},
	"newyork/kiste_diner": {"n": "Eiserne Reserve vom Diner", "drin": [["brot", 2], ["wurst", 2]]},
	"newyork/kiste_wasser": {"n": "Werkzeugkiste des Wasserwerks", "schloss": 40, "drin": [["schrott", 3], ["tang", 2]]},
	"newyork/kiste_theater": {"n": "Requisitenkiste", "drin": [["messer", 1], ["muenze", 2]]},
	"newyork/kiste_reihe": {"n": "Rutschende Kommode", "drin": [["wasser", 2], ["tang", 1]], "geld": 15},
	"newyork/kiste_buch": {"n": "Rückgabekasten", "drin": [["buch_leih", 1], ["muenze", 1]]},
	"newyork/kiste_schlaf": {"n": "Vergessener Seesack", "drin": [["tang", 2], ["bolzen", 6]]},
	"newyork/kiste_pfand": {"n": "Verfallene Pfänder", "schloss": 62, "diebstahl": "newyork", "drin": [["klinge2", 1], ["muenze", 4]], "geld": 40},
	"newyork/kiste_taxi": {"n": "Trinkgeldkasse", "schloss": 42, "drin": [["muenze", 5]], "geld": 20},
	"newyork/kiste_pizza": {"n": "Mehlkiste", "drin": [["brot", 3]]},
	"newyork/kiste_gasse": {"n": "Kiste hinter dem Theater", "drin": [["leucht", 8], ["tran", 1]]},
	"newyork/kiste_ost": {"n": "Koffer ohne Besitzer", "schloss": 52, "drin": [["harpune", 1], ["bolzen", 4]]}}

const LADEN := {
	"lou": [["tee", 8], ["wurst", 6], ["brot", 6], ["wasser", 6]], "stavros": [["wurst", 20], ["wasser", 4]], "benny": [["pistole", 1], ["kette", 1], ["klinge2", 1], ["muenze", 10], ["leucht", 16], ["naegel", 60], ["tang", 5]],
	"katze": [["brot", 5], ["wasser", 8], ["tang", 5], ["tran", 2], ["bolzen", 16], ["naegel", 40], ["muenze", 4]]}

const GEGENSTAENDE := {
	"wurst": {"n": "Wurst im Brötchen", "art": "heilung", "heil": 18, "wert": 9, "ico": "fisch", "txt": "Heilt 18 Punkte. Mit Senf. Woraus, fragt man nach dem Essen nicht mehr."},
	"russ": {"n": "Dose Ofenruß", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Schwärzer als schwarz. Riecht nach Oregano."},
	"blumenkarte": {"n": "Karte aus einem Blumenstrauß", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "»Für Florence. Heute Abend spielst du. Ich setze mich in Reihe eins und bin furchtbar stolz. V.«"},
	"fahrtenbuch": {"n": "Fahrtenbuch der Linie 6", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Letzter Eintrag: »Halt auf freier Strecke. Alle 212 Fahrgäste zu Fuß weiter, alle wohlauf. Der Mann am Signal hatte recht.«"},
	"leih_koch": {"n": "»Eier für Eilige«", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Fällig am 3. September 2049. Auf Seite 40 klebt ein Ei."},
	"leih_falsch": {"n": "»Echt oder falsch? Ein Ratgeber«", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Fällig am 3. September 2049. Der Stempel ist gefälscht."},
	"leih_wasser": {"n": "»Wie Wasser denkt«", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Fällig am 3. September 2049. Zweimal nass geworden, einmal absichtlich."},
	"grundbuch": {"n": "Grundbuch der Stadt New York", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Das echte. Seite 1: »Die Straßen, das Ufer und alles, was über den Dächern ist, gehört niemandem und darf darum von allen benutzt werden.«"},
	"trompete": {"n": "Earls Trompete", "art": "quest", "wert": 0, "ico": "spule", "txt": "Verbeult, blank, mit einem Zettel im Trichter: 140 Watt."},
	"buch_leih": {"n": "Handbuch für Aufzugführer", "art": "kram", "wert": 22, "ico": "protokoll", "txt": "Kapitel 1: Aufwärts. Kapitel 2: siehe Kapitel 1."}}

const SIEG := {"kaimane": ["set:kaimane_weg", "xp:80", "ruf:4"]}
const GRUPPEN := {"kaimane": "Die Kanalkaimane"}

const SPRUECHE := {
	"bieter": ["»Die Straße ist wieder da! Zum ersten Mal seit achtundvierzig Jahren! Und keiner weiß, wem sie gehört. Ich habe vorsichtshalber ein Handtuch hingelegt.«", "»Ich habe einen Parkplatz ersteigert. Ich habe kein Auto. Aber der Parkplatz hat Potenzial.«", "»Vierzig Watt für den Blick auf die Brücke. Den Blick! Man darf nicht mal näher ran.«",
		[["ny_extra_vance"], "»Jedes Stockwerk dreimal verkauft! Steht in der Zeitung! Ich wohne seit elf Jahren mit zwei fremden Familien in derselben Wohnung und dachte, das sei Altbau.«"], [["ny_extra_himmel"], "»Zehn Stationen, steht da. Eine davon in unserer Fackel. Und Vance wollte sie mir als Balkon mit Heizung verkaufen.«"], [["ny_grundbuch"], "»Der Himmel gehört niemandem. Amtlich! Mit Stempel! Ich habe trotzdem ein bisschen geweint, ich hatte schon angezahlt.«"]],
	"brueckler": ["»Die Brücke steht seit zweihundert Jahren. Ich bin seit neun Jahren oben, und sie hat mich noch nicht einmal gegrüßt.«", "»Man streicht sie von links nach rechts. Wenn man rechts ankommt, ist links wieder rostig. Das nennt man eine feste Stelle.«", "»Unter dem vierten Bogen ist der Jazz. Man spürt ihn bis in die Nieten.«",
		[["ny_blau_gut"], "»Earl spielt wieder. Gestern hat die ganze Brücke mitgesummt. Das ist kein Witz, ich habe die Hand drangehalten.«"], [["coney_turm"], "»Reihe 34 steht! Auf einem Turm, der liegt! Ich habe in der Schule gelernt, dass das nicht geht.«"], [["coney_bahn"], "»Ich war in der Nacht in Reihe 34. Wir haben zwei Häuser leer bekommen. Fragen Sie mich nicht nach dem dritten.«"]],
	"dachlaeufer": ["»Unten herum brauche ich zwanzig Minuten. Oben herum vier. Man darf nur nicht überlegen.«", "»Jedes Dach hat einen Tank, jeder Tank hat einen Namen. Meiner heißt Gerald. Er leckt.«", "»Auf dem Platz neben der Bibliothek spielen wir bis elf. Wer die Kette vom Korb trifft, darf den Ball behalten. Es gibt aber nur einen Ball.«",
		[["ny_wasser_alle"], "»Alle Tanks voll! Alle! Ich bin arbeitslos! Das ist das Schönste, was mir je passiert ist!«"], [["ny_wasser_reihe"], "»In Reihe 34 haben sie gestern gebadet. Nacheinander, in derselben Wanne, neunzig Leute. Der Letzte sagte, es sei immer noch herrlich gewesen.«"], [["ny_wasser_vance"], "»Vance hat jetzt einen Springbrunnen im Foyer. Ich trage weiter Eimer.«"]],
	"mieterin": ["»Neunter Stock, sagt der Vertrag. Das Haus hat acht. Ich warte, bis angebaut wird.«", "»Ich habe die Matratze immer dabei. Man weiß nie, wo ein Zimmer frei wird.«", "»Zimmer mit Fluss. Nicht Flussblick. Mit Fluss.«",
		[["theater_an"], "»Ich war im Theater! Im THEATER! Die Frau stand da oben, und ich habe zwei Stunden lang nicht an die Miete gedacht.«"], [["ny_extra_vance"], "»Dreimal! Er hat meine Wohnung dreimal verkauft! Ich habe die anderen beiden gestern kennengelernt. Nette Leute. Wir gründen etwas.«"], [["newyork_bereit"], "»Falls es losgeht: Tresorraum, alte Bank, rechts vom Rathauspark. Ich habe mir schon einen Platz an der Wand gemerkt.«"]],
	"nytaucher": ["»Früher sind wir zur Haustür von Nummer 12 getaucht. Jetzt gehen wir hin. Ich vergesse trotzdem jedes Mal, die Luft anzuhalten. Also, nicht anzuhalten.«", "»Unter der Börse ist ein Riss, in den passt mein Arm. Ich habe es Vance gemeldet. Er hat ihn als Souterrain inseriert.«", "»Die Schrauben unten sind so groß wie Brotlaibe. Man zieht sie im Uhrzeigersinn nach und hofft.«",
		[["kaimane_weg"], "»Die Kaimane an der Avenue sind weg? Dann kann ich ja wieder durch die Haustür.«"], [["!kaimane_weg"], "»Hinter Reihe 34, am Gitter zur U-Bahn, liegen drei Kaimane. Die Leute haben sie als Kinder das Klo runtergespült. Sie sind nachtragend.«"]],
	"eintreiber": ["»Gehweg: zwei Watt. Stehen auf dem Gehweg: drei.«", [["ny_grundbuch"], "»Die Straße gehört jetzt allen, sagt die alte Dame aus der Bibliothek. Wem soll ich denn dann eine Quittung geben?«"]]}

const NEBEN := {
	"ny_zweit": ["Die Zweitbesetzung", {
		1: "Im Theater Majestät wartet Florence Dupree seit achtundvierzig Jahren auf ihren Auftritt. Sie ist die Zweitbesetzung, und die Erste, Vivian Lark, hat nie abgesagt. Vivian kam immer mit dem Taxi. In der Taxizentrale am Kai gibt es Fahrtenbücher.",
		2: "Wagen 88 hat Vivian Lark am Tag des Einschlags abgeholt und ist nie angekommen. Letzte Meldung: Ecke Bibliothek, zwei Straßen vom Theater. Die Uhr läuft noch.",
		3: "Vivian saß noch im Taxi, mit einem Strauß Blumen für Florence. Auf der Karte steht, wer an dem Abend spielen sollte. Florence sollte es erfahren. Wie, liegt an dir.",
		9: "Im Theater Majestät ist die Frage geklärt, wer heute spielt."}],
	"ny_extra": ["Extrablatt", {
		1: "Opal Reyes hat eine Zeitung, eine Presse und keine Farbe. Der schwärzeste Ruß der Stadt sitzt im Ofen der Pizzeria am Kai.",
		2: "Die Farbe ist angerührt, die Presse läuft warm. Jetzt fehlt nur noch, was auf der ersten Seite steht. Das entscheidest du an der großen Presse.",
		9: "New York hat wieder etwas zu lesen."}],
	"ny_linie6": ["Linie 6", {
		1: "In der Station Rathaus klopft es jede Nacht aus dem Tunnel. Gus Lindqvist hat 2049 den letzten Zug hineinfahren lassen und glaubt, dass er zurückwill. Der Tunnel lässt sich erst betreten, wenn die Kaimane fort sind, die am anderen Ende hinter Reihe 34 auf dem Gitter liegen. Sie mögen Wurst. Sie mögen auch Beine.",
		2: "Im Tunnel stand der leere Zug, und im Führerstand lag das Fahrtenbuch. Gus sollte den letzten Eintrag lesen. Er steht am Bahnsteig und wartet, wie immer.",
		9: "Es klopft noch. Aber jetzt weiß Gus, was es ist."}],
	"ny_leih": ["Leihfrist", {
		1: "Drei Bücher fehlen Ruth Abernathy, seit dem 3. September 2049. Lou im Diner hat eins, Benny im Pfandhaus eins und Halima im Wasserwerk eins. Danach gibt sie heraus, was sie sonst keinem gibt: das echte Grundbuch der Stadt.",
		9: "Der Bestand ist vollständig."}],
	"ny_wasser": ["Oben ankommen", {
		1: "Halima Brandt hat Druck für genau einen großen Tank. Reihe 34 bittet, Lou bittet, und Vance zahlt. Wer Wasser bekommt, entscheidest du an den Ventilen. Es sei denn, jemand kriegt die alte Pumpe wieder flott.",
		9: "Das Wasser hat seinen Weg nach oben gefunden."}],
	"ny_blau": ["Blaue Stunde", {
		1: "Earl Whitlock sitzt jeden Abend in der Blauen Stunde und spielt nicht. Seine Trompete liegt im Pfandhaus Katz, für hundertvierzig Watt. Jeden Tag geht er hin und sieht sie an.",
		2: "Du hast die Trompete. Earl sitzt in der Blauen Stunde unter der Brücke.",
		9: "Unter der Brücke klingt es wieder."}]}
const NEBEN_PERSON := {"ny_zweit": "florence", "ny_extra": "opal", "ny_linie6": "gus", "ny_leih": "ruth", "ny_wasser": "halima", "ny_blau": "earl"}

const TATEN := {
	"ny_theater": {"t": "In New York hat eine Zweitbesetzung nach achtundvierzig Jahren gespielt. Alle Plätze waren besetzt, auch die Stehplätze.", "s": "»Florence Dupree! Meine Mutter hat immer gesagt, die Zweite ist besser. Ich dachte, das sei nur so ein Spruch.«", "w": 7},
	"ny_extra_vance": {"t": "In New York steht in der Zeitung, dass Vance jedes Stockwerk dreimal verkauft hat. Die Zeitung hast du bezahlt, mit Ruß.", "s": "»EXTRABLATT, sogar bei uns, eingewickelt um einen Fisch. Ich habe den Fisch weggelegt und gelesen.«", "w": 6},
	"ny_extra_himmel": {"t": "In New York steht in der Zeitung, was am Himmel hängt.", "s": "»Es stand in einer ZEITUNG. Mit Datum. Dann muss es ja stimmen.«", "w": 3},
	"ny_extra_werbung": {"t": "In New York ist nach achtundvierzig Jahren wieder eine Zeitung erschienen. Sie besteht aus Anzeigen.", "s": "»Ich habe die ganze Zeitung gelesen und jetzt ein Bedürfnis nach einem Balkon.«", "w": -4},
	"ny_linie6": {"t": "In New York hat ein alter Mann erfahren, dass zweihundertzwölf Leute wegen ihm nach Hause gekommen sind.", "s": "»Meine Großmutter war in dem Zug! Sie hat immer erzählt, da habe ein Junge am Signal gewinkt. Sie wollte sich noch bedanken.«", "w": 6},
	"ny_wasser_alle": {"t": "In New York läuft die alte Dachpumpe wieder. Alle Tanks sind voll.", "s": "»Fließendes Wasser im sechsten Stock. Ich glaube es erst, wenn ich drin sitze.«", "w": 7},
	"ny_grundbuch": {"t": "In New York gehören die Straßen und der Himmel wieder niemandem, mit Stempel.", "s": "»Es gibt da ein Buch, in dem steht, dass man einfach irgendwo langgehen darf. Wir hätten gern eine Abschrift.«", "w": 7}}
const MEINUNG := {
	"ny_theater": {"kira": [2, "Ich habe nicht geweint. Es war staubig. Theater sind sehr staubig."], "zehn": [3, "SIE HAT GEWARTET, BIS SIE DRAN WAR. ICH HABE SEHR LAUT GEKLATSCHT. EIN STUHL IST KAPUTT."], "pip": [2, "Achtundvierzig Jahre proben und dann keinen Fehler! Ich hätte bei Satz eins gelacht."]},
	"ny_extra_vance": {"kira": [2, "Jemand schreibt die Wahrheit hin, und alle lesen sie beim Frühstück. So einfach kann das sein."], "pip": [1, "Dreimal verkauft! Der Mann ist ein Künstler. Gut, dass er auffliegt. Schade, dass er auffliegt."]},
	"ny_extra_himmel": {"kira": [1, "Jetzt steht es da. Jetzt kann keiner mehr sagen, wir hätten nichts gesagt."], "zehn": [1, "DATUM UND UHRZEIT STIMMEN. ICH HABE NACHGESEHEN."], "pip": [0, "Und auf Seite zwei ein Rezept für Wurstsalat. Das nenne ich ausgewogen."]},
	"ny_extra_werbung": {"kira": [-2, "Hundertfünfzig Watt. Dafür hätte ich mir etwas Schöneres zum Schämen ausgesucht."], "zehn": [-1, "DIE KREUZWORTRÄTSEL WAREN AUCH ANZEIGEN."]},
	"ny_linie6": {"kira": [2, "Achtundvierzig Jahre schuld gewesen, und dann war er es gar nicht. Wie geht man nach so was nach Hause?"], "zehn": [3, "ER HAT AUF KLOPFZEICHEN GEANTWORTET. JEDE NACHT. FÜR DEN FALL. ICH MAG IHN."], "pip": [1, "Der hat mir seine Mütze geliehen. Kurz. Ich durfte Abfahrt rufen."]},
	"ny_wasser_alle": {"kira": [2, "Hast du die Gesichter gesehen? Wegen Wasser. Und zwar mal von oben, aber so, wie es sein soll."], "zehn": [1, "GERALD LECKT NOCH. SONST IST ALLES IN ORDNUNG."]},
	"ny_grundbuch": {"kira": [2, "Niemandem und allen. Den Satz hätte ich gern auf einem Schild."], "pip": [-1, "Wenn alles allen gehört, wo soll ich dann Zoll nehmen?"]}}
const NACHKLANG := [
	[["theater_an"], "Im Theater Majestät brennt jeden Abend die Schrift über der Tür. Reihe eins, Platz vier bleibt frei. Darauf liegt ein Strauß."],
	[["ny_blau_gut"], "Unter dem vierten Bogen der Brücke spielt ein alter Mann Trompete. In der ersten Reihe sitzt ein Pfandleiher und hat zum ersten Mal seit Jahren nichts dabei, das er zurückgeben müsste."],
	[["ny_linie6_faehrt"], "Linie 6 fährt wieder, drei Stationen hin, drei zurück. Gus gibt das Signal. Er schaut dem Zug nach, bis er sicher ist."],
	[["ny_extra_vance"], "Die Morgenausgabe erscheint täglich. Auf Seite zwei steht jeden Tag, welches Stockwerk Vance heute zurückgegeben hat. Es sind noch viele Tage übrig."],
	[["ny_wasser_alle"], "Auf den Dächern von New York laufen die Tanks über, wenn man nicht aufpasst. Niemand passt auf. Die Kinder stehen darunter."]]

const START := {
	"ezra": [[["coney_turm"], "steht"]],
	"lou": [[["lou_getroffen"], "wieder"]], "opal": [[["quest:ny_extra:9"], "danach"], [["opal_getroffen"], "wieder"]], "benny": [[["quest:ny_blau:9"], "danach"], [["benny_getroffen"], "wieder"]],
	"gus": [[["quest:ny_linie6:9"], "danach"], [["gus_getroffen"], "wieder"]], "ruth": [[["quest:ny_leih:9"], "danach"], [["ruth_getroffen"], "wieder"]], "halima": [[["quest:ny_wasser:9"], "danach"], [["halima_getroffen"], "wieder"]],
	"florence": [[["theater_an"], "danach"], [["florence_getroffen"], "wieder"]], "earl": [[["ny_blau_gut"], "danach"], [["earl_getroffen"], "wieder"]], "priya": [[["priya_getroffen"], "wieder"]], "stavros": [[["stavros_getroffen"], "wieder"]], "dez": [[["quest:ny_extra:9"], "danach"], [["dez_getroffen"], "wieder"]],
	"nd_presse": [[["quest:ny_extra:9"], "danach"], [["quest:ny_extra:2"], "wahl"]], "nd_ofen": [[["ny_russ"], "danach"]], "nd_werkbank": [[["ab:ny_zweit:2"], "danach"], [["quest:ny_zweit:1"], "suchen"]], "nd_fahrgast": [[["ab:ny_zweit:3"], "danach"], [["quest:ny_zweit:2"], "oeffnen"]],
	"nd_tunnel": [[["ab:ny_linie6:2"], "danach"], [["kaimane_weg", "quest:ny_linie6:1"], "offen"]], "nd_ventile": [[["quest:ny_wasser:9"], "danach"], [["quest:ny_wasser:1"], "wahl"]], "nd_trompete": [[["ab:ny_blau:2"], "danach"]], "nd_tresor": [[["ny_tresor"], "danach"]], "nd_eis": [[["ny_eis"], "danach"]],
	"nd_katze": [[["ny_katze"], "danach"]], "nd_fernrohr": [[["ny_fernrohr"], "danach"]], "nd_loewe": [[["ny_loewe"], "danach"]], "nd_ball": [[["ny_ball"], "danach"]], "nd_thron": [[["ny_thron"], "danach"]], "nd_souffleur": [[["theater_an"], "an"]], "nd_wagen": [[["ny_linie6_faehrt"], "faehrt"]]}

const FRAGEN := {
	"ezra": {"an": {}, "neu": {"steht": {"t": "Elf Grad. Seit dem Tag genau elf Grad, kein Zehntel mehr. Ich messe trotzdem jeden Morgen. Dann gehe ich hier an den Bögen vorbei und schaue etwas an, das ich nicht ausrechnen muss.", "a": [{"t": "Wie geht es Reihe 34?", "zu": "steht2"}, {"t": "Schönen Tag, Ezra.", "zu": ""}]},
		"steht2": {"t": "Schief und fröhlich. Im dritten Stock spielen sie jetzt Murmeln, bergauf. Sie sagen, es sei schwieriger als früher. Das ist das schönste Gutachten, das ich je bekommen habe.", "a": [{"t": "Bergauf!", "zu": ""}]}}},
	"sterling": {"an": {
		"himmel": [{"t": "Ich habe das Grundbuch dabei. Seite eins. Lesen Sie laut.", "wenn": ["hat:grundbuch:1"], "zu": "grund"}],
		"erst": [{"t": "Ich habe das Grundbuch dabei. Seite eins. Lesen Sie laut.", "wenn": ["hat:grundbuch:1"], "zu": "grund"}],
		"wieder": [{"t": "Ich habe das Grundbuch dabei. Seite eins. Lesen Sie laut.", "wenn": ["hat:grundbuch:1"], "zu": "grund"}],
		"danach": [{"t": "Ich habe das Grundbuch dabei. Seite eins. Lesen Sie laut.", "wenn": ["hat:grundbuch:1", "!ny_grundbuch"], "zu": "grund"}]},
		"neu": {"grund": {"t": "»Die Straßen, das Ufer und alles, was über den Dächern ist …« Das ist … das ist die alte Fassung. Die habe ich gesucht. Achtundvierzig Jahre lang habe ich gehofft, dass sie untergegangen ist. »… gehört niemandem.« Es hat ganz still in diesem Saal zu werden, wenn man so etwas vorliest, wissen Sie das? Da. Die Plombe. Bitte lesen Sie nicht weiter.", "do": ["set:newyork_zugang", "set:ny_grundbuch", "quest:newyork:2", "tat:ny_grundbuch", "xp:260", "ruf:12", "ton:glocke"], "a": [{"t": "»… und darf darum von allen benutzt werden.«", "zu": ""}]}}},
	"maeve": {"an": {
		"wieder": [{"t": "Ruth Abernathy hat das echte Grundbuch.", "wenn": ["hat:grundbuch:1", "!newyork_zugang"], "zu": "grund"}],
		"station": [{"t": "Und wenn jemand das echte Grundbuch hätte?", "wenn": ["!hat:grundbuch:1"], "zu": "grund0"}]},
		"neu": {"grund0": {"t": "Dann stünde darin, was wirklich wem gehört. Vance hat nur die Abschriften. Das Original hatte die Bibliothek, drüben am Löwenplatz. Aber Ruth Abernathy gibt nichts heraus, solange noch etwas fehlt. Sie hat da Grundsätze. Sie hat überhaupt nur Grundsätze.", "a": [{"t": "Ich frage sie.", "zu": ""}]},
			"grund": {"t": "Nein. Das gibt es wirklich? Halt es ihm hin. Vor allen Leuten. Und sag mir vorher Bescheid, ich will meine Taucher in die erste Reihe stellen.", "do": ["einmal:maeve_grund:xp:30"], "a": [{"t": "Er ist in der Börse.", "zu": ""}]}}}}

const D := {
"kaiman": {
	"erst": {"t": "Drei Meter Kaiman, ein Hundehalsband, eine Messingmarke. MUFFIN, steht darauf. Er liegt auf dem U-Bahn-Gitter, weil es von unten warm heraufzieht, und er sieht dich an wie jemand, der früher einmal auf einem Sofa gewohnt hat.", "do": ["einmal:ny_muffin:xp:20"], "a": [
		{"t": "Eine Wurst hinwerfen.", "wenn": ["hat:wurst:1"], "zu": "wurst"}, {"t": "Angreifen. (Kampf)", "zu": "", "do": ["kampf:kaimane"]}, {"t": "Brav, Muffin. (Gehen)", "zu": ""}]},
	"wurst": {"t": "Sie berührt den Boden nicht. Muffin rückt ein Stück näher. Die beiden anderen auch. Eine Wurst ist hier offenbar nur eine Frage. Stavros vor der Bibliothek weiß vielleicht die Antwort.", "do": ["nimm:wurst:1", "set:ny_wurst_rat"], "a": [{"t": "Langsam rückwärts gehen.", "zu": ""}]}},
"lou": {
	"erst": {"t": "Setz dich, wo Platz ist. Kaffee ist heiß, Eier sind Eier, gefragt wird nach dem Essen. Lou. Der Laden gehört mir, der Boden gehört dem Fluss, der Himmel gehört diesem Clown aus der Börse.", "do": ["set:lou_getroffen"], "a": [
		{"t": "Was gibt es?", "zu": "", "do": ["laden:lou"]}, {"t": "Einen Kaffee. Den ganzen, bitte. (6 Watt)", "wenn": ["geld:6"], "zu": "kaffee"}, {"t": "Was erzählt man sich so?", "zu": "reden"}, {"t": "Ich schaue nur.", "zu": ""}]},
	"kaffee": {"t": "Der ganze Kaffee kommt aus einer Kanne, die seit 2049 nicht leer war. Ich schütte oben nach. Irgendwo da unten ist noch ein Schluck von vorher. Vielleicht hast du ihn gerade gehabt.", "do": ["geld:-6", "heile", "einmal:ny_kaffee:xp:20"], "a": [{"t": "Er schmeckt nach vorher.", "zu": ""}, {"t": "Was erzählt man sich so?", "zu": "reden"}]},
	"reden": {"t": "Dass die Straße wieder da ist, siehst du ja. Achtundvierzig Jahre bin ich durchs Fenster im ersten Stock zur Arbeit gekommen, jetzt habe ich wieder eine Tür. Die eine Hälfte der Stadt tanzt, die andere misst nach. Und nachts klopft es unter dem Rathaus.", "a": [
		{"t": "Es klopft?", "zu": "klopft"}, {"t": "Und wer sitzt da jeden Abend allein?", "zu": "earl"}, {"t": "Noch einen Kaffee, dann gehe ich.", "zu": ""}]},
	"klopft": {"t": "Dreimal, Pause, dreimal. Gus von der Station sagt, das ist sein Zug. Ich sage nichts dazu. Ich bringe ihm nur jeden Abend ein Sandwich und bleibe, bis er es gegessen hat.", "a": [{"t": "Das ist nett.", "zu": ""}]},
	"earl": {"t": "Earl Whitlock. Bestellt Wasser und zahlt mit Verbeugungen. Der hat früher drüben unter der Brücke gespielt, da standen die Leute bis zur Straße. Seine Trompete liegt bei Benny im Pfand, und Benny gibt sie nicht her, und keiner von beiden sagt, warum.", "a": [{"t": "Interessant.", "zu": ""}]},
	"buch": {"t": "»Eier für Eilige«! Das habe ich mir am zweiten September geholt, für das Mittagessen am dritten. (Er wischt den Deckel mit der Schürze ab. Es hilft nicht.) Ich kann nicht … da steht alles drin, wie ich es mache. Meine Notizen. Was die Leute mochten, die nicht mehr kommen.", "a": [
		{"t": "Ruth nimmt es zurück und leiht es Ihnen wieder aus. So funktioniert das.", "probe": ["reden", 38], "zu": "buch_ja", "nein": "buch_ja2"},
		{"t": "Behalten Sie es. Ich sage ihr, es ist abgebrannt.", "zu": "buch_nein"}]},
	"buch_ja": {"t": "Das geht? Man bringt es zurück, und dann bekommt man es noch mal? … Da hätte ich mich ja achtundvierzig Jahre lang nicht verstecken müssen, wenn sie reinkam. Hier. Und sag ihr, das auf Seite vierzig ist ein Ei.", "do": ["gib:leih_koch:1", "set:ny_leih_a", "xp:50"], "a": [{"t": "Das sieht man.", "zu": ""}]},
	"buch_ja2": {"t": "Hm. Schwör es. Beim Kaffee. … Gut. Hier. Aber wenn sie es behält, koche ich ihr nie wieder ein Ei.", "do": ["gib:leih_koch:1", "set:ny_leih_a", "xp:30"], "a": [{"t": "Ich schwöre beim Kaffee.", "zu": ""}]},
	"buch_nein": {"t": "Das würdest du für mich tun? Ruth Abernathy anlügen? Ich habe Leute gesehen, die in die Bibliothek gegangen sind und größer wieder rauskamen. Aber nie nach einer Lüge. … Danke. Der Kaffee geht heute aufs Haus.", "do": ["set:ny_leih_a", "set:ny_leih_luege", "heile", "xp:20"], "a": [{"t": "Abgebrannt. Tragisch.", "zu": ""}]},
	"wieder": {"t": "Da bist du ja. Der Hocker ist noch warm. Das liegt aber am Rohr darunter.", "a": [
		{"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_a"], "zu": "buch"},
		{"t": "Halima hat Wasser für einen Tank. Brauchen Sie es?", "wenn": ["quest:ny_wasser:1"], "zu": "wasser"},
		{"t": "Was gibt es?", "zu": "", "do": ["laden:lou"]}, {"t": "Einen Kaffee. (6 Watt)", "wenn": ["geld:6"], "zu": "kaffee"}, {"t": "Was erzählt man sich so?", "zu": "reden"}, {"t": "Bis später, Lou.", "zu": ""}]},
	"wasser": {"t": "Ob ich Wasser brauche. Kind, ich koche Kaffee für die halbe Stadt und spüle mit dem, was vom Kaffee übrig ist. Aber wenn die in Reihe 34 nichts haben, dann nimm die. Ich kann warten. Ich bin gut im Warten, frag meine Eier.", "do": ["set:ny_wasser_lou"], "a": [{"t": "Ich denke darüber nach.", "zu": ""}]}},

"opal": {
	"erst": {"t": "Achtung, nasse Seite! Ach so, nein, sie ist nicht nass. Sie ist leer. Opal Reyes, Morgenausgabe. Ich schreibe sie, ich setze sie, ich trage sie aus. Drucken würde ich sie auch.", "do": ["set:opal_getroffen"], "a": [
		{"t": "Und warum druckst du nicht?", "zu": "farbe"}, {"t": "Was steht denn drin?", "zu": "drin"}, {"t": "Viel Glück damit.", "zu": ""}]},
	"drin": {"t": "Alles! Dass die Straßen wieder auftauchen und keiner weiß, wem sie gehören. Dass ein Mann ein Fenster gekauft hat, ohne Wand. Dass meine Uroma am dritten September einen Leitartikel über Falschparker geschrieben hat, und dann kam der Meteorit, und sie hat ihn trotzdem noch fertig getippt.", "a": [{"t": "Und warum druckst du nicht?", "zu": "farbe"}, {"t": "Klingt nach einer guten Zeitung.", "zu": ""}]},
	"farbe": {"t": "Keine Farbe. Ich habe es mit Tee versucht, mit Rost und mit Tintenfisch. Der Tintenfisch war beleidigt. Man braucht Ruß, richtig fetten, aus einem Ofen, der nie ausgeht. Pizza zum letzten Stück hat so einen, unten am Kai. Mich lassen sie nicht ran, ich habe mal über ihre Oliven geschrieben.", "do": ["quest:ny_extra:1"], "a": [{"t": "Ich hole dir Ruß.", "zu": ""}, {"t": "Was war mit den Oliven?", "zu": "oliven"}]},
	"oliven": {"t": "Es waren Schrauben. Kleine, runde. Das ist Journalismus.", "a": [{"t": "Verstehe. Ich hole dir Ruß.", "zu": ""}]},
	"wieder": {"t": "Extrablatt, Extrablatt! Nein, warte. Noch nicht.", "a": [
		{"t": "Hier ist der Ruß.", "wenn": ["quest:ny_extra:1", "hat:russ:1"], "zu": "russ"}, {"t": "Warum druckst du nicht?", "wenn": ["quest:ny_extra:0"], "zu": "farbe"}, {"t": "Was schreiben wir auf die erste Seite?", "wenn": ["quest:ny_extra:2"], "zu": "seite"}, {"t": "Bis nachher.", "zu": ""}]},
	"russ": {"t": "Riech mal! Oregano! Die erste Zeitung seit achtundvierzig Jahren, und sie wird nach Pizza riechen. Leinöl dazu, rühren, nicht atmen … So. So schwarz war hier lange nichts mehr, außer dem Himmel. Jetzt brauche ich eine erste Seite. Und da du den Ruß gebracht hast, bringst du auch die Geschichte.", "do": ["nimm:russ:1", "quest:ny_extra:2", "xp:60"], "a": [{"t": "Ich?", "zu": "seite"}]},
	"seite": {"t": "Du kommst herum. Du siehst Sachen. Ich habe drei leere Spalten und einen Zeitungsjungen, der vor Ungeduld platzt. Stell dich an die Presse und sag, was die Leute wissen sollen. Einzige Regel: Es muss stimmen. Zweite Regel, von Uroma: Es muss jemanden ärgern.", "a": [{"t": "Mir fällt etwas ein.", "zu": ""}]},
	"danach": {"t": "Ausverkauft! AUSVERKAUFT! Einer hat sich beschwert! Mit Namen und Anschrift! Weißt du, was das heißt? Wir haben LESER!", "a": [{"t": "Glückwunsch, Frau Herausgeberin.", "zu": ""}]}},

"nd_presse": {
	"erst": {"t": "Zwei Stockwerke Zahnräder und Walzen, liebevoll geölt. Auf dem Papier darunter steht die letzte Schlagzeile von 2049, blass und spiegelverkehrt: FALSCHPARKER. ES REICHT.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"wahl": {"t": "Die Walzen drehen sich schon, ganz langsam, wie ein Tier, das aufwacht. Opal hält einen Kasten voller Buchstaben. »Na?«", "a": [
		{"t": "VANCE VERKAUFT JEDES STOCKWERK DREIMAL. (Das Kassenbuch zeigen.)", "wenn": ["hat:kassenbuch:1"], "zu": "vance"},
		{"t": "VANCE VERKAUFT JEDES STOCKWERK DREIMAL. (Maeve hat das Kassenbuch.)", "wenn": ["newyork_bereit", "!hat:kassenbuch:1"], "zu": "vance"},
		{"t": "ZEHN STATIONEN HALTEN DEN HIMMEL ZU. EINE STEHT IN UNSERER FACKEL.", "zu": "himmel"},
		{"t": "BALKON OHNE HAUS, JETZT ZUGREIFEN. (Vance zahlt dafür 150 Watt.)", "wenn": ["sterling_getroffen", "!ny_grundbuch"], "zu": "werbung"},
		{"t": "Ich überlege noch.", "zu": ""}]},
	"vance": {"t": "Opal blättert, liest, blättert zurück. »Dreiundzwanzigster Stock, Zimmer mit Fluss. Das ist MEINE Wohnung.« Dann setzt sie die größten Buchstaben ein, die sie hat, und die Presse geht los wie ein Gewitter, das sich ausgeschlafen hat. Eine Stunde später stehen vor der Börse Leute, die sich vorstellen: »Wir wohnen offenbar zusammen.«", "do": ["set:ny_extra_vance", "quest:ny_extra:9", "tat:ny_extra_vance", "xp:260", "ruf:12", "ton:blech"], "a": [{"t": "Das ärgert jemanden.", "zu": ""}]},
	"himmel": {"t": "Opal hört auf zu grinsen. »Stimmt das?« Du nickst. Sie setzt die Zeile selbst, Buchstabe für Buchstabe, und beim letzten Punkt zittert ihre Hand ein bisschen. Draußen lesen die Leute im Gehen. Dann bleiben sie stehen. Dann schauen sie alle zur Fackel.", "do": ["set:ny_extra_himmel", "quest:ny_extra:9", "tat:ny_extra_himmel", "xp:240", "ruf:7", "ton:blech"], "a": [{"t": "Jetzt wissen sie es.", "zu": ""}]},
	"werbung": {"t": "»Eine Anzeige.« Opal sagt es, als hättest du ihr etwas Totes auf den Tisch gelegt. »Auf Seite eins.« Sie druckt es. Die Presse klingt wie sonst auch, das ist das Schlimme an Pressen.", "do": ["set:ny_extra_werbung", "quest:ny_extra:9", "tat:ny_extra_werbung", "geld:150", "xp:70", "ruf:-8"], "a": [{"t": "Farbe kostet auch Geld.", "zu": ""}]},
	"danach": {"t": "Die Presse läuft. Man spürt sie in den Füßen, bevor man sie hört. Neben dem Hebel klebt ein Zettel: Uroma wäre laut geworden vor Freude.", "a": [{"t": "Kurz zusehen.", "zu": ""}]}},

"nd_ofen": {
	"erst": {"t": "Ein Ofen wie ein Iglu aus Ziegeln. Er brennt seit neunzig Jahren, auch in den Jahren unter Wasser, da ist man sich hier einig und will keine Fragen hören. Auf dem Blech liegt genau ein Stück Pizza.", "a": [
		{"t": "Den Kamin auskratzen. Für die Presse.", "wenn": ["quest:ny_extra:1"], "zu": "russ"}, {"t": "Das letzte Stück nehmen. (4 Watt)", "wenn": ["geld:4"], "zu": "stueck"}, {"t": "Warm hier.", "zu": ""}]},
	"russ": {"t": "Du steckst den Arm bis zur Schulter hinein und ziehst ihn schwarz wieder heraus. Der Mann am Tisch klatscht. »Den Kamin macht hier keiner sauber, der ist heilig«, sagt er. »Aber wenn es für eine Zeitung ist. Steht dann auch was über unsere Oliven drin?«", "do": ["gib:russ:1", "set:ny_russ", "xp:50"], "a": [{"t": "Nur Gutes.", "zu": ""}]},
	"stueck": {"t": "Du nimmst das letzte Stück. Als du wieder hinsiehst, liegt da ein letztes Stück.", "do": ["geld:-4", "einmal:ny_pizza:xp:20", "gib:brot:1"], "a": [{"t": "Aha.", "zu": ""}]},
	"danach": {"t": "Der Kamin zieht besser als vorher. Auf dem Blech liegt genau ein Stück Pizza.", "a": [{"t": "Das letzte Stück nehmen. (4 Watt)", "wenn": ["geld:4"], "zu": "stueck"}, {"t": "Nächstes Mal.", "zu": ""}]}},

"dez": {
	"erst": {"t": "Extrablatt! Extrablatt! Will keiner? Gut, ist auch keins da. Ich übe nur. Ich heiße Dez, ich trage die Morgenausgabe aus, sobald es eine gibt. Ich kenne jede Abkürzung. Ich kenne sogar Abkürzungen, die länger sind.", "do": ["set:dez_getroffen"], "a": [
		{"t": "Was sollte ich hier gesehen haben?", "zu": "sehen"}, {"t": "Warum gibt es keine Zeitung?", "wenn": ["quest:ny_extra:0"], "zu": "zeitung"}, {"t": "Übe weiter.", "zu": ""}]},
	"zeitung": {"t": "Opal hat keine Farbe. Sie sagt, eine leere Zeitung ist auch eine Aussage, aber die verkauft sich schlecht. Hinter der Börse, wo ZEITUNG dran steht.", "a": [{"t": "Danke, Dez.", "zu": ""}]},
	"sehen": {"t": "Das Taxi da mit der Uhr. Die läuft seit vor meiner Mutter. Den Wal auf der Avenue. Den Löwen musst du streicheln, sonst regnet es. Es regnet eh immer. Aber stell dir vor, wie schlimm es wäre, wenn keiner ihn streichelt!", "a": [{"t": "Das leuchtet ein.", "zu": ""}]},
	"wieder": {"t": "Noch kein Extrablatt. Ich habe aber schon eine Stimme dafür. Willst du sie hören? EXTRABLATT!", "a": [{"t": "Was sollte ich gesehen haben?", "zu": "sehen"}, {"t": "Sehr überzeugend.", "zu": ""}]},
	"danach": {"t": "Alle weg! Ich habe in einer Stunde zweihundert verkauft! Einer hat gleich drei genommen, weil er sagt, das hält warm. Und morgen gibt es NOCH eine! Mit neuen Sachen drin! JEDEN TAG neue Sachen!", "a": [{"t": "So ist das mit den Tagen.", "zu": ""}]}},

"florence": {
	"erst": {"t": "Psst. Man hört hier hinten jeden Schritt. Sie sind früh dran, der Vorhang geht erst um acht auf. Florence Dupree. Ich bin die Zweitbesetzung. Falls Miss Lark verhindert ist, spiele ich die Königin.", "do": ["set:florence_getroffen"], "a": [
		{"t": "Und, ist sie verhindert?", "zu": "lark"}, {"t": "Seit wann warten Sie?", "zu": "wann"}, {"t": "Ich setze mich leise hin.", "zu": ""}]},
	"wann": {"t": "Seit der Generalprobe. Zweiter September 2049. Ich war achtzehn, ich hatte Lampenfieber und eine geliehene Perücke. Die Perücke habe ich zurückgegeben.", "a": [{"t": "Und Miss Lark?", "zu": "lark"}]},
	"lark": {"t": "Sie hat nicht abgesagt. So ist die Regel: Solange die Erste nicht absagt, geht die Zweite nicht raus. Ich habe jeden Abend um acht hier gestanden, fertig angezogen, und zugehört, ob ihr Taxi kommt. Sie kam immer mit dem Taxi. Immer Wagen 88.", "do": ["quest:ny_zweit:1"], "a": [
		{"t": "Ich finde heraus, wo Wagen 88 ist.", "zu": ""}, {"t": "Es ist achtundvierzig Jahre her, Miss Dupree. Gehen Sie einfach raus.", "zu": "raus"}]},
	"raus": {"t": "Das sagen alle. Wissen Sie, was passiert, wenn man eine Rolle nimmt, die einem niemand gegeben hat? Man spielt sie wie gestohlen. Das hört das Publikum. Das hört man bis in die letzte Reihe.", "a": [{"t": "Dann finde ich Wagen 88.", "zu": ""}]},
	"wieder": {"t": "Haben Sie draußen ein Taxi gehört? Nein? Ich dachte nur.", "a": [
		{"t": "Ich habe Miss Lark gefunden. Sie hat Ihnen Blumen mitgebracht. (Die Karte geben.)", "wenn": ["quest:ny_zweit:3", "hat:blumenkarte:1"], "zu": "karte"},
		{"t": "Miss Lark lässt absagen. Sie hat Schnupfen.", "wenn": ["quest:ny_zweit:3"], "probe": ["reden", 48], "zu": "luege", "nein": "luege_nein"},
		{"t": "Kommt Miss Lark noch?", "wenn": ["quest:ny_zweit:0"], "zu": "lark"}, {"t": "Wovon handelt das Stück?", "zu": "stueck"}, {"t": "Ich halte die Ohren offen.", "zu": ""}]},
	"stueck": {"t": "Eine Königin verliert ihr Reich, Stück für Stück, an das Meer. Im letzten Akt hat sie nur noch einen Stuhl. Und sie sagt: »Rückt zusammen. Hier ist noch Platz.« 2049 fanden die Kritiker das weit hergeholt.", "a": [{"t": "Ich würde es gern sehen.", "zu": ""}]},
	"luege_nein": {"t": "Schnupfen. (Sie sieht dich an, sehr freundlich, und du weißt, dass sie ihr Leben lang Leuten beim Spielen zugesehen hat.) Üben Sie das noch einmal. Mit weniger Händen.", "a": [{"t": "(Schweigen.)", "zu": ""}]},
	"luege": {"t": "Schnupfen? Die Arme. (Lange Pause.) Dann … dann bin ich ja dran. Heute. Heute! Wo ist mein … ich habe alles an. Ich habe seit achtundvierzig Jahren alles an. Sagen Sie draußen Bescheid. Und sagen Sie Miss Lark, sie soll Tee mit Honig trinken.", "do": ["set:theater_an", "set:ny_zweit_luege", "quest:ny_zweit:9", "tat:ny_theater", "xp:220", "ruf:9", "ton:glocke"], "a": [{"t": "Ich richte es aus.", "zu": "abend"}]},
	"karte": {"t": "(Sie liest. Sie setzt sich auf den Thron, obwohl man das nicht darf.) »Heute Abend spielst du.« Sie wollte an dem Abend gar nicht … sie war auf dem Weg, um mir zu sagen … und ich habe die ganze Zeit auf sie gewartet, und sie saß zwei Straßen weiter und hatte es mir schon geschenkt.", "do": ["nimm:blumenkarte:1"], "a": [{"t": "Es ist Ihre Rolle. Sie ist nicht gestohlen.", "zu": "karte2"}, {"t": "(Ihr die Hand reichen.)", "zu": "karte2"}]},
	"karte2": {"t": "Geben Sie mir fünf Minuten. Nein. Geben Sie mir keine. Ich hatte genug. Machen Sie das Licht an. ALLE Lichter. Und lassen Sie in Reihe eins einen Platz frei.", "do": ["set:theater_an", "set:ny_zweit_wahr", "quest:ny_zweit:9", "tat:ny_theater", "xp:320", "ruf:14", "nah:kira:1", "ton:glocke"], "a": [{"t": "Vorhang auf.", "zu": "abend"}]},
	"abend": {"t": "Um acht ist kein Platz mehr frei, außer einem. Florence Dupree geht hinaus, als wäre sie nie woanders gewesen. Im letzten Akt, vor dem Stuhl, sagt sie ihren Satz: »Rückt zusammen. Hier ist noch Platz.« Und vierhundert Leute rücken zusammen, einfach so, ohne es zu merken.", "a": [{"t": "(Aufstehen und klatschen.)", "zu": ""}]},
	"danach": {"t": "Acht Vorstellungen die Woche, und vor jeder ist mir schlecht. Es ist herrlich! Ich habe übrigens eine Zweitbesetzung. Ein Mädchen aus Reihe 34. Ich habe ihr gesagt: Wenn du merkst, dass du besser bist, dann komm rein und sag es mir.", "a": [{"t": "Das ist eine gute Regel.", "zu": ""}]}},

"priya": {
	"erst": {"t": "Taxi? Ich fahre dich überallhin, wo Straße ist. Das sind im Moment elf Blocks. Vor vier Jahren war es noch eine Garageneinfahrt, also bitte Applaus. Priya Nair, dritte Generation, zweite Kupplung.", "do": ["set:priya_getroffen"], "a": [
		{"t": "Ich suche Wagen 88.", "wenn": ["quest:ny_zweit:1"], "zu": "wagen"}, {"t": "Was machst du, wenn das Wasser zurückkommt?", "zu": "wasser"}, {"t": "Heute zu Fuß.", "zu": ""}]},
	"wasser": {"t": "Dann bin ich wieder Fährfrau. Meine Mutter hat beides gemacht, mit demselben Wagen. Sie sagte, der Unterschied ist nur, ob man den Blinker setzt.", "a": [{"t": "Kluge Frau.", "zu": ""}]},
	"wagen": {"t": "Achtundachtzig war Omas Wagen. Sie hat ihn am Tag des Einschlags stehen lassen, mit Fahrgast. Sie hat nur gesagt: »Ich bin Hilfe holen gegangen, und dann war keine Straße mehr da.« Wo genau, hat sie nie erzählt. Aber sie hat alles aufgeschrieben. Die Bücher liegen hinten auf der Werkbank.", "do": ["set:ny_priya_wagen"], "a": [{"t": "Darf ich nachsehen?", "zu": "wagen2"}]},
	"wagen2": {"t": "Bitte. Und falls du ihn findest: Die Uhr läuft noch. Darauf wette ich. Oma hat sie nie ausgemacht. Ich habe es mal ausgerechnet, der Fahrgast schuldet uns einen Wolkenkratzer.", "a": [{"t": "Ich schaue ins Buch.", "zu": ""}]},
	"wieder": {"t": "Na, wohin? Elf Blocks stehen zur Auswahl.", "a": [
		{"t": "Ich suche Wagen 88.", "wenn": ["quest:ny_zweit:1", "!ny_priya_wagen"], "zu": "wagen"},
		{"t": "Ich habe den Fahrgast gefunden.", "wenn": ["ab:ny_zweit:3", "!ny_uhr"], "zu": "uhr"}, {"t": "Was machst du, wenn das Wasser zurückkommt?", "zu": "wasser"}, {"t": "Danke, ich laufe.", "zu": ""}]},
	"uhr": {"t": "Mit Blumen? … Oma hat nie wieder jemanden aussteigen lassen, ohne zu warten, bis die Haustür zu war. Jetzt weiß ich, warum. Weißt du was? Die Fahrt geht aufs Haus. Alle achtundvierzig Jahre. Mach die Uhr aus, wenn du vorbeikommst. Oder nein. Ich mache das.", "do": ["set:ny_uhr", "xp:80", "ruf:3", "gib:muenze:3"], "a": [{"t": "Sie hätte sich gefreut.", "zu": ""}]}},

"nd_werkbank": {
	"erst": {"t": "Ein Regal voller Fahrtenbücher, eins je Wagen. Die Schrift wechselt alle zwanzig Jahre, die Beschwerden über Baustellen nie.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"suchen": {"t": "Wagen 12. Wagen 31. Wagen 88. Der letzte Eintrag, sehr ordentlich: »3. Sept., Vivian L., ab Hotel, nach Theater Majestät. Hat Blumen dabei, riecht der ganze Wagen. 19:20 Ecke Bibliothek, Rückstau, alle steigen aus und sehen nach oben.« Danach kommt nur noch weißes Papier.", "do": ["quest:ny_zweit:2", "xp:60"], "a": [{"t": "Ecke Bibliothek.", "zu": ""}]},
	"danach": {"t": "»… alle steigen aus und sehen nach oben.«", "a": [{"t": "Zuklappen.", "zu": ""}]}},
"nd_fahrgast": {
	"erst": {"t": "Ein Taxi, Wagen 88. Die Scheiben sind blind von Salz. Drinnen leuchtet die Uhr: 1.214.880 Watt. Während du hinsiehst, springt sie eine Stelle weiter.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"oeffnen": {"t": "Die Tür klemmt, dann nicht mehr. Auf der Rückbank sitzt, sehr gerade, was von Vivian Lark übrig ist, im Reisekostüm, mit Hut. Auf ihrem Schoß ein Strauß. Die Blüten sind aus Seide. Sie haben die Farbe behalten. Zwischen den Stielen steckt eine Karte.", "a": [
		{"t": "Die Karte lesen.", "zu": "karte"}]},
	"karte": {"t": "»Für Florence. Heute Abend spielst du. Ich setze mich in Reihe eins und bin furchtbar stolz. V.« Die Uhr springt wieder eine Stelle weiter.", "do": ["gib:blumenkarte:1", "quest:ny_zweit:3", "xp:100"], "a": [{"t": "(Die Tür ganz leise schließen.)", "zu": ""}]},
	"danach": {"t": "Du nickst Vivian zu. Man gewöhnt sich das an.", "a": [{"t": "Weitergehen.", "zu": ""}]}},

"gus": {
	"erst": {"t": "Zurückbleiben, bitte! … Entschuldigung. Reflex. Es fährt ja nichts. Lindqvist, Gus. Ich bin für Linie 6 zuständig. Haben Sie es auch gehört?", "do": ["set:gus_getroffen"], "a": [{"t": "Was gehört?", "zu": "klopfen"}, {"t": "Fährt hier wieder etwas?", "zu": "faehrt"}, {"t": "Ich höre nichts.", "zu": ""}]},
	"faehrt": {"t": "Der Wagen da könnte. Der Strom reicht für drei Stationen, die Schienen auch. Alle fragen mich: Gus, wann fährst du endlich los? Und ich sage: Sobald der vor mir zurück ist.", "a": [{"t": "Der vor Ihnen?", "zu": "klopfen"}]},
	"klopfen": {"t": "Dreimal, Pause, dreimal. Jede Nacht, da aus dem Tunnel. Am dritten September 2049 stand ich hier am Signal, mit zweiundzwanzig. Der Zug war voll, zweihundertzwölf Leute, ich habe gezählt. Und ich habe auf Grün gestellt. Zehn Minuten später kam das Wasser.", "a": [{"t": "Und Sie glauben, das Klopfen …", "zu": "klopfen2"}]},
	"klopfen2": {"t": "Ich glaube gar nichts. Ich klopfe zurück. Jede Nacht, dreimal. Falls jemand wissen will, ob noch einer da ist. Hinein kann ich nicht. Am anderen Ende, hinter Reihe 34, liegen Kaimane auf dem Gitter, und wenn man hier am Holz rüttelt, kommen sie durch. Sie sind schneller, als ihr Bauch aussieht.", "do": ["quest:ny_linie6:1"], "a": [{"t": "Ich kümmere mich um die Kaimane.", "zu": ""}, {"t": "Wie wird man Kaimane los?", "zu": "kaimane"}]},
	"kaimane": {"t": "Mit Gewalt, sagen die Taucher. Mit Wurst, sagt Stavros vor der Bibliothek, aber der sagt das bei allem.", "a": [{"t": "Ich probiere etwas.", "zu": ""}]},
	"wieder": {"t": "Es hat gestern wieder geklopft. Ich habe geantwortet.", "a": [
		{"t": "Ich war im Tunnel. Lesen Sie. (Das Fahrtenbuch geben.)", "wenn": ["quest:ny_linie6:2", "hat:fahrtenbuch:1"], "zu": "buch"},
		{"t": "Die Kaimane sind weg.", "wenn": ["quest:ny_linie6:1", "kaimane_weg"], "zu": "frei"},
		{"t": "Was klopft da?", "wenn": ["quest:ny_linie6:0"], "zu": "klopfen"}, {"t": "Wie wird man Kaimane los?", "wenn": ["quest:ny_linie6:1", "!kaimane_weg"], "zu": "kaimane"}, {"t": "Bis nachher, Gus.", "zu": ""}]},
	"frei": {"t": "Weg? Dann könnte man … (Er schaut zum Tunnel und bleibt stehen, wo er steht.) Gehen Sie. Bitte. Ich sage Ihnen ehrlich, ich kann nicht. Ich habe achtundvierzig Jahre lang geübt, und ich kann es nicht.", "a": [{"t": "Ich gehe.", "zu": ""}]},
	"buch": {"t": "Das ist Mortons Schrift. »Signal am Rathaus gegen die Vorschrift lange auf Rot, Junge winkt, zeigt nach oben. Fahre langsam. Halt auf freier Strecke, Wasser voraus. Alle 212 Fahrgäste zu Fuß weiter, alle wohlauf. Der Mann am Signal hatte recht.« … Ich habe gewinkt. Das hatte ich vergessen. Ich habe erst gewinkt und dann gestellt.", "do": ["nimm:fahrtenbuch:1"], "a": [{"t": "Sie haben zweihundertzwölf Leute gerettet.", "zu": "buch2"}, {"t": "(Nichts sagen und stehen bleiben.)", "zu": "buch2"}]},
	"buch2": {"t": "(Er setzt die Mütze ab und wieder auf und wieder ab.) Alle wohlauf. Alle! Und was klopft dann?", "a": [{"t": "Halimas Hauptleitung. Jede Nacht, wenn der Druck steigt.", "zu": "rohr"}]},
	"rohr": {"t": "Ein Rohr. Ich habe achtundvierzig Jahre mit einem Rohr geredet. (Er lacht, bis er sich setzen muss.) Wissen Sie, es hat immer sehr höflich geantwortet. … Na gut. Dann ist ja der vor mir zurück.", "a": [
		{"t": "Dann fahren Sie. Ich gebe das Signal.", "zu": "fahrt"}, {"t": "Lassen Sie sich Zeit.", "zu": "zeit"}]},
	"fahrt": {"t": "Der Wagen ruckt, seufzt und rollt. Gus steht vorn, die Mütze gerade, und als er an dir vorbeifährt, hebt er die Hand. Du hebst sie auch. Drei Stationen weit. Als er zurückkommt, hat er elf Fahrgäste und kann nicht sprechen.", "do": ["set:ny_linie6_faehrt", "quest:ny_linie6:9", "tat:ny_linie6", "xp:320", "ruf:12", "nah:zehn:1", "ton:glocke"], "a": [{"t": "Zurückbleiben, bitte!", "zu": ""}]},
	"zeit": {"t": "Ja. Einen Abend noch. Ich will heute Nacht dreimal klopfen und mich verabschieden. Und morgen früh fahre ich, dann stehen Sie besser hinter der weißen Linie.", "do": ["set:ny_linie6_faehrt", "quest:ny_linie6:9", "tat:ny_linie6", "xp:300", "ruf:10"], "a": [{"t": "Hinter der weißen Linie. Verstanden.", "zu": ""}]},
	"danach": {"t": "Rathaus, Kanal, Ende. Rathaus, Kanal, Ende. Es ist eine kurze Strecke, aber die Leute steigen gern ein. Eine alte Dame hat gesagt, ihre Mutter sei auch einmal hier gefahren, bis auf freie Strecke. Sie habe einen Jungen winken sehen.", "a": [{"t": "Grüßen Sie das Rohr.", "zu": ""}]}},
"nd_tunnel": {
	"erst": {"t": "Bretter, kreuz und quer, jedes aus einem anderen Jahrzehnt. Dahinter ist es sehr dunkel und riecht nach Fluss. Etwas Schweres rutscht über Kies. Dann ist es still, auf eine Art, die zuhört.", "a": [{"t": "Dreimal klopfen.", "zu": "klopf"}, {"t": "Langsam rückwärts gehen.", "zu": ""}]},
	"klopf": {"t": "Klopf, klopf, klopf. Lange nichts. Dann, von weit hinten: klopf, klopf, klopf.", "do": ["einmal:ny_klopf:xp:20"], "a": [{"t": "…", "zu": ""}]},
	"offen": {"t": "Kein Rutschen mehr, kein Atmen. Zwei Bretter lassen sich zur Seite drehen. Du gehst zwischen den Schienen, bis das Licht des Bahnsteigs so klein ist wie eine Münze.", "a": [{"t": "Weitergehen.", "zu": "zug"}, {"t": "Später.", "zu": ""}]},
	"zug": {"t": "Der Zug steht mitten auf der Strecke, die Türen offen, ordentlich, alle auf derselben Seite. Er ist leer. Keine Knochen, kein Koffer, nur an einer Haltestange hängt ein Regenschirm. Neben dem Führerstand läuft ein dickes Rohr die Wand entlang. Es sagt: klopf, klopf, klopf. Auf dem Pult liegt ein Buch.", "do": ["gib:fahrtenbuch:1", "quest:ny_linie6:2", "xp:120"], "a": [{"t": "Den letzten Eintrag lesen. Dann noch einmal.", "zu": ""}]},
	"danach": {"t": "Der Tunnel ist nur noch ein Tunnel. Dreimal klopft es.", "a": [{"t": "Zurückklopfen, aus Höflichkeit.", "zu": ""}]}},
"nd_wagen": {
	"erst": {"t": "Ein einzelner Wagen, innen geputzt, die Sitze geflickt. Im Fenster hängt ein Schild: SOFORT. Darunter in kleinerer Schrift: sobald frei.", "a": [{"t": "Kurz hineinsetzen.", "zu": "sitz"}, {"t": "Weitergehen.", "zu": ""}]},
	"sitz": {"t": "Du sitzt. Es ist der stillste Wagen der Welt. Irgendwann merkst du, dass du dich festhältst.", "do": ["einmal:ny_wagen:xp:15"], "a": [{"t": "Aussteigen.", "zu": ""}]},
	"faehrt": {"t": "Die Türen stehen offen, die Lampen brennen, auf jedem zweiten Sitz liegt eine Morgenausgabe oder ein Handschuh. Gus wartet auf dich, er würde es nur nie zugeben.", "a": [
		{"t": "Eine Runde mitfahren.", "zu": "runde"}, {"t": "Nächster Zug.", "zu": ""}]},
	"runde": {"t": "Rathaus, Kanal, Ende. Im Tunnel wird es dunkel, und alle Fahrgäste schauen aneinander vorbei, wie es sich gehört. Es ist das Gewöhnlichste, was dir seit Jahren passiert ist.", "do": ["ruhe", "einmal:ny_runde:xp:60"], "a": [{"t": "Aussteigen, bitte.", "zu": ""}]}},

"stavros": {
	"erst": {"t": "Wurst! Heiß! Echt! Na ja, zwei von drei. Ich bin Stavros, das ist mein Wagen, das ist meine Ecke. Vance will Miete für die Ecke. Ich habe ihm eine Wurst gegeben. Er hat bezahlt.", "do": ["set:stavros_getroffen"], "a": [
		{"t": "Zeig mal, was du hast.", "zu": "", "do": ["laden:stavros"]}, {"t": "Mögen Kaimane Wurst?", "wenn": ["quest:ny_linie6:1", "!kaimane_weg"], "zu": "kaiman"}, {"t": "Später.", "zu": ""}]},
	"kaiman": {"t": "Kaimane? Kaimane sind meine besten Kunden! Die zahlen nur nie. Pass auf: fünf Würste, viel Senf, und dann ziehst du sie an der Schnur hinter dir her bis zum Wasser. Bis zum großen Fluss, nicht bis zur Pfütze. Da haben sie Platz und Fisch und sind weg. Fünf Würste. Nicht vier. Bei vier werden sie traurig, und dann beißen sie.", "do": ["set:ny_wurst_rat"], "a": [
		{"t": "Hier sind fünf Würste. Zeig mir den Knoten.", "wenn": ["hat:wurst:5"], "zu": "locken"}, {"t": "Zeig mal, was du hast.", "zu": "", "do": ["laden:stavros"]}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"locken": {"t": "Stavros knotet. Ihr geht zusammen, er vorn, du hinten, was du erst unterwegs unfair findest. Am Gitter hebt sich ein Kopf, dann noch einer, dann noch einer. Zwanzig Minuten später schwimmen drei Kaimane den East River hinunter, der mittlere mit einer Schnur im Maul und einem Ausdruck großer Zufriedenheit.", "do": ["nimm:wurst:5", "set:kaimane_weg", "xp:200", "ruf:8", "zeit:1"], "a": [{"t": "Das hat funktioniert!", "zu": "locken2"}]},
	"locken2": {"t": "Natürlich hat es funktioniert! (Er setzt sich auf den Bordstein.) Ich habe das noch nie gemacht.", "a": [{"t": "Nie?!", "zu": ""}]},
	"wieder": {"t": "Wurst! Heiß! Ah, du bist es. Wurst. Heiß.", "a": [
		{"t": "Mögen Kaimane Wurst?", "wenn": ["quest:ny_linie6:1", "!kaimane_weg", "!ny_wurst_rat"], "zu": "kaiman"},
		{"t": "Fünf Würste für die Kaimane. Zeig mir den Knoten.", "wenn": ["ny_wurst_rat", "!kaimane_weg", "hat:wurst:5"], "zu": "locken"},
		{"t": "Zeig mal, was du hast.", "zu": "", "do": ["laden:stavros"]}, {"t": "Bis später.", "zu": ""}]}},

"ruth": {
	"erst": {"t": "(Sehr leise.) Guten Tag. Bitte die Füße abtreten, bitte nicht mit nassen Fingern blättern, bitte nicht laut lesen, was nicht laut gedruckt ist. Abernathy. Womit kann ich helfen?", "do": ["set:ruth_getroffen"], "a": [
		{"t": "(Leise.) Was gibt es hier zu lesen?", "zu": "lesen"}, {"t": "Haben Sie das echte Grundbuch?", "zu": "grundbuch"}, {"t": "(Leise.) Ich sehe mich um.", "zu": ""}]},
	"lesen": {"t": "Einundvierzigtausendzweihundertsechs Bände. Als das Wasser kam, haben wir sie nach oben getragen, eine Kette von Leuten, vom Erdgeschoss bis aufs Dach. Keiner hat gefragt, warum gerade Bücher. Einer hat gefragt, ob er seins kurz fertig lesen darf. Ich habe Ja gesagt.", "a": [{"t": "Und alle sind noch da?", "zu": "fehlt"}, {"t": "Danke.", "zu": ""}]},
	"grundbuch": {"t": "Selbstverständlich. Das Original. Was der Herr von der Börse hat, sind Abschriften mit Fantasie. Ausleihen kann ich es Ihnen nicht. Nicht, solange der Bestand unvollständig ist. Wo kämen wir hin.", "a": [{"t": "Was fehlt denn?", "zu": "fehlt"}]},
	"fehlt": {"t": "Drei. Fällig am dritten September 2049. »Eier für Eilige«: Marchetti, Diner. »Echt oder falsch?«: Katz, Pfandhaus. »Wie Wasser denkt«: Brandt, Wasserwerk, das war die Mutter. Ich weiß genau, wo sie sind. Ich gehe jeden Freitag vorbei und sehe die Leute an. Sie verstecken sich unter der Theke.", "do": ["quest:ny_leih:1"], "a": [{"t": "Ich hole sie zurück.", "zu": ""}, {"t": "Wie hoch ist die Gebühr?", "zu": "gebuehr"}]},
	"gebuehr": {"t": "Zwei Cent am Tag. Das sind inzwischen dreihunderteinundfünfzig Watt pro Buch. Aber sagen Sie es ihnen nicht gleich. Sonst sehen wir sie nie wieder. Die Bücher, meine ich.", "a": [{"t": "Ich hole sie.", "zu": ""}]},
	"wieder": {"t": "(Sie legt den Finger an die Lippen, bevor du etwas gesagt hast.)", "a": [
		{"t": "(Leise.) Alle drei. Bitte sehr.", "wenn": ["quest:ny_leih:1", "hat:leih_koch:1", "hat:leih_falsch:1", "hat:leih_wasser:1"], "zu": "alle"},
		{"t": "(Leise.) Es tut mir leid, nicht alle haben es geschafft.", "wenn": ["quest:ny_leih:1", "ny_leih_a", "ny_leih_b", "ny_leih_c", "ny_leih_luege"], "zu": "luege"},
		{"t": "Was fehlt denn?", "wenn": ["quest:ny_leih:0"], "zu": "fehlt"}, {"t": "Wie hoch ist die Gebühr?", "wenn": ["quest:ny_leih:1"], "zu": "gebuehr"}, {"t": "(Auf Zehenspitzen gehen.)", "zu": ""}]},
	"alle": {"t": "(Sie nimmt eins nach dem anderen, klappt den Deckel auf, setzt den Stempel. Dreimal klack. Dann stellt sie die Bücher ins Regal, und da sind drei Lücken, genau so breit, seit achtundvierzig Jahren frei gehalten.) … So. (Sie holt ein Taschentuch aus dem Ärmel.) Und jetzt die Gebühr.", "do": ["nimm:leih_koch:1", "nimm:leih_falsch:1", "nimm:leih_wasser:1"], "a": [
		{"t": "Vielleicht könnten Sie die Gebühr erlassen.", "zu": "gnade"}, {"t": "Drei mal dreihunderteinundfünfzig. Ich treibe sie ein.", "zu": "streng"}]},
	"gnade": {"t": "Erlassen? (Pause.) Es gibt da einen Paragrafen. »Bei höherer Gewalt.« Ich habe ihn nie angewandt, weil jeder glaubt, bei ihm sei die Gewalt höher gewesen. Aber ein Meteorit … ja. Ja, ich denke, das geht durch. Hier. Das Grundbuch. Leihfrist: bis auf Weiteres.", "do": ["gib:grundbuch:1", "set:ny_leih_gnade", "quest:ny_leih:9", "xp:260", "ruf:8"], "a": [{"t": "(Sehr leise.) Danke.", "zu": ""}]},
	"streng": {"t": "Eintreiben. (Sie überlegt und sieht dabei zum ersten Mal müde aus.) Ich habe die ganze Zeit gedacht, dass ich mich darauf freue. Lassen Sie es gut sein. Sagen Sie ihnen, sie sollen freitags herkommen und vorlesen, bis es abgegolten ist. Laut. Hier das Grundbuch.", "do": ["gib:grundbuch:1", "set:ny_leih_streng", "quest:ny_leih:9", "xp:260", "ruf:5"], "a": [{"t": "Laut, in der Bibliothek?", "zu": ""}]},
	"luege": {"t": "(Sie sieht dich lange an.) Abgebrannt. Im einzigen Haus der Stadt, das achtundvierzig Jahre unter Wasser stand. (Sie macht einen sehr kleinen Strich in ein sehr großes Buch.) Ich weiß, warum Sie das sagen. Es ist freundlich, und es ist falsch, und ich hebe mir das für Sie auf. Das Grundbuch lese ich Ihnen vor. Ausleihen tue ich es Ihnen nicht.", "do": ["quest:ny_leih:9", "set:ny_leih_halb", "xp:120", "ruf:-2"], "a": [{"t": "Das habe ich verdient.", "zu": "luege2"}]},
	"luege2": {"t": "»Die Straßen, das Ufer und alles, was über den Dächern ist, gehört niemandem und darf darum von allen benutzt werden.« Sie können es ja weitersagen. Ohne Beweis klingt es allerdings nur schön.", "a": [{"t": "Das ist schon etwas.", "zu": ""}]},
	"danach": {"t": "(Leise.) Seit der Bestand vollständig ist, schlafe ich schlecht. Es ist so still. Ich glaube, ich fange an, neue zu bestellen. Bei Leuten, die welche schreiben. Haben Sie schon einmal darüber nachgedacht?", "a": [{"t": "Über ein Buch?", "zu": "schreiben"}, {"t": "(Leise.) Auf Wiedersehen.", "zu": ""}]},
	"schreiben": {"t": "Sie sind in einem Flugboot um die Welt gereist, um den Himmel aufzumachen, und reden mit jedem. Schreiben Sie es auf. Ich halte einen Platz frei. (Sie zeigt auf eine Lücke im Regal. Sie ist ungefähr einen Daumen breit.) Es muss nicht dick sein.", "do": ["einmal:ny_schreiben:xp:60"], "a": [{"t": "Ich überlege es mir.", "zu": ""}]}},
"nd_kartei": {
	"erst": {"t": "Vierzig Schubladen voller Karten. Jede Karte ein Buch, jede Zeile ein Mensch, der es gelesen hat. Bei »Wie Wasser denkt« steht zuletzt: Brandt. Daneben, mit Bleistift: nett, tropft.", "a": [
		{"t": "Unter »Himmel« nachsehen.", "zu": "himmel"}, {"t": "Unter »Vance« nachsehen.", "zu": "vance"}, {"t": "Zuschieben.", "zu": ""}]},
	"himmel": {"t": "»Himmel, siehe auch: Wetter, Glaube, Eigentum.«", "do": ["einmal:ny_kartei:xp:15"], "a": [{"t": "Unter »Vance« nachsehen.", "zu": "vance"}, {"t": "Zuschieben.", "zu": ""}]},
	"vance": {"t": "»Vance, S., geboren 2041. Entliehen: Der kleine Kaufmann, ein Spiel. Zurückgegeben: ja. Vollständig: nein, es fehlt das Geld.«", "a": [{"t": "Unter »Himmel« nachsehen.", "zu": "himmel"}, {"t": "Zuschieben.", "zu": ""}]}},

"benny": {
	"erst": {"t": "Nicht anfassen, nicht atmen, nicht sagen, dass es Ihrer Großmutter gehört hat, das sagt jeder. Katz. Ich leihe Geld auf Dinge und Dinge auf Geld. Was haben wir denn da? … Nichts? Auch das nehme ich, aber darauf gibt es wenig.", "do": ["set:benny_getroffen"], "a": [
		{"t": "Ich möchte etwas kaufen.", "zu": "", "do": ["laden:benny"]}, {"t": "Die Trompete da. Wem gehört die?", "wenn": ["!ab:ny_blau:2"], "zu": "trompete"}, {"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_b"], "zu": "buch"}, {"t": "Ich atme draußen.", "zu": ""}]},
	"trompete": {"t": "Die ist nicht … also sie ist zu verkaufen, natürlich, hier ist alles zu verkaufen. Hundertvierzig. Gehört einem Earl Whitlock. Er kommt jeden Tag um vier und schaut sie an. Ich mache dann immer gerade Tee. Zwei Tassen, aus Versehen.", "do": ["quest:ny_blau:1"], "a": [
		{"t": "Hundertvierzig Watt. Hier.", "wenn": ["geld:140"], "zu": "kauf"},
		{"t": "Sie haben Angst, dass er nicht mehr kommt, wenn er sie hat.", "probe": ["reden", 46], "zu": "angst", "nein": "angst_nein"},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"kauf": {"t": "Hundertvierzig. (Er zählt sehr langsam, zweimal.) Da ist sie. Sagen Sie ihm … nein. Sagen Sie ihm nichts. Um vier wird es hier dann wohl ruhig sein.", "do": ["geld:-140", "gib:trompete:1", "quest:ny_blau:2", "xp:80"], "a": [{"t": "Kommen Sie doch mit. Er spielt sicher heute Abend.", "zu": "mit"}, {"t": "Danke.", "zu": ""}]},
	"mit": {"t": "Ich? Unter die Leute? Wer soll denn auf das alles hier aufpassen? … Man könnte abschließen. Ich habe vierhundert Schlösser. Ich könnte eins davon benutzen.", "do": ["set:ny_benny_mit"], "a": [{"t": "Bis heute Abend, Herr Katz.", "zu": ""}]},
	"angst_nein": {"t": "Angst? Ich? Ich bin Geschäftsmann. Hundertvierzig. (Er rührt in einer Tasse, in der nichts ist.)", "a": [{"t": "Hundertvierzig. Hier.", "wenn": ["geld:140"], "zu": "kauf"}, {"t": "Ich komme wieder.", "zu": ""}]},
	"angst": {"t": "(Er nimmt die Lupe ab. Ohne sie sieht er aus wie jemand anders.) Es kommen viele Leute hierher. Alle an ihrem schlechtesten Tag. Er ist der Einzige, der kommt und fragt, wie es mir geht. Wenn er sie wiederhat, warum sollte er dann noch …", "a": [{"t": "Weil er nicht wegen der Trompete fragt.", "zu": "angst2"}]},
	"angst2": {"t": "… Nehmen Sie sie. Nehmen Sie sie, bevor ich nachrechne. Und sagen Sie ihm, er schuldet mir hundertvierzig, zahlbar in Liedern, und ich komme sie persönlich abholen. Heute. Um acht. Ich ziehe die gute Weste an.", "do": ["gib:trompete:1", "set:ny_benny_mit", "quest:ny_blau:2", "xp:160", "ruf:4"], "a": [{"t": "Die gute Weste. Richte ich aus.", "zu": ""}]},
	"buch": {"t": "Welches Buch? Ach, DIESES Buch. »Echt oder falsch«. Ich wollte es zurückbringen, aber dann stand auf Seite zwölf, woran man einen gefälschten Bibliotheksstempel erkennt, und da habe ich gesehen, dass unserer … egal. Was bieten Sie?", "a": [
		{"t": "Nichts. Es gehört Ihnen nicht.", "zu": "buch2"}, {"t": "Ein Tauschgeschäft: eine alte Münze.", "wenn": ["hat:muenze:1"], "zu": "buch3"}, {"t": "Behalten Sie es. Ich sage, es ist abgebrannt.", "zu": "buch_nein"}]},
	"buch2": {"t": "Das ist ein starkes Argument. Das höre ich hier selten. Da. Aber die Eselsohren sind von mir, die nimmt sie mir nicht weg.", "do": ["gib:leih_falsch:1", "set:ny_leih_b", "xp:40"], "a": [{"t": "Die bleiben drin.", "zu": ""}]},
	"buch3": {"t": "Eine Münze für ein Buch, das mir nicht gehört. (Er beißt darauf.) Echt! Es war mir ein Vergnügen. So soll Handel sein: Beide haben ein schlechtes Gewissen.", "do": ["nimm:muenze:1", "gib:leih_falsch:1", "set:ny_leih_b", "xp:50"], "a": [{"t": "Bis zum nächsten Mal.", "zu": ""}]},
	"buch_nein": {"t": "Abgebrannt. Das ist die älteste Geschichte der Welt, ich höre sie dreimal die Woche. Aber noch nie zu meinen Gunsten! Hier, eine Kleinigkeit. Unter Fachleuten.", "do": ["set:ny_leih_b", "set:ny_leih_luege", "geld:30", "xp:15"], "a": [{"t": "Abgebrannt.", "zu": ""}]},
	"wieder": {"t": "Sie schon wieder. Ich habe Ihnen einen guten Preis gemerkt. Ich weiß nur nicht mehr, für was.", "a": [
		{"t": "Ich möchte etwas kaufen.", "zu": "", "do": ["laden:benny"]}, {"t": "Reden wir über die Trompete.", "wenn": ["!ab:ny_blau:2"], "zu": "trompete"}, {"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_b"], "zu": "buch"}, {"t": "Bis später.", "zu": ""}]},
	"danach": {"t": "Um vier war er da. Ohne Trompete im Schaufenster, einfach so. Er hat gefragt, wie es mir geht. Ich musste erst nachsehen.", "a": [
		{"t": "Ich möchte etwas kaufen.", "zu": "", "do": ["laden:benny"]}, {"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_b"], "zu": "buch"}, {"t": "Und, wie geht es Ihnen?", "zu": ""}]}},
"nd_trompete": {
	"erst": {"t": "Hinter dem Gitter liegt eine Trompete auf blauem Samt. Sie ist verbeult und blank geputzt, jeden Tag, das sieht man. Am Ventil hängt ein Schild: 140 Watt. Die Zahl ist schon oft durchgestrichen und wieder hingeschrieben worden.", "a": [
		{"t": "Durch das Gitter greifen, während Benny Tee macht.", "wenn": ["!ab:ny_blau:2"], "probe": ["schleichen", 58], "zu": "klau", "nein": "klau_nein"}, {"t": "Weitergehen.", "zu": ""}]},
	"klau": {"t": "Zwei Finger, ein Haken, ein sehr langer Atemzug. Als du dich umdrehst, steht Benny da, mit zwei Tassen. Er sieht auf die leere Stelle. Er sagt nichts. Er stellt eine Tasse zurück.", "do": ["gib:trompete:1", "quest:ny_blau:2", "set:ny_blau_klau", "xp:60", "ruf:-5"], "a": [{"t": "(Gehen.)", "zu": ""}]},
	"klau_nein": {"t": "Das Gitter klingelt. Jeder einzelne Stab hat einen eigenen Ton. »Das ist auch ein Instrument«, sagt Benny, ohne sich umzudrehen.", "a": [{"t": "Sehr schön gestimmt.", "zu": ""}]},
	"danach": {"t": "Blauer Samt mit einem Abdruck in Form einer Trompete.", "a": [{"t": "Weitergehen.", "zu": ""}]}},

"earl": {
	"erst": {"t": "Setz dich, setz dich. Kostet nichts, hier spielt ja keiner. Earl Whitlock. Früher hat man auf der Brücke angehalten, wenn ich unten Luft geholt habe. Nur Luft geholt!", "do": ["set:earl_getroffen"], "a": [
		{"t": "Warum spielen Sie nicht?", "zu": "warum"}, {"t": "Was trinkt man hier?", "zu": "trinkt"}, {"t": "Ich höre einfach der Stille zu.", "zu": ""}]},
	"trinkt": {"t": "Wasser mit Eis. Das Eis kommt von nebenan, aus dem dritten Bogen. Wenn du lange genug hineinsiehst, ist es Musik. Kein Witz. Na gut, ein Witz.", "a": [{"t": "Warum spielen Sie nicht?", "zu": "warum"}, {"t": "Prost.", "zu": ""}]},
	"warum": {"t": "Weil meine Trompete bei Benny Katz im Fenster liegt. Der Winter war lang, die Miete war dreimal fällig, wie bei allen. Hundertvierzig Watt. Ich gehe jeden Tag um vier hin und sage ihr Guten Tag. Benny macht dann Tee. Der Mann ist der einsamste Mensch in Manhattan und weiß es nicht.", "do": ["quest:ny_blau:1"], "a": [{"t": "Ich rede mit ihm.", "zu": ""}, {"t": "Das tut mir leid.", "zu": ""}]},
	"wieder": {"t": "Hörst du das? Eben. Nichts. In B-Dur.", "a": [
		{"t": "Hier. Sie hat Sie vermisst. (Die Trompete geben.)", "wenn": ["quest:ny_blau:2", "hat:trompete:1"], "zu": "da"}, {"t": "Warum spielen Sie nicht?", "wenn": ["quest:ny_blau:0"], "zu": "warum"}, {"t": "Was trinkt man hier?", "zu": "trinkt"}, {"t": "Bis später.", "zu": ""}]},
	"da": {"t": "(Er nimmt sie nicht gleich. Er wischt sich erst die Hände an der Hose ab.) Hallo, altes Mädchen. … Hat Benny sie dir gegeben?", "do": ["nimm:trompete:1"], "a": [
		{"t": "Er kommt um acht. In der guten Weste.", "wenn": ["ny_benny_mit"], "zu": "gut"},
		{"t": "Sie gehört wieder Ihnen, das ist die Hauptsache.", "zu": "gekauft"},
		{"t": "Nicht direkt gegeben.", "wenn": ["ny_blau_klau"], "zu": "geklaut"}]},
	"gut": {"t": "In der guten Weste! Er hat eine gute Weste! (Er lacht, und dann setzt er an.) Um acht ist der Bogen voll. Es fängt ganz unten an, ein einziger Ton, den man erst für die Brücke hält. In der ersten Reihe sitzt Benny Katz und hört mit offenem Mund, dass ihm niemand etwas schuldet.", "do": ["set:ny_blau_gut", "quest:ny_blau:9", "xp:260", "ruf:10", "ton:glocke"], "a": [{"t": "(Die Augen zumachen.)", "zu": ""}]},
	"gekauft": {"t": "Einfach so? Für einen alten Mann mit einem leeren Glas? Dann hör wenigstens zu. (Es fängt ganz unten an, ein einziger Ton, den man erst für die Brücke hält.) … Morgen um vier gehe ich trotzdem zu Benny. Einer muss ihm ja den Tee trinken.", "do": ["set:ny_blau_gut", "quest:ny_blau:9", "xp:220", "ruf:8"], "a": [{"t": "(Die Augen zumachen.)", "zu": ""}]},
	"geklaut": {"t": "(Er lässt sie sinken.) Junge Leute. Ihr denkt immer, es geht um das Ding. … Ich bringe sie ihm zurück. Und dann reden wir, er und ich. Das hätten wir längst tun sollen. Trotzdem danke. Es war schön, sie zu halten.", "do": ["quest:ny_blau:9", "xp:80", "ruf:-3"], "a": [{"t": "Das wollte ich nicht.", "zu": ""}]},
	"danach": {"t": "Heute Abend spielen wir »Rücksicht auf Verluste«. Das habe ich selbst geschrieben, für Benny. Er singt mit. Sag ihm bitte nicht, wie das klingt.", "a": [{"t": "Spielen Sie etwas.", "zu": "lied"}, {"t": "Bis heute Abend.", "zu": ""}]},
	"lied": {"t": "Er spielt etwas Langsames. Ein Glas hört auf zu klirren. Oben auf der Brücke bleibt jemand stehen, man hört es an den Schritten.", "do": ["ruhe", "einmal:ny_lied:xp:40", "nah:kira:1"], "a": [{"t": "(Sitzen bleiben, bis es aus ist.)", "zu": ""}]}},

"halima": {
	"erst": {"t": "Hörst du das Rauschen? Gut, nicht? Schlecht ist, wenn es still ist. Halima Brandt, Wasserwerk. Ich drücke den Fluss durch vier Filter und dann aufs Dach. Den Rest macht die Schwerkraft, die arbeitet umsonst.", "do": ["set:halima_getroffen"], "a": [
		{"t": "Wer bekommt das Wasser?", "zu": "wasser"}, {"t": "Nachts klopft es im Tunnel. Sind Sie das?", "wenn": ["ab:ny_linie6:1"], "zu": "klopfen"}, {"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_c"], "zu": "buch"}, {"t": "Rauschen Sie weiter.", "zu": ""}]},
	"klopfen": {"t": "Das ist die Hauptleitung. Um Mitternacht gebe ich Druck, dann schlägt sie dreimal an und dreimal nach. Im Tunnel klingt das bestimmt gruselig. Einmal hat sie ein Echo gehabt. Seitdem jede Nacht. Ich dachte, das liegt an den Schellen.", "do": ["set:ny_rohr"], "a": [{"t": "Das Echo heißt Gus.", "zu": ""}]},
	"wasser": {"t": "Das ist genau das Elend. Früher standen auf jedem Dach Tanks, und alle waren voll. Heute habe ich Druck für einen großen. Einen! Reihe 34 schickt mir Kinder mit Eimern. Lou schickt mir Kaffee. Und Vance schickt mir einen Umschlag, für seinen Springbrunnen. Ich kann das nicht mehr entscheiden. Mach du es.", "do": ["quest:ny_wasser:1"], "a": [
		{"t": "Und mit einer stärkeren Pumpe?", "zu": "pumpe"}, {"t": "Ich sehe mir die Ventile an.", "zu": ""}]},
	"pumpe": {"t": "Die alte Dachpumpe, Nummer zwei, die große da. Die hat mal das ganze Viertel geschafft. Lagerschaden. Man bräuchte ruhige Hände, etwas Schrott und zwei Stunden, in denen einem keiner Kaffee bringt.", "a": [{"t": "Ich sehe sie mir an.", "zu": ""}]},
	"buch": {"t": "»Wie Wasser denkt.« Das hat meine Mutter ausgeliehen. Es lag aufgeschlagen auf dem Tisch, als sie an dem Morgen los ist, um die Schieber zuzudrehen. Alle zu. Darum gibt es das Viertel noch. Es liegt immer noch aufgeschlagen da. Seite einundneunzig.", "a": [
		{"t": "Ruth würde es sicher noch einmal ausleihen. Auf Ihren Namen.", "zu": "buch_ja"}, {"t": "Lassen Sie es liegen. Ich sage, es ist abgebrannt.", "zu": "buch_nein"}]},
	"buch_ja": {"t": "Auf meinen Namen. … Weißt du, ich habe es nie umgeblättert. Als ob sie dann nicht mehr zurückfindet. (Sie liest Seite einundneunzig, laut, und dann blättert sie um.) Es geht noch weiter. Natürlich geht es noch weiter. Hier. Nimm es mit.", "do": ["gib:leih_wasser:1", "set:ny_leih_c", "xp:70"], "a": [{"t": "Ich passe darauf auf.", "zu": ""}]},
	"buch_nein": {"t": "Abgebrannt, im Wasserwerk. Das glaubt dir Ruth Abernathy nie. … Aber danke.", "do": ["set:ny_leih_c", "set:ny_leih_luege", "xp:20"], "a": [{"t": "Ich probiere es.", "zu": ""}]},
	"wieder": {"t": "Es rauscht. Alles gut.", "a": [
		{"t": "Wer bekommt das Wasser?", "wenn": ["quest:ny_wasser:0"], "zu": "wasser"}, {"t": "Und mit einer stärkeren Pumpe?", "wenn": ["quest:ny_wasser:1"], "zu": "pumpe"},
		{"t": "Nachts klopft es im Tunnel. Sind Sie das?", "wenn": ["ab:ny_linie6:1", "!ny_rohr"], "zu": "klopfen"}, {"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_c"], "zu": "buch"}, {"t": "Weiter so.", "zu": ""}]},
	"danach": {"t": "Entschieden ist entschieden, und das Wasser ist unterwegs. Weißt du, was das Schöne an Wasser ist? Es will immer nach unten, und wenn man es nett bittet, geht es trotzdem hinauf.", "a": [
		{"t": "Nachts klopft es im Tunnel. Sind Sie das?", "wenn": ["ab:ny_linie6:1", "!ny_rohr"], "zu": "klopfen"}, {"t": "Ruth Abernathy vermisst ein Buch.", "wenn": ["quest:ny_leih:1", "!ny_leih_c"], "zu": "buch"}, {"t": "Bis bald.", "zu": ""}]}},
"nd_ventile": {
	"erst": {"t": "Drei Tanks, sieben Ventile, ein Kessel, der seufzt. An jedem Handrad hängt ein Schild, und jedes Schild ist ein Vorname. Das große Rad heißt Mama.", "a": [{"t": "Finger weg.", "zu": ""}]},
	"wahl": {"t": "Druck für einen Tank. Auf den Schildern steht heute: REIHE 34. LOU. HERR VANCE (BEZAHLT). Daneben steht stumm die alte Pumpe Nummer zwei.", "a": [
		{"t": "Die alte Pumpe zerlegen und neu lagern. (2 Schrott)", "wenn": ["hat:schrott:2"], "probe": ["mechanik", 56], "zu": "alle", "nein": "pumpe_nein"},
		{"t": "Reihe 34 aufdrehen.", "zu": "reihe"}, {"t": "Lou aufdrehen.", "zu": "lou"}, {"t": "Vance aufdrehen und den Umschlag nehmen. (180 Watt)", "zu": "vance"}, {"t": "Noch nicht.", "zu": ""}]},
	"pumpe_nein": {"t": "Du bekommst sie auf. Du bekommst sie auch wieder zu. Dazwischen hast du ein Teil übrig, und Halima hat es gesehen.", "a": [{"t": "Das gehört so.", "zu": ""}]},
	"alle": {"t": "Es dauert zwei Stunden, und einmal rollt eine Kugel unter den Kessel. Dann hustet Nummer zwei Rost, schüttelt sich und zieht an. Oben auf den Dächern fängt es an zu trommeln, erst auf einem, dann auf dreien, dann überall. Halima hält beide Hände an das große Rad. »Hörst du das, Mama?«", "do": ["nimm:schrott:2", "set:ny_wasser_alle", "quest:ny_wasser:9", "tat:ny_wasser_alle", "xp:320", "ruf:14", "gib:wasser:4"], "a": [{"t": "(Dem Trommeln zuhören.)", "zu": ""}]},
	"reihe": {"t": "Das Rad dreht sich schwer, dann leicht. Weit weg, auf einem schiefen Dach, beginnt es zu gluckern. Nach einer Weile kommt ein Kind mit einem leeren Eimer, stellt ihn ab und sagt: »Den brauchen wir nicht mehr.«", "do": ["set:ny_wasser_reihe", "quest:ny_wasser:9", "xp:200", "ruf:9"], "a": [{"t": "Behaltet ihn trotzdem.", "zu": ""}]},
	"lou": {"t": "Das Rad dreht sich. Eine Stunde später riecht die ganze Water Street nach frischem Kaffee, und Lou hat ein Schild ins Fenster gestellt: HEUTE GESPÜLT.", "do": ["set:ny_wasser_diner", "quest:ny_wasser:9", "xp:180", "ruf:6", "gib:brot:2"], "a": [{"t": "Endlich.", "zu": ""}]},
	"vance": {"t": "Das Rad dreht sich genauso leicht wie die anderen, das ist das Erstaunliche. Im Foyer der Obergeschoss AG springt ein Brunnen an. Drei Leute bleiben davor stehen und halten heimlich ihre Flaschen darunter.", "do": ["set:ny_wasser_vance", "quest:ny_wasser:9", "geld:180", "xp:70", "ruf:-9"], "a": [{"t": "Bezahlt ist bezahlt.", "zu": ""}]},
	"danach": {"t": "Es rauscht. An dem Rad, das du gedreht hast, hängt jetzt ein neues Schild. Darauf steht dein Name.", "a": [{"t": "Einmal streicheln.", "zu": ""}]}},

"nd_trommel": {"erst": {"t": "Ein Schlagzeug mit einer Radkappe als Becken. Auf der großen Trommel steht BLAUE STUNDE, darunter: bitte nicht vor zehn.", "a": [{"t": "Einmal ganz leise.", "zu": "leise"}, {"t": "Weitergehen.", "zu": ""}]},
	"leise": {"t": "Es war nicht leise. Drei Leute nicken anerkennend, einer bestellt dir ein Wasser.", "do": ["einmal:ny_trommel:gib:wasser:1"], "a": [{"t": "Verbeugen.", "zu": ""}]}},
"nd_becken": {"erst": {"t": "Ein viereckiges Loch im Boden, darin schwarzes Wasser. Eine Leiter führt hinunter, eine Leine auch. An der Wand steht: WER UNTEN WAR, SCHREIBT SICH EIN. Dreihundertelf Namen, und hinter jedem ein Haken fürs Wiederkommen. Hinter vieren ist keiner.", "a": [{"t": "Den Namen ohne Haken zunicken.", "zu": ""}]}},
"nd_eis": {"erst": {"t": "Der größte Eisblock im Keller, Nummer 9, unverkäuflich. Tief drin ist etwas Flaches, Rundes eingeschlossen. Es hat acht Ecken aus Salami.", "a": [{"t": "Genauer hinsehen.", "zu": "sehen"}, {"t": "Weitergehen.", "zu": ""}]},
	"sehen": {"t": "Eine Pizza, bestellt am dritten September 2049. Der Zettel ist lesbar: »Bitte beeilen, haben Hunger, Eiskeller, dritter Bogen.« Sie wurde geliefert. Es hat sie nur keiner mehr geöffnet. Darunter hat jemand in das Eis geritzt: Für wenn es wieder warm wird.", "do": ["set:ny_eis", "xp:40"], "a": [{"t": "Guten Appetit, irgendwann.", "zu": ""}]},
	"danach": {"t": "Die Pizza wartet. Sie ist sehr geduldig.", "a": [{"t": "Bald vielleicht.", "zu": ""}]}},
"nd_modell": {"erst": {"t": "Ein Modell von Turm Fünf, fünfzig Etagen, mit winzigen Bäumen auf dem Dach. In jedem Fenster klebt ein roter Punkt für VERKAUFT. In manchen kleben drei.", "a": [
		{"t": "In die Lobby schauen.", "zu": "lobby"}, {"t": "Weitergehen.", "zu": ""}]},
	"lobby": {"t": "In der Lobby stehen Figürchen: ein Mann mit goldenem Helm, eine Familie, ein Hund. Der Boden ist aus Pappe. Darunter ist nichts. Man hätte es wissen können.", "do": ["einmal:ny_modell:xp:30"], "a": [{"t": "Den Hund geradestellen.", "zu": ""}]}},
"nd_tresor": {"erst": {"t": "Eine runde Tür, dick wie ein Bett lang ist. Sie steht offen. Innen sind Striche an die Wand geritzt, vier Tage lang, und dazwischen Namen. Einundsechzig Leute haben hier den Einschlag überlebt. Der letzte Strich ist länger als die anderen und führt zur Tür hinaus.", "a": [
		{"t": "Die Namen lesen. Alle.", "zu": "lesen"}, {"t": "Weitergehen.", "zu": ""}]},
	"lesen": {"t": "Okoro, dreimal. Marchetti. Katz. Brandt steht nicht da. Ganz unten, in Kinderschrift: »S. Vance, 8 Jahre, hat allen Platz gemacht.« Der Satz ist unterstrichen, von einer anderen Hand.", "do": ["set:ny_tresor", "xp:50"], "a": [{"t": "Noch einmal lesen.", "zu": ""}]},
	"danach": {"t": "Einundsechzig Namen. Wenn man zusammenrückt, passen vierhundert hinein. Jemand hat angefangen, mit Kreide Plätze einzuzeichnen.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"nd_deli": {"erst": {"t": "Hinter der Theke steht niemand. Auf der Kasse sitzt eine schwarze Katze und sieht dich an. Neben ihr ein Schild: PREISE SIEHE ZETTEL. GELD IN DIE DOSE. SIE ZÄHLT MIT.", "a": [
		{"t": "Einkaufen.", "zu": "", "do": ["laden:katze"]}, {"t": "Nichts nehmen und trotzdem nervös sein.", "zu": ""}]}},
"nd_katze": {"erst": {"t": "Auf dem Schild an ihrem Hals steht: BEREICHSLEITUNG. Sie legt eine Pfote auf deine Hand. Es fühlt sich an wie ein Vorstellungsgespräch.", "a": [{"t": "Hinter dem linken Ohr.", "zu": "links"}, {"t": "Unter dem Kinn.", "zu": "kinn"}, {"t": "Lieber nicht.", "zu": ""}]},
	"links": {"t": "Falsches Ohr. Sie nimmt es zur Kenntnis.", "a": [{"t": "Unter dem Kinn.", "zu": "kinn"}, {"t": "Verzeihung.", "zu": ""}]},
	"kinn": {"t": "Sie schließt die Augen. Der ganze Laden schnurrt mit, das sind wahrscheinlich die Kühlschränke. Als du gehen willst, schiebt sie dir etwas zu.", "do": ["set:ny_katze", "gib:tran:1", "xp:30"], "a": [{"t": "Danke, Chefin.", "zu": ""}]},
	"danach": {"t": "Sie blinzelt langsam. Du bist eingestellt.", "a": [{"t": "Zurückblinzeln.", "zu": ""}]}},
"nd_box": {"erst": {"t": "Eine Musikbox, rund und bunt wie ein Bonbon. Auf den Knöpfen stehen Titel, die keiner mehr kennt. Der Schlitz nimmt nur alte Münzen.", "a": [
		{"t": "Eine Münze einwerfen.", "wenn": ["hat:muenze:1"], "zu": "lied"}, {"t": "Weitergehen.", "zu": ""}]},
	"lied": {"t": "Es knistert, dann singt eine Frau von einem Sommer. Im ganzen Diner hört jemand auf zu kauen. Lou steht mit der Kanne da und schenkt nichts ein, drei Minuten lang.", "do": ["nimm:muenze:1", "heile", "einmal:ny_box:xp:40", "einmal:ny_box2:nah:kira:1"], "a": [{"t": "Noch einmal drücken. (1 Münze)", "wenn": ["hat:muenze:1"], "zu": "lied"}, {"t": "(Leise mitsummen.)", "zu": ""}]}},
"nd_fernrohr": {"erst": {"t": "Ein Fernrohr am Kai, schwenkbar, für Münzen. Auf der Plakette: SEHEN SIE DIE GANZE WELT. Es hat Rost, aber die Linse ist sauber. Jemand kommt regelmäßig her.", "a": [
		{"t": "Eine Münze einwerfen.", "wenn": ["hat:muenze:1"], "zu": "sehen"}, {"t": "Dagegenklopfen, wie alle.", "probe": ["mechanik", 34], "zu": "sehen2", "nein": "nichts"}, {"t": "Weitergehen.", "zu": ""}]},
	"nichts": {"t": "Es klopft zurück. Das ist die Feder.", "a": [{"t": "Na gut.", "zu": ""}]},
	"sehen": {"t": "Klack. Erst Wasser, dann Wolken, dann, ganz draußen, wo Coney Island ist, ein Bogen aus Stahl. Auf dem höchsten Punkt sitzt jemand und winkt. Nicht dir. Aber du winkst zurück.", "do": ["nimm:muenze:1", "set:ny_fernrohr", "xp:35"], "a": [{"t": "Klack. Zeit um.", "zu": ""}]},
	"sehen2": {"t": "Klack. Erst Wasser, dann Wolken, dann, ganz draußen, wo Coney Island ist, ein Bogen aus Stahl. Auf dem höchsten Punkt sitzt jemand und winkt. Nicht dir. Aber du winkst zurück.", "do": ["set:ny_fernrohr", "xp:45"], "a": [{"t": "Klack. Zeit um.", "zu": ""}]},
	"danach": {"t": "Heute sieht man nur Wolken. Sie sind sehr scharf.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"nd_thron": {"erst": {"t": "Ein Thron aus Gips und Samt. Auf der Rückseite steht mit Kreide: NICHT DRAUFSETZEN. Darunter: AUCH DU NICHT, EDDIE.", "a": [{"t": "Draufsetzen.", "zu": "sitz"}, {"t": "Respekt haben.", "zu": ""}]},
	"sitz": {"t": "Von hier oben ist der Saal ein einziges, rotes, geduldiges Tier. Du sagst unwillkürlich etwas Bedeutendes. Aus der dritten Reihe ruft jemand: »Lauter!«", "do": ["set:ny_thron", "xp:20"], "a": [{"t": "Abdanken.", "zu": ""}]},
	"danach": {"t": "Auf der Rückseite steht jetzt auch dein Name, mit einem Ausrufezeichen.", "a": [{"t": "Verdient.", "zu": ""}]}},
"nd_souffleur": {"erst": {"t": "Der Kasten, aus dem einem zugeflüstert wird, wenn man nicht weiterweiß. Es ist niemand drin. Das Textbuch liegt aufgeschlagen auf der letzten Seite, und der letzte Satz ist so oft mit dem Finger nachgefahren worden, dass man ihn kaum noch lesen kann.", "a": [{"t": "»Rückt zusammen. Hier ist noch Platz.«", "zu": ""}]},
	"an": {"t": "Im Kasten sitzt jetzt jeden Abend jemand aus dem Publikum, das wird ausgelost. Bis jetzt musste keiner flüstern.", "a": [{"t": "Trotzdem gut zu wissen.", "zu": ""}]}},
"nd_loewe": {"erst": {"t": "Zwei Steinlöwen bewachen die Treppe. Der linke heißt »Moment«, der rechte »Gleich«. So steht es im Sockel, und die Leute fassen Moment an die Pfote, wenn sie auf etwas warten. Die Pfote ist blank wie ein Türgriff.", "a": [{"t": "Die Pfote anfassen.", "zu": "pfote"}, {"t": "Weitergehen.", "zu": ""}]},
	"pfote": {"t": "Der Stein ist warm. Das kann nicht sein, es ist seit achtundvierzig Jahren nichts mehr warm, das im Freien steht. Dann fällt dir ein, wie viele Hände heute schon hier waren.", "do": ["set:ny_loewe", "xp:30", "fert:reden:1"], "a": [{"t": "Moment noch.", "zu": ""}]},
	"danach": {"t": "Moment. Gleich.", "a": [{"t": "Moment.", "zu": ""}]}},
"nd_ball": {"erst": {"t": "Ein Ball, so abgespielt, dass er keine Farbe mehr hat, nur noch Erinnerung an Orange. Alle auf dem Platz sehen jetzt dich an.", "a": [
		{"t": "Aus der Mitte werfen.", "probe": ["flink", 6], "zu": "drin", "nein": "daneben"}, {"t": "Durchs Gitter in den Papierkorb zielen.", "probe": ["auge", 7], "zu": "trick", "nein": "daneben"}, {"t": "Den Ball liegen lassen.", "zu": ""}]},
	"daneben": {"t": "Der Ball trifft das Brett, den Zaun, einen Hydranten und kommt zu dir zurück. »Noch mal!«, ruft jemand. Hier darf man nämlich immer noch mal.", "a": [{"t": "Noch mal.", "zu": "erst"}, {"t": "Ein andermal.", "zu": ""}]},
	"drin": {"t": "Die Kette klirrt. Das ist hier das schönste Geräusch, das es gibt, und einen Moment lang ist es deins. »Wer IST das?«, fragt jemand. Es klingt wie ein Orden.", "do": ["set:ny_ball", "xp:60", "ruf:3"], "a": [{"t": "Ganz lässig weggehen.", "zu": ""}]},
	"trick": {"t": "Der Ball fliegt durch das Loch im Zaun, prallt von einem Taxi ab und landet im Papierkorb. Sekundenlang ist es still. Dann ziehen vier erwachsene Leute den Hut, und einer hat gar keinen auf.", "do": ["set:ny_ball", "xp:90", "ruf:5"], "a": [{"t": "Nie wieder etwas werfen.", "zu": ""}]},
	"danach": {"t": "Man nickt dir zu. Man nennt dich hier »Klirr«.", "a": [{"t": "Zurücknicken.", "zu": ""}]}},
"nd_bett": {"erst": {"t": "Ein freies Bett, die Decke scharf gefaltet. Darüber hängen die zwei Regeln des Hauses: 1. Schuhe aus. 2. Wer schreit, wird geweckt und bekommt Tee.", "a": [{"t": "Eine Nacht bleiben. (10 Watt)", "wenn": ["geld:10"], "zu": "schlaf"}, {"t": "Später.", "zu": ""}]},
	"schlaf": {"t": "Elf Leute atmen. Irgendwann schreit einer, dann klirrt eine Tasse, dann ist es wieder gut. Als du aufwachst, liegt eine zweite Decke auf dir.", "do": ["geld:-10", "ruhe"], "a": [{"t": "Die Decke falten. Scharf.", "zu": ""}]}},
"nd_wal": {"erst": {"t": "Das Gerippe eines Wals, mitten auf der Avenue. Als das Wasser fiel, ist er hiergeblieben, wahrscheinlich hat er die Ampel nicht verstanden. In den Rippen hängen Lichterketten. Man sagt »am Wal links«, wenn man jemandem den Weg erklärt.", "a": [{"t": "Unter den Rippen durchgehen.", "zu": "durch"}, {"t": "Am Wal links.", "zu": ""}]},
	"durch": {"t": "Es ist wie ein Kirchenschiff, nur ehrlicher. An der letzten Rippe hängt ein Parkschein, gültig bis 2050.", "do": ["einmal:ny_wal:xp:30"], "a": [{"t": "Den Schein gerade rücken.", "zu": ""}]}}}
