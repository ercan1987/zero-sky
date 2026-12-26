extends RefCounted
## Die grosse Stadt Tokio: neue Leute, Haeuser, Auftraege und Entdeckungen rund um die Kreuzung. Liegt ueber skripte/staedte/tokio.gd.

## Was beim ersten Betreten unter dem Hausnamen steht
const HAEUSER := {
	"Ringbahnhof": "Der nächste Zug hat achtundvierzig Jahre Verspätung", "Ringzug, Wagen zwei": "Hier schlafen die Kranken", "Ringzug, Wagen drei": "Einundvierzig Jahre lang bewohnt", "Ringzug, Wagen vier": "Sechzig Klingelschilder, eine Tür",
	"Spielhalle Level 17": "Nicht auf den Boden gucken, auf den Bildschirm", "Kapselhotel": "Vierundzwanzig Zimmer, jedes so groß wie sein Gast", "Stille Platten": "Bitte anfassen", "Café Aussicht": "Mit Blick auf die Kreuzung und auf ein Lächeln",
	"Bühne Mitternacht": "Es ist immer Mitternacht", "Kabelparadies": "Alles, was einen Stecker hat oder einmal hatte", "Haus der tausend Dinge": "Es sind neunhundertsechsundachtzig", "Zylinder": "Mode aus Dingen, die einmal ein Auto waren",
	"Kino Mitternacht": "Seit 2049 derselbe Film", "Halle der Blechringer": "Zwei Tonnen Höflichkeit", "Laden Fünfundzwanzig": "Fünfundzwanzig Stunden geöffnet", "Waschsalon Schaum": "Hier wird alles sauber, außer der Himmel",
	"Kugelhalle Glück": "Das Haus gewinnt, aber es klingelt so schön", "Kapselturm": "Unten die Post, oben die Leute", "Izakaya Gleis Null": "Umgezogen, aber der Name war schon gemalt", "Kanda Reparaturen": "Repariert, was noch grüßt",
	"Fischhalle": "Fünf Uhr früh, den ganzen Tag", "Badehaus Vierzig Grad": "Schuhe aus, Sorgen auch", "Sechs Hocker, obere Reihe": "Drei Bars, neun Hocker, alle besetzt", "Sechs Hocker, untere Reihe": "Wer hier umfällt, fällt in die Nachbarbar",
	"Schrein der Wartenden": "Wer wartet, ist hier richtig", "Teehaus am Ende": "Dahinter kommt nur noch Garten"}

## Fuer den Stadtplan
const ZIELE := {"Ringbahnhof": "michiko", "Ringzug, Wagen zwei": "sato", "Ringzug, Wagen drei": "wagen3", "Ringzug, Wagen vier": "ring1", "Spielhalle Level 17": "jun", "Kapselhotel": "hotel1", "Stille Platten": "musik2", "Café Aussicht": "cafe2", "Bühne Mitternacht": "buehne1", "Kabelparadies": "kabel2", "Haus der tausend Dinge": "kauf2", "Zylinder": "mode1", "Kino Mitternacht": "kino1", "Halle der Blechringer": "ringer1", "Laden Fünfundzwanzig": "laden1", "Waschsalon Schaum": "wasch1", "Kugelhalle Glück": "kugeln", "Kapselturm": "turm1", "Izakaya Gleis Null": "izakaya2", "Kanda Reparaturen": "haruto", "Fischhalle": "fisch1", "Badehaus Vierzig Grad": "hisa", "Sechs Hocker, obere Reihe": "gasse1", "Schrein der Wartenden": "schrein1", "Teehaus am Ende": "tee1"}
const PLAETZE := {"Der leere Sockel": "sockel", "Elektrischer Kirschbaum": "kirsche", "Bahnsteig": "zug", "Nachtgasse": "goro", "Marktgasse": "markt2", "Okabes Büro": "okabe", "Garten der Kapselleute": "scheuche", "Großes Tor, Station 10": "station", "Hafen": "start"}
const KURZ := {"Ringzug, Wagen zwei": "Wagen zwei", "Ringzug, Wagen drei": "Wagen drei", "Ringzug, Wagen vier": "Wagen vier", "Spielhalle Level 17": "Spielhalle", "Kanda Reparaturen": "Harutos Werkstatt", "Badehaus Vierzig Grad": "Badehaus", "Sechs Hocker, obere Reihe": "Gasse der sechs Hocker", "Schrein der Wartenden": "Schrein", "Teehaus am Ende": "Teehaus", "Laden Fünfundzwanzig": "Laden 25", "Waschsalon Schaum": "Waschsalon", "Kugelhalle Glück": "Kugelhalle", "Izakaya Gleis Null": "Izakaya", "Haus der tausend Dinge": "Tausend Dinge", "Halle der Blechringer": "Blechringer", "Elektrischer Kirschbaum": "Kirschbaum", "Garten der Kapselleute": "Garten"}
const WEGWEISER := [
	[["quest:tokio:1", "!haruto_getroffen"], "Kanda Reparaturen"], [["quest:tokio:1", "haruto_getroffen", "!tonband_da"], "Hafen"], [["hat:tonband:1", "!tokio_zugang"], "Großes Tor, Station 10"], [["quest:tokio:2"], "Großes Tor, Station 10"],
	[["quest:tk_miete:1"], "Okabes Büro"], [["quest:tk_miete:2"], "Ringbahnhof"], [["quest:tk_miete:2"], "Bahnsteig"], [["quest:tk_filter:1"], "Ringzug, Wagen zwei"], [["quest:tk_filter:2"], "Kapselturm"],
	[["quest:tk_ring:1"], "Ringbahnhof"], [["quest:tk_ring:1", "!tk_weiche"], "Bahnsteig"], [["quest:tk_bad:1"], "Badehaus Vierzig Grad"], [["quest:tk_bad:2"], "Badehaus Vierzig Grad"], [["quest:tk_bad:3"], "Kanda Reparaturen"], [["quest:tk_bad:3"], "Ringbahnhof"],
	[["quest:tk_spiel:1"], "Spielhalle Level 17"], [["quest:tk_meister:1"], "Bahnsteig"], [["quest:tk_meister:1", "!tk_band_gehoert"], "Ringzug, Wagen drei"], [["quest:tk_meister:2"], "Großes Tor, Station 10"],
	[["quest:tk_hund:1"], "Sechs Hocker, obere Reihe"], [["quest:tk_hund:2"], "Teehaus am Ende"], [["quest:tk_hund:3"], "Der leere Sockel"], [["quest:tk_hund:3"], "Halle der Blechringer"],
	[["quest:tk_bild:1"], "Kino Mitternacht"], [["quest:tk_bild:1", "hat:bildband:1"], "Café Aussicht"], [["quest:tk_bild:2"], "Café Aussicht"], [["quest:tk_film:1"], "Kapselhotel"], [["quest:tk_film:2"], "Kino Mitternacht"],
	[["quest:tk_ringer:1"], "Halle der Blechringer"], [["quest:tk_ringer:2"], "Halle der Blechringer"], [["quest:tk_kugel:1"], "Kugelhalle Glück"], [["quest:tk_kugel:2"], "Kugelhalle Glück"], [["quest:tk_laden:1"], "Laden Fünfundzwanzig"],
	[["quest:tk_bseite:1"], "Bühne Mitternacht"], [["quest:tk_bseite:2"], "Stille Platten"], [["quest:tk_kai:1"], "Fischhalle"], [["quest:tk_kai:2"], "Fischhalle"],
	[["quest:tk_post:1", "hat:brief_daigo:1"], "Halle der Blechringer"], [["quest:tk_post:1", "hat:brief_kaede:1"], "Sechs Hocker, obere Reihe"], [["quest:tk_post:1", "hat:brief_michiko:1"], "Ringbahnhof"], [["quest:tk_post:1", "hat:brief_fumiko:1"], "Teehaus am Ende"], [["quest:tk_post:2"], "Kapselturm"]]

const FIGUREN := {
	"fumiko": {"n": "Fumiko Arai", "u": "Teehaus am Ende, neunundsiebzig, ungeschlagen", "wer": true, "bild": "fumiko_0", "por": "fumiko", "grp": "tokio", "mut": 70, "hp": 26, "ap": 5, "s": [3, 6], "wap": 3, "rw": 1, "fert": 44, "aus": 2, "rs": 0, "flink": 2, "xp": 10, "beute": [["tee", 3, 1]]},
	"shun": {"n": "Shun Wada", "u": "Zuständig für das Lächeln", "wer": true, "bild": "shun_0", "por": "shun", "grp": "tokio", "mut": 25, "hp": 30, "ap": 7, "s": [3, 6], "wap": 3, "rw": 1, "fert": 46, "aus": 6, "rs": 0, "flink": 5, "xp": 15, "beute": [["leucht", 4, 1]]},
	"yuki": {"n": "Yuki Hayami", "u": "Filmvorführerin, kennt nur vier Fünftel", "wer": true, "bild": "yuki_0", "por": "yuki", "grp": "tokio", "mut": 40, "hp": 32, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 5, "xp": 15, "beute": [["tee", 1, 1]]},
	"sumi": {"n": "Sumi Tanabe", "u": "Hotelchefin, spricht leise, weil Kapseln dünn sind", "wer": true, "bild": "sumi_0", "por": "sumi", "grp": "tokio", "mut": 45, "hp": 34, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 5, "xp": 15, "beute": [["muenze", 2, 1]]},
	"daigo": {"n": "Daigo Mori", "u": "Trainer der Blechringer", "wer": true, "bild": "daigo_0", "por": "daigo", "grp": "tokio", "mut": 82, "hp": 68, "ap": 7, "s": [8, 14], "wap": 3, "rw": 1, "fert": 64, "aus": 2, "rs": 2, "flink": 3, "xp": 60, "ton": "treffer", "beute": [["tran", 1, 1]]},
	"riese": {"n": "Roter Riese", "u": "Großmeister, 412 Siege, möchte lieber nicht", "wer": true, "bild": "riese_0", "por": "riese", "grp": "ringtk", "feind": ["ringtk_feind"], "mut": 999, "hp": 78, "ap": 7, "s": [9, 14], "wap": 4, "rw": 1, "fert": 62, "aus": 0, "rs": 5, "flink": 2, "xp": 180, "ton": "blech", "blech": true, "hack": 1, "beute": []},
	"fukuhara": {"n": "Kazuo Fukuhara", "u": "Besitzer der Kugelhalle, lächelt gegen Aufpreis", "wer": true, "bild": "fukuhara_0", "por": "fukuhara", "grp": "tokio", "mut": 30, "hp": 40, "ap": 7, "waffe": "pistole", "s": [7, 12], "wap": 4, "rw": 8, "fert": 56, "aus": 4, "rs": 1, "flink": 4, "xp": 40, "ton": "leucht", "beute": [["muenze", 6, 1]]},
	"kaede": {"n": "Kaede Noguchi", "u": "Wirtin, sechs Hocker, tausend Geheimnisse", "wer": true, "bild": "kaede_0", "por": "kaede", "grp": "tokio", "mut": 60, "hp": 38, "ap": 7, "s": [5, 9], "wap": 3, "rw": 1, "fert": 54, "aus": 4, "rs": 0, "flink": 5, "xp": 20, "beute": [["wasser", 2, 1]]},
	"ren": {"n": "Ren Kitagawa", "u": "Hört nichts, spürt alles", "wer": true, "bild": "ren_0", "por": "ren", "grp": "tokio", "mut": 35, "hp": 34, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 5, "xp": 15, "beute": [["muenze", 1, 1]]},
	"tanuma": {"n": "Frau Tanuma", "u": "Auktionatorin der Fischhalle", "wer": true, "bild": "tanuma_0", "por": "tanuma", "grp": "tokio", "mut": 78, "hp": 48, "ap": 7, "waffe": "haken", "s": [6, 11], "wap": 3, "rw": 2, "fert": 58, "aus": 4, "rs": 1, "flink": 4, "xp": 30, "ton": "treffer", "beute": [["fisch", 3, 1]]},
	"ogata": {"n": "Herr Ogata", "u": "Postbote im Ruhestand, seit achtundvierzig Jahren im Dienst", "wer": true, "bild": "ogata_0", "por": "ogata", "grp": "tokio", "mut": 20, "hp": 26, "ap": 6, "s": [2, 5], "wap": 3, "rw": 1, "fert": 42, "aus": 2, "rs": 0, "flink": 3, "xp": 10, "beute": [["tee", 1, 1]]},
	"chiyo": {"n": "Chiyo Inoue", "u": "Hüterin des Schreins der Wartenden", "wer": true, "bild": "chiyo_0", "por": "chiyo", "grp": "tokio", "mut": 55, "hp": 32, "ap": 8, "waffe": "haken", "s": [5, 10], "wap": 3, "rw": 2, "fert": 58, "aus": 10, "rs": 0, "flink": 7, "xp": 20, "ton": "treffer", "beute": [["tee", 1, 1]]},
	"masa": {"n": "Masa Ito", "u": "Schneidert aus Airbags und Sitzgurten", "wer": true, "bild": "masa_0", "por": "masa", "grp": "tokio", "mut": 30, "hp": 32, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 1, "flink": 5, "xp": 15, "beute": [["mantel", 1, .3]]},
	"pendler": {"n": "Pendler", "u": "Geht jeden Morgen zur Arbeit. Die Arbeit liegt unter Wasser", "bild": "pendler_0", "por": "pendler", "grp": "tokio", "bummelt": true, "mut": 12, "hp": 28, "ap": 7, "s": [2, 6], "wap": 3, "rw": 1, "fert": 44, "aus": 4, "rs": 0, "flink": 4, "xp": 10, "beute": [["muenze", 1, .4]]},
	"taucher": {"n": "Hafentaucher", "u": "Holt Dinge aus dem vierten Stock", "bild": "taucher_0", "por": "taucher", "grp": "tokio", "bummelt": true, "mut": 58, "hp": 42, "ap": 7, "waffe": "haken", "s": [6, 10], "wap": 3, "rw": 2, "fert": 54, "aus": 4, "rs": 1, "flink": 4, "xp": 20, "ton": "treffer", "beute": [["schrott", 1, .6]]},
	"bastler": {"n": "Bastlerin", "u": "Kabel im Haar, Lötzinn am Ärmel", "bild": "bastler_0", "por": "bastler", "grp": "tokio", "bummelt": true, "mut": 36, "hp": 32, "ap": 8, "s": [4, 8], "wap": 3, "rw": 1, "fert": 50, "aus": 8, "rs": 0, "flink": 6, "xp": 15, "beute": [["schrott", 1, .6]]},
	"kaikrabbe": {"n": "Kaikrabbe", "u": "Trägt ein Halteverbotsschild als Panzer", "bild": "krabbe_0", "grp": "kaikrabben", "feind": ["kaikrabben_feind"], "mut": 999, "hp": 38, "ap": 7, "s": [7, 12], "wap": 3, "rw": 1, "fert": 62, "aus": 8, "rs": 2, "flink": 5, "xp": 70, "ton": "krabbe", "hack": 1, "beute": [["fisch", 1, .6], ["schrott", 1, .5]]}}

const BESETZUNG := {
	"tee1": "fumiko", "cafe1": "shun", "kino1": "yuki", "hotel1": "sumi", "ringer3": "daigo", "ringer2": "riese", "kugel1": "fukuhara", "bar1": "kaede", "musik1": "ren", "fisch1": "tanuma", "turm1": "ogata", "schrein1": "chiyo", "mode1": "masa",
	"bad1": "ringleute", "bad2": "pendler", "bar2": "taucher", "bar4": "bastler", "bar5": "pendler", "bhf1": "bastler", "bhf2": "ringleute", "bhf3": "pendler", "bhf4": "nachtlaeufer", "buehne1": "nachtlaeufer", "cafe2": "pendler", "fisch2": "taucher", "fisch3": "ringleute",
	"gasse1": "nachtlaeufer", "gasse2": "pendler", "gasse3": "bastler", "hotel2": "pendler", "info": "ringleute", "izakaya1": "taucher", "izakaya2": "pendler", "izakaya3": "nachtlaeufer", "kabel1": "bastler", "kabel2": "bastler", "kauf1": "ringleute", "kauf3": "nachtlaeufer",
	"kino2": "nachtlaeufer", "kino3": "pendler", "kugel2": "pendler", "laden2": "taucher", "markt1": "ringleute", "markt3": "bastler", "mode2": "nachtlaeufer", "musik2": "nachtlaeufer", "nacht5": "pendler", "nacht6": "bastler", "nacht7": "taucher", "nacht8": "pendler",
	"platz1": "nachtlaeufer", "platz2": "pendler", "platz3": "bastler", "spiel1": "bastler", "spiel2": "nachtlaeufer", "tee2": "pendler", "wasch1": "ringleute", "wasch2": "bastler", "kai2": "taucher", "kai1": "taucher", "weg4": "pendler", "weg10": "ringleute",
	"krabbe1": "kaikrabbe", "krabbe2": "kaikrabbe", "krabbe3": "kaikrabbe"}
## Marken, die der gerechnete Plan noch nicht kennt: [x, y] in Metern ab der Mitte
const MARKEN := {"krabbe1": [-24, 61], "krabbe2": [-20, 63], "krabbe3": [-27, 60], "gartenplatz": [31, 52], "sockel2": [-23, 4]}
## Dinge, die es nach einer Entscheidung nicht mehr gibt
const FEHLT := {"hund": [["tk_hund_da"], ["tk_hund_geschmolzen"]]}
const UMZUG := {"riese": [["tk_riese_garten"], "gartenplatz"]}
const FORT := {"tokio/kaikrabbe": ["kaikrabben_weg"], "tokio/shun": ["tk_shun_weg"]}

const DINGE := {"sockel": "Der leere Sockel", "kirsche": "Elektrischer Kirschbaum", "fahrplan": "Fahrplantafel", "bildpult": "Steuerpult der Leinwand", "kapsel9": "Kapsel neun", "platte": "Plattenspieler", "projektor": "Filmprojektor", "ringer": "Übungspuppe", "kugeln": "Kugelkasten 17",
	"kasse": "Kasse", "post": "Briefkästen", "band": "Kassettenspieler", "glocke": "Schreinglocke", "lose": "Losschrank", "altar": "Altar der Wartenden", "brett": "Go-Brett", "scheuche": "Vogelscheuche", "telefon": "Telefonzelle", "becken": "Fischbecken", "gleisnull": "Schild »Gleis 0«", "hund": "Etwas im Gebüsch"}
const DIALOGDINGE := {"sockel": "tk_sockel", "kirsche": "tk_kirsche", "fahrplan": "tk_fahrplan", "bildpult": "tk_bildpult", "kapsel9": "tk_kapsel9", "projektor": "tk_projektor", "kugeln": "tk_kugeln", "kasse": "tk_kasse", "post": "tk_post", "band": "tk_band", "glocke": "tk_glocke", "lose": "tk_lose", "altar": "tk_altar", "brett": "tk_brett", "scheuche": "tk_scheuche", "telefon": "tk_telefon", "becken": "tk_becken", "hund": "tk_hund"}
const WICHTIG := {"bildpult": ["quest:tk_bild:2"], "kapsel9": ["quest:tk_film:1"], "kugeln": ["quest:tk_kugel:1"], "kasse": ["quest:tk_laden:1"], "band": ["quest:tk_meister:1", "!tk_band_gehoert"], "sockel": ["quest:tk_hund:3"], "hund": ["quest:tk_hund:2"], "projektor": ["quest:tk_film:2"]}
const HINWEISE := {"platte": "Die Nadel tanzt, die Boxen sind ausgesteckt. Wer die Hand auf den Deckel legt, versteht, warum.", "ringer": "Die Übungspuppe trägt einen Zettel: »Bitte nicht zurückschlagen, sie nimmt es persönlich.«", "gleisnull": "Darunter klebt ein Zettel: »Wir sind in die Marktgasse gezogen. Das Schild ging nicht ab. Die Tür schon.«"}

const KISTEN := {
	"tokio/kiste_hotel": {"n": "Vergessene Koffer", "drin": [["tee", 2], ["muenze", 1]], "geld": 30},
	"tokio/kiste_kauf": {"n": "Ding Nummer 987", "schloss": 52, "drin": [["robo_akku", 1], ["leucht", 10]], "geld": 20},
	"tokio/kiste_wasch": {"n": "Fundsachen: einzelne Socken", "drin": [["muenze", 2], ["schrott", 1]]},
	"tokio/kiste_fisch": {"n": "Eiskiste mit Zahlenschloss", "schloss": 58, "drin": [["fisch", 4], ["haken2", 1]], "geld": 50},
	"tokio/kiste_iza": {"n": "Kiste unter dem Grill", "schloss": 48, "drin": [["tran", 2], ["brot", 2]], "geld": 35},
	"tokio/kiste_bar": {"n": "Pfandkiste der Gasse", "drin": [["wasser", 3], ["muenze", 1]]}}

const LADEN := {
	"masa": [["mantel", 2], ["kette", 1], ["panzer3", 1]], "tanuma": [["fisch", 12], ["tran", 3], ["haken2", 1]], "kaede": [["wasser", 6], ["tee", 6], ["brot", 2]], "kasse": [["brot", 6], ["wasser", 8], ["tee", 6], ["leucht", 20], ["bolzen", 20], ["tran", 3], ["muenze", 2]]}

const GEGENSTAENDE := {
	"bildband": {"n": "Bildband der Leinwand", "art": "quest", "wert": 0, "ico": "folie", "txt": "Eine Rolle Magnetband, so schwer wie eine Katze. Aufschrift: ALLES ANDERE."},
	"letzte_rolle": {"n": "Rolle fünf von fünf", "art": "quest", "wert": 0, "ico": "folie", "txt": "Der letzte Akt. Auf der Dose steht: NICHT ZEIGEN. Darunter, kleiner: noch nicht."},
	"bseite": {"n": "Schallplatte ohne Etikett", "art": "quest", "wert": 0, "ico": "folie", "txt": "Auf der A-Seite ein Schlager. Auf der B-Seite atmet jemand, und dann singt sie."},
	"kugel17": {"n": "Magnetkugel", "art": "quest", "wert": 0, "ico": "schrott", "txt": "Sieht aus wie jede andere. Klebt an deinem Messer."},
	"brief_daigo": {"n": "Brief an D. Mori", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Kindliche Schrift, elf Marken, alle schief."},
	"brief_kaede": {"n": "Brief an K. Noguchi", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Kein Absender. Riecht noch ganz leicht nach Rauch."},
	"brief_michiko": {"n": "Brief an die Zugführerin Ando", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Dienstpost. Stempel: 2. September 2049."},
	"brief_fumiko": {"n": "Brief an F. Arai", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Dick. Darin rutscht etwas Kleines, Rundes hin und her."}}

const SIEG := {"ringtk": ["quest:tk_ringer:2"], "kaikrabben": ["quest:tk_kai:2", "xp:60"]}
const GRUPPEN := {"ringtk": "Die Blechringer", "kaikrabben": "Der Kai"}

const SPRUECHE := {
	"pendler": ["»Mein Büro liegt im zwölften Stock. Der zwölfte Stock liegt acht Meter tief. Ich winke jeden Morgen hinunter.«", "»Ich bin nur eine Station zu spät. Seit 2049.«", "»Man gewöhnt sich an alles. Nur an die Krawatte nicht.«", "»Mein Chef ist ertrunken. Ich habe trotzdem gekündigt. Es fühlte sich ordentlicher an.«",
		[["tk_bild_leute"], "»Gestern stand mein Name auf der Leinwand. Meine Schwester sucht mich! Aus Osaka! Ich wusste nicht, dass Osaka noch da ist!«"], [["tk_bild_werbung"], "»›KUGELHALLE GLÜCK. NUR HEUTE.‹ Es steht da jeden Tag. Heute auch.«"], [["tk_film_zu"], "»Ich habe den Schluss gesehen. Mehr sage ich nicht. Ich habe achtundvierzig Jahre gewartet, warte du auch bis heute Abend.«"], [["tk_hund_da"], "»Er ist wieder da! Der Hund! Ich habe ihm meine Verspätung erklärt. Er versteht das.«"], [["tk_laden_frei"], "»Der Laden hatte gestern eine Stunde zu. ZU! Ich stand davor und wusste nicht, wer ich bin.«"]],
	"taucher": ["»Vierter Stock, Schreibwaren. Ich habe heute einen Bleistift geholt. Er schreibt noch.«", "»Unten auf der Rolltreppe wohnt ein Aal. Er fährt nicht. Er wartet nur, dass sie wieder geht.«", "»Man taucht nicht nach Gold. Man taucht nach Marmelade.«",
		[["!kaikrabben_weg"], "»Am Westkai sitzen Krabben, so groß wie Klapptische. Eine trägt ein Halteverbot. Sie hält sich nicht dran.«"], [["kaikrabben_weg"], "»Der Westkai ist frei! Frau Tanuma hat gelächelt. Es sah aus, als täte es weh.«"], [["tk_robos_wach"], "»Haruto hat uns einen von seinen Robotern mitgegeben. Der hält unten das Licht. Er sagt zu jedem Fisch Guten Tag.«"]],
	"bastler": ["»Im Kabelparadies gibt es ein Kabel, das passt nirgends. Ich habe drei davon.«", "»Rot auf Rot, Blau auf Blau, Grün auf gut Glück.«", "»Die Boote draußen im Hafen haben mehr Rechenleistung als wir. Sie benutzen sie zum Hupen.«",
		[["tk_scheuche_an"], "»Im Garten hinter Okabe steht ein Roboter und singt den Tomaten vor. Elf heißt er. Die Tomaten sind dieses Jahr riesig.«"], [["tk_riese_garten"], "»Der Rote Riese gießt jetzt Rettich. Vierhundertzwölf Siege, und er hat Angst vor Schnecken.«"], [["tk_kugel_zu"], "»In der Kugelhalle gewinnt man neuerdings! Nicht oft. Aber echt.«"]],
	"nachtlaeufer": ["»Unter der großen Leinwand treffen sich alle, die sich verabredet haben. Und alle, die so tun.«", "»Geh nie bei Grün. Bei Grün gehen alle. Bei Rot hast du die Kreuzung für dich.«", [["!tk_hund_da"], "»Wir treffen uns am Hund, sagen alle. Der Hund ist seit acht Jahren weg. Wir treffen uns trotzdem da.«"], [["tk_hund_da"], "»Treffen wir uns am Hund? Am RICHTIGEN Hund!«"], [["tk_bseite_gut"], "»Nozomi hat gestern mit den Händen gesungen. Kein Ton. Der ganze Saal hat geweint, sogar die Boxen.«"], [["tk_bild_himmel"], "»Auf der Leinwand steht, was da oben hängt. Seitdem lächelt sie nicht mehr. Ich finde das ehrlicher.«"]],
	"ringleute": ["»Meine Mutter ist achtzehn Stationen weit gefahren, ohne auszusteigen. Danach war Weltuntergang. Sie sagt, sie hätte in Meguro raus sollen.«", "»Im Schrein kann man fürs Warten beten. Wir gehen gern hin. Wir sind gut darin.«", [["tk_post_da"], "»Herr Ogata hat seine Mütze aufgesetzt und Feierabend gemacht. Achtundvierzig Jahre! Ich hätte vorher gekündigt.«"]],
	"ronin": ["»Bronze, Kupfer, Messing. Ich sehe Städte und rechne.«", [["tk_hund_da"], "»Vierzig Kilo Bronze, frei auf dem Platz. Und keiner von uns rührt ihn an. Rika hat gesagt: Der nicht.«"]],
	"kaikrabbe": ["»Klack.«"]}

const NEBEN := {
	"tk_hund": ["Vier Pfoten", {
		1: "Auf dem Bahnhofsvorplatz steht ein leerer Sockel mit vier Pfotenabdrücken. Der Bronzehund, an dem sich ganz Tokio verabredet hat, ist seit acht Jahren weg. Kaede in der Gasse der sechs Hocker vergisst nie, wer in welcher Nacht was getragen hat.",
		2: "In der Nacht, als der Hund verschwand, bestellte in Kaedes Bar eine alte Dame drei Tassen Tee und bezahlte mit einer geliehenen Schubkarre. Sie wohnt am Ende der Altstadt, im Teehaus.",
		3: "Fumiko gibt den Hund zurück, wenn ihn jemand trägt, der ihn nicht fallen lässt. Vierzig Kilo Bronze. Bei den Blechringern gibt es starke Arme. Oder du nimmst ihn selbst.",
		9: "Der Hund hat entschieden, wo er sitzt."}],
	"tk_bild": ["Bitte lächeln", {
		1: "Seit 2049 zeigt die große Leinwand an der Kreuzung nur ein Lächeln. Shun Wada im Café Aussicht könnte sie umschalten, aber das Bildband fehlt. Er hat es damals für einen Film ausgeliehen, an das Kino Mitternacht.",
		2: "Das Bildband ist da. Am Steuerpult im Café Aussicht kannst du bestimmen, was Tokio ab heute sieht.",
		9: "Die Leinwand lächelt nicht mehr. Oder doch, aber aus Gründen."}],
	"tk_film": ["Vier Fünftel", {
		1: "Im Kino Mitternacht läuft seit achtundvierzig Jahren derselbe Film, ohne Schluss. Rolle fünf ist am Tag des Einschlags verschwunden, zusammen mit dem Vorführer. Yuki glaubt, dass er noch lebt. Im Kapselhotel, Kapsel neun, wohnt jemand, der nie auszieht.",
		2: "Du weißt jetzt, wie es um den Schluss steht. Yuki und ein voller Saal warten darauf.",
		9: "Der Film ist zu Ende."}],
	"tk_ringer": ["Vierhundertzwölf Siege", {
		1: "Der Rote Riese, Großmeister der Blechringer, verbeugt sich nur noch. Trainer Daigo braucht einen Kampf, sonst bleibt die Halle leer. Du könntest antreten. Oder den Riesen fragen, was er lieber täte.",
		2: "Der Riese liegt, ganz ohne Groll. Daigo schuldet dir den Preis.",
		9: "In der Halle der Blechringer ist etwas in Bewegung geraten."}],
	"tk_kugel": ["Das Haus gewinnt", {
		1: "In der Kugelhalle verliert an Kasten 17 jeder, und zwar immer. Ein Pendler hat dort seine Kapsel verspielt. Sieh dir den Kasten genau an.",
		2: "Unter Kasten 17 klebt ein Magnet, und die Kugeln sind nicht aus Stahl. Fukuhara sollte erfahren, dass du das weißt. Was er dann tut, liegt an dir.",
		9: "In der Kugelhalle rollen die Kugeln, wohin du es wolltest."}],
	"tk_laden": ["Die fünfundzwanzigste Stunde", {
		1: "Der Kassenroboter im Laden 25 hat noch nie Feierabend gehabt. Zwischen Mitternacht und Mitternacht gibt es eine Stunde, in der keiner kommt. Er wüsste gern, was dann draußen ist.",
		9: "Der Laden hat fünfundzwanzig Stunden geöffnet. Oder vierundzwanzig."}],
	"tk_bseite": ["B-Seite", {
		1: "Ren verkauft Platten und hört sie mit den Händen. Seine Schwester singt hundert Schritte weiter auf der Bühne Mitternacht, und sie haben seit neun Jahren nicht miteinander gesprochen. Auf einer Platte ohne Etikett ist etwas für sie. Bring sie Nozomi.",
		2: "Nozomi hat die Platte gehört. Ren wartet, auch wenn er das nicht sagen würde.",
		9: "Zwischen dem Plattenladen und der Bühne liegen immer noch hundert Schritte."}],
	"tk_kai": ["Halteverbot", {
		1: "Am Westkai hinter der Fischhalle sitzen Kaikrabben, und Frau Tanumas Leute kommen nicht an ihre Boote. Vertreiben, oder ihnen etwas anbieten, das besser ist als ein Kai.",
		2: "Der Westkai ist frei. Frau Tanuma wartet mit offenem Kassenbuch.",
		9: "Am Westkai legen wieder Boote an."}],
	"tk_post": ["Unzustellbar", {
		1: "Herr Ogata hat am Tag des Einschlags seine Runde nicht zu Ende gebracht. Vier Briefe sind übrig: für Daigo Mori bei den Blechringern, Kaede Noguchi in der Gasse der sechs Hocker, die Zugführerin Ando im Ringbahnhof und Fumiko Arai im Teehaus.",
		2: "Alle vier Briefe sind zugestellt. Herr Ogata wartet bei den Briefkästen im Kapselturm.",
		9: "Die Post von Tokio hat Feierabend."}]}
const NEBEN_PERSON := {"tk_bild": "shun", "tk_film": "yuki", "tk_ringer": "daigo", "tk_kugel": "fukuhara", "tk_bseite": "ren", "tk_kai": "tanuma", "tk_post": "ogata"}

const TATEN := {
	"tk_hund_da": {"t": "In Tokio sitzt der Bronzehund wieder auf seinem Sockel.", "s": "»Der Hund in Tokio ist zurück! Mein Großvater hat sich da verlobt. Mit der Falschen, aber am richtigen Hund.«", "w": 5},
	"tk_hund_geschmolzen": {"t": "Du hast in Tokio den Bronzehund verkauft. Nach Gewicht.", "s": "»Vierzig Kilo Bronze. Weißt du, was die daraus gemacht haben? Lagerschalen. Ich will nicht darüber reden.«", "w": -12},
	"tk_bild_leute": {"t": "Auf der großen Leinwand von Tokio stehen jetzt die Namen von allen, die gesucht werden.", "s": "»Ich habe meinen Vetter gefunden! Über eine LEINWAND! Er schuldet mir noch Geld!«", "w": 8},
	"tk_bild_himmel": {"t": "Tokio weiß jetzt, was wirklich über ihm hängt. In drei Meter hohen Buchstaben.", "s": "»In Tokio steht es an der Wand: Der Himmel ist kaputt gemacht worden. Mit Absicht. Alle reden davon.«", "w": 2},
	"tk_bild_werbung": {"t": "Du hast in Tokio die Leinwand an eine Kugelhalle verkauft.", "s": "»›NUR HEUTE.‹ Das ist das Einzige, was von Tokio bei uns ankommt.«", "w": -4},
	"tk_post_da": {"t": "In Tokio sind vier Briefe angekommen, nach achtundvierzig Jahren.", "s": "»Du hast in Tokio die Post ausgetragen? Dann hätte ich hier auch noch etwas. Es eilt nicht.«", "w": 5}}
const MEINUNG := {
	"tk_hund_da": {"kira": [2, "Vierzig Kilo Hund. Und du hast nicht einmal geflucht. Doch. Zweimal."], "zehn": [3, "ER WARTET AUCH. WIR HABEN UNS NICHTS ZU SAGEN BRAUCHEN."], "pip": [2, "Ein Hund aus Metall! Der frisst nichts! Warum haben wir so etwas nicht?"]},
	"tk_hund_geschmolzen": {"kira": [-4, "Den Hund. Du hast den Hund verkauft."], "zehn": [-6, "ER HAT NIEMANDEM ETWAS GETAN. ER HAT NUR GESESSEN."], "pip": [-3, "Das erzählen wir zu Hause nicht."]},
	"tk_bild_leute": {"kira": [3, "Ich habe Junos Namen hingeschrieben. Einfach so. Weil ich weiß, wo sie ist."], "zehn": [2, "ICH HABE NACH IHR GESUCHT. DANN IST MIR EINGEFALLEN, DASS ICH ES WEISS."], "pip": [2, "Ich stehe auch drauf! Pip, der Erste! Gesucht von: niemandem. Noch!"]},
	"tk_post_da": {"kira": [1, "Vier Briefe, eine halbe Stadt. Ich glaube, das war das Beste, was wir hier gemacht haben."], "zehn": [2, "PÜNKTLICHKEIT IST EINE FRAGE DER GEDULD."]}}
const NACHKLANG := [
	[["tk_hund_da"], "Vor dem Ringbahnhof sitzt ein Hund aus Bronze und wartet, dass jemand sagt: Da bist du ja. Es sagt fast jeden Tag jemand."],
	[["tk_bild_leute"], "Auf der großen Leinwand von Tokio stehen jede Nacht weniger Namen. Shun Wada sagt, es sei die einzige Anzeige der Welt, die sich über Kündigungen freut."],
	[["tk_film_zu"], "Im Kino Mitternacht läuft seit Kurzem ein zweiter Film. Er hat einen Schluss. Yuki verrät ihn nicht."],
	[["tk_bseite_gut"], "Auf der Bühne Mitternacht steht eine Box mit dem Gesicht nach oben. Darauf liegen zwei Hände."],
	[["tk_riese_garten"], "Der Rote Riese hat einen Rettich gezogen, so groß wie ein Kind. Er hat sich vor ihm verbeugt und ihn dann nicht gegessen."]]

const START := {
	"fumiko": [[["tk_hund_da"], "danach"], [["tk_hund_bleibt"], "bleibt"], [["tk_hund_geschmolzen"], "kalt"], [["fumiko_getroffen"], "wieder"]],
	"shun": [[["quest:tk_bild:9"], "danach"], [["shun_getroffen"], "wieder"]], "yuki": [[["quest:tk_film:9"], "danach"], [["yuki_getroffen"], "wieder"]],
	"sumi": [[["sumi_getroffen"], "wieder"]], "daigo": [[["quest:tk_ringer:9"], "danach"], [["tk_ringer_verloren"], "verloren"], [["daigo_getroffen"], "wieder"]],
	"riese": [[["tk_riese_garten"], "garten"], [["tk_riese_bleibt"], "bleibt"], [["riese_getroffen"], "wieder"]],
	"fukuhara": [[["quest:tk_kugel:9"], "danach"], [["fukuhara_getroffen"], "wieder"]], "kaede": [[["kaede_getroffen"], "wieder"]],
	"ren": [[["tk_bseite_gut"], "danach"], [["quest:tk_bseite:9"], "still"], [["ren_getroffen"], "wieder"]], "tanuma": [[["quest:tk_kai:9"], "danach"], [["tanuma_getroffen"], "wieder"]],
	"ogata": [[["quest:tk_post:9"], "danach"], [["ogata_getroffen"], "wieder"]], "chiyo": [[["chiyo_getroffen"], "wieder"]], "masa": [[["masa_getroffen"], "wieder"]],
	"tk_sockel": [[["tk_hund_da"], "da"], [["tk_zettel"], "zettel"], [["quest:tk_hund:3"], "drei"], [["ab:tk_hund:1"], "wieder"]],
	"tk_hund": [[["tk_hund_da"], "weg"], [["tk_hund_geschmolzen"], "weg"], [["tk_hund_gesehen"], "wieder"]],
	"tk_bildpult": [[["quest:tk_bild:9"], "danach"], [["quest:tk_bild:2"], "wahl"]], "tk_kapsel9": [[["quest:tk_film:9"], "danach"], [["quest:tk_film:2"], "zu"], [["quest:tk_film:1"], "klopfen"]],
	"tk_projektor": [[["quest:tk_film:9"], "danach"]], "tk_kugeln": [[["quest:tk_kugel:9"], "danach"], [["quest:tk_kugel:2"], "gewusst"]],
	"tk_kasse": [[["tk_laden_frei"], "danach"], [["quest:tk_laden:9"], "gebraucht"], [["kasse_getroffen"], "wieder"]],
	"tk_post": [[["tk_post_da"], "danach"]], "tk_band": [[["tk_band_gehoert"], "danach"]], "tk_lose": [[["tk_los"], "danach"]], "tk_brett": [[["tk_brett"], "danach"]], "tk_scheuche": [[["tk_scheuche_an"], "danach"]], "tk_telefon": [[["tk_telefon"], "danach"]], "tk_kirsche": [[["tk_kirsche"], "danach"]], "tk_glocke": [[["tk_glocke"], "danach"]], "tk_fahrplan": [[["tk_fahrplan"], "danach"]]}

const D := {
"tk_sockel": {
	"erst": {"t": "Ein Steinsockel mit vier Pfotenabdrücken. Ringsum Dosen, Blumen aus Draht und kleine Zettel: »Bin am Hund. Wo bist du?« Der Hund fehlt.", "do": ["quest:tk_hund:1"], "a": [
		{"t": "Einen Zettel lesen.", "zu": "zettel_l"}, {"t": "Jemanden nach dem Hund fragen.", "zu": ""}]},
	"zettel_l": {"t": "»Er war acht Jahre lang nicht da, und ich habe jeden Tag gewartet. Jetzt weiß ich, wie es ihm ging.« Darunter in anderer Schrift: »Frag Kaede. Sechs Hocker, hinter der Bahn. Die weiß immer, wer was getragen hat.«", "a": [{"t": "Sechs Hocker, hinter der Bahn.", "zu": ""}]},
	"wieder": {"t": "Vier Pfotenabdrücke. Jemand hat sie frisch geputzt.", "a": [{"t": "Einen Zettel lesen.", "zu": "zettel_l"}, {"t": "Weiter.", "zu": ""}]},
	"drei": {"t": "Vier Pfotenabdrücke, frisch geputzt. Jetzt fehlt nur noch jemand, der ihn herträgt.", "a": [
		{"t": "Einen Zettel hinlegen: »Bin kurz weg. Mir geht es gut. Der Hund.«", "zu": "zettel_n"},
		{"t": "Ich hole ihn.", "zu": ""}]},
	"zettel_n": {"t": "Du klemmst den Zettel unter eine Dose. Eine Pendlerin liest ihn, bevor du dich umdrehst. Sie liest ihn zweimal. Dann stellt sie sich gerade hin, als hätte sie jemand gegrüßt.", "do": ["set:tk_zettel", "set:tk_hund_bleibt", "quest:tk_hund:9", "xp:120", "ruf:4"], "a": [{"t": "(Weitergehen.)", "zu": ""}]},
	"zettel": {"t": "»Bin kurz weg. Mir geht es gut. Der Hund.« Darunter stehen inzwischen vierzig Antworten. Die meisten sind: »Lass dir Zeit.«", "a": [{"t": "(Weitergehen.)", "zu": ""}]},
	"da": {"t": "Er sitzt. Ein Ohr oben, eins geknickt, die Nase blank gerieben. Jemand hat ihm einen Schal umgebunden. Sieben Leute stehen herum und tun, als warteten sie auf jemanden.", "a": [{"t": "Die Nase reiben.", "zu": "nase"}, {"t": "Weiter.", "zu": ""}]},
	"nase": {"t": "Kalt und glatt und genau in der richtigen Höhe.", "a": [{"t": "Guter Hund.", "zu": ""}]}},
"tk_hund": {
	"erst": {"t": "Zwischen Farn und einem alten Rasenmäher sitzt ein Hund aus Bronze. Ein Ohr steht, eins ist geknickt. Vor ihm steht eine Schale mit frischem Wasser. Jemand hat ihm eine Decke auf den Rücken gelegt, gegen die Asche.", "do": ["set:tk_hund_gesehen", "xp:40"], "a": [
		{"t": "Wem gehört der Garten?", "zu": "garten"}, {"t": "Guter Hund.", "zu": ""}]},
	"garten": {"t": "Durch die offene Teehaustür sagt eine alte Stimme: »Er beißt nicht. Ich schon.«", "do": ["quest:tk_hund:2"], "a": [{"t": "(Ins Teehaus gehen.)", "zu": ""}]},
	"wieder": {"t": "Der Hund wartet. Das kann er wirklich gut.", "a": [
		{"t": "Ihn hochheben und zum Bahnhof tragen.", "wenn": ["quest:tk_hund:3"], "probe": ["kraft", 7], "zu": "tragen", "nein": "zu_schwer"},
		{"t": "»Nummer zehn, hilfst du mir kurz?«", "wenn": ["quest:tk_hund:3", "mit_zehn"], "zu": "zehn"},
		{"t": "Ihn an die Schrottritter verkaufen. Vierzig Kilo Bronze. (90 Watt)", "wenn": ["quest:tk_hund:3", "!ritter_feind", "!tk_ritter_ruhig"], "zu": "verkauf"},
		{"t": "Guter Hund.", "zu": ""}]},
	"zu_schwer": {"t": "Du hebst. Der Hund hebt nicht mit. Von drinnen kommt ein Geräusch, das sehr nach unterdrücktem Lachen klingt.", "a": [{"t": "Ich hole jemanden mit Armen.", "zu": ""}]},
	"tragen": {"t": "Vierzig Kilo sind viel, wenn man sie trägt, und wenig, wenn alle zusehen. Durch die Unterführung, über den Platz. Auf den letzten Metern gehen zwölf Leute neben dir her, und keiner sagt etwas. Als er sitzt, macht jemand ein Geräusch wie ein Zug, der ankommt.", "do": ["set:tk_hund_da", "quest:tk_hund:9", "xp:220", "ruf:14", "tat:tk_hund_da"], "a": [{"t": "Sitz. Bleib.", "zu": ""}]},
	"zehn": {"t": "ICH TRAGE IHN. (Nummer zehn nimmt ihn auf den Arm, wie man ein Kind trägt, das eingeschlafen ist.) DARF ICH FRAGEN, WIE LANGE ER GEWARTET HAT? … ACH. NUR SO KURZ.", "do": ["set:tk_hund_da", "quest:tk_hund:9", "xp:220", "ruf:14", "tat:tk_hund_da", "nah:zehn:2"], "a": [{"t": "Komm. Er kennt den Weg.", "zu": ""}]},
	"verkauf": {"t": "Zwei Ritter kommen mit einem Karren. Der jüngere schaut dem Hund ins Gesicht und dann schnell weg. »Neunzig«, sagt der andere. »Für Bronze ist das gut.« Aus dem Teehaus kommt kein Geräusch mehr.", "do": ["geld:90", "set:tk_hund_geschmolzen", "quest:tk_hund:9", "ruf:-22", "tat:tk_hund_geschmolzen"], "a": [{"t": "(Das Geld zählen.)", "zu": ""}]},
	"weg": {"t": "Ein runder Fleck im Gras, eine leere Wasserschale.", "a": [{"t": "(Weitergehen.)", "zu": ""}]}},

"kaede": {
	"erst": {"t": "Ein Hocker ist noch frei. Es ist immer genau einer frei, das ist die Kunst daran. Kaede. Du trinkst, ich vergesse nichts, danach sind wir quitt.", "do": ["set:kaede_getroffen"], "a": [
		{"t": "Ein Brief für dich.", "wenn": ["quest:tk_post:1", "hat:brief_kaede:1"], "zu": "brief"},
		{"t": "Wer hat den Hund mitgenommen?", "wenn": ["quest:tk_hund:1"], "zu": "hund"},
		{"t": "Was ist das hier für eine Gasse?", "zu": "gasse"},
		{"t": "Was schenkst du aus?", "zu": "", "do": ["laden:kaede"]},
		{"t": "Ich lasse den Hocker frei.", "zu": ""}]},
	"wieder": {"t": "Derselbe Hocker? Er hat sich deine Form gemerkt.", "a": [
		{"t": "Ein Brief für dich.", "wenn": ["quest:tk_post:1", "hat:brief_kaede:1"], "zu": "brief"},
		{"t": "Wer hat den Hund mitgenommen?", "wenn": ["quest:tk_hund:1"], "zu": "hund"},
		{"t": "Was weißt du über Fukuhara?", "wenn": ["quest:tk_kugel:0"], "zu": "kugel"},
		{"t": "Was weißt du über Nozomi?", "wenn": ["quest:tk_bseite:0"], "zu": "nozomi"},
		{"t": "Was ist das hier für eine Gasse?", "zu": "gasse"},
		{"t": "Was schenkst du aus?", "zu": "", "do": ["laden:kaede"]},
		{"t": "Gute Nacht, Kaede.", "zu": ""}]},
	"gasse": {"t": "Sechs Bars, jede drei Tatami groß, jede mit drei Hockern. Als das Wasser kam, saßen achtzehn Leute drin und haben beschlossen, auszutrinken. Sie sind heute noch nicht fertig. Okabe wollte die Gasse abreißen. Er kam, um zu messen, und ist vier Stunden geblieben.", "a": [{"t": "Und dann?", "zu": "gasse2"}, {"t": "Verstehe.", "zu": "wieder"}]},
	"gasse2": {"t": "Dann hat er geweint und gezahlt. In der Reihenfolge.", "do": ["einmal:tk_gasse:xp:20"], "a": [{"t": "Klingt nach ihm.", "zu": "wieder"}]},
	"hund": {"t": "Vor acht Jahren, im November, halb drei. Drei Tassen Tee, eine Dame, neunundsiebzig heute, damals einundsiebzig. Sie hat mit einer Schubkarre bezahlt. Leihweise, für eine Nacht. Am Morgen stand sie wieder vor der Tür, geputzt. Auf der Ladefläche war ein Kratzer, so breit wie eine Pfote.", "do": ["quest:tk_hund:2", "xp:40"], "a": [{"t": "Und du hast nichts gesagt?", "zu": "hund2"}, {"t": "Das Teehaus am Ende. Danke.", "zu": ""}]},
	"hund2": {"t": "Acht Jahre lang hat mich keiner gefragt. Alle haben nur geschimpft. Das ist nicht dasselbe.", "a": [{"t": "Stimmt.", "zu": ""}]},
	"kugel": {"t": "Fukuhara trinkt nur Wasser, das er selbst mitbringt. Trau keinem, der sein eigenes Wasser mitbringt. In seiner Halle sitzt an Kasten 17 ein Mann, der früher eine Kapsel hatte. Jetzt hat er Kasten 17.", "do": ["quest:tk_kugel:1"], "a": [{"t": "Ich sehe mir den Kasten an.", "zu": ""}]},
	"nozomi": {"t": "Hat einen Bruder. Ren, der mit den Platten. Sie haben zusammen angefangen, er am Schlagzeug. Dann kam das Fieber, und sein Gehör ist gegangen. Und sie hat weitergesungen. Seitdem wohnen sie hundert Schritte auseinander und grüßen beide nur mich.", "do": ["set:tk_weiss_bruder"], "a": [{"t": "Hundert Schritte sind viel.", "zu": "wieder"}]},
	"brief": {"t": "Ohne Absender. (Sie riecht daran, bevor sie ihn öffnet.) »Liebe K., ich habe deinen Hocker angesägt, damit du endlich mal herunterfällst und lachst. Entschuldige. Der Einschlag war lauter.« … Er steht da drüben, der Hocker. Dritte Bar. Ich habe mich achtundvierzig Jahre lang gefragt, warum der wackelt.", "do": ["nimm:brief_kaede:1", "set:tk_brief1", "xp:40"], "a": [
		{"t": "Und? Lachst du?", "zu": "brief2"}]},
	"brief2": {"t": "Setz dich hin, ich hole ihn. Einer von uns fällt gleich herunter.", "do": ["gib:wasser:2"], "a": [{"t": "Nach dir.", "zu": ""}]}},

"fumiko": {
	"erst": {"t": "Schuhe aus. Setz dich. Nicht dahin, da sitzt mein Mann. Er ist seit elf Jahren tot, aber er sitzt da gern. Fumiko Arai. Du kommst wegen Tee, wegen Go oder wegen des Hundes. Nur zwei davon kann ich empfehlen.", "do": ["set:fumiko_getroffen"], "a": [
		{"t": "Wegen des Hundes.", "wenn": ["ab:tk_hund:1"], "zu": "hund"},
		{"t": "Post für Sie.", "wenn": ["quest:tk_post:1", "hat:brief_fumiko:1"], "zu": "brief"},
		{"t": "Wegen Tee.", "zu": "tee"},
		{"t": "Wegen Go.", "zu": "go"},
		{"t": "Ich habe mich verlaufen.", "zu": ""}]},
	"wieder": {"t": "Du ziehst die Schuhe jetzt schon von allein aus. Aus dir wird noch was.", "a": [
		{"t": "Wegen des Hundes.", "wenn": ["ab:tk_hund:1", "!quest:tk_hund:9", "!quest:tk_hund:3"], "zu": "hund"},
		{"t": "Post für Sie.", "wenn": ["quest:tk_post:1", "hat:brief_fumiko:1"], "zu": "brief"},
		{"t": "Einen Tee, bitte.", "zu": "tee"},
		{"t": "Eine Partie Go?", "zu": "go"},
		{"t": "Auf Wiedersehen.", "zu": ""}]},
	"tee": {"t": "Grün, bitter, zwei Minuten. In zwei Minuten kann man sehr viel falsch machen, deshalb machen wir jetzt gar nichts. … So. Jetzt darfst du wieder.", "do": ["heile", "einmal:tk_tee:xp:20"], "a": [{"t": "Danke.", "zu": ""}]},
	"go": {"t": "Das Brett steht drüben. Es fehlt ein Zug, seit achtundvierzig Jahren. Mein Mann war dran. Wenn du ihn findest, sag nichts, setz ihn einfach.", "a": [{"t": "Ich sehe es mir an.", "zu": ""}]},
	"hund": {"t": "Die Schrottritter hatten einen Karren dabei und eine Säge. Da war es halb drei. Ich hatte Rücken und eine Schubkarre. Seitdem sitzt er im Garten, und jeden Abend erzähle ich ihm, wer heute nicht gekommen ist.", "do": ["quest:tk_hund:2"], "a": [
		{"t": "Die ganze Stadt wartet an einem leeren Sockel auf ihn.", "zu": "ueberlegen"},
		{"t": "Er sieht zufrieden aus.", "zu": "zufrieden"},
		{"t": "Das war Diebstahl, Frau Arai.", "zu": "dieb"}]},
	"dieb": {"t": "Ja. Der beste, den ich je begangen habe. Willst du mich verhaften? Ich brauche ungefähr eine Stunde bis zur Tür.", "a": [{"t": "Die ganze Stadt wartet auf ihn.", "zu": "ueberlegen"}, {"t": "Vergessen Sie es.", "zu": ""}]},
	"zufrieden": {"t": "Er hat ein Gesicht, das immer zufrieden aussieht. Das ist das Traurige an Bronze.", "a": [{"t": "Und wenn man ihn fragt, wo er hinwill?", "zu": "ueberlegen"}]},
	"ueberlegen": {"t": "Sie legen ihm Dosen hin, habe ich gehört. Und Zettel. (Sie gießt Tee nach, obwohl die Tasse voll ist.) … Wenn ihn jemand trägt, der ihn nicht fallen lässt, dann soll er gehen. Und wenn du findest, er soll hierbleiben, dann schreib es ihnen wenigstens hin. Man lässt niemanden acht Jahre im Ungewissen. Das habe ich auch erst jetzt verstanden.", "do": ["quest:tk_hund:3", "xp:50"], "a": [{"t": "Ich kümmere mich darum.", "zu": ""}]},
	"brief": {"t": "Für mich? (Aus dem Umschlag rollt ein schwarzer Go-Stein.) »Fumi, ich bin in Yokohama und komme erst morgen. Mein Zug ist der Stein, den ich dir schicke. Rechts oben. Du hast verloren. Koch schon mal.« … Dieser Mistkerl. Rechts oben. Er hat recht.", "do": ["nimm:brief_fumiko:1", "set:tk_brief4", "set:tk_go_tipp", "xp:50"], "a": [{"t": "Er hat gewonnen.", "zu": "brief2"}, {"t": "Soll ich den Stein setzen?", "zu": "brief2"}]},
	"brief2": {"t": "Setz ihn. Ich kann gerade nicht so gut sehen. Es ist der Dampf.", "a": [{"t": "Natürlich.", "zu": ""}]},
	"danach": {"t": "Ich gehe jetzt jeden Dienstag zum Bahnhof. Eine Stunde hin, eine Stunde zurück, dazwischen sitze ich am Hund. Man trifft da Leute. Ich hatte vergessen, dass es so viele sind.", "a": [
		{"t": "Post für Sie.", "wenn": ["quest:tk_post:1", "hat:brief_fumiko:1"], "zu": "brief"}, {"t": "Einen Tee, bitte.", "zu": "tee"}, {"t": "Eine Partie Go?", "zu": "go"}, {"t": "Bis Dienstag.", "zu": ""}]},
	"bleibt": {"t": "Gestern kam ein Mann mit einer Krawatte durch den Garten, hat sich neben den Hund gesetzt und eine Stunde nichts gesagt. Dann hat er sich bedankt. Bei mir! Morgen will er seine Kollegen mitbringen. Ich brauche mehr Tassen.", "a": [
		{"t": "Post für Sie.", "wenn": ["quest:tk_post:1", "hat:brief_fumiko:1"], "zu": "brief"}, {"t": "Einen Tee, bitte.", "zu": "tee"}, {"t": "Eine Partie Go?", "zu": "go"}, {"t": "Das freut mich.", "zu": ""}]},
	"kalt": {"t": "Es ist kein Tee mehr da.", "a": [{"t": "Post für Sie.", "wenn": ["quest:tk_post:1", "hat:brief_fumiko:1"], "zu": "brief"}, {"t": "(Gehen.)", "zu": ""}]}},

"shun": {
	"erst": {"t": "Setzen Sie sich ans Fenster, da sieht man es am besten. Also, man sieht es überall am besten, es ist elf Meter hoch. Shun Wada. Ich bin zuständig für das Lächeln.", "do": ["set:shun_getroffen"], "a": [
		{"t": "Warum zeigt die Leinwand immer dasselbe?", "zu": "bild"}, {"t": "Es ist etwas unheimlich.", "zu": "unheimlich"}, {"t": "Schöne Aussicht.", "zu": ""}]},
	"unheimlich": {"t": "Etwas? Ich träume davon. Mein Vater hat es gewartet, mein Großvater hat es eingeschaltet. Es war für einen Tag gedacht. Eine Zahnpasta.", "a": [{"t": "Dann schalten Sie doch um.", "zu": "bild"}]},
	"bild": {"t": "Das Bildband fehlt. Darauf ist alles andere: Schrift, Nachrichten, Farben. Mein Großvater hat es am Morgen des Einschlags verliehen, an das Kino Mitternacht, drüben an der Hangstraße. ›Nur für einen Tag‹, steht im Buch. In unserer Familie dauert alles einen Tag.", "do": ["quest:tk_bild:1"], "a": [{"t": "Ich frage im Kino.", "zu": ""}]},
	"wieder": {"t": "Es lächelt noch. Ich habe nachgesehen.", "a": [
		{"t": "Hier ist Ihr Bildband.", "wenn": ["quest:tk_bild:1", "hat:bildband:1"], "zu": "band"},
		{"t": "Warum zeigt die Leinwand immer dasselbe?", "wenn": ["quest:tk_bild:0"], "zu": "bild"},
		{"t": "Halten Sie durch.", "zu": ""}]},
	"band": {"t": "»ALLES ANDERE«. Großvaters Schrift! (Er hält die Rolle wie ein Neugeborenes.) Jetzt müsste nur noch jemand entscheiden, was da steht. Ich kann das nicht. Ich habe mein Leben lang nur gelächelt. Das Pult steht da vorn an der Wand. Bitte.", "do": ["nimm:bildband:1", "quest:tk_bild:2", "xp:60"], "a": [{"t": "Ich überlege mir etwas.", "zu": ""}]},
	"danach": {"t": "Leute bleiben stehen! Früher sind sie schneller gegangen. Ich habe heute zum ersten Mal schlecht gelaunt gefrühstückt, es war wunderbar.", "a": [{"t": "Guten Appetit.", "zu": ""}]}},
"tk_bildpult": {
	"erst": {"t": "Ein Pult mit einem einzigen Knopf, blank gerieben. Beschriftung: LÄCHELN. Daneben ein leerer Schlitz, so breit wie eine Bandrolle.", "a": [{"t": "Lächeln drücken.", "zu": "knopf"}, {"t": "Lassen.", "zu": ""}]},
	"knopf": {"t": "Es lächelt. Es hat vorher auch gelächelt.", "a": [{"t": "Beruhigend.", "zu": ""}]},
	"wahl": {"t": "Das Band läuft. Der Bildschirm fragt höflich: WAS SOLL TOKIO SEHEN?", "a": [
		{"t": "Die Namen von allen, die jemanden suchen.", "zu": "leute"},
		{"t": "Was wirklich da oben hängt. Und wer es hätte abschalten sollen.", "wenn": ["wissen_himmel"], "zu": "himmel"},
		{"t": "»KUGELHALLE GLÜCK. NUR HEUTE.« Fukuhara zahlt dafür. (120 Watt)", "wenn": ["fukuhara_getroffen"], "zu": "werbung"},
		{"t": "Ich denke noch nach.", "zu": ""}]},
	"leute": {"t": "Du tippst den ersten Namen, der dir einfällt, und »wird gesucht von«. Unten auf der Kreuzung bleibt eine Frau stehen. Dann zwei. Nach einer Stunde reicht die Schlange vor dem Café bis zum Bahnhof, und Shun Wada schreibt mit, mit offenem Mund.", "do": ["set:tk_bild_leute", "quest:tk_bild:9", "xp:240", "ruf:14", "tat:tk_bild_leute"], "a": [{"t": "Der Nächste, bitte.", "zu": ""}]},
	"himmel": {"t": "ZEHN STATIONEN HALTEN DAS GRAU FEST. NIEMAND HAT SIE ABGESCHALTET. ES GIBT EINEN HEBEL. Der Verkehr auf der Kreuzung hält an, was etwas heißt, denn es sind nur Fußgänger. Lange sagt niemand etwas. Dann ruft einer: »Ich hab's gewusst!«, und alle anderen rufen: »Hast du nicht!«", "do": ["set:tk_bild_himmel", "quest:tk_bild:9", "xp:220", "ruf:6", "tat:tk_bild_himmel"], "a": [{"t": "Jetzt wissen es alle.", "zu": ""}]},
	"werbung": {"t": "KUGELHALLE GLÜCK. NUR HEUTE. Die Buchstaben drehen sich. Shun Wada schaut lange hin. »Es blinkt«, sagt er. »Das Lächeln hat nie geblinkt.«", "do": ["set:tk_bild_werbung", "quest:tk_bild:9", "geld:120", "ruf:-8", "xp:60", "tat:tk_bild_werbung"], "a": [{"t": "Geschäft ist Geschäft.", "zu": ""}]},
	"danach": {"t": "Neben dem Knopf LÄCHELN klebt jetzt ein Zettel: Nur im Notfall.", "a": [{"t": "Sehr gut.", "zu": ""}]}},

"yuki": {
	"erst": {"t": "Einmal »Der Leuchtturm von Morgen«? Vier Rollen, acht Watt. Es waren mal fünf Rollen, zehn Watt. Yuki Hayami. Ich führe vor, was da ist.", "do": ["set:yuki_getroffen"], "a": [
		{"t": "Was ist mit Rolle fünf?", "zu": "rolle"},
		{"t": "Haben Sie das Bildband der großen Leinwand?", "wenn": ["quest:tk_bild:1", "!hat:bildband:1"], "zu": "bildband"},
		{"t": "Einmal vier Fünftel, bitte. (8 Watt)", "wenn": ["geld:8", "!tk_film_gesehen"], "zu": "film"},
		{"t": "Später.", "zu": ""}]},
	"wieder": {"t": "Der Leuchtturm geht gleich aus. Also im Film. Danach wird es weiß, und alle seufzen.", "a": [
		{"t": "Hier ist Rolle fünf.", "wenn": ["hat:letzte_rolle:1"], "zu": "zeigen"},
		{"t": "Es gibt keinen Schluss mehr. Ich erzähle ihnen einen.", "wenn": ["quest:tk_film:2", "!hat:letzte_rolle:1"], "zu": "erzaehlen"},
		{"t": "Was ist mit Rolle fünf?", "wenn": ["quest:tk_film:0"], "zu": "rolle"},
		{"t": "Haben Sie das Bildband der großen Leinwand?", "wenn": ["quest:tk_bild:1", "!hat:bildband:1"], "zu": "bildband"},
		{"t": "Einmal vier Fünftel, bitte. (8 Watt)", "wenn": ["geld:8", "!tk_film_gesehen"], "zu": "film"},
		{"t": "Bis später.", "zu": ""}]},
	"rolle": {"t": "Weg. Am Tag des Einschlags, mitten in der Vorstellung, ist der Vorführer mit ihr hinausgelaufen. Der Saal wartet noch, manche sind die Enkel von denen, die damals saßen. Jeder hat seinen eigenen Schluss. Es gab schon Scheidungen deswegen. Und im Kapselhotel, Kapsel neun, wohnt einer, der nie auszieht und nie einen Namen sagt.", "do": ["quest:tk_film:1"], "a": [{"t": "Ich klopfe mal an.", "zu": ""}]},
	"film": {"t": "Ein Leuchtturmwärter wartet auf ein Schiff. Das Schiff wartet auf besseres Wetter. In der vierten Rolle geht das Licht im Turm aus, er steigt die Treppe hinauf, er legt die Hand an die Tür, und dann ist die Leinwand weiß. Der ganze Saal seufzt. Es ist ein sehr geübter Seufzer.", "do": ["geld:-8", "set:tk_film_gesehen", "xp:30"], "a": [{"t": "Und was ist hinter der Tür?", "zu": "rolle"}, {"t": "(Mitseufzen.)", "zu": ""}]},
	"bildband": {"t": "Das Band? Ach du … Wir benutzen es als Türstopper. Seit ich hier bin. Es steht »ALLES ANDERE« drauf, ich dachte, das ist ein Witz. Nimm es. Nein, warte, die Tür. So. Jetzt.", "do": ["gib:bildband:1", "xp:30"], "a": [{"t": "Danke. Achtung, Tür.", "zu": ""}]},
	"zeigen": {"t": "(Sie liest die Dose. Sie liest sie noch einmal.) »Nicht zeigen. Noch nicht.« … Wenn ich die einlege, ist es vorbei. Dann war es achtundvierzig Jahre lang ein offenes Ende und ab heute Abend nur noch ein Film. Was meinst du?", "a": [
		{"t": "Einlegen. Sie haben lange genug gewartet.", "zu": "ende"},
		{"t": "Verstecken. Manche Türen sind schöner zu.", "zu": "verstecken"}]},
	"ende": {"t": "Es wird dunkel. Hinter der Tür im Leuchtturm steht … Du verrätst es niemandem. Als das Licht angeht, sagt lange keiner etwas. Dann steht eine alte Frau auf und verbeugt sich vor der Leinwand. Dann der ganze Saal. In der letzten Reihe sitzt ein sehr alter Mann im Schlafanzug.", "do": ["nimm:letzte_rolle:1", "set:tk_film_zu", "quest:tk_film:9", "xp:220", "ruf:12", "geld:40"], "a": [{"t": "(Leise hinausgehen.)", "zu": ""}]},
	"verstecken": {"t": "Gut. … Gut! Dann weiß es außer ihm und dir und mir keiner. (Sie schiebt die Dose unter die Kasse, zu den Popcorntüten.) Heute Abend wird der Seufzer besonders schön. Ich werde mitseufzen und dabei grinsen.", "do": ["nimm:letzte_rolle:1", "set:tk_film_offen", "quest:tk_film:9", "xp:160", "ruf:5", "geld:25"], "a": [{"t": "Kein Wort.", "zu": ""}]},
	"erzaehlen": {"t": "Du? Vor vollem Saal? Die haben achtundvierzig Jahre Vorsprung! … Na gut. Wenn es weiß wird, gehst du nach vorn.", "a": [
		{"t": "»Hinter der Tür steht jemand, der auch gewartet hat.«", "probe": ["stimme", 6], "zu": "erz_gut", "nein": "erz_na"},
		{"t": "»Hinter der Tür ist eine Treppe. Nach unten. Er geht nach Hause.«", "probe": ["reden", 56], "zu": "erz_gut", "nein": "erz_na"},
		{"t": "Lieber nicht.", "zu": ""}]},
	"erz_gut": {"t": "Es ist so still, dass man den Projektor abkühlen hört. »Ja«, sagt jemand in Reihe drei. »Ja, so war es.« Und dann reden alle gleichzeitig, und keiner streitet. Yuki steht hinten und wischt sich mit dem Kartenblock die Augen.", "do": ["set:tk_film_zu", "quest:tk_film:9", "xp:240", "ruf:14", "geld:40"], "a": [{"t": "Ende.", "zu": ""}]},
	"erz_na": {"t": "»Buh«, sagt jemand freundlich. »Das hatten wir schon 2061.« Aber sie klatschen, weil du dich getraut hast. Und streiten sich danach zwei Stunden lang, so gut wie lange nicht mehr.", "do": ["set:tk_film_offen", "quest:tk_film:9", "xp:110", "ruf:4"], "a": [{"t": "Gern geschehen.", "zu": ""}]},
	"danach": {"t": "Wir spielen jetzt einen zweiten Film. Jemand hat ihn im Kabelparadies gefunden. Er hat alle Rollen, aber keinen Ton. Ich spreche mit. Alle Rollen. Auch das Pferd.", "a": [
		{"t": "Haben Sie das Bildband der großen Leinwand?", "wenn": ["quest:tk_bild:1", "!hat:bildband:1"], "zu": "bildband"}, {"t": "Toi, toi, toi.", "zu": ""}]}},
"tk_projektor": {
	"erst": {"t": "Der Projektor ist warm wie ein Tier. Vier Spulen, viermal geklebt, das Fach für die fünfte ist leer und staubfrei. Jemand wischt es jeden Tag aus.", "a": [{"t": "(Leise sein.)", "zu": ""}]},
	"danach": {"t": "Das fünfte Fach ist nicht mehr leer. Darin liegt ein Butterbrot.", "a": [{"t": "Auch schön.", "zu": ""}]}},

"sumi": {
	"erst": {"t": "(Sehr leise.) Willkommen im Kapselhotel. Bitte flüstern Sie. Die Wände sind so dünn, dass wir alle dieselben Träume haben. Sumi Tanabe. Eine Nacht acht Watt.", "do": ["set:sumi_getroffen"], "a": [
		{"t": "Eine Kapsel für heute. (8 Watt, 10 Stunden)", "wenn": ["geld:8"], "zu": "bett"},
		{"t": "Wer wohnt in Kapsel neun?", "wenn": ["quest:tk_film:1"], "zu": "neun"},
		{"t": "Dieselben Träume?", "zu": "traum"},
		{"t": "(Flüsternd gehen.)", "zu": ""}]},
	"wieder": {"t": "(Sehr leise.) Sie schon wieder. Zimmer vierzehn hat nach Ihnen gefragt. Im Schlaf.", "a": [
		{"t": "Eine Kapsel für heute. (8 Watt, 10 Stunden)", "wenn": ["geld:8"], "zu": "bett"},
		{"t": "Wer wohnt in Kapsel neun?", "wenn": ["quest:tk_film:1"], "zu": "neun"},
		{"t": "Dieselben Träume?", "zu": "traum"},
		{"t": "(Flüsternd gehen.)", "zu": ""}]},
	"bett": {"t": "Kapsel elf. Bitte nicht aufsetzen, das hat noch nie jemand geschafft.", "do": ["geld:-8", "ruhe"], "a": [{"t": "(Sehr gut schlafen.)", "zu": ""}]},
	"traum": {"t": "Montags ist es meistens ein Aufzug. Er fährt sehr lange nach oben, und wenn die Tür aufgeht, ist da Wetter. Neulich kam eine Kuh vor. Die Hälfte der Gäste wusste nicht, was das ist.", "do": ["einmal:tk_traum:xp:20"], "a": [{"t": "Ich träume heute etwas Nettes.", "zu": "wieder"}]},
	"neun": {"t": "Ein Herr. Er war vor mir da. Er war vor meiner Mutter da. Er zahlt jeden Monat pünktlich, in Kinokarten von 2049. Ich nehme sie an. Es erschien mir unhöflich zu fragen.", "a": [{"t": "Darf ich klopfen?", "zu": "neun2"}]},
	"neun2": {"t": "Leise. Hinten rechts, untere Reihe.", "a": [{"t": "Danke.", "zu": ""}]}},
"tk_kapsel9": {
	"erst": {"t": "Kapsel neun. Der Vorhang ist zu. Dahinter atmet jemand, sehr gleichmäßig, wie jemand, der so tut, als ob er schläft.", "a": [{"t": "Nicht stören.", "zu": ""}]},
	"klopfen": {"t": "»Belegt«, sagt eine alte Stimme hinter dem Vorhang. »Seit 2049.«", "a": [
		{"t": "»Im Kino warten sie auf Rolle fünf.«", "zu": "rolle"},
		{"t": "»Was ist hinter der Tür im Leuchtturm?«", "wenn": ["tk_film_gesehen"], "zu": "tuer"},
		{"t": "Leise in die Kapsel greifen, wenn er schläft.", "probe": ["schleichen", 50], "zu": "klau", "nein": "wach"},
		{"t": "Später.", "zu": ""}]},
	"rolle": {"t": "Lange nichts. »Ich habe sie gesehen«, sagt er dann. »Ich war der Einzige. Ich habe gedacht: Das kann man denen nicht zeigen. Nicht heute. Also bin ich gerannt, und als ich mich umdrehte, war der Himmel weg.«", "a": [
		{"t": "»Es ist nicht mehr heute. Es ist achtundvierzig Jahre später.«", "probe": ["reden", 52], "zu": "gibt", "nein": "bleibt_zu"},
		{"t": "»Behalten Sie sie. Ich erzähle ihnen einen eigenen Schluss.«", "zu": "eigen"},
		{"t": "»Ich komme wieder.«", "zu": ""}]},
	"tuer": {"t": "Der Vorhang geht einen Finger breit auf. »Du hast ihn gesehen? Alle vier? Und du fragst nach der Tür, nicht nach dem Schiff.« Pause. »Alle fragen immer nach dem Schiff.« Eine dünne Hand schiebt eine flache Dose heraus. »Sag ihr, sie soll den Ton in der Mitte leiser machen.«", "do": ["gib:letzte_rolle:1", "quest:tk_film:2", "xp:100"], "a": [{"t": "»Kommen Sie heute Abend.«", "zu": "komm"}]},
	"gibt": {"t": "Es raschelt. Etwas Flaches, Rundes schiebt sich unter dem Vorhang durch. »Achtundvierzig. Ich dachte, höchstens eine Woche.« Dann: »Ist sie voll, die Vorstellung?«", "do": ["gib:letzte_rolle:1", "quest:tk_film:2", "xp:90"], "a": [{"t": "»Bis auf den letzten Platz. Ihrer ist noch frei.«", "zu": "komm"}]},
	"komm": {"t": "»Ich habe nichts anzuziehen.« Sehr lange nichts. »Ich könnte im Schlafanzug kommen. Es ist ja dunkel.«", "a": [{"t": "»Bis heute Abend.«", "zu": ""}]},
	"bleibt_zu": {"t": "»Belegt«, sagt er noch einmal, aber es klingt müder.", "a": [{"t": "»Behalten Sie sie. Ich erzähle ihnen einen eigenen Schluss.«", "zu": "eigen"}, {"t": "Später.", "zu": ""}]},
	"eigen": {"t": "Etwas hinter dem Vorhang lacht, ganz eingerostet. »Das hätte ich auch tun sollen. Mach ihn gut.«", "do": ["quest:tk_film:2", "xp:60"], "a": [{"t": "»Ich gebe mir Mühe.«", "zu": ""}]},
	"klau": {"t": "Du hast sie. Flach, kalt, rund. Hinter dem Vorhang ist das Atmen kurz weg und dann wieder da. Er hat dich gehört. Er hat nichts gesagt.", "do": ["gib:letzte_rolle:1", "quest:tk_film:2", "ruf:-4", "xp:50"], "a": [{"t": "(Gehen.)", "zu": ""}]},
	"wach": {"t": "»Ich habe seit 2049 nicht geschlafen«, sagt die Stimme. »Ich ruhe nur die Augen.«", "a": [{"t": "Verzeihung.", "zu": ""}]},
	"zu": {"t": "Hinter dem Vorhang wird etwas gebügelt.", "a": [{"t": "(Leise weitergehen.)", "zu": ""}]},
	"danach": {"t": "Der Vorhang ist offen, das Bett gemacht. Auf dem Kissen liegt eine Kinokarte mit dem Datum von heute.", "a": [{"t": "(Lächeln.)", "zu": ""}]}},

"daigo": {
	"erst": {"t": "HALT! Barfuß oder gar nicht! Gut. Willkommen bei den Blechringern! Zwei Tonnen, zwei Seile, null Verletzte, wenn man die Halle nicht mitzählt. Daigo Mori, Trainer. Der da vorn ist der Rote Riese. Vierhundertzwölf Siege!", "do": ["set:daigo_getroffen"], "a": [
		{"t": "Post für Daigo Mori.", "wenn": ["quest:tk_post:1", "hat:brief_daigo:1"], "zu": "brief"},
		{"t": "Er verbeugt sich seit fünf Minuten.", "zu": "problem"},
		{"t": "Ich bräuchte starke Arme für einen Hund aus Bronze.", "wenn": ["quest:tk_hund:3"], "zu": "hund"},
		{"t": "Ich schaue nur.", "zu": ""}]},
	"wieder": {"t": "BARFUSS! Ach, du. Gut. Und?", "a": [
		{"t": "Post für Daigo Mori.", "wenn": ["quest:tk_post:1", "hat:brief_daigo:1"], "zu": "brief"},
		{"t": "Er liegt. Mein Preis?", "wenn": ["quest:tk_ringer:2"], "zu": "preis"},
		{"t": "Ich trete an.", "wenn": ["quest:tk_ringer:1"], "zu": "antreten"},
		{"t": "Er will nicht mehr kämpfen, Daigo. Er will gießen.", "wenn": ["quest:tk_ringer:1", "tk_riese_wunsch"], "zu": "giessen"},
		{"t": "Was ist mit dem Riesen los?", "wenn": ["quest:tk_ringer:0"], "zu": "problem"},
		{"t": "Ich bräuchte starke Arme für einen Hund aus Bronze.", "wenn": ["quest:tk_hund:3"], "zu": "hund"},
		{"t": "Weitermachen.", "zu": ""}]},
	"problem": {"t": "(Er flüstert. Es ist das lauteste Flüstern, das du je gehört hast.) ER WILL NICHT MEHR. Er verbeugt sich, dann verbeugt er sich noch mal, und dann ist die Vorstellung vorbei. Die Leute wollen ihr Geld zurück! Ich brauche EINEN richtigen Kampf. Gegen einen Menschen! Achtzig Watt. Es wird keiner gestorben, das ist hier verboten.", "do": ["quest:tk_ringer:1"], "a": [
		{"t": "Ich trete an.", "zu": "antreten"}, {"t": "Hat ihn mal jemand gefragt, was er will?", "zu": "gefragt"}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"gefragt": {"t": "GEFRAGT? … Gefragt. Nein. Frag du. Mich siezt er.", "a": [{"t": "Mache ich.", "zu": ""}]},
	"antreten": {"t": "JA! Leute! LEUTE! Ein Mensch! … Regeln: raus aus dem Seil oder flach auf dem Boden, dann ist Schluss. Verbeugen! ER verbeugt sich sowieso. UND LOS!", "a": [
		{"t": "(Verbeugen und los. Kampf)", "zu": "", "do": ["kampf:ringtk"]}, {"t": "Moment noch.", "zu": ""}]},
	"verloren": {"t": "Du liegst! WUNDERBAR gelegen! So hat hier seit Jahren keiner gelegen! Noch mal? Der Riese hat sich Sorgen gemacht, er hat dir ein Kissen gebracht.", "do": ["los:tk_ringer_verloren"], "a": [{"t": "Noch mal.", "zu": "antreten"}, {"t": "Gleich. Erst das Kissen.", "zu": ""}]},
	"preis": {"t": "ACHTZIG WATT! Und die Halle ist voll, hörst du das? Das ist eine volle Halle! Und er? Er hat sich vor dir verbeugt, bevor er umgefallen ist. Das hat er noch nie. Was mache ich jetzt mit ihm?", "do": ["geld:80", "xp:120", "ruf:6"], "a": [
		{"t": "Lass ihn gehen. Er hat genug gewonnen.", "zu": "giessen2"}, {"t": "Noch vierhundertzwölf Kämpfe.", "zu": "weiter"}]},
	"giessen": {"t": "GIESSEN? Vierhundertzwölf Siege, und er will … (Er sieht zum Riesen hinüber. Der Riese hält eine leere Teeschale, als wäre ein Vogel darin.) … Ich habe ihn gebaut, weißt du. Aus einem Kran. Ich dachte, Kräne wollen heben.", "a": [
		{"t": "Vielleicht wollte er immer nur etwas hochheben, das wächst.", "zu": "giessen2"},
		{"t": "Er kann ja beides: mittwochs Ringkampf, sonst Rettich.", "probe": ["handeln", 46], "zu": "beides", "nein": "giessen2"}]},
	"giessen2": {"t": "GUT. (Leiser.) Gut. RIESE! Du bist frei! … Er verbeugt sich. Natürlich verbeugt er sich. Und wer kämpft jetzt? Der Blaue? Der Blaue schläft beim Verbeugen ein! … Na, dann schlafen wir eben um die Wette.", "do": ["set:tk_riese_garten", "quest:tk_ringer:9", "xp:180", "ruf:10"], "a": [{"t": "Barfuß, versteht sich.", "zu": ""}]},
	"beides": {"t": "MITTWOCHS! Mit Rettich-Pause! »DER GÄRTNER KOMMT ZURÜCK!« Das ist ein Plakat! Das ist DAS Plakat! Hier, dein Anteil, bevor ich es mir anders überlege.", "do": ["set:tk_riese_garten", "quest:tk_ringer:9", "xp:220", "ruf:12", "geld:60"], "a": [{"t": "Ich nehme Reihe eins.", "zu": ""}]},
	"weiter": {"t": "SO redet ein Fan! (Der Rote Riese stellt die Teeschale weg und geht in die Mitte des Rings. Er verbeugt sich. Etwas langsamer als vorher.)", "do": ["set:tk_riese_bleibt", "quest:tk_ringer:9", "xp:40", "ruf:-3"], "a": [{"t": "Bis zum nächsten Mal.", "zu": ""}]},
	"hund": {"t": "DER HUND? Unser Hund? Ich habe mir an dem Hund meinen ersten Korb geholt! RIESE! ARBEIT!", "a": [{"t": "Er soll ihn nicht fallen lassen.", "zu": "hund2"}]},
	"hund2": {"t": "Der Rote Riese trägt den Hund mit zwei Fingern und einem ganzen Gesicht voll Vorsicht. Quer durch die Altstadt, unter der Bahn hindurch, über den Platz. Alle Leute machen Platz und gehen dann hinterher. Als der Hund sitzt, verbeugt sich der Riese. Alle verbeugen sich mit.", "do": ["set:tk_hund_da", "set:tk_riese_traegt", "quest:tk_hund:9", "xp:220", "ruf:14", "tat:tk_hund_da"], "a": [{"t": "Sitz. Bleib.", "zu": ""}]},
	"brief": {"t": "FÜR MICH? (Er dreht den Umschlag um. Er wird sehr leise. Du wusstest nicht, dass er das kann.) Den habe ich geschrieben. Da war ich sieben. An mich, wenn ich groß bin. »Lieber Daigo, bist du stark geworden? Hast du einen Roboter? Hör nicht auf zu rennen.« … Entschuldigung. Ich muss kurz rennen.", "do": ["nimm:brief_daigo:1", "set:tk_brief2", "xp:40"], "a": [{"t": "Renn.", "zu": ""}]},
	"danach": {"t": "Die Halle ist VOLL! Der Blaue ist gestern im Stehen eingeschlafen und hat trotzdem gewonnen! Das Publikum ist mit ihm eingeschlafen! ES WAR DER SCHÖNSTE ABEND!", "a": [
		{"t": "Post für Daigo Mori.", "wenn": ["quest:tk_post:1", "hat:brief_daigo:1"], "zu": "brief"},
		{"t": "Ich bräuchte starke Arme für einen Hund aus Bronze.", "wenn": ["quest:tk_hund:3"], "zu": "hund"}, {"t": "Gute Nacht!", "zu": ""}]}},
"riese": {
	"erst": {"t": "(Er verbeugt sich.) GUTEN ABEND. ICH BIN DER ROTE RIESE. ICH WERDE SIE JETZT SEHR VORSICHTIG WERFEN. (Er verbeugt sich noch einmal.) ES SEI DENN, SIE MÖCHTEN NICHT.", "do": ["set:riese_getroffen"], "a": [
		{"t": "Möchtest du denn?", "zu": "wunsch"}, {"t": "(Zurückverbeugen.)", "zu": "verbeugen"}, {"t": "Heute nicht.", "zu": ""}]},
	"verbeugen": {"t": "(Er verbeugt sich.) (Du verbeugst dich.) (Er verbeugt sich.) DAS WAR SEHR SCHÖN. SO KÖNNTE ES IMMER SEIN.", "do": ["einmal:tk_verbeugt:xp:20"], "a": [{"t": "Möchtest du überhaupt noch kämpfen?", "zu": "wunsch"}, {"t": "(Letzte Verbeugung.)", "zu": ""}]},
	"wunsch": {"t": "ICH HABE VIERHUNDERTZWÖLF KOLLEGEN AUF DEN BODEN GELEGT. SIE SAHEN JEDES MAL ÜBERRASCHT AUS. HINTER DEM BÜRO VON HERRN OKABE GIBT ES EINEN GARTEN. DORT LEGT MAN AUCH ETWAS AUF DEN BODEN. ABER ES STEHT DANN WIEDER AUF UND IST GRÖSSER.", "do": ["set:tk_riese_wunsch", "quest:tk_ringer:1", "xp:40"], "a": [{"t": "Ich rede mit Daigo.", "zu": ""}]},
	"wieder": {"t": "(Er verbeugt sich.)", "a": [{"t": "(Zurückverbeugen.)", "zu": "verbeugen"}, {"t": "Möchtest du überhaupt noch kämpfen?", "wenn": ["!tk_riese_wunsch"], "zu": "wunsch"}, {"t": "Bis gleich.", "zu": ""}]},
	"bleibt": {"t": "(Er verbeugt sich.) VIERHUNDERTDREIZEHN. (Er sagt es, wie man eine Hausnummer sagt.)", "a": [{"t": "(Weggehen.)", "zu": ""}]},
	"garten": {"t": "PSSST. DER RETTICH SCHLÄFT. (Er hält eine Gießkanne, die in seiner Hand aussieht wie ein Fingerhut.) GESTERN KAM EINE SCHNECKE. ICH HABE MICH VERBEUGT. SIE AUCH, GLAUBE ICH.", "a": [{"t": "Er wächst gut.", "zu": "garten2"}, {"t": "Weiterschlafen lassen.", "zu": ""}]},
	"garten2": {"t": "ER IST SCHON GRÖSSER ALS MEIN ERSTER GEGNER. HIER, NEHMEN SIE EINEN MIT. ICH HABE MICH VON IHM VERABSCHIEDET.", "do": ["einmal:tk_rettich:gib:brot:2"], "a": [{"t": "(Sich beim Rettich bedanken.)", "zu": ""}]}},

"fukuhara": {
	"erst": {"t": "Willkommen, willkommen! In diesem Haus hat jeder schon einmal gewonnen. Zusammen, meine ich. Einer. Fukuhara. Darf ich Ihnen einen Hocker anwärmen?", "do": ["set:fukuhara_getroffen"], "a": [{"t": "Unter Kasten 17 klebt ein Magnet.", "wenn": ["quest:tk_kugel:2"], "zu": "ertappt"},
		{"t": "An Kasten 17 gewinnt nie jemand.", "zu": "siebzehn"},
		{"t": "Würden Sie für die große Leinwand zahlen?", "wenn": ["ab:tk_bild:1", "!quest:tk_bild:9"], "zu": "leinwand"},
		{"t": "Ich spiele nicht.", "zu": ""}]},
	"wieder": {"t": "Da sind Sie ja! Die Kugeln haben schon nach Ihnen gefragt.", "a": [
		{"t": "Unter Kasten 17 klebt ein Magnet.", "wenn": ["quest:tk_kugel:2"], "zu": "ertappt"},
		{"t": "An Kasten 17 gewinnt nie jemand.", "wenn": ["quest:tk_kugel:0"], "zu": "siebzehn"},
		{"t": "Würden Sie für die große Leinwand zahlen?", "wenn": ["ab:tk_bild:1", "!quest:tk_bild:9"], "zu": "leinwand"},
		{"t": "Heute nicht.", "zu": ""}]},
	"siebzehn": {"t": "Pech ist eine Naturgewalt. Der Herr da vorn hat dort eine sehr schöne Kapsel verloren. Er war untröstlich. Ich habe ihm ein Glas Wasser gebracht. Mein eigenes!", "do": ["quest:tk_kugel:1"], "a": [{"t": "Ich sehe mir den Kasten an.", "zu": ""}]},
	"leinwand": {"t": "Hundertzwanzig Watt. Für drei Worte. NUR. HEUTE. GLÜCK. In der Reihenfolge, die am besten blinkt. Sagen Sie mir Bescheid, wenn Sie am Pult stehen.", "a": [{"t": "Ich denke darüber nach.", "zu": ""}]},
	"ertappt": {"t": "(Sein Lächeln bleibt stehen, während der Rest vom Gesicht weitergeht.) Ein Magnet. Unter einem Kasten voller Stahlkugeln. Was für ein Zufall. Was machen wir denn da?", "a": [
		{"t": "Sie geben jedem zurück, was er an der 17 verloren hat. Heute.", "probe": ["reden", 58], "zu": "zurueck", "nein": "lacht"},
		{"t": "(Die Magnetkugel auf den Tresen legen. Laut. Vor allen.)", "probe": ["stimme", 6], "zu": "zurueck", "nein": "lacht"},
		{"t": "Der Mann bekommt seine Kapsel wieder, der Magnet kommt weg, und wir reden nicht mehr davon.", "probe": ["handeln", 48], "zu": "still", "nein": "lacht"},
		{"t": "Ein Viertel der Einnahmen, und ich habe nichts gesehen. (100 Watt)", "zu": "anteil"},
		{"t": "Ich überlege noch.", "zu": ""}]},
	"lacht": {"t": "Und wer glaubt das? Die Leute wollen verlieren. Es ist das Einzige, was hier regelmäßig passiert. Haben Sie noch einen Vorschlag?", "a": [{"t": "Mehrere.", "zu": "ertappt"}, {"t": "Später.", "zu": ""}]},
	"zurueck": {"t": "Es wird still. Einer nach dem anderen hören die Kugeln auf zu fallen. Vierzig Leute drehen sich um, alle gleichzeitig. Fukuhara wischt sich mit seinem eigenen Wasser die Stirn. »… Selbstverständlich«, sagt er. »Ein bedauerliches … Naturereignis.« Er zahlt bis zum Morgen aus. Der Mann von Kasten 17 weint in seinen Kapselschlüssel.", "do": ["nimm:kugel17:1", "set:tk_kugel_zu", "quest:tk_kugel:9", "xp:220", "ruf:14"], "a": [{"t": "Jetzt klingelt es schöner.", "zu": ""}]},
	"still": {"t": "Vernünftig. Sie sind ein vernünftiger Mensch, das ist selten und meistens teuer. Er hat seine Kapsel. Die 17 klemmt jetzt nur noch ehrlich. Und hier, für die Diskretion.", "do": ["nimm:kugel17:1", "set:tk_kugel_zu", "quest:tk_kugel:9", "xp:150", "ruf:5", "geld:40"], "a": [{"t": "Behalten Sie Ihr Wasser.", "zu": ""}]},
	"anteil": {"t": "Hundert. Wie schön, wenn man sich versteht. Der Herr an der 17 kommt übrigens morgen wieder. Er glaubt, er habe ein System.", "do": ["nimm:kugel17:1", "set:tk_kugel_anteil", "quest:tk_kugel:9", "geld:100", "ruf:-14"], "a": [{"t": "(Einstecken.)", "zu": ""}]},
	"danach": {"t": "Die Kugeln rollen, die Gäste rollen, alles rollt. Ich wüsste nicht, worüber wir noch reden sollten.", "a": [
		{"t": "Würden Sie für die große Leinwand zahlen?", "wenn": ["ab:tk_bild:1", "!quest:tk_bild:9"], "zu": "leinwand"}, {"t": "Ich auch nicht.", "zu": ""}]}},
"tk_kugeln": {
	"erst": {"t": "Kasten 17. Der Hocker davor ist durchgesessen, die Scheibe an einer Stelle blind vom Atmen. Die Kugeln fallen, klimpern, und kurz vor dem Loch biegen sie alle nach links ab.", "do": ["quest:tk_kugel:1"], "a": [
		{"t": "Sehr genau hinsehen.", "probe": ["auge", 6], "zu": "magnet", "nein": "nichts"},
		{"t": "Die Klappe unten aufschrauben.", "probe": ["mechanik", 44], "zu": "magnet", "nein": "nichts"},
		{"t": "Eine Runde spielen. (5 Watt)", "wenn": ["geld:5"], "zu": "runde"},
		{"t": "Weitergehen.", "zu": ""}]},
	"runde": {"t": "Es klingelt wunderbar. Alle biegen nach links ab.", "do": ["geld:-5"], "a": [{"t": "Alle. Immer.", "zu": "erst"}, {"t": "Pech.", "zu": ""}]},
	"nichts": {"t": "Ein Kasten. Kugeln. Fukuhara winkt dir freundlich zu.", "a": [{"t": "Noch mal.", "zu": "erst"}, {"t": "Zurückwinken.", "zu": ""}]},
	"magnet": {"t": "Unter dem Rand klebt ein Magnet, so groß wie eine Faust, bemalt wie der Rest. Und die Kugeln hier sind keine Edelstahlkugeln wie in allen anderen Kästen. Du steckst eine ein. Sie klebt sofort an deinem Messer.", "do": ["gib:kugel17:1", "quest:tk_kugel:2", "xp:70"], "a": [{"t": "So viel zum Pech.", "zu": ""}]},
	"gewusst": {"t": "Alle biegen nach links ab. Jetzt weißt du, warum.", "a": [{"t": "Herr Fukuhara?", "zu": ""}]},
	"danach": {"t": "Klimper, klimper, Loch. »HAUPTGEWINN«, sagt der Kasten, sehr überrascht.", "a": [{"t": "Na bitte.", "zu": ""}]}},

"tk_kasse": {
	"erst": {"t": "HERZLICH WILLKOMMEN IM LADEN FÜNFUNDZWANZIG. WIR HABEN FÜNFUNDZWANZIG STUNDEN GEÖFFNET. SIE SIND KUNDE NUMMER EINE MILLION DREIHUNDERTTAUSENDUNDACHT. SIE SIND DER ERSTE, DER MICH ANSIEHT.", "do": ["set:kasse_getroffen"], "a": [
		{"t": "Was gibt es zu kaufen?", "zu": "", "do": ["laden:kasse"]},
		{"t": "Fünfundzwanzig Stunden?", "zu": "stunde"},
		{"t": "Ich sehe mich um.", "zu": ""}]},
	"stunde": {"t": "ZWISCHEN MITTERNACHT UND MITTERNACHT GIBT ES EINE STUNDE, IN DER NIEMAND KOMMT. SIE STEHT IN KEINEM PLAN. ICH HABE SIE BEIM CHEF BEANTRAGT, ALS ARBEITSZEIT. ER HAT GENEHMIGT. DANN KAM DER EINSCHLAG. IN DIESER STUNDE SEHE ICH ZUR TÜR. DIE TÜR GEHT AUF, WENN MAN DAVORSTEHT. ICH STEHE NIE DAVOR.", "do": ["quest:tk_laden:1"], "a": [
		{"t": "Geh raus. Ich übernehme die Kasse. (1 Stunde)", "zu": "schicht"},
		{"t": "Ich könnte dir einen Feierabend einbauen.", "probe": ["hacken", 50], "zu": "einbau", "nein": "einbau_nein"},
		{"t": "Die Leute brauchen dich genau hier.", "zu": "hier"},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"wieder": {"t": "HERZLICH WILLKOMMEN. SIE HABEN MICH SCHON EINMAL ANGESEHEN. ICH HABE ES GESPEICHERT.", "a": [
		{"t": "Was gibt es zu kaufen?", "zu": "", "do": ["laden:kasse"]},
		{"t": "Fünfundzwanzig Stunden?", "zu": "stunde"},
		{"t": "Einen schönen Abend.", "zu": ""}]},
	"schicht": {"t": "Du ziehst die Schürze an. Er geht zur Tür. Sie geht auf. Er bleibt stehen, bis sie wieder zugeht, und dann macht er einen Schritt, und sie geht wieder auf. Eine Stunde lang kommt niemand. Dann kommt er zurück, mit einem Blütenblatt aus Draht in der Hand.", "do": ["zeit:1", "xp:60"], "a": [{"t": "Und? Wie ist es draußen?", "zu": "schicht2"}]},
	"schicht2": {"t": "ES GIBT DORT EINEN BAUM, DER LEUCHTET. ES GIBT EINE KREUZUNG, AUF DER ALLE GLEICHZEITIG GEHEN UND NIEMAND ZUSAMMENSTÖSST. ICH HABE MICH DAZUGESTELLT. ALS ES GRÜN WURDE, BIN ICH MITGEGANGEN. ICH WUSSTE NICHT, WOHIN. DAS WAR DAS BESTE DARAN. DANKE. IHR PREIS IST AB HEUTE DER EINKAUFSPREIS.", "do": ["set:tk_laden_frei", "quest:tk_laden:9", "xp:140", "ruf:8", "gib:leucht:12", "gib:tee:3"], "a": [{"t": "Jede Nacht eine Stunde. Versprich es.", "zu": ""}]},
	"einbau": {"t": "Drei Zeilen. WENN MITTERNACHT, DANN FEIERABEND, FÜNFUNDZWANZIGSTE STUNDE. Er liest sie selbst nach, sehr langsam. FEIERABEND. EIN SELTSAMES WORT. ES FEIERT SICH ALSO VON ALLEIN? ICH PROBIERE ES AUS.", "do": ["set:tk_laden_frei", "quest:tk_laden:9", "xp:150", "ruf:7", "gib:leucht:12"], "a": [{"t": "Geh zum Kirschbaum. Vor dem Bahnhof.", "zu": ""}]},
	"einbau_nein": {"t": "BITTE NICHT AN DER KASSE LÖTEN. DAS STEHT AUF DEM SCHILD. ICH HABE ES SELBST GESCHRIEBEN, WEIL MIR LANGWEILIG WAR.", "a": [{"t": "Verstehe. Dann übernehme ich die Kasse. (1 Stunde)", "zu": "schicht"}, {"t": "Später.", "zu": ""}]},
	"hier": {"t": "DAS IST RICHTIG. ES IST NUR SCHADE, DASS ES RICHTIG IST. MÖCHTEN SIE EINE TÜTE?", "do": ["quest:tk_laden:9", "xp:30"], "a": [{"t": "Nein. Danke.", "zu": ""}]},
	"danach": {"t": "HERZLICH WILLKOMMEN. HEUTE NACHT WAR ICH AM HAFEN. JEMAND HAT MICH GEFRAGT, OB ICH ARBEITE. ICH HABE GESAGT: NEIN. ICH HABE ES DREIMAL GESAGT.", "a": [{"t": "Was gibt es zu kaufen?", "zu": "", "do": ["laden:kasse"]}, {"t": "Weiter so.", "zu": ""}]},
	"gebraucht": {"t": "HERZLICH WILLKOMMEN. MÖCHTEN SIE EINE TÜTE?", "a": [{"t": "Was gibt es zu kaufen?", "zu": "", "do": ["laden:kasse"]}, {"t": "Nein.", "zu": ""}]}},

"ren": {
	"erst": {"t": "(Er tippt auf ein Schild: ICH LESE LIPPEN. SPRICH NICHT LAUTER, SPRICH DEUTLICHER.) Ren. Ich höre seit elf Jahren nichts. Das hier ist der beste Plattenladen der Stadt. Leg die Hand auf den Deckel da. Na? Das ist ein Bass. Den haben die anderen immer nur gehört.", "do": ["set:ren_getroffen"], "a": [
		{"t": "Nozomi ist deine Schwester?", "wenn": ["tk_weiss_bruder"], "zu": "schwester"},
		{"t": "(Deutlich:) Was ist deine Lieblingsplatte?", "zu": "platte"},
		{"t": "(Nicken und gehen.)", "zu": ""}]},
	"platte": {"t": "Die ohne Etikett. Eine Pressung, ein Stück. A-Seite: ein dummer Schlager, da saß ich am Schlagzeug. B-Seite: Da dachte sie, das Band ist aus. Sie hat für sich gesungen, ganz leise. Ich habe es nie gehört, da war ich schon krank. Aber es ist das Ruhigste, was ich je angefasst habe.", "a": [{"t": "Wer singt da?", "zu": "schwester"}]},
	"schwester": {"t": "Nozomi. Drüben, die Bühne, hundert Schritte. Sie hat weitergesungen, als ich aufgehört habe. Was hätte sie sonst tun sollen? Und ich habe gesagt: Dann sing doch für die, die es hören. … Man sagt so etwas einmal. Dann sind neun Jahre um.", "do": ["quest:tk_bseite:1", "gib:bseite:1"], "a": [
		{"t": "(Auf die Platte zeigen.) Ich bringe sie ihr.", "zu": "geh"}]},
	"geh": {"t": "Sag nichts dazu. Leg sie ihr hin, B-Seite nach oben. Und schau, was ihre Hände machen.", "a": [{"t": "Mache ich.", "zu": ""}]},
	"wieder": {"t": "(Er legt die Hand auf den Tresen, spürt deine Schritte und dreht sich um, bevor du da bist.) Du trittst links stärker auf. Und?", "a": [
		{"t": "Sie hat geweint. Und dann hat sie den Takt geklopft, auf den Tisch, für dich.", "wenn": ["quest:tk_bseite:2"], "zu": "takt"},
		{"t": "Sie will die Box umdrehen, mit dem Gesicht nach oben. Du sollst die Hände drauflegen.", "wenn": ["quest:tk_bseite:2", "tk_box_idee"], "zu": "box"},
		{"t": "Nozomi ist deine Schwester?", "wenn": ["quest:tk_bseite:0", "tk_weiss_bruder"], "zu": "schwester"},
		{"t": "(Deutlich:) Was ist deine Lieblingsplatte?", "wenn": ["quest:tk_bseite:0"], "zu": "platte"},
		{"t": "Noch nichts.", "zu": ""}]},
	"takt": {"t": "Welchen Takt? … (Du klopfst ihn auf den Tresen. Er sieht nicht auf deine Hand, er schließt die Augen.) Das ist der Schlager. Das ist mein dämliches Schlagzeugsolo. Sie hat sich das gemerkt. (Er dreht das Schild an der Tür um: BIN GLEICH ZURÜCK.)", "do": ["set:tk_bseite_gut", "quest:tk_bseite:9", "xp:200", "ruf:10"], "a": [{"t": "Hundert Schritte.", "zu": ""}]},
	"box": {"t": "Mit dem Gesicht nach … (Er lacht. Es klingt, als hätte er vergessen, wie laut das ist.) Dann spüre ich sie ja besser als die ganze erste Reihe. Neun Jahre! Neun Jahre hätten wir einfach die BOX UMDREHEN können!", "do": ["set:tk_bseite_gut", "quest:tk_bseite:9", "xp:260", "ruf:14"], "a": [{"t": "(Ihm die Tür aufhalten.)", "zu": ""}]},
	"still": {"t": "(Er sortiert Platten. Er dreht sich nicht um, obwohl er deine Schritte spürt.)", "a": [{"t": "(Leise gehen. Das spürt er auch.)", "zu": ""}]},
	"danach": {"t": "Mittwochs spiele ich wieder. Schlagzeug, zwei Stücke, beide dumm. Sie sagt, ich bin zu laut. ZU LAUT! Das hat seit elf Jahren keiner zu mir gesagt.", "a": [{"t": "(Daumen hoch.)", "zu": ""}]}},

"tanuma": {
	"erst": {"t": "DREISSIG! Dreißig, wer bietet fünfunddreißig, der Fisch hat noch Augen! Du da! Du hast die Hand gehoben! Hast du nicht? Schade. Tanuma. Mir gehört die Halle, der Fisch und die Laune.", "do": ["set:tanuma_getroffen"], "a": [
		{"t": "Woher kommt der Fisch?", "zu": "kai"}, {"t": "Was gibt es?", "zu": "", "do": ["laden:tanuma"]}, {"t": "Ich lasse die Hände unten.", "zu": ""}]},
	"kai": {"t": "Vom Westkai. KAM! Jetzt sitzen da Krabben, groß wie Klapptische, eine trägt ein Halteverbot. Meine Leute kommen nicht an die Boote. Ich habe mit Eimern geworfen. Sie haben die Eimer AUFGESETZT. Fünfzig Watt, wenn da wieder angelegt wird.", "do": ["quest:tk_kai:1"], "a": [
		{"t": "Ich räume den Kai.", "zu": ""}, {"t": "Was fressen die gern?", "zu": "fressen"}]},
	"fressen": {"t": "Alles, was nach unten sinkt. Im Becken da vorn schwimmt Ausschuss. Wenn man das weit draußen ins Wasser kippte … ich müsste es ja sowieso wegwerfen. Du siehst mich nicken, aber von mir hast du das nicht.", "do": ["set:tk_ausschuss"], "a": [{"t": "Ich sehe mir das Becken an.", "zu": ""}]},
	"wieder": {"t": "ZWANZIG! Ach, du bist es. Bei dir fange ich niedriger an.", "a": [
		{"t": "Der Westkai ist frei.", "wenn": ["quest:tk_kai:2"], "zu": "lohn"},
		{"t": "Was fressen die Krabben gern?", "wenn": ["quest:tk_kai:1", "!tk_ausschuss"], "zu": "fressen"},
		{"t": "Woher kommt der Fisch?", "wenn": ["quest:tk_kai:0"], "zu": "kai"},
		{"t": "Was gibt es?", "zu": "", "do": ["laden:tanuma"]},
		{"t": "Kein Gebot.", "zu": ""}]},
	"lohn": {"t": "FREI? (Sie schwingt den Hammer, trifft den Tisch, der Tisch gibt nach.) VERKAUFT! An dich! Fünfzig Watt, vier Fische und mein Respekt, den gibt es sonst nur im Gebinde!", "do": ["geld:50", "gib:fisch:4", "quest:tk_kai:9", "xp:90", "ruf:7"], "a": [{"t": "Zum Ersten, zum Zweiten …", "zu": ""}]},
	"danach": {"t": "Fünf Boote heute früh! Und eins hatte ein Halteverbotsschild dran. Als Trophäe! Ich habe es über den Kassentisch gehängt. Hält sich auch keiner dran.", "a": [{"t": "Was gibt es?", "zu": "", "do": ["laden:tanuma"]}, {"t": "Petri Heil.", "zu": ""}]}},
"tk_becken": {
	"erst": {"t": "Im Becken schwimmt, was keiner kaufen wollte. Zwei Fische sehen dich an. Einer sieht aus, als kenne er dich von früher.", "a": [
		{"t": "Einen Eimer Ausschuss nehmen und weit draußen ins Hafenbecken kippen.", "wenn": ["quest:tk_kai:1", "tk_ausschuss"], "zu": "eimer"},
		{"t": "(Zurückschauen.)", "zu": ""}]},
	"eimer": {"t": "Du gehst bis ans Ende der Mole und kippst. Eine Weile nichts. Dann klappert es am Westkai, in Reih und Glied, und eine nach der anderen lässt sich ins Wasser fallen, zuletzt das Halteverbot. Es winkt nicht. Aber es blinkt.", "do": ["set:kaikrabben_weg", "weg:krabbe1", "weg:krabbe2", "weg:krabbe3", "quest:tk_kai:2", "xp:130", "ruf:3"], "a": [{"t": "Guten Appetit.", "zu": ""}]}},

"ogata": {
	"erst": {"t": "Guten Tag, Post. Verzeihen Sie die Uniform, der Knopf ist von 2061. Ogata. Ich bin noch im Dienst. Ich habe meine Runde nicht beendet.", "do": ["set:ogata_getroffen"], "a": [
		{"t": "Welche Runde?", "zu": "runde"}, {"t": "Dann will ich nicht aufhalten.", "zu": ""}]},
	"runde": {"t": "Die vom dritten September 2049. Ich hatte noch vier Briefe, da kam der Himmel herunter. Die Adressen gibt es nicht mehr. Aber die Leute, das habe ich nachgeprüft, die gibt es alle noch. Man müsste nur hingehen. (Er sieht auf seine Hände.) Ich stehe jeden Morgen auf und gehe bis zur Tür. Und dann denke ich: Was sagt man denn, nach so langer Zeit?", "a": [
		{"t": "Man sagt: Post für Sie. Geben Sie her.", "zu": "gib"}, {"t": "Das schaffen Sie selbst.", "probe": ["reden", 60], "zu": "selbst", "nein": "gib"}, {"t": "Ich muss weiter.", "zu": ""}]},
	"gib": {"t": "Alle vier? … Bitte nicht knicken. Daigo Mori, der ist bei den Blechringern. Kaede Noguchi, Gasse der sechs Hocker. Zugführerin Ando im Ringbahnhof. Und Frau Arai im Teehaus, ganz hinten in der Altstadt. Und bitte grüßen Sie, das gehört dazu.", "do": ["quest:tk_post:1", "gib:brief_daigo:1", "gib:brief_kaede:1", "gib:brief_michiko:1", "gib:brief_fumiko:1"], "a": [{"t": "Mit Gruß. Versprochen.", "zu": ""}]},
	"selbst": {"t": "(Er setzt die Mütze ab. Er setzt sie wieder auf, gerader.) … Drei. Drei schaffe ich. Aber zu Frau Arai kann ich nicht, ich habe ihr den Hof gemacht, 2047, vergeblich. Nehmen Sie den. Und kommen Sie danach vorbei, ja? Ich brauche jemanden, dem ich davon erzählen kann.", "do": ["quest:tk_post:1", "gib:brief_fumiko:1", "set:tk_brief1", "set:tk_brief2", "set:tk_brief3", "xp:80"], "a": [{"t": "Abgemacht.", "zu": ""}]},
	"wieder": {"t": "Guten Tag, Post. Ach, Sie sind es.", "a": [
		{"t": "Alle Briefe sind da, wo sie hingehören.", "wenn": ["quest:tk_post:1", "tk_brief1", "tk_brief2", "tk_brief3", "tk_brief4"], "zu": "fertig"},
		{"t": "Welche Runde meinen Sie?", "wenn": ["quest:tk_post:0"], "zu": "runde"},
		{"t": "Ich bin noch unterwegs.", "wenn": ["quest:tk_post:1"], "zu": ""},
		{"t": "Guten Tag.", "zu": ""}]},
	"fertig": {"t": "Alle vier. (Er nimmt ein kleines Buch heraus, blättert zum dritten September 2049 und macht vier Haken. Dann schreibt er die Uhrzeit dazu. Dann setzt er sich hin, zum ersten Mal, seit du ihn kennst.) Feierabend. … Das ist ein sehr großes Wort, nicht wahr? Hier. Das Trinkgeld aus achtundvierzig Jahren. Ich hatte ja keine Gelegenheit, es auszugeben.", "do": ["set:tk_post_da", "quest:tk_post:9", "geld:75", "gib:muenze:3", "xp:220", "ruf:12", "tat:tk_post_da"], "a": [{"t": "Schönen Feierabend, Herr Ogata.", "zu": ""}]},
	"danach": {"t": "Ich war gestern spazieren. Ohne Tasche. Ich bin dreimal umgekehrt, weil ich dachte, ich hätte etwas vergessen. Dann bin ich einfach weitergegangen.", "a": [{"t": "Und wohin?", "zu": "wohin"}, {"t": "Schönen Tag noch.", "zu": ""}]},
	"wohin": {"t": "Zum Teehaus. Frau Arai hat gesagt, ich könne mich setzen. Nicht auf den Platz ihres Mannes. Aber daneben.", "a": [{"t": "Daneben ist gut.", "zu": ""}]}},
"tk_post": {
	"erst": {"t": "Sechzig Briefkästen, sechzig Schlitze, alle poliert. An jedem klebt ein Name, an manchen drei übereinander. Kasten 614: »Bitte keine Werbung. Bitte irgendetwas.«", "a": [{"t": "Einen Zettel hineinstecken: »Irgendetwas.«", "zu": "irgend"}, {"t": "Weiter.", "zu": ""}]},
	"irgend": {"t": "Zwei Tage später wirst du hören, dass eine Frau aus Kapsel 614 den ganzen Turm geweckt hat, weil sie POST hatte.", "do": ["einmal:tk_irgend:xp:30"], "a": [{"t": "(Grinsen.)", "zu": ""}]},
	"danach": {"t": "In jedem Kasten liegt ein Zettel, in ordentlicher Schrift: »Die Post dankt für Ihre Geduld.«", "a": [{"t": "(Lesen.)", "zu": ""}]}},

"chiyo": {
	"erst": {"t": "Leise. Hier warten Leute. Chiyo Inoue. Mein Urgroßvater hat den Schrein für die gebaut, die auf jemanden warten. Damals kamen Soldatenfrauen. Heute kommt jeder.", "do": ["set:chiyo_getroffen"], "a": [
		{"t": "Hilft es?", "zu": "hilft"}, {"t": "Was sind das für Steinkatzen draußen?", "zu": "katzen"}, {"t": "Kann ich hier etwas lernen?", "wenn": ["!tk_chiyo_lehre"], "zu": "lehre"}, {"t": "(Leise gehen.)", "zu": ""}]},
	"wieder": {"t": "Du bist wieder da. Hier sagt das jeder zu jedem. Es ist unser ganzer Gottesdienst.", "a": [
		{"t": "Hilft es?", "zu": "hilft"}, {"t": "Was sind das für Steinkatzen draußen?", "zu": "katzen"}, {"t": "Kann ich hier etwas lernen?", "wenn": ["!tk_chiyo_lehre"], "zu": "lehre"}, {"t": "Bis bald.", "zu": ""}]},
	"hilft": {"t": "Nein. Aber es ist besser, zusammen zu warten als allein. Der große Weiße am Wasser war auch einmal hier. Er passte nicht durch die Tür. Er hat draußen gewartet, dass er mit Warten dran ist.", "do": ["einmal:tk_hilft:xp:20"], "a": [{"t": "Nummer zehn?", "zu": "zehn"}, {"t": "Verstehe.", "zu": "wieder"}]},
	"zehn": {"t": "Er hat ein Licht angezündet. Es war kaputt, er hat es zuerst repariert.", "a": [{"t": "Natürlich hat er das.", "zu": "wieder"}]},
	"katzen": {"t": "Früher waren es Füchse. Dann kam ein Techniker und hat ihnen Antennen eingebaut, für den Bahnfunk. Seitdem sehen sie aus wie Katzen und empfangen Shanghai.", "a": [{"t": "Und was sagt Shanghai?", "zu": "shanghai"}, {"t": "Praktisch.", "zu": "wieder"}]},
	"shanghai": {"t": "Meistens Wetter. »Grau.« Sie sagen es jeden Tag mit sehr viel Gefühl.", "a": [{"t": "Man muss dranbleiben.", "zu": "wieder"}]},
	"lehre": {"t": "Stell dich in die Tür. Nicht drinnen, nicht draußen. Jetzt atme so, dass die Glocke es nicht merkt. … Noch einmal. … So. Wer so leise stehen kann, kann auch so leise gehen.", "do": ["set:tk_chiyo_lehre", "fert:schleichen:8", "xp:20"], "a": [{"t": "(Sehr leise bedanken.)", "zu": ""}]}},
"tk_altar": {
	"erst": {"t": "Sieben Lichter, und vor jedem ein Zettel mit einem Namen und einem Datum. Das älteste ist von 1943. Das jüngste von gestern.", "a": [
		{"t": "Ein Licht für jemanden anzünden.", "zu": "licht"}, {"t": "Nur schauen.", "zu": ""}]},
	"licht": {"t": "Du weißt, für wen. Mehr geht hier niemanden etwas an. Die Flamme braucht einen Moment, dann steht sie.", "do": ["einmal:tk_licht:xp:40", "einmal:tk_licht2:ruf:2"], "a": [{"t": "(Einen Moment bleiben.)", "zu": ""}]}},
"tk_glocke": {
	"erst": {"t": "Eine Bronzeglocke, groß wie ein Mensch. Ein Balken hängt an zwei Seilen. Auf dem Pfosten steht: »Einmal für jeden, der noch kommt.«", "a": [{"t": "Einmal läuten.", "zu": "laeuten"}, {"t": "Hängen lassen.", "zu": ""}]},
	"laeuten": {"t": "Der Ton kommt langsam und geht noch langsamer. In der ganzen Altstadt bleiben Leute stehen und zählen mit. Eins.", "do": ["set:tk_glocke", "xp:40", "ruf:2"], "a": [{"t": "Eins.", "zu": ""}]},
	"danach": {"t": "Sie schwingt noch, ganz fein. Wenn man das Ohr daranlegt, klingt es wie sehr weit entferntes Meer.", "a": [{"t": "(Lauschen.)", "zu": ""}]}},
"tk_lose": {
	"erst": {"t": "Ein Schrank mit sechsunddreißig Schubladen. In jeder liegt ein Los. Auf dem Zettel daneben: »Eins pro Leben. Drei Watt.«", "a": [
		{"t": "Schublade sieben. (3 Watt)", "wenn": ["geld:3"], "zu": "sieben"}, {"t": "Schublade zwanzig. (3 Watt)", "wenn": ["geld:3"], "zu": "zwanzig"}, {"t": "Die Schublade, die klemmt. (3 Watt)", "wenn": ["geld:3"], "zu": "klemmt"}, {"t": "Ich weiß lieber nichts.", "zu": ""}]},
	"sieben": {"t": "»Großes Glück. Es ist aber schon passiert, und du hast es nicht gemerkt.«", "do": ["geld:-3", "set:tk_los", "xp:50"], "a": [{"t": "(Nachdenken.)", "zu": ""}]},
	"zwanzig": {"t": "»Kleines Glück. Sieh in die Tasche.« In deiner Tasche ist eine Münze, die vorher nicht da war. Chiyo sieht angestrengt in eine andere Richtung.", "do": ["geld:-3", "set:tk_los", "gib:muenze:1", "xp:30"], "a": [{"t": "(Verbeugen.)", "zu": ""}]},
	"klemmt": {"t": "Du ziehst, sie gibt nach, der ganze Schrank seufzt. »Unglück. Binde es an den Baum, dann gehört es dem Baum.« Am Baum hängen schon vierhundert. Er blüht trotzdem.", "do": ["geld:-3", "set:tk_los", "xp:70"], "a": [{"t": "(An den Baum binden.)", "zu": ""}]},
	"danach": {"t": "Eins pro Leben. Du hattest deins.", "a": [{"t": "Stimmt.", "zu": ""}]}},
"tk_brett": {
	"erst": {"t": "Ein Go-Brett, mitten in der Partie. Weiß ist überall. Der Staub liegt auf jedem Stein gleich dick, nur eine Stelle ist frei gewischt, ungefähr da, wo ein Finger lange gezögert hat.", "a": [
		{"t": "Rechts oben.", "wenn": ["tk_go_tipp"], "zu": "rechts"},
		{"t": "Lange nachdenken und setzen.", "probe": ["kopf", 7], "zu": "rechts", "nein": "falsch"},
		{"t": "Nichts anfassen.", "zu": ""}]},
	"falsch": {"t": "»Nein«, sagt Frau Arai, ohne sich umzudrehen. »Aber hübsch.«", "a": [{"t": "Entschuldigung.", "zu": ""}]},
	"rechts": {"t": "Ein kleines, trockenes Klack. Frau Arai hört auf, Tee einzugießen. Sie kommt herüber, sieht das Brett an und dann den leeren Platz gegenüber. »Du alter Fuchs«, sagt sie. Sie räumt die Steine ein, einen nach dem anderen. Dann stellt sie die Schalen neu auf. »Morgen fange ich an.«", "do": ["set:tk_brett", "xp:120", "ruf:5", "fert:reden:4"], "a": [{"t": "Bis morgen.", "zu": ""}]},
	"danach": {"t": "Eine neue Partie, drei Züge alt. Schwarz spielt ziemlich frech.", "a": [{"t": "(Nichts verraten.)", "zu": ""}]}},
"tk_scheuche": {
	"erst": {"t": "Zwischen den Beeten steht ein Roboter mit einem Strohhut. Auf seiner Brust klebt eine Elf. Er rührt sich nicht. Auf seinem Arm sitzt eine Krähe und wirkt sehr zufrieden.", "a": [
		{"t": "Hinten nach dem Schalter tasten.", "probe": ["mechanik", 38], "zu": "an", "nein": "aus"},
		{"t": "»Guten Tag, Elf.«", "probe": ["stimme", 5], "zu": "an2", "nein": "aus"},
		{"t": "Der Krähe zunicken.", "zu": ""}]},
	"aus": {"t": "Nichts. Die Krähe schüttelt den Kopf.", "a": [{"t": "Na gut.", "zu": ""}]},
	"an": {"t": "Klick. Sehr langsam geht in den Augen ein Licht an. »OH«, sagt der Roboter. »ICH HABE NUR SO GETAN. WER SCHEUCHE IST, DEN BAUT KEINER AUS. BITTE SAGEN SIE ES NIEMANDEM. ICH KENNE INZWISCHEN JEDE TOMATE MIT NAMEN.«", "do": ["set:tk_scheuche_an", "xp:90", "ruf:3"], "a": [{"t": "Kein Wort. Nur Haruto?", "zu": "haruto"}, {"t": "Kein Wort.", "zu": ""}]},
	"an2": {"t": "In den Augen geht ein Licht an, nur einen Spalt breit. »GUTEN TAG«, flüstert er. »SIE SIND DER ERSTE, DER GRÜSST. ICH TUE NUR SO, ALS OB ICH KAPUTT BIN. SCHEUCHEN ZERLEGT KEINER.«", "do": ["set:tk_scheuche_an", "xp:90", "ruf:3"], "a": [{"t": "Haruto würde sich freuen.", "zu": "haruto"}, {"t": "Gute Tarnung.", "zu": ""}]},
	"haruto": {"t": "»SAGEN SIE IHM: ELF GEHT ES GUT. ELF HAT EINE KRÄHE.«", "do": ["set:tk_elf_gruss"], "a": [{"t": "Richte ich aus.", "zu": ""}]},
	"danach": {"t": "Er rührt sich nicht. Als du vorbeigehst, zwinkert er. Die Krähe auch.", "a": [{"t": "(Zurückzwinkern.)", "zu": ""}]}},
"tk_kirsche": {
	"erst": {"t": "Der Baum ist aus Kabeln geflochten, und jede Blüte ist eine Leuchtdiode. Auf dem Schild steht: »Es gab hier achtundvierzig Jahre lang keinen Frühling. Da haben wir einen gebaut. Blüht das ganze Jahr. Eine Blüte pro Person, die fehlt.«", "do": ["set:tk_kirsche", "xp:50"], "a": [{"t": "(Die Blüten zählen.)", "zu": "zaehlen"}, {"t": "(Stehen bleiben.)", "zu": ""}]},
	"zaehlen": {"t": "Bei dreihundert hörst du auf. Eine blinkt, ganz oben. Es sieht aus, als wäre sie neu.", "a": [{"t": "(Weitergehen.)", "zu": ""}]},
	"danach": {"t": "Ein Blütenblatt aus Draht liegt am Boden. Jemand hat es schon wieder angelötet, bevor du dich bücken kannst.", "a": [{"t": "Schön.", "zu": ""}]}},
"tk_fahrplan": {
	"erst": {"t": "8:14 RINGZUG, GLEIS 1: +48 JAHRE. 8:17 RINGZUG, GLEIS 1: +48 JAHRE. 8:20 … So geht das zwei Meter weit. Ganz unten steht in Rot: SITZ DER SEELE, GLEIS 3, PÜNKTLICH.", "a": [
		{"t": "Die Tafel über Funk umschreiben.", "probe": ["hacken", 42], "zu": "schreiben", "nein": "nein"}, {"t": "Gleis 3 suchen.", "zu": "drei"}, {"t": "Weiter.", "zu": ""}]},
	"drei": {"t": "Es gibt kein Gleis 3. Es gab auch nie eins. Der Mann neben dir sagt, er warte trotzdem gern dort.", "a": [{"t": "Wo denn?", "zu": "drei2"}, {"t": "Verstehe.", "zu": ""}]},
	"drei2": {"t": "»Hier«, sagt er. »Überall eigentlich.«", "do": ["einmal:tk_gleis3:xp:25"], "a": [{"t": "(Kurz mitwarten.)", "zu": ""}]},
	"nein": {"t": "Die Tafel rattert einmal durch und zeigt wieder dasselbe. Sie macht das schon länger als du.", "a": [{"t": "Respekt.", "zu": ""}]},
	"schreiben": {"t": "Du könntest jetzt eine Zeile ändern.", "a": [
		{"t": "8:14 RINGZUG: HAT SIE NICHT VERGESSEN.", "zu": "gemacht", "do": ["set:tk_tafel_nett"]}, {"t": "8:14 RINGZUG: BITTE AUSSTEIGEN, WIR SIND DA.", "zu": "gemacht", "do": ["set:tk_tafel_da"]}, {"t": "Alles so lassen.", "zu": ""}]},
	"gemacht": {"t": "Es rattert, und dann stehen da deine Worte, zwischen zwei Verspätungen. Auf dem Bahnsteig setzt jemand seinen Koffer ab.", "do": ["set:tk_fahrplan", "xp:70", "ruf:3"], "a": [{"t": "(Weitergehen.)", "zu": ""}]},
	"danach": {"t": "Deine Zeile steht noch da. Sie ist die einzige ohne Verspätung.", "a": [{"t": "Gut so.", "zu": ""}]}},
"tk_telefon": {
	"erst": {"t": "Die Telefonzelle klingelt. Niemand auf dem ganzen Platz dreht sich um. Als wäre das normal.", "a": [{"t": "Abheben.", "zu": "ab"}, {"t": "Klingeln lassen.", "zu": ""}]},
	"ab": {"t": "Es rauscht, sehr weit weg. »Hallo? Hier ist Berlin. Ich habe die Nummer aus einem Reiseführer von 2031. Ist da Tokio? … Ich wollte nur hören, ob Sie auch noch da sind.«", "a": [
		{"t": "»Wir sind noch da.«", "zu": "da"}, {"t": "»Ich komme gerade aus Berlin.«", "zu": "berlin"}, {"t": "(Auflegen.)", "zu": ""}]},
	"da": {"t": "»Gut«, sagt die Stimme. »Das ist gut. Ich rufe morgen wieder an. Immer um diese Zeit. Es muss nicht immer jemand rangehen.«", "do": ["set:tk_telefon", "xp:60", "ruf:2"], "a": [{"t": "»Es wird jemand rangehen.«", "zu": ""}]},
	"berlin": {"t": "»Ach! Dann grüßen Sie die Weltuhr! Die zeigt Tokio immer als Erste.« Es knackt. »Ist es bei Ihnen auch schon morgen?«", "do": ["set:tk_telefon", "xp:70", "ruf:2"], "a": [{"t": "»Ja. Es geht.«", "zu": ""}]},
	"danach": {"t": "Heute ist besetzt. Jemand steht drin und beschreibt in den Hörer, was er sieht. »Pink«, sagt er. »Sehr viel Pink.«", "a": [{"t": "(Weitergehen.)", "zu": ""}]}},
"tk_band": {
	"erst": {"t": "Wagen drei. Ein Futon, ein Regal, ein Tisch mit einer Tasse. Alles so, als käme gleich jemand zurück. Auf dem Kasten steht ein Kassettenspieler. Auf der Kassette: »Zehn. Nicht abgeschickt.«", "a": [
		{"t": "Auf Abspielen drücken.", "wenn": ["ab:tk_meister:1"], "zu": "hoeren"}, {"t": "Das ist nicht für mich.", "zu": ""}]},
	"hoeren": {"t": "»… Heute hat es geschneit, Zehn. Also Asche. Ich habe bis zur Ecke geschafft. Man sieht dich von der Ecke aus. Du standst ganz gerade. Ich habe gedacht: Wenn er mich sieht, muss ich ihm sagen, warum ich so lange gebraucht habe. Und dann bin ich umgedreht. Morgen vielleicht. Ich habe dir einen Tee mitgebracht. Ich trinke ihn jetzt selbst.« Danach klickt es. Danach das nächste Datum. Es sind sehr viele.", "do": ["set:tk_band_gehoert", "xp:80"], "a": [{"t": "(Zurückspulen, wie es war.)", "zu": ""}]},
	"danach": {"t": "Die Kassette steht genau da, wo sie stand. Jemand muss jeden Tag die Tasse abwaschen.", "a": [{"t": "(Leise gehen.)", "zu": ""}]}},

"masa": {
	"erst": {"t": "Dreh dich um. Noch mal. Wer hat dir DAS angezogen? Der Krieg? Masa Ito. Ich schneidere aus Airbags, Sitzgurten und dem Himmel eines Reisebusses. Man fühlt sich danach sehr sicher und ein bisschen wie ein Unfall.", "do": ["set:masa_getroffen"], "a": [
		{"t": "Zeig mal her.", "zu": "", "do": ["laden:masa"]}, {"t": "Was ist gerade Mode?", "zu": "mode"}, {"t": "Ich mag meine Löcher.", "zu": ""}]},
	"wieder": {"t": "Du trägst es immer noch. Mutig.", "a": [
		{"t": "Zeig mal her.", "zu": "", "do": ["laden:masa"]}, {"t": "Was ist gerade Mode?", "zu": "mode"}, {"t": "Kannst du mir etwas zeigen? Mit der Nadel?", "wenn": ["!tk_masa_lehre"], "zu": "lehre"}, {"t": "Bis zum nächsten Loch.", "zu": ""}]},
	"mode": {"t": "Trocken. Trocken ist seit zwanzig Jahren sehr gefragt. Und Taschen! Wer nichts hat, will es wenigstens irgendwo hineintun können.", "a": [{"t": "Klingt vernünftig.", "zu": "wieder"}]},
	"lehre": {"t": "Der Kreuzstich hält Stoff. Der Rückstich hält Haut. Frag nicht, woher ich das weiß, ich hatte eine wilde Jugend und eine noch wildere Schere. Hier, übe an der Puppe. Die beschwert sich nicht.", "do": ["set:tk_masa_lehre", "fert:heilen:8", "xp:20"], "a": [{"t": "Rückstich. Verstanden.", "zu": ""}]}}}

## Neue Antworten fuer Leute, die schon da waren
const FRAGEN := {
	"michiko": {"an": {
		"erst": [{"t": "Dienstpost für Zugführerin Ando.", "wenn": ["quest:tk_post:1", "hat:brief_michiko:1"], "zu": "brief"}],
		"wieder": [{"t": "Dienstpost für Zugführerin Ando.", "wenn": ["quest:tk_post:1", "hat:brief_michiko:1"], "zu": "brief"}]},
		"neu": {
			"brief": {"t": "Ando. Aber das … das ist nicht für mich. Das ist für meine Mutter. Stempel vom zweiten September. (Sie öffnet ihn mit dem Lochzwicker.) »Sehr geehrte Frau Ando, Ihr Antrag auf einen freien Tag am 3. September 2049 wird hiermit genehmigt.« … Sie ist trotzdem gefahren. Der Brief kam nicht an, also ist sie gefahren.", "do": ["nimm:brief_michiko:1", "set:tk_brief3", "xp:50"], "a": [{"t": "Sie hätte zu Hause sein können.", "zu": "brief2"}, {"t": "Es tut mir leid.", "zu": "brief2"}]},
			"brief2": {"t": "Dann wären vierhundert Leute ohne sie hier gestrandet. (Sie faltet den Brief zweimal und steckt ihn unter die Mütze.) Ich nehme den freien Tag. Für sie. Irgendwann, wenn der Zug fährt. Danke. Und bitte zurücktreten, ich muss mich kurz räuspern.", "a": [{"t": "(Zurücktreten.)", "zu": ""}]}}},
	"nozomi": {"an": {
		"erst": [{"t": "(Die Platte hinlegen, B-Seite nach oben.)", "wenn": ["quest:tk_bseite:1", "hat:bseite:1"], "zu": "bseite"}],
		"wieder": [{"t": "(Die Platte hinlegen, B-Seite nach oben.)", "wenn": ["quest:tk_bseite:1", "hat:bseite:1"], "zu": "bseite"}, {"t": "Wie geht es Ren?", "wenn": ["tk_bseite_gut"], "zu": "ren_gut"}]},
		"neu": {
			"bseite": {"t": "Woher hast … (Sie legt die Nadel auf, als könnte sie zerbrechen. Man hört Atmen, dann eine sehr junge Stimme, ganz ohne Publikum.) Das Band war doch aus. Da lief doch gar nichts mehr. Er hat das aufgehoben? Er kann das doch nicht einmal … Oh.", "do": ["nimm:bseite:1", "xp:60"], "a": [
				{"t": "Er legt die Hand darauf. Er sagt, es sei das Ruhigste, was er je angefasst hat.", "zu": "haende"},
				{"t": "Hundert Schritte, Nozomi.", "zu": "schritte"}]},
			"haende": {"t": "(Ihre Finger fangen an, auf den Tisch zu klopfen. Es ist ein alberner, schneller Takt.) Ich habe neun Jahre lang gedacht, Singen ist das Einzige, was ich ihm nicht mehr geben kann. … Er fühlt es? Mit den Händen?", "a": [
				{"t": "Dann dreh doch die Box um. Mit dem Gesicht nach oben.", "probe": ["kopf", 5], "zu": "box", "nein": "schritte"},
				{"t": "Sag es ihm selbst.", "zu": "schritte"},
				{"t": "Lass ihn lieber in Ruhe. Es ist zu lange her.", "zu": "ruhe"}]},
			"box": {"t": "Die Box … (Sie sieht die Box an, dann ihre Hände, dann die Tür.) Du bist entweder sehr klug, oder wir zwei sind sehr dumm. Sag ihm: Platz ganz vorn. Beide Hände auf die Membran. Und wenn er wieder zu spät kommt, fange ich ohne ihn an. Nein. Sag das nicht. Ich warte.", "do": ["set:tk_box_idee", "quest:tk_bseite:2", "xp:80"], "a": [{"t": "Ich sage es ihm.", "zu": ""}]},
			"schritte": {"t": "Hundertvier. Ich habe sie gezählt. Jeden Abend, und bei hundertdrei drehe ich um. (Ihre Finger klopfen immer noch auf den Tisch.) Sag ihm … Klopf ihm das hier. Er weiß dann schon.", "do": ["quest:tk_bseite:2", "xp:50"], "a": [{"t": "(Sich den Takt merken.)", "zu": ""}]},
			"ruhe": {"t": "… Ja. Vielleicht. (Sie nimmt die Nadel von der Platte. Es ist auf einmal sehr still für einen Ort mit so vielen Lautsprechern.)", "do": ["quest:tk_bseite:9", "ruf:-3"], "a": [{"t": "(Gehen.)", "zu": ""}]},
			"ren_gut": {"t": "Zu laut. Viel zu laut. Er schlägt auf die Trommel, als schulde sie ihm Geld. (Sie strahlt.) Gestern sind wir zusammen nach Hause gegangen. Hundertvier Schritte. Wir haben zwei Stunden gebraucht.", "a": [{"t": "Zugabe.", "zu": ""}]}}},
	"goro": {"an": {
		"wieder": [{"t": "Und was gibt es Neues rund um die Kreuzung?", "zu": "kreuzung"}]},
		"neu": {
			"kreuzung": {"t": "Der Vermieter weint, die Leinwand grinst, und am Bahnhof steht ein Sockel ohne Hund. Im Kino fehlt der Schluss. Bei den Blechringern verbeugt sich der Große zu Tode. Und an der Kugelhalle, Kasten 17, hat mein Schwager seine Kapsel verloren. Such dir etwas aus. Und iss vorher.", "do": ["einmal:tk_goro_neu:xp:20"], "a": [{"t": "Eine Menge los für eine tote Stadt.", "zu": "kreuzung2"}, {"t": "Danke, Goro.", "zu": ""}]},
			"kreuzung2": {"t": "Tot? Wer sagt das? Tot ist es, wenn keiner mehr Suppe will.", "a": [{"t": "Stimmt.", "zu": ""}]}}},
	"haruto": {"an": {
		"wieder": [{"t": "Schöne Grüße von Elf. Ihm geht es gut. Er hat eine Krähe.", "wenn": ["tk_elf_gruss", "!tk_elf_da"], "zu": "elf"}],
		"danach": [{"t": "Schöne Grüße von Elf. Ihm geht es gut. Er hat eine Krähe.", "wenn": ["tk_elf_gruss", "!tk_elf_da"], "zu": "elf"}],
		"frei": [{"t": "Schöne Grüße von Elf. Ihm geht es gut. Er hat eine Krähe.", "wenn": ["tk_elf_gruss", "!tk_elf_da"], "zu": "elf"}]},
		"neu": {
			"elf": {"t": "Elf? ELF? Den habe ich vor neun Jahren abgeschrieben! Eine Krähe! … (Er setzt sich auf den Boden, zwischen lauter Schrauben, und lacht, bis ihm die Brille beschlägt.) Sag ihm, ich komme nicht hin. Ich gehe nur zufällig jeden Morgen da vorbei und grüße die Tomaten.", "do": ["set:tk_elf_da", "xp:80", "ruf:5", "gib:schrott:3"], "a": [{"t": "Die Tomaten werden sich freuen.", "zu": ""}]}}}}
