class_name Alexander extends RefCounted
## Der grosse Alexanderplatz: Leute, Haeuser, Auftraege und Dinge, die zu den alten Berliner Texten dazukommen.
## Aufbau wie bei den Weltstaedten (siehe dialoge.gd fuer das Format). Die alten Personen stehen weiter in daten.gd und dialoge.gd.

## Zusaetzliche oder verschobene Marken [x, y] in Metern um die Platzmitte. Die uebrigen kommen aus der Kartendatei
const MARKEN := {
	"ring_ansage": [84, 12], "gast1": [81, 13], "gast2": [90, 21], "gast3": [83, 22], "puppe5": [-33, 48], "puppe6": [-41, 49],
	"hof1": [-74, -47], "hof2": [-70, -50], "hof3": [-77, -43], "hof4": [-72, -41], "gem1": [-36, -55], "gem2": [-32, -56], "gem3": [-38, -53],
	"pas1": [31, -52], "pas2": [44, -48], "pas3": [36, -57], "pla1": [20, 82], "pla2": [32, 80], "alb1": [-75, 16], "alb2": [-80, 14], "hoefe": [-77, -51], "strand": [30, -14], "platz1": [4, 28], "platz2": [-14, 26], "platz3": [12, 44], "forum1": [-6, -58], "milo": [-90, -19], "krause": [15, 36], "zelt1": [-26, -21], "zelt2": [-17, -19], "weg7": [14, -66], "weg8": [-6, -31], "mann1": [20, 25], "frau2": [-20, -18], "mann2": [34, 24], "forum2": [14, -44]}

## Was beim ersten Betreten unter dem Hausnamen steht
const HAEUSER := {
	"Fernsehturm, Foyer": "Zweihundert Leute, sechs Betten und ein Aufzug, der nur noch nach unten fährt", "Rotes Rathaus": "Amt für Wiederauftauchen, Sprechzeit: immer", "Marienkirche": "Gemeinde zum Licht",
	"Bahnhof Alexanderplatz": "Alle Züge fallen aus, die Nudeln nicht", "Zanges Werkstatt": "Nichts anfassen", "Kraftwerk Alex": "Hier kommt das Leuchten her", "Klinik Voss": "Aschelunge, lose Buchsen, schlechte Entscheidungen",
	"Berolinahaus": "Bar »Zum letzten Bus«", "Alexanderhaus": "Antiquariat und Herberge", "Kaufhaus": "Durchgehend geöffnet seit 2049", "Hotel Panorama": "Zimmer mit Aussicht auf Grau", "Haus des Lehrers": "Eine Schule, neun Schüler",
	"Kongresshalle": "Der Ring: jeden Abend, solange noch jemand steht", "Rathauspassage": "Seit einem Winter wieder trocken", "Platte an der Alexanderstraße": "Seit zwei Wintern wieder trocken", "Altbau, Rosenthaler Straße": "Es riecht nach Brot", "Hinterhof": "Hier wohnt etwas mit zu vielen Beinen", "Altbau, Dircksenstraße": "Die Tapete ist noch von früher"}

const GEGENSTAENDE := {
	"suppe": {"n": "Schüssel Brühe", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Kalles Brühe, elf Jahre alt und jeden Tag frisch. Schwappt."},
	"platte": {"n": "Schallplatte, B 7", "art": "quest", "wert": 0, "ico": "folie", "txt": "»Morgen fährt der Hunderter ans Meer«. Ein Kratzer, genau vor dem Refrain."},
	"grundbuch": {"n": "Grundbuch von Mitte", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Vier Kilo. Jedes Haus steht darin, auch die, die es nicht mehr gibt."},
	"formular": {"n": "Formular 27b", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "»Unterbringung bei Naturereignissen. In dreifacher Ausfertigung.« Es ist die dritte."},
	"fundbuch": {"n": "Liste der Fundsachen", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "2048 bis 2049. Letzter Eintrag: ein Regenschirm, abgegeben am Tag des Einschlags."},
	"pegelkurve": {"n": "Pegelkurve", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Achtundvierzig Jahre Wasserstand auf einem Meter Papier. Am Ende zeigt sie nach unten."},
	"schirm": {"n": "Regenschirm", "art": "kram", "wert": 18, "ico": "folie", "txt": "Geht nicht auf. Der Kassenzettel ist noch dran: 25 Watt, Umtausch ausgeschlossen."},
}

const FIGUREN := {
	"rosa": {"n": "Rosa Pankow", "u": "Wirtin, Zum letzten Bus", "wer": true, "bild": "rosa_0", "por": "rosa", "grp": "alex", "mut": 62, "hp": 42, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 55, "aus": 4, "rs": 0, "flink": 4, "xp": 25, "beute": [["wasser", 3, 1], ["tee", 1, 1]]},
	"lumen": {"n": "Bruder Lumen", "u": "Prediger, Gemeinde zum Licht", "wer": true, "bild": "lumen_0", "por": "lumen", "grp": "alex", "mut": 30, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 44, "aus": 4, "rs": 0, "flink": 3, "xp": 15, "beute": [["schrott", 2, 1]]},
	"quast": {"n": "Herr Quast", "u": "Amt für Wiederauftauchen", "wer": true, "bild": "quast_0", "por": "quast", "grp": "alex", "mut": 12, "hp": 26, "ap": 6, "s": [2, 5], "wap": 3, "rw": 1, "fert": 40, "aus": 2, "rs": 0, "flink": 2, "xp": 10, "beute": [["muenze", 1, 1]]},
	"addo": {"n": "Philomena Addo", "u": "Antiquarin", "wer": true, "bild": "addo_0", "por": "addo", "grp": "alex", "mut": 28, "hp": 24, "ap": 5, "s": [3, 6], "wap": 3, "rw": 1, "fert": 42, "aus": 0, "rs": 0, "flink": 1, "xp": 10, "beute": [["muenze", 1, 1]]},
	"jupp": {"n": "Jupp Kanter", "u": "Ansager im Ring", "wer": true, "bild": "jupp_0", "por": "jupp", "grp": "alex", "mut": 70, "hp": 54, "ap": 7, "s": [6, 12], "wap": 3, "rw": 1, "fert": 60, "aus": 4, "rs": 1, "flink": 4, "xp": 35, "beute": [["tran", 1, 1]]},
	"nour": {"n": "Nour Haddad", "u": "Lehrerin", "wer": true, "bild": "nour_0", "por": "nour", "grp": "alex", "mut": 48, "hp": 32, "ap": 8, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 8, "rs": 0, "flink": 5, "xp": 15, "beute": [["wasser", 1, 1]]},
	"kalle": {"n": "Kalle Brühe", "u": "Koch der Nudelbar", "wer": true, "bild": "kalle_0", "por": "kalle", "grp": "alex", "mut": 58, "hp": 48, "ap": 7, "s": [5, 9], "wap": 3, "rw": 1, "fert": 52, "aus": 2, "rs": 0, "flink": 3, "xp": 20, "beute": [["fisch", 4, 1]]},
	"wanda": {"n": "Wanda Teig", "u": "Bäckerin", "wer": true, "bild": "wanda_0", "por": "wanda", "grp": "alex", "mut": 66, "hp": 50, "ap": 7, "s": [6, 11], "wap": 3, "rw": 1, "fert": 55, "aus": 4, "rs": 0, "flink": 4, "xp": 20, "beute": [["brot", 3, 1]]},
	"muhme": {"n": "Sammlerin", "u": "Trägt alles, was sie hat", "bild": "muhme_0", "por": "muhme", "grp": "alex", "bummelt": true, "mut": 15, "hp": 22, "ap": 6, "s": [2, 5], "wap": 3, "rw": 1, "fert": 42, "aus": 2, "rs": 0, "flink": 2, "xp": 8, "beute": [["schrott", 1, .8], ["tang", 1, .4]]},
	"goere": {"n": "Funkerin", "u": "Hört drei Kanäle und dir nicht zu", "bild": "goere_0", "por": "goere", "grp": "alex", "bummelt": true, "mut": 46, "hp": 30, "ap": 8, "s": [4, 8], "wap": 3, "rw": 1, "fert": 54, "aus": 12, "rs": 0, "flink": 7, "xp": 12, "beute": [["schrott", 1, .7]]},
	"kurier": {"n": "Kurier", "u": "Immer auf dem Weg", "bild": "kurier_0", "por": "kurier", "grp": "alex", "bummelt": true, "mut": 34, "hp": 32, "ap": 9, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 12, "rs": 0, "flink": 8, "xp": 12, "beute": [["wasser", 1, .7]]},
	"pelzmann": {"n": "Händler", "u": "Handelt mit Wärme", "bild": "pelzmann_0", "por": "pelzmann", "grp": "alex", "bummelt": true, "mut": 40, "hp": 40, "ap": 6, "s": [4, 8], "wap": 3, "rw": 1, "fert": 48, "aus": 2, "rs": 1, "flink": 2, "xp": 12, "beute": [["muenze", 1, .6], ["fisch", 1, .5]]},
	"puppe_chef": {"n": "Abteilungsleiterin", "u": "Kaufhaus, Erdgeschoss", "bild": "puppe_0", "por": "puppe", "grp": "puppen", "feind": ["puppen_feind", "!puppen_ruhe", "!puppen_aus"], "still": ["puppen_aus"], "mut": 999, "hp": 46, "ap": 8, "s": [7, 12], "wap": 3, "rw": 1, "fert": 62, "aus": 8, "rs": 3, "flink": 5, "xp": 70, "ton": "blech", "blech": true, "hack": 2, "beute": [["schrott", 2, 1], ["leucht", 3, .6]]},
	"puppe": {"n": "Schaufensterpuppe", "u": "Fachverkäuferin", "bild": "puppe_0", "por": "puppe", "grp": "puppen", "feind": ["puppen_feind", "!puppen_ruhe", "!puppen_aus"], "still": ["puppen_aus"], "mut": 999, "hp": 27, "ap": 7, "s": [5, 9], "wap": 3, "rw": 1, "fert": 56, "aus": 6, "rs": 2, "flink": 4, "xp": 40, "ton": "blech", "blech": true, "hack": 1, "beute": [["schrott", 1, .7]]},
	"ringer1": {"n": "Kabel-Kurt", "u": "Kämpft für die Miete", "bild": "mann_0", "por": "mann", "grp": "ring1", "feind": ["ring1_feind"], "mut": 999, "hp": 34, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 54, "aus": 4, "rs": 1, "flink": 4, "xp": 45, "beute": []},
	"ringer2": {"n": "Die Klinge vom Wedding", "u": "Sieben Kämpfe, sieben Siege", "bild": "hai_1", "por": "klinge", "grp": "ring2", "feind": ["ring2_feind"], "mut": 999, "hp": 46, "ap": 8, "waffe": "messer", "s": [6, 11], "wap": 3, "rw": 1, "fert": 66, "aus": 12, "rs": 1, "flink": 7, "xp": 80, "ton": "treffer", "beute": []},
	"ringer3": {"n": "Blech-Berta", "u": "Umgebaute Wachdrohne mit Fanclub", "bild": "drohne_0", "grp": "ring3", "feind": ["ring3_feind"], "mut": 999, "hp": 66, "ap": 7, "s": [7, 12], "wap": 3, "rw": 6, "fert": 62, "aus": 2, "rs": 4, "flink": 3, "xp": 130, "ton": "boje", "blech": true, "hack": 2, "beute": []},
	"spaeher1": {"n": "Flosse", "u": "Führt Vesnas Späher", "bild": "hai_5", "por": "hai", "grp": "spaeher", "feind": ["spaeher_feind"], "mut": 80, "hp": 40, "ap": 7, "waffe": "axt", "s": [7, 13], "wap": 4, "rw": 1, "fert": 60, "aus": 6, "rs": 2, "flink": 4, "xp": 65, "ton": "blech", "beute": [["tang", 1, 1], ["kette", 1, .3]]},
	"spaeher2": {"n": "Späherin", "u": "Zählt Container", "bild": "schuetze_7", "por": "schuetze", "grp": "spaeher", "feind": ["spaeher_feind"], "mut": 55, "hp": 27, "ap": 7, "waffe": "nagler", "s": [5, 9], "wap": 3, "rw": 9, "fert": 60, "aus": 8, "rs": 0, "flink": 5, "xp": 55, "ton": "nagler", "beute": [["naegel", 14, 1]]},
	"spaeher3": {"n": "Späher", "u": "Schläft im Dienst", "bild": "hai_1", "por": "klinge", "grp": "spaeher", "feind": ["spaeher_feind"], "mut": 58, "hp": 30, "ap": 8, "waffe": "messer", "s": [5, 9], "wap": 3, "rw": 1, "fert": 62, "aus": 10, "rs": 1, "flink": 6, "xp": 50, "ton": "treffer", "beute": [["messer", 1, .5]]},
	"hofkrabbe": {"n": "Hofkrabbe", "u": "Wohnt hier, zahlt keine Miete", "bild": "krabbe_0", "grp": "hofkrabben", "feind": [], "mut": 999, "hp": 24, "ap": 7, "s": [5, 9], "wap": 3, "rw": 1, "fert": 56, "aus": 8, "rs": 1, "flink": 5, "xp": 40, "ton": "krabbe", "hack": 1, "beute": [["fisch", 1, .5], ["schrott", 1, .5]]},
}

## Marke -> Person
const LEUTE := {
	"nudel": "kalle", "bar1": "rosa", "buch1": "addo", "rat1": "quast", "schule1": "nour", "brot1": "wanda", "kirche1": "lumen", "ring_ansage": "jupp",
	"ring2": "ringer1", "ring3": "ringer2", "ring4": "ringer3", "gast1": "goere", "gast2": "kurier", "gast3": "pelzmann",
	"kauf1": "puppe_chef", "kauf2": "puppe", "kauf3": "puppe", "puppe5": "puppe", "puppe6": "puppe",
	"hotel1": "spaeher1", "hotel2": "spaeher2", "hotel3": "spaeher3", "hof1": "hofkrabbe", "hof2": "hofkrabbe", "hof3": "hofkrabbe",
	"bar2": "pelzmann", "bar3": "goere", "kirche2": "muhme", "gem1": "frau", "gem2": "mann", "rat2": "muhme", "rat5": "kurier", "bhf1": "kurier", "bhf2": "muhme", "bhf3": "pelzmann", "bhf4": "frau",
	"herb1": "kurier", "herb2": "goere", "klinik1": "mann", "markt1": "pelzmann", "markt2": "muhme", "markt3": "frau", "zelt1": "goere", "zelt2": "mann", "platz1": "kurier", "platz2": "frau", "platz3": "goere",
	"weg6": "muhme", "weg7": "kurier", "weg8": "pelzmann", "weg9": "frau", "weg10": "mann", "forum1": "goere", "forum2": "muhme"}
## Erst da, wenn Quast die Haeuser freigibt
const GAST := {
	"pas1": ["frau", ["haeuser_frei"]], "pas2": ["mann", ["haeuser_frei"]], "pas3": ["muhme", ["haeuser_frei"]], "platte3": ["goere", ["haeuser_frei"]], "platte4": ["pelzmann", ["haeuser_frei"]], "alb1": ["frau", ["haeuser_frei"]], "alb2": ["kurier", ["haeuser_frei"]]}
const FORT := {"alex/spaeher1": ["spaeher_weg"], "alex/spaeher2": ["spaeher_weg"], "alex/spaeher3": ["spaeher_weg"], "alex/hofkrabbe": ["hofkrabben_weg"]}
const GRUPPEN := {"puppen": "Das Kaufhaus", "ring1": "Der Ring", "ring2": "Der Ring", "ring3": "Der Ring", "spaeher": "Vesnas Späher", "hofkrabben": "Der Hinterhof"}
const SIEG := {"puppen": ["set:puppen_aus", "quest:puppen:9", "xp:60"], "spaeher": ["quest:spaeher:2", "xp:40"], "hofkrabben": ["quest:mehl:2"], "ring1": ["quest:ring:2"], "ring2": ["quest:ring:3"], "ring3": ["quest:ring:4"]}

const DINGE := {"kapsel": "Deine Kapsel", "uhr": "Weltuhr", "neptun": "Neptunbrunnen", "anzeige": "Anzeigetafel", "server": "Rechner des Hauses", "jukebox": "Musiktruhe", "archiv": "Aktenregal", "backofen": "Backofen", "schalter": "Schaltpult", "altar": "Altar aus Licht", "plakat": "Litfaßsäule", "wal": "Walgerippe"}
## Wer in der Nacht dazukommt, siehe nacht.gd
const NACHTLEUTE := {"abholer": {"n": "Der Abholer", "u": "Eins von elf", "boss": "abholer", "bild": "abholer_2", "por": "abholer", "grp": "abholer", "feind": ["abholer_feind"], "mut": 999, "hp": 145, "ap": 8, "s": [7, 12], "wap": 4, "rw": 2, "fert": 70, "aus": 0, "rs": 9, "flink": 3, "xp": 0, "hack": 1, "ton": "blitz", "beute": []},
	"wachmann": {"n": "Zweite Wache", "u": "Zittert nur ein bisschen", "bild": "kurier_0", "por": "kurier", "grp": "alex", "mut": 80, "hp": 30, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 54, "aus": 6, "rs": 0, "flink": 5, "xp": 0, "beute": []}}

## Akt 2 bis 4 und Haus Stille, siehe akt2.gd bis akt4.gd, bosse.gd und haus.gd. "gross" vergroessert die Figur
const AKTLEUTE := {
	"grossmutter": {"n": "Großmutter", "u": "Älter als die meisten Berliner", "boss": "grossmutter", "bild": "grossmutter_0", "por": "grossmutter", "grp": "grossmutter", "feind": ["gm_feind"], "mut": 999, "hp": 190, "ap": 9, "s": [11, 19], "wap": 4, "rw": 3, "fert": 78, "aus": -10, "rs": 9, "flink": 2, "xp": 0, "hack": 0, "ton": "krabbe", "gross": 1.9, "beute": []},
	"kiel": {"n": "Kiel", "u": "Vesnas Stellvertreter", "boss": "kiel", "wer": true, "bild": "kiel_0", "por": "kiel", "grp": "kiel", "feind": ["kiel_feind"], "mut": 999, "hp": 96, "ap": 8, "s": [9, 15], "wap": 4, "rw": 1, "fert": 72, "aus": 10, "rs": 4, "flink": 6, "xp": 0, "hack": 1, "beute": []},
	"kielhai": {"n": "Spreehai", "u": "Batterie auf elf Tage", "bild": "hai_5", "por": "hai", "grp": "kiel", "feind": ["kiel_feind"], "mut": 60, "hp": 28, "ap": 7, "s": [5, 9], "wap": 3, "rw": 1, "fert": 56, "aus": 8, "rs": 1, "flink": 5, "xp": 25, "hack": 1, "beute": [["schrott", 1, 0.5]]},
	"ida": {"n": "Ida", "u": "Kuppelgärtnerin, 23", "boss": "ida", "bild": "ida_0", "por": "ida", "grp": "ida", "feind": ["ida_feind"], "mut": 999, "hp": 400, "ap": 2, "s": [1, 2], "wap": 4, "rw": 1, "fert": 10, "aus": 0, "rs": 0, "flink": 1, "xp": 0, "beute": []},
	"drohne_ida": {"n": "Nestdrohne", "u": "Trägt Blätter", "bild": "drohne_0", "por": "drohne", "grp": "ida", "feind": ["ida_feind"], "mut": 999, "hp": 26, "ap": 7, "s": [6, 11], "wap": 4, "rw": 8, "fert": 60, "aus": 6, "rs": 2, "flink": 4, "xp": 15, "hack": 2, "ton": "boje", "beute": []},
	"drohne_chor": {"n": "Suchdrohne", "u": "Kommt nachsehen", "bild": "drohne_0", "por": "drohne", "grp": "chor", "feind": ["chor_feind"], "mut": 999, "hp": 26, "ap": 7, "s": [5, 10], "wap": 4, "rw": 8, "fert": 58, "aus": 6, "rs": 2, "flink": 4, "xp": 20, "hack": 2, "ton": "boje", "beute": []},
	"lampe": {"n": "Violette Lampe", "u": "Speist das Nest", "bild": "lampe_0", "grp": "fass", "fass": true, "mut": 999, "hp": 3, "ap": 0, "aus": -10},
	"pfeife": {"n": "Orgelpfeife", "u": "Hält die Anzüge aufrecht", "bild": "pfeife_0", "grp": "fass", "fass": true, "mut": 999, "hp": 4, "ap": 0, "aus": -10},
	"chorist": {"n": "Chorist", "u": "Techniker von Station 9", "boss": "chorist", "bild": "chorist_0", "por": "chorist", "grp": "chor", "feind": ["chor_feind"], "mut": 999, "hp": 32, "ap": 6, "s": [5, 9], "wap": 4, "rw": 15, "fert": 60, "aus": 0, "rs": 0, "flink": 2, "xp": 0, "beute": []},
	"anselm": {"n": "Anselm Reuter", "u": "Steuermann des Kranich", "wer": true, "bild": "anselm_0", "por": "anselm", "grp": "gast", "mut": 5, "hp": 30, "ap": 6, "s": [2, 5], "wap": 4, "rw": 1, "fert": 30, "aus": 2, "rs": 0, "flink": 3, "xp": 0, "beute": []},
	"abholer_zwei": {"n": "Der Abholer", "u": "Zwei von elf", "boss": "abholer", "bild": "abholer_2", "por": "abholer", "grp": "abholer", "feind": ["abholer_feind"], "mut": 999, "hp": 165, "ap": 8, "s": [8, 13], "wap": 4, "rw": 2, "fert": 74, "aus": 0, "rs": 9, "flink": 4, "xp": 0, "hack": 1, "ton": "blitz", "beute": []},
	"anzug": {"n": "Leerer Anzug", "u": "Hört", "boss": "anzug", "bild": "abholer_2", "por": "abholer", "grp": "haus", "feind": ["haus_alarm"], "still": ["anzuege_aus"], "mut": 999, "hp": 74, "ap": 8, "s": [9, 15], "wap": 4, "rw": 2, "fert": 70, "aus": 0, "rs": 5, "flink": 3, "xp": 0, "hack": 1, "ton": "blech", "beute": []}}
## Die Mannschaft der drei Schiffe und die Intendantin, siehe crew.gd. Hier, weil der Paketbau ohne Spielzustand laeuft
const CREWORT := {"newyork": "cass", "london": "sanne", "istanbul": "nuri", "dubai": "ragna", "mumbai": "elim", "shanghai": "wen", "tokio": "mika", "rio": "ivo"}
const HAUSLEUTE := ["intendantin", "anzug", "abholer", "abholer_zwei", "pfeife", "kalle", "anselm", "kiel", "cass", "sanne", "nuri", "ragna", "elim", "wen", "mika", "ivo"]

const DIALOGDINGE := {"kapsel": "a_kapsel", "uhr": "a_uhr", "neptun": "a_neptun", "anzeige": "a_anzeige", "server": "a_server", "archiv": "a_archiv", "altar": "a_altar", "plakat": "a_plakat"}
const HINWEISE := {
	"jukebox": [[["musik_an"], "Eine Nadel, eine Platte, ein Kratzer. Kurz vor dem Refrain holt die ganze Bar Luft."], [[], "Die Musiktruhe leuchtet, aber sie schweigt. Taste B 7 ist blanker als alle anderen."]],
	"backofen": [[[], "Warm. Das ist heutzutage schon fast ein Beruf."]],
	"schalter": [[["haeuser_frei"], "Vier neue Schalter, mit Klebeband beschriftet: PASSAGE, PLATTE, DIRCKSEN, NICHT DIESER."], [[], "Zwölf Schalter für zwölf Straßen. An elf klebt ein Zettel: AUS LASSEN."]],
	"wal": [[[], "Ein Wal, oder was die Krabben übrig gelassen haben. Als das Wasser ging, war er schneller als die Leute und langsamer als das Wasser."]]}

const KISTEN := {
	"alex/kiste_rat": {"n": "Asservatenkiste", "schloss": 40, "schluessel": "hatice_rathaus", "drin": [["leucht", 6], ["tran", 1]], "geld": 35},
	"alex/kiste_kirche": {"n": "Opferstock", "drin": [["muenze", 1], ["schrott", 1]], "geld": 18},
	"alex/kiste_kauf": {"n": "Koffer der Fundstelle", "schloss": 30, "drin": [["grundbuch", 1], ["muenze", 1], ["naegel", 20]], "geld": 30, "diebstahl": "puppen", "ruhig": ["puppen_ruhe"]},
	"alex/kiste_hotel": {"n": "Koffer an der Rezeption", "drin": [["tee", 2], ["bolzen", 5]], "geld": 25, "diebstahl": "spaeher"}}

const LADEN := {
	"rosa": [["wasser", 6], ["tee", 4], ["tran", 1], ["messer", 1]], "kalle": [["fisch", 10], ["tee", 6], ["wasser", 4]], "wanda": [["brot", 6]]}

const QUESTS := {
	"suppen": ["Drei Schüsseln", {
		1: "Kalle von der Nudelbar im Bahnhof schickt Brühe an drei Leute, die sonst das Essen vergessen: Rosa in der Bar im Berolinahaus, Nour in der Schule im Haus des Lehrers und Herrn Quast im Roten Rathaus.",
		9: "Alle haben gegessen. Sogar das Amt."}],
	"musik": ["Taste B 7", {
		1: "In Rosas Bar schweigt die Musiktruhe. Eine einzige Platte würde reichen, die, die Krauses Lore immer gedrückt hat. Philomena Addo im Antiquariat hat alles, was flach und alt ist.",
		9: "Die Musiktruhe spielt wieder."}],
	"puppen": ["Durchgehend geöffnet", {
		1: "Im Kaufhaus läuft die Verkaufsanlage seit achtundvierzig Jahren weiter. Die Schaufensterpuppen begrüßen jeden, und wer nicht kauft, geht nicht wieder. Hinten im Lager liegt der Koffer der Fundstelle.",
		9: "Im Kaufhaus ist Ruhe."}],
	"haeuser": ["Amt für Wiederauftauchen", {
		1: "Rathauspassage, Platte und Altbau stehen leer und trocken, während in der Kugel zweihundert Leute übereinander schlafen. Quast weist sie erst zu, wenn ihm jemand das Grundbuch bringt. Es liegt im Koffer der Fundstelle, hinten im Kaufhaus. Oder du findest einen anderen Weg.",
		9: "In den Häusern brennt wieder Licht."}],
	"pegel": ["Kommt das Meer zurück?", {
		1: "Nours Schüler wollen wissen, ob das Wasser wiederkommt. Der Rechner im Haus des Lehrers hat den Pegel mitgeschrieben, aber er will ein Passwort. Auf dem Schirm klebt ein Zettel: siehe Weltuhr.",
		2: "Seit es unter dem Schirm so kalt ist, friert das Meer am Pol wieder fest, und Berlin taucht auf. Wird es hell, steigt das Wasser wieder: zwei Finger im Jahr. Nour wartet auf eine Antwort. Hatice sollte es auch wissen.",
		9: "Neun Kinder wissen Bescheid."}],
	"licht": ["Sechzig Paar Augen", {
		1: "Bruder Lumen will bei null mit seiner ganzen Gemeinde draußen stehen und in den offenen Himmel sehen. Jemand sollte ihm sagen, was dann passiert. Dr. Voss weiß etwas über Licht. Und sein Altar ist verdächtig hell.",
		9: "Die Gemeinde zum Licht wartet drinnen."}],
	"ring": ["Der Ring", {
		1: "In der Kongresshalle kannst du gegen drei Gegner antreten: Kabel-Kurt, die Klinge vom Wedding und Blech-Berta. Wer verliert, steht wieder auf. Wer gewinnt, bekommt Geld und einen Namen.",
		2: "Kabel-Kurt liegt. Hol dir bei Jupp dein Geld.", 3: "Die Klinge vom Wedding liegt. Hol dir bei Jupp dein Geld.", 4: "Blech-Berta liegt, und der Fanclub weint. Jupp schuldet dir den Gürtel.",
		9: "Der Gürtel gehört dir."}],
	"spaeher": ["Licht im Hotel", {
		1: "Im Hotel Panorama am Südrand brennt nachts Licht, und bezahlt hat dort seit 2049 keiner. Bolle will wissen, wer da wohnt.",
		2: "Vesnas Späher sind fort. Bolle wird das hören wollen.",
		9: "Im Hotel ist es wieder dunkel."}],
	"mehl": ["Sauerteig", {
		1: "Wandas Mehl steht im Hinterhof nördlich der Bäckerei. Die Krabben auch. Vertreiben, oder sie mit etwas locken, das besser riecht als Mehl.",
		2: "Der Hinterhof ist frei. Wanda wartet auf ihr Mehl.",
		9: "Es gibt wieder Brot am Alex."}]}
## Wohin offene Auftraege fuehren, fuer den Stadtplan: [Bedingungen, Ort]
const WEGWEISER := [
	[["!log_gelesen"], "Deine Kapsel"], [["quest:crew:1", "juno_heim", "!juno_crew"], "Hafen"],
	[["!hatice_getroffen"], "Fernsehturm, Foyer"], [["quest:warnung:1"], "Fernsehturm, Foyer"], [["juno_frei", "!juno_gemeldet"], "Fernsehturm, Foyer"], [["quest:juno:1", "!begleiter", "!kira_getroffen"], "Hafen"],
	[["quest:stromdieb:1"], "Kraftwerk Alex"], [["quest:stromdieb:2"], "Containerdorf"], [["quest:stromdieb:3"], "Kraftwerk Alex"], [["quest:dach:1", "hat:folie:2"], "Zanges Werkstatt"],
	[["quest:suppen:1", "!suppe_rosa"], "Berolinahaus"], [["quest:suppen:1", "!suppe_nour"], "Haus des Lehrers"], [["quest:suppen:1", "!suppe_quast"], "Rotes Rathaus"], [["quest:suppen:1", "suppe_rosa", "suppe_nour", "suppe_quast"], "Bahnhof Alexanderplatz"],
	[["quest:musik:1", "!hat:platte:1"], "Alexanderhaus"], [["quest:musik:1", "hat:platte:1"], "Berolinahaus"], [["quest:puppen:1"], "Kaufhaus"], [["quest:haeuser:1"], "Rotes Rathaus"], [["quest:haeuser:1", "!hat:grundbuch:1", "!hat:formular:1"], "Kaufhaus"],
	[["quest:pegel:1", "!uhr_gelesen"], "Weltuhr"], [["quest:pegel:1"], "Haus des Lehrers"], [["quest:pegel:2"], "Haus des Lehrers"], [["quest:licht:1"], "Marienkirche"], [["quest:licht:1", "!licht"], "Klinik Voss"],
	[["ab:ring:1", "!ring_sieg"], "Kongresshalle"], [["quest:spaeher:1"], "Hotel Panorama"], [["quest:spaeher:2"], "Hafen"], [["quest:mehl:1"], "Hinterhof"], [["quest:mehl:2"], "Altbau, Rosenthaler Straße"]]
const QUEST_PERSON := {"suppen": "kalle", "musik": "rosa", "haeuser": "quast", "pegel": "nour", "licht": "lumen", "ring": "jupp", "mehl": "wanda"}

const SPRUECHE := {
	"frau": [[["!wissen_himmel"], "»Du hast ja alle Zähne. Darf ich mal sehen? Nur gucken.«"], [["!wissen_himmel"], "»Meine Mutter sagt, ich soll dir nichts geben und nichts von dir nehmen. Du riechst nach gar nichts. Das ist unheimlich.«"], "»Ich habe mir die Uhr aus dem Auge löschen lassen. Jetzt höre ich sie.«", "»Ich bin auf einem Ponton geboren. Mir wird schlecht, wenn der Boden stillhält.«", [["haeuser_frei"], "»Ich habe jetzt eine Tür. Ich habe sie heute elfmal zugemacht.«"], [["musik_an"], "»Gestern hat in der Bar jemand getanzt. Opa Krause. Mit einem Stuhl.«"], [["anzeige_alles"], "»Alles wird gut, steht am Bahnhof. Ich glaube Anzeigetafeln eigentlich nie. Aber sie hatten mal recht, 2044.«"]],
	"mann": [[["!wissen_himmel"], "»Kieck ma, frisch jewaschen. Wer hat dir denn ausjepackt?«"], [["!wissen_himmel"], "»Seit du da runterkamst, zählt mir einer im Auge rum. Ich sage nicht, dass du es warst. Ich sage nur: seitdem.«"], "»Unter uns liegt eine ganze U-Bahn-Station. Manchmal gehen da unten noch die Lichter an.«", "»Letzten Winter war hier noch eine Treppe ins Wasser. Jetzt ist es eine Treppe in eine Drogerie.«", [["ring_sieg"], "»Du hast Berta umgehauen! Ich hatte auf Berta gesetzt. Trotzdem: Hut ab.«"], [["anzeige_nudeln"], "»Zwei Nudeln zum Preis von einer, stand da. Kalle hat geweint. Dann hat er es gemacht.«"], [["puppen_aus"], "»Im Kaufhaus ist es still. Mir fehlt das ›Herzlich willkommen‹ ein bisschen. Das sagt sonst keiner.«"]],
	"muhme": [[["!juno_frei"], "»Den Fallschirm, brauchst du den noch? Ich frage für mich.«"], "»Siebenunddreißig Kilo. Das ist mein Haus. Man muss nur wissen, wo die Küche ist.«", "»Wenn das Wasser geht, legt es Sachen frei. Schuhe vor allem. Immer einzelne.«", "»Nummer einundvierzig. Seit vier Jahren. Ich habe das Gefühl, bald bin ich dran.«", [["haeuser_frei"], "»Zimmer mit Fenster haben sie mir gegeben. Ich habe den Rucksack hingestellt. Da habe ich gemerkt, wie klein ich bin.«"], [["mehl_da"], "»Brot! Mit Rinde! Ich hatte vergessen, dass Essen Geräusche macht.«"]],
	"goere": [[["!juno_frei"], "»In der Nacht, als du kamst, haben elf Stimmen gleichzeitig geredet. Eine hat geflucht. Das warst du, oder?«"], "»Pssst. … Kanal neun. Da atmet einer. … Was?«", "»Auf dem Teufelsberg sendet was. Jede Nacht dieselbe Zahl minus eins. Gruselig, aber pünktlich.«", "»Wenn du die Codeleserin rausholst, sag ihr, sie schuldet mir ein Kabel. Und dass ich sie vermisse. Nein. Sag das mit dem Kabel.«", [["anzeige_himmel"], "»ACHTUNG: HIMMEL. Das ist das Beste, was je auf dieser Tafel stand.«"], [["uhr_laeuft"], "»Die Weltuhr geht wieder! In Tokio ist es immer schon morgen. Die Glücklichen.«"], [["juno_frei"], "»Juno ist zurück. Sie hat mir mein Kabel gegeben. Es war ein anderes. Es war besser.«"]],
	"kurier": [[["!wissen_himmel"], "»Mach den Kragen zu, wenn es regnet. Wir husten schon, bei dir wäre es schade.«"], "»Rathaus, Klinik, Schule, Ring. Vierzig Minuten. Früher bin ich geschwommen, da waren es drei Stunden.«", "»Kurztipp: Wer hinter die Kirche geht, findet mehr, als er verloren hat.«", "»Im Hotel nehme ich keine Lieferungen an. Die geben Trinkgeld in Messern.«", [["spaeher_weg"], "»Hotel ist wieder frei! Leider liefert da jetzt keiner mehr was hin.«"], [["wissen_pegel"], "»Zwei Finger im Jahr, sagt die Lehrerin. Ich habe nachgemessen. Meine Finger sind kurz. Das beruhigt mich.«"]],
	"pelzmann": [[["!wissen_himmel"], "»Was kostet der Anzug? Nein? Was kosten die Stiefel? Nein? Was kostet ein Knopf?«"], "»Echter Pelz! Frag nicht, wovon. Ich frage auch nicht.«", "»Alle reden vom Licht. Ich verkaufe Wärme. Wenn der Himmel aufgeht, bin ich ruiniert. Ich komme trotzdem gucken.«", "»Der im Rathaus wollte einen Gewerbeschein sehen. Ich habe ihm eine Mütze gegeben. Er trägt sie heimlich.«", [["lumen_klug"], "»Der Prediger verteilt jetzt Augenbinden. Umsonst! Das macht den Markt kaputt.«"], [["haeuser_frei"], "»Drei Häuser voller Leute, und keiner hat einen Teppich. Es sind gute Zeiten, Strippe.«"]],
	"ringer1": ["»Kein Wort zu meiner Mutter. Die denkt, ich trage Kabel.«"], "ringer2": ["»Du stehst in meinem Licht. Es ist mein bestes.«"], "ringer3": ["»BERTA HAT DICH GERN. BERTA HAUT DICH TROTZDEM.«"],
	"puppe": ["»Beachten Sie auch unsere Angebote im Untergeschoss. Das Untergeschoss ist vorübergehend ein See.«", "»Diese Farbe steht Ihnen nicht. Vielen Dank.«"],
	"spaeher2": ["»Red mit Flosse. Ich zähle.«"], "spaeher3": ["»Ich habe nicht geschlafen. Ich habe das Dunkle beobachtet.«"]}

const START := {
	"kalle": [[["suppen_fertig"], "danach"], [["quest:suppen:1"], "wieder"], [["kalle_getroffen"], "wieder"]],
	"rosa": [[["rosa_getroffen"], "wieder"]], "addo": [[["addo_getroffen"], "wieder"]],
	"quast": [[["haeuser_frei"], "danach"], [["quast_getroffen"], "wieder"]],
	"nour": [[["quest:pegel:9"], "danach"], [["nour_getroffen"], "wieder"]],
	"lumen": [[["lumen_klug"], "danach"], [["lumen_bezahlt"], "bitter"], [["lumen_getroffen"], "wieder"]],
	"jupp": [[["quest:ring:9"], "danach"], [["ring_verloren"], "verloren"], [["quest:ring:4"], "sieg3"], [["quest:ring:3", "!ring2_lohn"], "sieg2"], [["quest:ring:2", "!ring1_lohn"], "sieg1"], [["jupp_getroffen"], "wieder"]],
	"wanda": [[["mehl_da"], "danach"], [["quest:mehl:2"], "fertig"], [["wanda_getroffen"], "wieder"]],
	"puppe_chef": [[["puppen_ruhe"], "danach"]], "spaeher1": [[["spaeher_getroffen"], "wieder"]],
	"a_kapsel": [[["log_gelesen"], "wieder"]], "a_server": [[["wissen_pegel"], "danach"]], "a_uhr": [[["uhr_laeuft"], "danach"]], "a_anzeige": [[["anzeige_da"], "danach"]], "a_altar": [[["altar_gesehen"], "danach"]]}

const D := {
"kalle": {
	"erst": {"t": "Setz dich. Steh wieder auf, hier ist kein Platz. Kalle. Ich koche seit elf Jahren dieselbe Brühe, ich habe den Topf nie ganz leer werden lassen. Im Grunde isst du hier Geschichte.", "do": ["set:kalle_getroffen"], "a": [
		{"t": "Was kostet Geschichte?", "zu": "", "do": ["laden:kalle"]},
		{"t": "Du siehst aus, als könntest du Hilfe brauchen.", "zu": "suppe"},
		{"t": "Ein andermal.", "zu": ""}]},
	"suppe": {"t": "Drei Schüsseln, drei Häuser, zwei Beine. Rosa in der Bar, gleich hinten raus im Berolinahaus, sonst trinkt sie das Abendbrot. Nour in der Schule im Haus des Lehrers, die vergisst das Essen, sobald jemand etwas fragt. Und Quast im Roten Rathaus. Der nimmt Suppe nur auf Antrag. Sag ihm, das hier ist der Antrag.", "do": ["quest:suppen:1", "gib:suppe:3"], "a": [{"t": "Bin schon weg.", "zu": ""}, {"t": "Und was springt für mich heraus?", "zu": "lohn"}]},
	"lohn": {"t": "Dreißig Watt. Und du kennst danach drei Leute, die etwas können. Das ist mehr wert, aber es klimpert nicht so schön.", "a": [{"t": "Abgemacht.", "zu": ""}]},
	"wieder": {"t": "Schon wieder leer, der Bauch? Oder schon wieder voll, der Kopf?", "a": [
		{"t": "Alle drei haben gegessen.", "wenn": ["quest:suppen:1", "suppe_rosa", "suppe_nour", "suppe_quast"], "zu": "fertig"},
		{"t": "Du siehst aus, als könntest du Hilfe brauchen.", "wenn": ["quest:suppen:0"], "zu": "suppe"},
		{"t": "Was hast du im Topf?", "zu": "", "do": ["laden:kalle"]},
		{"t": "Was erzählt man sich am Tresen?", "zu": "klatsch"},
		{"t": "Bis später.", "zu": ""}]},
	"klatsch": {"t": "Dass im Hotel am Südrand nachts Licht brennt. Dass im Kaufhaus die Puppen grüßen. Und dass Jupp in der Kongresshalle jemanden sucht, der sich gern hinlegt. Such dir was aus, alles ungesund.", "a": [{"t": "Klingt nach meinem Tag.", "zu": "wieder"}]},
	"fertig": {"t": "Sogar Quast? Mit Löffel? … Ich habe elf Jahre lang gekocht und mich nie gefragt, wer nicht kommt. Hier, dreißig, und zwei Tee. Und wenn du Hunger hast: Du stehst jetzt im Topf. Also, auf der Liste.", "do": ["geld:30", "gib:tee:2", "set:suppen_fertig", "quest:suppen:9", "xp:70"], "a": [{"t": "Danke, Kalle.", "zu": ""}]},
	"danach": {"t": "Da ist ja meine Lieferung! Setz dich. Nein, wirklich. Ich habe einen Hocker gekauft.", "a": [
		{"t": "Was hast du im Topf?", "zu": "", "do": ["laden:kalle"]}, {"t": "Was erzählt man sich am Tresen?", "zu": "klatsch"}, {"t": "Bis später.", "zu": ""}]}},

"rosa": {
	"erst": {"t": "Letzter Bus, letzte Runde, letzte Frau Berlins, die noch anschreibt. Rosa. Setz dich dahin, wo es nicht klebt. Also stell dich.", "do": ["set:rosa_getroffen"], "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_rosa"], "zu": "suppe"},
		{"t": "Was gibt es?", "zu": "", "do": ["laden:rosa"]},
		{"t": "Die Musiktruhe ist ja stumm.", "zu": "truhe"},
		{"t": "Nichts. Ich sehe mich nur um.", "zu": ""}]},
	"wieder": {"t": "Na, Strippe? Durst, Kummer oder beides?", "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_rosa"], "zu": "suppe"},
		{"t": "Hier ist die Platte. B 7.", "wenn": ["quest:musik:1", "hat:platte:1"], "zu": "platte"},
		{"t": "Die Musiktruhe ist ja stumm.", "wenn": ["quest:musik:0"], "zu": "truhe"},
		{"t": "Was gibt es?", "zu": "", "do": ["laden:rosa"]},
		{"t": "Hast du ein Bett? (10 Watt, 10 Stunden)", "wenn": ["geld:10", "!rosa_bett"], "zu": "bett"},
		{"t": "Ich nehme mein Bett. (10 Stunden)", "wenn": ["rosa_bett"], "zu": "bett_frei"},
		{"t": "Was ist das für ein Haus?", "zu": "haus"},
		{"t": "Bis später.", "zu": ""}]},
	"suppe": {"t": "Der Mann schickt mir Suppe. Weißt du, wie lange mir keiner mehr etwas gebracht hat, das kein leeres Glas war? … Sag ihm, sie ist versalzen. Er wird sich freuen.", "do": ["nimm:suppe:1", "set:suppe_rosa", "xp:25"], "a": [{"t": "Richte ich aus.", "zu": "wieder"}]},
	"truhe": {"t": "Seit das Wasser gegangen ist. Der Motor läuft, die Nadel ist gut, nur die Platten sind Pudding. Opa Krause kommt jeden Abend, setzt sich daneben und bestellt nichts. Seine Lore hat da immer dieselbe Taste gedrückt. B 7. Frag Addo drüben im Antiquariat, die hat alles, was flach ist und alt.", "do": ["quest:musik:1"], "a": [{"t": "Ich höre mich um.", "zu": ""}]},
	"platte": {"t": "(Sie legt die Platte auf wie ein Baby.) »Morgen fährt der Hunderter ans Meer.« … Dreh dich nicht um. Da steht er in der Tür, der Alte, und singt mit. Er singt »Nächster Halt Morgenrot«. Komisch. Das kommt in dem Lied gar nicht vor.", "do": ["nimm:platte:1", "set:musik_an", "set:losung", "quest:musik:9", "xp:120"], "a": [{"t": "Nächster Halt Morgenrot. Das merke ich mir.", "zu": "platte2"}]},
	"platte2": {"t": "Das haben sie damals am Teufelsberg gesagt, am Tor. Die Techniker, wenn er sie nachts hochgefahren hat. … Dein Bett kostet ab heute nichts mehr. Und jetzt sei still, gleich kommt der Kratzer.", "a": [{"t": "(Still sein.)", "zu": "", "do": ["set:rosa_bett"]}]},
	"bett": {"t": "Oben, zweite Tür. Wenn einer an die Wand klopft, klopf zurück, das ist die Heizung.", "do": ["geld:-10", "ruhe"], "a": [{"t": "Danke, Rosa.", "zu": ""}]},
	"bett_frei": {"t": "Zweite Tür, wie immer. Ich dreh die Musik leiser. Ein bisschen.", "do": ["ruhe"], "a": [{"t": "Gute Nacht, Rosa.", "zu": ""}]},
	"haus": {"t": "Berolinahaus. Vor zwei Wintern stand hier drin noch das Wasser bis zur Lampe. Ich habe die Fische hinausgekehrt und aufgemacht. Man muss nehmen, was auftaucht.", "do": ["set:wissen_ebbe"], "a": [{"t": "Gutes Motto.", "zu": "wieder"}]}},

"addo": {
	"erst": {"t": "Nicht anfassen. Doch, anfassen, das ist der ganze Sinn. Nur nicht mit nassen Händen. Philomena Addo, geboren im Wedding, vierter Stock. Damals hieß das Hinterhaus. Später hieß es Glück.", "do": ["set:addo_getroffen"], "a": [
		{"t": "Hast du eine Schallplatte? B 7, aus der Bar.", "wenn": ["quest:musik:1", "!hat:platte:1"], "zu": "platte"},
		{"t": "Wo ist das ganze Wasser hin?", "zu": "wasser"},
		{"t": "Kennst du das Kaufhaus gegenüber?", "zu": "kaufhaus"},
		{"t": "Aus dem Wedding? Kanntest du eine Ada Lindow?", "wenn": ["ada_gehoert"], "zu": "ada"},
		{"t": "Ich stöbere nur.", "zu": ""}]},
	"ada": {"t": "Ada Lindow? Malplaquetstraße, Vorderhaus, jeden Abend mit dem Fernrohr auf dem Balkon? Die hat mir mein erstes Buch geliehen. Über Vögel. Dann ist sie weggeflogen, und ich hatte es immer noch. … Sie lebt?", "a": [{"t": "Sie ist einundneunzig. Sie hat mich großgezogen.", "zu": "ada2"}]},
	"ada2": {"t": "(Sie sucht sehr lange in einem Regal, das sie auswendig kennt.) Hier. Kranich, Schwalbe, Storch, alles drin. Bring es ihr. Sag ihr, es hat sich verspätet. Und sag ihr, das Fernrohr hat jemand gestohlen, aber der Balkon steht noch.", "do": ["gib:vogelbuch:1", "set:ada_buch", "xp:90"], "a": [{"t": "Kranich, Schwalbe, Storch. Daher also.", "zu": ""}]},
	"wieder": {"t": "Du schon wieder. Gut. Bücher mögen Wiederholungstäter.", "a": [
		{"t": "Hast du eine Schallplatte? B 7, aus der Bar.", "wenn": ["quest:musik:1", "!hat:platte:1"], "zu": "platte"},
		{"t": "Wo ist das ganze Wasser hin?", "zu": "wasser"},
		{"t": "Kennst du das Kaufhaus gegenüber?", "wenn": ["quest:puppen:0"], "zu": "kaufhaus"},
		{"t": "Aus dem Wedding? Kanntest du eine Ada Lindow?", "wenn": ["ada_gehoert", "!ada_buch"], "zu": "ada"},
		{"t": "Bis zum nächsten Kapitel.", "zu": ""}]},
	"platte": {"t": "»Morgen fährt der Hunderter ans Meer«, Mono, ein Kratzer vor dem Refrain. Habe ich. Verkaufe ich nicht. Ich tausche. Bring mir etwas, das ich noch nicht gelesen habe. Das ist schwerer, als du denkst.", "a": [
		{"t": "Die Liste der Fundsachen, 2048 bis 2049.", "wenn": ["hat:fundbuch:1"], "zu": "tausch"},
		{"t": "Das Protokoll von Station 9. Nur leihweise.", "wenn": ["hat:protokoll:1"], "zu": "tausch2"},
		{"t": "Opa Krauses Lore hat dieses Lied gedrückt. Jeden Abend.", "probe": ["reden", 42], "zu": "lore", "nein": "lore_nein"},
		{"t": "Vierzig Watt, und wir vergessen das mit dem Lesen.", "wenn": ["geld:40"], "zu": "geld"},
		{"t": "Ich finde etwas.", "zu": ""}]},
	"tausch": {"t": "»Ein linker Handschuh, rot. Ein Gebiss, oben. Ein Regenschirm, abgegeben am Tag des Einschlags.« Wer gibt an so einem Tag einen Regenschirm ab? … Das ist der beste Roman, den ich seit Jahren gesehen habe. Nimm die Platte.", "do": ["nimm:fundbuch:1", "gib:platte:1", "xp:60"], "a": [{"t": "Viel Freude damit.", "zu": ""}]},
	"tausch2": {"t": "»Ozon normal.« Zwölf Jahre lang, jeden Tag, dieselbe Zeile. Und darunter einmal, ganz klein: »Ich traue mich nicht.« … Nimm es zurück, ich kann es jetzt auswendig. Und nimm die Platte.", "do": ["gib:platte:1", "xp:70"], "a": [{"t": "Danke, Frau Addo.", "zu": ""}]},
	"lore": {"t": "Lore Krause. Sie hat hier immer Kochbücher gekauft und nie gekocht. … Warum sagst du das nicht gleich? Manche Dinge tauscht man nicht, die gibt man zurück.", "do": ["gib:platte:1", "xp:80"], "a": [{"t": "Er wird sich freuen.", "zu": ""}]},
	"lore_nein": {"t": "Eine rührende Geschichte. Ich habe achttausend davon, nach Farben sortiert. Bring mir eine neue.", "a": [{"t": "Na gut.", "zu": ""}]},
	"geld": {"t": "Vierzig. Dafür bekomme ich Kohle für eine Woche, und Kohle ist auch nur ein sehr altes Buch. Hier.", "do": ["geld:-40", "gib:platte:1", "xp:30"], "a": [{"t": "Danke.", "zu": ""}]},
	"wasser": {"t": "Dahin, wo es herkam. Unter dem grauen Deckel ist es so kalt geworden, dass am Pol alles wieder festfriert. Jeden Winter geht das Meer ein Stück zurück, und den Rest pumpt Stulle über den Damm. Erst kamen die Dächer, dann die Balkone, letztes Jahr die Straßen. Wir kriegen die Stadt wieder, weil keiner mehr eine Sonne hat. Ich nenne das keinen guten Tausch. Aber ich habe wieder ein Erdgeschoss.", "do": ["set:wissen_ebbe", "einmal:addo_wasser:xp:25"], "a": [{"t": "Und wenn die Sonne zurückkommt?", "zu": "sonne"}, {"t": "Verstehe.", "zu": "wieder"}]},
	"sonne": {"t": "Kluge Frage. Stell sie nicht mir, ich habe nur Bücher. Nebenan im Haus des Lehrers steht ein Rechner, der all die Jahre den Pegel mitgeschrieben hat. Nour kriegt ihn nicht auf.", "a": [{"t": "Dann frage ich dort.", "zu": "wieder"}]},
	"kaufhaus": {"t": "Da drin läuft die Verkaufsanlage noch. Die Puppen holen jeden ab, der hereinkommt, sehr höflich. Und wer nichts kauft, den holen sie auch ab. Hinten im Lager liegt der Koffer der Fundstelle, das Rathaus weint ihm seit Jahren nach.", "do": ["quest:puppen:1"], "a": [{"t": "Ich nehme etwas Kleingeld mit.", "zu": ""}]}},

"quast": {
	"erst": {"t": "Nummer ziehen. … Es gibt keine Nummern mehr. Warten Sie trotzdem. … So. Quast, Amt für Wiederauftauchen. Sie wünschen?", "do": ["set:quast_getroffen"], "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_quast"], "zu": "suppe"},
		{"t": "Amt für was?", "zu": "amt"},
		{"t": "In der Kugel schlafen zweihundert Leute übereinander.", "zu": "wohnen"},
		{"t": "Nichts. Verzeihung.", "zu": ""}]},
	"wieder": {"t": "Sie schon wieder. Haben Sie eine Nummer? Nein. Ich auch nicht. Bitte.", "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_quast"], "zu": "suppe"},
		{"t": "Hier ist Ihr Grundbuch.", "wenn": ["hat:grundbuch:1"], "zu": "buch"},
		{"t": "Formular 27b. Unterbringung bei Naturereignissen.", "wenn": ["hat:formular:1"], "zu": "formular"},
		{"t": "Das Wasser hat allen gekündigt, Herr Quast. Fristlos.", "wenn": ["quest:haeuser:1"], "probe": ["reden", 62], "zu": "gekuendigt", "nein": "gekuendigt_nein"},
		{"t": "In der Kugel schlafen zweihundert Leute übereinander.", "wenn": ["quest:haeuser:0"], "zu": "wohnen"},
		{"t": "Amt für was?", "zu": "amt"},
		{"t": "Auf Wiedersehen.", "zu": ""}]},
	"suppe": {"t": "Speisen und Getränke sind im Publikumsverkehr … Ist das ein Antrag? Mündlich? … Stattgegeben. (Er isst sehr gerade und sehr schnell.) Das bleibt bitte unter uns. Und in den Akten.", "do": ["nimm:suppe:1", "set:suppe_quast", "xp:25"], "a": [{"t": "Guten Appetit.", "zu": "wieder"}]},
	"amt": {"t": "Die Stadt kommt aus dem Wasser, junger Mensch, jedes Jahr ein Stockwerk. Das sind keine Ruinen, das sind Grundstücke. Jemandem haben die gehört. Und ich bin der Letzte, der dafür noch ein Formular hat.", "a": [{"t": "Und was tun Sie damit?", "zu": "wohnen"}, {"t": "Beeindruckend.", "zu": ""}]},
	"wohnen": {"t": "Und Passage, Platte und Altbau stehen leer und trocken, das weiß ich selbst. Ich kann sie nicht zuweisen. Ohne Grundbuch ist ein Haus nur ein Haufen mit Fenstern. Und das Grundbuch lag in der Fundstelle, und die Fundstelle lag im Kaufhaus. Fragen Sie nicht, warum. Es gab einen Umzug.", "do": ["quest:haeuser:1", "quest:puppen:1"], "a": [{"t": "Ich hole es.", "zu": ""}, {"t": "Geht es nicht auch ohne?", "zu": "ohne"}]},
	"ohne": {"t": "Ohne! … Es gab einmal ein Formular für Notlagen. 27b. Die Vordrucke sind im Archiv, hier links, irgendwo zwischen Hundesteuer und Weltuntergang.", "a": [{"t": "Ich sehe nach.", "zu": ""}]},
	"buch": {"t": "… Das ist meine Handschrift. Da war ich achtzehn, ich durfte die Nummern eintragen. (Er blättert lange.) Alle verstorben, verzogen oder beides. Dann entscheidet das Amt. Das Amt bin ich. Wer soll hinein?", "do": ["nimm:grundbuch:1", "xp:60"], "a": [
		{"t": "Familien mit Kindern zuerst.", "zu": "frei", "do": ["set:haus_kinder"]},
		{"t": "Wer anpacken kann. Dann steht der Rest bald auch.", "zu": "frei", "do": ["set:haus_helfer"]},
		{"t": "Ziehen Sie Nummern, Herr Quast.", "zu": "frei", "do": ["set:haus_lose"]}]},
	"formular": {"t": "27b. In dreifacher Ausfertigung, und Sie bringen mir die dritte. Die Vorschrift sagt: »Bei Naturereignissen genügt der Augenschein.« Ich habe achtundvierzig Jahre lang nicht hinausgesehen. … Einen Moment. … Ja. Das genügt. Wer soll hinein?", "do": ["nimm:formular:1", "xp:70"], "a": [
		{"t": "Familien mit Kindern zuerst.", "zu": "frei", "do": ["set:haus_kinder"]},
		{"t": "Wer anpacken kann. Dann steht der Rest bald auch.", "zu": "frei", "do": ["set:haus_helfer"]},
		{"t": "Ziehen Sie Nummern, Herr Quast.", "zu": "frei", "do": ["set:haus_lose"]}]},
	"gekuendigt": {"t": "Fristlos. … Dann wären sämtliche Eigentumsverhältnisse seit dem dritten September 2049 … gegenstandslos. (Er legt den Stempel hin. Er hebt ihn wieder auf.) Wissen Sie, wie lange ich darauf gewartet habe, dass das jemand sagt? Wer soll hinein?", "do": ["xp:100"], "a": [
		{"t": "Familien mit Kindern zuerst.", "zu": "frei", "do": ["set:haus_kinder"]},
		{"t": "Wer anpacken kann. Dann steht der Rest bald auch.", "zu": "frei", "do": ["set:haus_helfer"]},
		{"t": "Ziehen Sie Nummern, Herr Quast.", "zu": "frei", "do": ["set:haus_lose"]}]},
	"gekuendigt_nein": {"t": "Das Wasser ist keine zeichnungsberechtigte Person. Der Nächste, bitte.", "a": [{"t": "Da ist niemand.", "zu": ""}]},
	"frei": {"t": "So wird es gemacht. (Er stempelt dreimal. Es klingt wie Applaus.) Richten Sie den Leuten aus, sie sollen sich die Füße abtreten. Und Strom beantragen. Bei Herrn … Stulle.", "do": ["set:haeuser_frei", "quest:haeuser:9", "xp:120", "geld:40"], "a": [{"t": "Danke, Herr Quast.", "zu": ""}]},
	"danach": {"t": "Heute Morgen kam jemand und hat sich über laute Nachbarn beschwert. Eine Beschwerde! Ich habe sie gerahmt.", "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_quast"], "zu": "suppe"}, {"t": "Glückwunsch zum Dienst, Herr Quast.", "zu": ""}]}},

"nour": {
	"erst": {"t": "Moment. … Und das, Kinder, ist die Strippe. Ja, vom Himmel gefallen. Nein, nicht anfassen. Pause! … Nour Haddad. Neun Schüler, eine Tafel und seit drei Tagen nur noch ein Thema. Der dritte Stock war letztes Jahr noch Strand.", "do": ["set:nour_getroffen"], "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_nour"], "zu": "suppe"},
		{"t": "Worüber redet ihr gerade?", "zu": "frage"},
		{"t": "Ich will nicht stören.", "zu": ""}]},
	"wieder": {"t": "Setz dich, wo du willst, außer auf die Weltkarte. Die trocknet noch.", "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_nour"], "zu": "suppe"},
		{"t": "Ich habe die Antwort. Wird es hell, kommt das Wasser wieder. Zwei Finger im Jahr.", "wenn": ["quest:pegel:2"], "zu": "antwort"},
		{"t": "Worüber redet ihr gerade?", "wenn": ["quest:pegel:0"], "zu": "frage"},
		{"t": "Kann ich etwas lernen?", "wenn": ["!nour_lehre"], "zu": "lehre"},
		{"t": "Bis dann.", "zu": ""}]},
	"suppe": {"t": "Ist es schon Mittag? Ist es noch Mittag? … Kalle ist ein Engel mit Fettflecken. Setz dich, ich esse schnell, dann erkläre ich den Kindern, wie Suppe entsteht.", "do": ["nimm:suppe:1", "set:suppe_nour", "xp:25"], "a": [{"t": "Langsam. Heiß.", "zu": "wieder"}]},
	"frage": {"t": "Ob das Meer zurückkommt. Sechs sagen ja, zwei sagen nein, einer sagt, er wird sowieso Taucher. Ich habe gesagt, ich finde es heraus. Das sagt man so. Im Nebenzimmer steht der Rechner des Hauses, der hat den Pegel all die Jahre mitgeschrieben. Er will ein Passwort, und auf dem Schirm klebt ein Zettel: siehe Weltuhr.", "do": ["quest:pegel:1"], "a": [{"t": "Ich finde es heraus. Wirklich.", "zu": ""}]},
	"antwort": {"t": "Also kostet uns das Licht die Straße vor der Tür. … Zwei Finger. Das ist langsam. Das ist so langsam, dass man dabei groß werden kann. Was sage ich ihnen?", "a": [
		{"t": "Die Wahrheit. Sie zählen ohnehin schon mit.", "zu": "wahr", "do": ["set:pegel_wahr"]},
		{"t": "Frag sie, was sie bauen würden.", "probe": ["kopf", 6], "zu": "bauen", "nein": "wahr"},
		{"t": "Sag ihnen, es bleibt trocken.", "zu": "luege", "do": ["set:pegel_luege"]}]},
	"wahr": {"t": "Die Wahrheit. Ich hatte gehofft, dass du das sagst, und gehofft, dass nicht. Danke. Hier, das haben sie für dich gesammelt. Es ist sehr viel Kleingeld.", "do": ["quest:pegel:9", "xp:90", "geld:26"], "a": [{"t": "Sag ihnen danke.", "zu": ""}]},
	"bauen": {"t": "Was sie … (Sie dreht sich zur Tafel um und schreibt: WAS WÜRDET IHR BAUEN? Sofort sind neun Arme oben.) Treppen, die schwimmen. Ein Aufzug für Kühe. Was ist eine Kuh? … Du hast mir gerade ein ganzes Schuljahr geschenkt.", "do": ["set:pegel_bauen", "quest:pegel:9", "xp:140", "geld:26"], "a": [{"t": "Ich will den Aufzug sehen.", "zu": ""}]},
	"luege": {"t": "Gut. … Gut. Dann lüge ich eben. Ich habe nur nie gelernt, wie man danach die Tafel wischt.", "do": ["quest:pegel:9", "xp:60"], "a": [{"t": "Manchmal ist das so.", "zu": ""}]},
	"lehre": {"t": "Jeder kann etwas lernen. Aufgabe eins: Lies, was da steht, und nicht, was du erwartest. Das gilt für Bücher, Schlösser und Leute.", "do": ["set:nour_lehre", "fert:hacken:8", "xp:20"], "a": [{"t": "Danke, Frau Haddad.", "zu": ""}]},
	"danach": {"t": "Sie zeichnen seit gestern nur noch. Einer hat eine Stadt gemalt, in der jedes Haus ein Boot auf dem Dach hat. Er hat gesagt, das sei keine Angst, das sei Planung.", "a": [
		{"t": "Kalle schickt Suppe.", "wenn": ["quest:suppen:1", "hat:suppe:1", "!suppe_nour"], "zu": "suppe"}, {"t": "Kluges Kind.", "zu": ""}]}},

"lumen": {
	"erst": {"t": "Tritt ein, hier ist es hell genug für alle. Ich bin Bruder Lumen. Du hast die Zahl auch im Auge, ich sehe sie rückwärts in deinem. Weißt du, was bei null geschieht?", "do": ["set:lumen_getroffen"], "a": [
		{"t": "Nein. Du?", "zu": "null_"},
		{"t": "Der Himmel geht auf.", "wenn": ["wissen_himmel"], "zu": "null_"},
		{"t": "Hübsche Lampen.", "zu": "lampen"},
		{"t": "Ich muss weiter.", "zu": ""}]},
	"lampen": {"t": "Zwölf. Eine für jeden Monat, in dem es einmal Sommer gab. Man hat mir gesagt, das stimme nicht ganz. Man hat mir auch gesagt, es werde nie wieder hell.", "a": [{"t": "Und was passiert bei null?", "zu": "null_"}, {"t": "Auf Wiedersehen.", "zu": ""}]},
	"null_": {"t": "Der Deckel geht auf. Und wir werden draußen stehen, alle sechzig, mit weit offenen Augen, und endlich etwas sehen.", "do": ["quest:licht:1"], "a": [
		{"t": "Ihr werdet blind.", "zu": "blind"}, {"t": "Und wenn ein Sturm kommt?", "zu": "sturm"}, {"t": "Viel Erfolg.", "zu": ""}]},
	"blind": {"t": "Das haben sie über jede schöne Sache gesagt. Hast du einen Beweis, oder nur Angst?", "a": [
		{"t": "Dr. Voss sagt: ein klarer Mittag, und die Hälfte der Leute sieht nie wieder etwas.", "wenn": ["licht"], "zu": "einsicht"},
		{"t": "Ich komme mit einem Beweis zurück.", "zu": ""}]},
	"sturm": {"t": "Dann hält uns das Licht. (Er sagt es sehr sicher. Seine Hände wissen nichts davon.)", "a": [{"t": "Licht hält niemanden fest.", "zu": "blind"}, {"t": "Na dann.", "zu": ""}]},
	"wieder": {"t": "Du kommst wieder. Das Licht hat Geduld, ich übe noch.", "a": [
		{"t": "Was passiert bei null?", "wenn": ["quest:licht:0"], "zu": "null_"},
		{"t": "Dr. Voss sagt: ein klarer Mittag, und die Hälfte der Leute sieht nie wieder etwas.", "wenn": ["licht"], "zu": "einsicht"},
		{"t": "In deinem Altar steckt ein Theaterscheinwerfer.", "wenn": ["altar_gesehen"], "zu": "ertappt"},
		{"t": "Sechzig Leute vertrauen dir. Willst du ihnen dabei zusehen?", "wenn": ["quest:licht:1"], "probe": ["reden", 55], "zu": "einsicht", "nein": "stur"},
		{"t": "Nichts. Leuchte weiter.", "zu": ""}]},
	"stur": {"t": "Sie vertrauen nicht mir. Sie vertrauen dem Licht. Geh in Frieden, aber geh.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
	"einsicht": {"t": "… Meine Mutter war blind. Sie hat gesagt, sie erinnere sich an Gelb. Ich wollte, dass sie recht hat. (Er schaltet eine der zwölf Lampen aus.) Sag mir, was ich tun soll.", "a": [
		{"t": "Geht in die Kugel, mit allen, bevor es null ist. Und verbindet euch die Augen.", "zu": "klug"}]},
	"ertappt": {"t": "… Zweitausend Watt, aus der Volksbühne. Ich weiß. Ich habe ihn selbst hergetragen. Es war so dunkel hier drin, und die Leute sind immer wieder gegangen. Wem hast du es gesagt?", "a": [
		{"t": "Niemandem. Bring deine Leute in die Kugel, dann bleibt es dabei.", "zu": "klug"},
		{"t": "Sag es ihnen selbst. Sie kommen trotzdem wieder.", "probe": ["stimme", 5], "zu": "beichte", "nein": "klug"},
		{"t": "Sechzig Watt, und ich habe nichts gesehen.", "zu": "erpresst"}]},
	"klug": {"t": "Dann warten wir drinnen, mit verbundenen Augen, und machen sie eine nach der anderen auf. Das ist auch eine Art zu beten. Sag der Wartin, wir sind sechzig, und einer schnarcht.", "do": ["set:lumen_klug", "quest:licht:9", "xp:120"], "a": [{"t": "Das ist mutiger als alles andere.", "zu": ""}]},
	"beichte": {"t": "(Er steigt auf eine Bank.) »Brüder und Schwestern. Das da vorn ist eine Lampe.« … Stille. Dann eine alte Frau: »Wissen wir doch. Deswegen kommen wir ja. Zu Hause haben wir keine.« Er setzt sich hin. Er bleibt eine Weile sitzen.", "do": ["set:lumen_ehrlich"], "a": [{"t": "Und bei null?", "zu": "klug"}]},
	"erpresst": {"t": "Sechzig. Einen für jeden. … Nimm sie. Ich hätte dir etwas anderes gewünscht.", "do": ["geld:60", "set:lumen_bezahlt"], "a": [{"t": "Geschäft ist Geschäft.", "zu": ""}]},
	"bitter": {"t": "Der Opferstock ist leer. Du weißt, warum.", "a": [
		{"t": "Hier sind deine sechzig zurück. Und jetzt hör mir zu.", "wenn": ["geld:60"], "do": ["geld:-60"], "zu": "einsicht"}, {"t": "(Gehen.)", "zu": ""}]},
	"danach": {"t": "Wir üben. Jeden Abend eine Minute mit verbundenen Augen. Einer hat gesagt, er habe Gelb gesehen. Ich habe ihn umarmt.", "a": [{"t": "Bis bald, Lumen.", "zu": ""}]}},

"jupp": {
	"erst": {"t": "Meine Damen, meine Herren, meine Unentschlossenen! Du da. Du hast Arme. Das reicht hier als Bewerbung. Jupp Kanter. Ich sage an, du fällst um, alle haben einen schönen Abend.", "do": ["set:jupp_getroffen"], "a": [
		{"t": "Wer kämpft hier?", "zu": "wer"}, {"t": "Ich trete an.", "zu": "wieder"}, {"t": "Ich schaue nur zu.", "zu": ""}]},
	"wer": {"t": "Drei. Kabel-Kurt, der kämpft für die Miete. Die Klinge vom Wedding, sieben Kämpfe, sieben Siege, null Freunde. Und Blech-Berta. Berta war mal eine Wachdrohne, dann hat ihr jemand Lippenstift gemalt. Regeln? Du hörst auf, wenn du liegst. Hier stirbt keiner, das gibt Papierkram.", "do": ["quest:ring:1"], "a": [{"t": "Dann los.", "zu": "wieder"}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"wieder": {"t": "Da ist sie, die Strippe! Der Saal tobt! Der Saal ist zu viert, aber er tobt! Gegen wen?", "do": ["quest:ring:1"], "a": [
		{"t": "Kabel-Kurt. (gibt 30 Watt)", "wenn": ["quest:ring:1"], "zu": "", "do": ["kampf:ring1"]},
		{"t": "Die Klinge vom Wedding. (gibt 60 Watt)", "wenn": ["ring1_lohn", "quest:ring:2"], "zu": "", "do": ["kampf:ring2"]},
		{"t": "Blech-Berta. (gibt 120 Watt und den Gürtel)", "wenn": ["ring2_lohn", "quest:ring:3"], "zu": "", "do": ["kampf:ring3"]},
		{"t": "Heute nicht.", "zu": ""}]},
	"sieg1": {"t": "Und er liegt! Er winkt! Er ist froh, dass es vorbei ist! Dreißig Watt für die Strippe. Kurt sagt, du hast Hände wie seine Mutter.", "do": ["geld:30", "set:ring1_lohn", "xp:30"], "a": [{"t": "Wer kommt als Nächstes?", "zu": "wieder"}, {"t": "Das reicht für heute.", "zu": ""}]},
	"sieg2": {"t": "Sieben zu eins! Zum ersten Mal in ihrem Leben sieht die Klinge die Decke dieses Saals! Sie sagt, sie sei schön. Sechzig Watt!", "do": ["geld:60", "set:ring2_lohn", "xp:50"], "a": [{"t": "Jetzt Berta.", "zu": "wieder"}, {"t": "Das reicht für heute.", "zu": ""}]},
	"sieg3": {"t": "… (Er lässt das Mikrofon sinken.) Berta ist noch nie umgefallen. Nicht einmal, als das Dach kam. … Meine Damen, meine Herren: Der Gürtel geht an jemanden, der neulich noch am Fernsehturm hing. Hundertzwanzig Watt. Und das hier hat dem letzten Meister gehört. Er braucht es nicht, er hat jetzt eine Bäckerei.", "do": ["geld:120", "gib:kette:1", "set:ring_sieg", "quest:ring:9", "xp:120"], "a": [{"t": "Sag Berta, sie war gut.", "zu": ""}]},
	"verloren": {"t": "Und der Boden gewinnt! Der Boden ist ungeschlagen seit Eröffnung! … Alles noch dran? Linh hat gesagt, ich soll dir das hier geben, wenn du wieder geradeaus guckst. Nochmal?", "do": ["los:ring_verloren", "gib:tang:1"], "a": [{"t": "Nochmal.", "zu": "wieder"}, {"t": "Gleich. Alles dreht sich.", "zu": ""}]},
	"danach": {"t": "Champion! Ich habe deinen Namen auf die Bande geschrieben. Falsch, aber groß.", "a": [{"t": "Ich nehme es, wie es kommt.", "zu": ""}]}},

"wanda": {
	"erst": {"t": "Vorsicht, heiß! Nicht ich, der Ofen. Wanda. Ich backe mit dem, was da ist: Algenmehl, Salz, gute Laune. Heute fehlt das Mehl. Und wenn das Mehl fehlt, fehlt auch die Laune.", "do": ["set:wanda_getroffen"], "a": [
		{"t": "Wo ist es denn?", "zu": "mehl"}, {"t": "Dann komme ich morgen wieder.", "zu": ""}]},
	"mehl": {"t": "Im Hinterhof, einmal die Straße hoch, gegenüber der Kirche. Vierzig Säcke, trocken, wunderbar. Und drei Krabben, die das auch wunderbar finden. Ich habe es mit dem Nudelholz versucht. Es war ein gutes Nudelholz.", "do": ["quest:mehl:1"], "a": [
		{"t": "Krabben mögen Fisch lieber als Mehl. Hier, zwei Stück, leg sie an die Kanalkante.", "wenn": ["hat:fisch:2"], "zu": "fisch"},
		{"t": "Ich kümmere mich darum.", "zu": ""}]},
	"wieder": {"t": "Und? Was machen die Untermieter?", "a": [
		{"t": "Wo ist das Mehl noch mal?", "wenn": ["quest:mehl:0"], "zu": "mehl"},
		{"t": "Krabben mögen Fisch lieber als Mehl. Hier, zwei Stück, leg sie an die Kanalkante.", "wenn": ["quest:mehl:1", "hat:fisch:2"], "zu": "fisch"},
		{"t": "Ich bin dran.", "zu": ""}]},
	"fisch": {"t": "Umsiedeln statt draufhauen! Warum denkt man an so was erst, wenn das Nudelholz kaputt ist? … (Zehn Minuten später klappert es die Straße hinunter, in Reih und Glied.) Schau dir das an. Eine Prozession.", "do": ["nimm:fisch:2", "set:hofkrabben_weg", "set:mehl_sanft", "weg:hof1", "weg:hof2", "weg:hof3", "quest:mehl:2", "xp:50"], "a": [{"t": "Guten Appetit, die Damen.", "zu": "fertig"}]},
	"fertig": {"t": "Der Hof ist frei! In zwei Stunden riecht der ganze Alex danach. Hier, die ersten drei. Die erste Rinde gehört dem, der den Hof gefegt hat, das ist ein altes Gesetz. Von heute.", "do": ["gib:brot:3", "set:mehl_da", "quest:mehl:9", "xp:70"], "a": [{"t": "Danke, Wanda.", "zu": ""}]},
	"danach": {"t": "Brot, Brötchen, Schrippen! Alles dasselbe, aber die Leute wollen eine Auswahl.", "a": [{"t": "Zeig mal.", "zu": "", "do": ["laden:wanda"]}, {"t": "Bis morgen.", "zu": ""}]}},

"puppe_chef": {
	"erst": {"t": "Herzlich willkommen im Kaufhaus am Alexanderplatz! Sie sind heute unser … erster Kunde. Seit siebzehntausendfünfhundert Tagen. Wie dürfen wir Sie glücklich machen?", "do": ["quest:puppen:1"], "a": [
		{"t": "Ich möchte etwas kaufen. (25 Watt)", "wenn": ["geld:25"], "zu": "kauf"},
		{"t": "Ich sehe mich nur um.", "zu": "umsehen"},
		{"t": "Revision. Zeigen Sie mir bitte die Steuerung.", "probe": ["hacken", 45], "zu": "revision", "nein": "alarm"},
		{"t": "Es ist zwanzig Uhr. Feierabend.", "probe": ["reden", 52], "zu": "feierabend", "nein": "umsehen"},
		{"t": "(Angreifen.)", "zu": "", "do": ["kampf:puppen"]}]},
	"umsehen": {"t": "Umsehen ist seit dem Einschlag leider kostenpflichtig. Bitte kaufen Sie etwas. Oder bitte werden Sie etwas. Wir suchen noch jemanden für das Schaufenster.", "a": [
		{"t": "Dann kaufe ich lieber. (25 Watt)", "wenn": ["geld:25"], "zu": "kauf"},
		{"t": "Ich bin gleich wieder da.", "zu": ""}]},
	"kauf": {"t": "Eine ausgezeichnete Wahl! Ein Regenschirm. Er geht nicht auf. Vielen Dank für Ihren Einkauf. (Vier weiße Köpfe verneigen sich gleichzeitig.) Die Fundstelle finden Sie hinten links. Bitte beehren Sie uns bald wieder. Bitte.", "do": ["geld:-25", "gib:schirm:1", "set:puppen_ruhe", "quest:puppen:9", "xp:90"], "a": [{"t": "Sehr gern.", "zu": ""}]},
	"revision": {"t": "Revision! Bitte entschuldigen Sie die Unordnung, wir hatten … Wasser. Hier ist der Schrank. Der rote Schalter ist AUS, der grüne ist auch AUS, das ist ein Fehler, den wir seit 2047 … (Klick.)", "do": ["set:puppen_aus", "quest:puppen:9", "xp:130", "geld:30"], "a": [{"t": "Ohne Beanstandung.", "zu": ""}]},
	"alarm": {"t": "Ihr Ausweis ist … eine Büroklammer. Kolleginnen! Ladendiebstahl in der Herrenabteilung!", "a": [{"t": "Moment …", "zu": "", "do": ["kampf:puppen"]}]},
	"feierabend": {"t": "Feier … abend. Dieses Wort ist in meinem Wörterbuch. Es ist noch nie benutzt worden. (Sie dreht den Kopf einmal ganz herum.) Kolleginnen? Sie dürfen sich setzen. … Wie macht man das?", "do": ["set:puppen_aus", "quest:puppen:9", "xp:160"], "a": [{"t": "Einfach loslassen.", "zu": ""}]},
	"danach": {"t": "Unser Stammkunde! Heute im Angebot: noch ein Regenschirm.", "a": [{"t": "Einer reicht. Danke.", "zu": ""}]}},

"spaeher1": {
	"erst": {"t": "Zimmer sind aus. Alle. Auch die ohne Dach.", "do": ["set:spaeher_getroffen", "quest:spaeher:1"], "a": [
		{"t": "Du trägst eine Flosse auf der Schulter. Ihr seid Vesnas Leute.", "zu": "vesna"}, {"t": "Dann eben nicht.", "zu": ""}]},
	"wieder": {"t": "Immer noch kein Zimmer frei.", "a": [{"t": "Ihr seid Vesnas Leute.", "zu": "vesna"}, {"t": "Schönen Abend.", "zu": ""}]},
	"vesna": {"t": "Und du bist die Strippe. Reg dich ab. Wir zählen nur. Container, Kabel, Köpfe. Vesna plant nicht gern blind.", "a": [
		{"t": "Vesna und ich haben ein Abkommen.", "wenn": ["vesna_freund"], "zu": "freund"},
		{"t": "Zählt lieber die Stunden. Bei null kommt ein Sturm, und eure Brücke steht mitten im Wind.", "wenn": ["wissen_himmel"], "zu": "sturm"},
		{"t": "Dann zählt mich mit. Und jetzt raus.", "probe": ["kraft", 7], "zu": "raus", "nein": "lacht"},
		{"t": "Dreißig Watt, und ihr meldet: nichts zu holen.", "wenn": ["geld:30"], "zu": "geld"},
		{"t": "(Angreifen.)", "zu": "", "do": ["kampf:spaeher"]},
		{"t": "Ich habe nichts gesehen.", "zu": ""}]},
	"freund": {"t": "Du bist das mit dem Bündnis? Warum sagt uns das keiner? Wir liegen seit sechs Tagen in einem Hotel ohne Frühstück! … Los, einpacken.", "do": ["set:spaeher_weg", "weg:hotel1", "weg:hotel2", "weg:hotel3", "quest:spaeher:2", "xp:80"], "a": [{"t": "Gute Heimfahrt.", "zu": ""}]},
	"sturm": {"t": "Wie, ein Sturm? … Die Kleine da oben hat das auch gesagt, die mit dem Knopf im Ohr. Wir dachten, sie will uns ärgern. Einpacken. Sofort. Und Strippe? Danke. Sag das keinem.", "do": ["set:spaeher_weg", "set:spaeher_gewarnt", "weg:hotel1", "weg:hotel2", "weg:hotel3", "quest:spaeher:2", "xp:90"], "a": [{"t": "Kein Wort.", "zu": ""}]},
	"raus": {"t": "(Er sieht dir auf die Hände. Dann auf seine Leute. Dann auf die Tür.) … Das Frühstück war sowieso schlecht.", "do": ["set:spaeher_weg", "weg:hotel1", "weg:hotel2", "weg:hotel3", "quest:spaeher:2", "xp:90"], "a": [{"t": "Kluge Entscheidung.", "zu": ""}]},
	"lacht": {"t": "Süß. Sag das noch mal, wenn du dabei nicht nach hinten rutschst.", "a": [{"t": "(Gehen.)", "zu": ""}, {"t": "(Angreifen.)", "zu": "", "do": ["kampf:spaeher"]}]},
	"geld": {"t": "»Nichts zu holen.« Das ist ja nicht einmal gelogen. Abgemacht.", "do": ["geld:-30", "set:spaeher_weg", "weg:hotel1", "weg:hotel2", "weg:hotel3", "quest:spaeher:2", "xp:50"], "a": [{"t": "Und die Schlüssel bleiben hier.", "zu": ""}]}},

"a_kapsel": {
	"erst": {"t": "Deine Kapsel. Drei Meter hoch, halb im Schlamm, und schon hat jemand mit Kreide darangeschrieben: Vorsicht, frisch gefallen. Die rote Lampe blinkt noch. Drinnen läuft der Bordrechner auf dem letzten Rest Strom.", "a": [
		{"t": "Das Logbuch abhören.", "zu": "log"}, {"t": "Die Nachrichten von zu Hause abspielen.", "zu": "ada"},
		{"t": "Im Staufach nachsehen.", "wenn": ["!kapsel_fach"], "zu": "fach"}, {"t": "Dich in den Sitz legen und die Luke zuziehen. (Schlafen, 10 Stunden)", "wenn": ["quest:nacht:1"], "zu": "", "do": ["ruhe"]}, {"t": "Später.", "zu": ""}]},
	"wieder": {"t": "Deine Kapsel. Die Kreideschrift ist verlaufen, die Lampe blinkt noch. Auf dem Sitz liegt ein Blatt. Du brauchst einen Moment, bis dir einfällt, dass so etwas von Bäumen kommt.", "a": [
		{"t": "Das Logbuch abhören.", "zu": "log"}, {"t": "Die Nachrichten von zu Hause abspielen.", "zu": "ada"},
		{"t": "Im Staufach nachsehen.", "wenn": ["!kapsel_fach"], "zu": "fach"}, {"t": "Den Erdkasten prüfen.", "zu": "kasten"}, {"t": "Dich in den Sitz legen und die Luke zuziehen. (Schlafen, 10 Stunden)", "zu": "", "do": ["ruhe"]}, {"t": "Gehen.", "zu": ""}]},
	"log": {"wer": "sanne", "t": "»Kranich an alle, Höhe sechzig Kilometer. Da sind Lichter. Ganze Reihen. Anselm sagt, das ist Eis. Eis steht nicht in Reihen. … Es bewegt sich. Es macht uns Platz. Nein. Es macht uns keinen …«", "do": ["set:log_gelesen"], "a": [{"t": "Weiterhören.", "zu": "log2"}]},
	"log2": {"t": "Danach kommen nur noch Kennungen. Elf Kapseln, elf Töne. Einer bleibt über Berlin stehen, das bist du. Die zehn anderen werden leiser, jeder in eine andere Richtung. Abgebrochen ist keiner.", "do": ["quest:crew:1", "einmal:log2:xp:40"], "a": [{"t": "Dann leben sie.", "zu": "kasten"}]},
	"kasten": {"t": "Der Erdkasten an deinem Gürtel, versiegelt, mit einem kleinen Fenster aus Glas. Dahinter ist Platz für eine Handvoll Erde. Du siehst hinunter auf den Schlamm. Er glitzert silbern und riecht nach Salz. Der ist es nicht.", "do": ["quest:erde:1"], "a": [{"t": "Die Nachrichten von zu Hause abspielen.", "zu": "ada"}, {"t": "Gehen.", "zu": ""}]},
	"ada": {"wer": "ada", "t": "»Läuft das? … Gut. Wenn du das hörst, stehst du am Alex, ich habe gesagt, fang am Alex an. Im Sommer sitzen sie da am Brunnen, halten die Füße ins Wasser und essen Eis, das schneller schmilzt, als man lecken kann. Es ist laut, und keiner ist nett zu dir, und du wirst es lieben. Zieh einmal die Schuhe aus. Für mich.«", "do": ["set:ada_gehoert", "einmal:ada1:xp:30"], "a": [{"t": "(Zum Brunnen hinübersehen.)", "zu": "ada2"}, {"t": "Die nächste Nachricht.", "zu": "tove"}]},
	"ada2": {"t": "Am Brunnen sitzt niemand. Es regnet Asche ins Becken, und wer Schuhe hat, zieht sie nicht aus. Du ziehst sie trotzdem aus, eine halbe Minute lang. Es ist kalt, es ist widerlich, und es ist der erste Boden deines Lebens, der nachgibt.", "do": ["einmal:ada_schuhe:xp:40"], "a": [{"t": "Die nächste Nachricht.", "zu": "tove"}, {"t": "Stiefel wieder an.", "zu": ""}]},
	"tove": {"wer": "tove", "t": "»Hier ist Tove. Mama sagt, ich soll mich kurz fassen, wegen Strom. Ist Regen laut? Und wie riecht Erde? Ada sagt, nach Erde, aber das ist keine Antwort. Bring mir welche mit. Eine Handvoll. Eine kleine reicht.«", "do": ["quest:erde:1"], "a": [{"t": "(Noch einmal von vorn.)", "zu": "ada"}, {"t": "Eine kleine. Versprochen.", "zu": ""}]},
	"fach": {"t": "Zwei Flaschen Filterwasser, zwei Verbände und ein Zettel in der Handschrift deiner Schwester: »Iss was. Mira.« Zu essen liegt nichts dabei. Sie hat es wohl vorausgesehen.", "do": ["set:kapsel_fach", "gib:wasser:2", "gib:tang:2"], "a": [{"t": "Einpacken.", "zu": "@"}]}},

"a_uhr": {
	"erst": {"t": "Die Weltuhr. Zehn Städte stehen noch lesbar darauf, New York, Kairo, Tokio, und in allen ist es zehn nach drei. Der Einschlag war um zehn nach drei.", "a": [
		{"t": "Den Zettel an der Unterseite lesen.", "zu": "zettel"},
		{"t": "Das Räderwerk ausräumen: Muscheln, Tang, eine Gabel.", "probe": ["mechanik", 38], "zu": "laeuft", "nein": "klemmt"},
		{"t": "Weitergehen.", "zu": ""}]},
	"zettel": {"t": "Klebeband, Filzstift, eine müde Handschrift: »Für alle, die es wieder vergessen: ZEIT IST ORT. Gruß, die Haustechnik im Haus des Lehrers.«", "do": ["set:uhr_gelesen", "einmal:uhr_zettel:xp:20"], "a": [{"t": "Zeit ist Ort.", "zu": "erst"}]},
	"klemmt": {"t": "Irgendwo tief drin knackt es. Die Zeiger zucken kurz, als hätten sie schlecht geträumt.", "a": [{"t": "Später noch mal.", "zu": ""}]},
	"laeuft": {"t": "Ein Zahn greift in den nächsten. Zehn Ringe drehen sich, rasten ein. In Rio ist es Mittag. In Tokio ist es schon morgen. Hinter dir bleiben Leute stehen und sagen eine Weile gar nichts.", "do": ["set:uhr_laeuft", "xp:110"], "a": [{"t": "Guten Morgen, Tokio.", "zu": ""}]},
	"danach": {"t": "Sie geht. Zwei Minuten vor, aber sie geht. Jemand hat unter Berlin mit Kreide geschrieben: hier.", "a": [{"t": "Den Zettel an der Unterseite lesen.", "wenn": ["!uhr_gelesen"], "zu": "zettel"}, {"t": "Hier.", "zu": ""}]}},
"a_server": {
	"erst": {"t": "Ein Schrank voller Lüfter, warm wie ein Tier. Auf dem Schirm blinkt: PASSWORT? Daneben klebt ein Zettel: siehe Weltuhr.", "a": [
		{"t": "ZEIT IST ORT eingeben.", "wenn": ["uhr_gelesen"], "zu": "offen"},
		{"t": "Am Passwort vorbei.", "probe": ["hacken", 44], "zu": "offen", "nein": "falsch"},
		{"t": "MORGENROT eingeben.", "wenn": ["losung"], "zu": "schoen"},
		{"t": "Lassen.", "zu": ""}]},
	"falsch": {"t": "FALSCH. NOCH BELIEBIG VIELE VERSUCHE. ICH HABE ZEIT.", "a": [{"t": "Ich auch. Nur jetzt nicht.", "zu": ""}]},
	"schoen": {"t": "FALSCH. ABER SCHÖN.", "a": [{"t": "Danke.", "zu": "erst"}]},
	"offen": {"t": "Achtundvierzig Jahre Pegel, eine einzige Kurve. Drei Tage steigt sie steil. Zwölf Jahre bleibt sie oben. Seit der Himmel zum zweiten Mal zuging, fällt sie, weil am Pol alles wieder festfriert. Darunter zwei gestrichelte Linien. DUNKEL: Berlin in vierzig Jahren trocken. HELL: Das Wasser kehrt zurück. Zwei Finger im Jahr.", "do": ["set:wissen_pegel", "set:wissen_ebbe", "quest:pegel:1", "quest:pegel:2", "gib:pegelkurve:1", "xp:90"], "a": [{"t": "Die Kurve ausdrucken.", "zu": ""}]},
	"danach": {"t": "Der Rechner schreibt weiter. Pegel heute: minus null Komma null eins. Er wirkt zufrieden.", "a": [{"t": "Weitermachen.", "zu": ""}]}},
"a_neptun": {
	"erst": {"t": "Neptun hat noch drei Zacken und ein Handtuch von irgendwem. Im Becken steht klares, leuchtendes Wasser, am Grund liegt Kleingeld aus zwei Jahrhunderten.", "a": [
		{"t": "Ein Watt hineinwerfen.", "wenn": ["geld:1", "!neptun_wunsch"], "zu": "wunsch"},
		{"t": "Hineingreifen.", "wenn": ["!neptun_dieb"], "zu": "dieb"},
		{"t": "Weitergehen.", "zu": ""}]},
	"wunsch": {"t": "Die Zelle sinkt, blinkt zweimal und geht aus. Du wünschst dir etwas. Es ist erstaunlich klein.", "do": ["geld:-1", "set:neptun_wunsch", "xp:20"], "a": [{"t": "Mal sehen.", "zu": ""}]},
	"dieb": {"t": "Elf Watt, zwei Knöpfe, eine Krabbe. Eine alte Frau mit einem sehr großen Rucksack sieht dir zu und schüttelt den Kopf.", "do": ["geld:11", "set:neptun_dieb"], "a": [{"t": "Die braucht doch keiner mehr.", "zu": ""}]}},
"a_anzeige": {
	"erst": {"t": "Die Anzeigetafel im Bahnhof. S 7 nach Potsdam: ca. 25 Minuten später. Seit achtundvierzig Jahren. Hinter der Klappe steckt eine Tastatur.", "a": [
		{"t": "Eine neue Zeile hineinschreiben.", "probe": ["hacken", 30], "zu": "schreib", "nein": "nichts"}, {"t": "Auf die S 7 warten.", "zu": "warten"}, {"t": "Weitergehen.", "zu": ""}]},
	"warten": {"t": "Du wartest. Neben dir wartet ein Mann mit einer Aktentasche. Nach einer Weile nickt er dir zu und geht, wie jeden Abend.", "do": ["einmal:s7:xp:15"], "a": [{"t": "Bis morgen.", "zu": ""}]},
	"nichts": {"t": "BITTE NICHT DAGEGEN LEHNEN, sagt die Tafel. Sie meint dich.", "a": [{"t": "Verzeihung.", "zu": ""}]},
	"schreib": {"t": "Ein leeres Feld blinkt. Ganz Alexanderplatz wird es lesen.", "a": [
		{"t": "ALLES WIRD GUT.", "zu": "da", "do": ["set:anzeige_alles"]}, {"t": "HEUTE: ZWEI NUDELN ZUM PREIS VON EINER.", "zu": "da", "do": ["set:anzeige_nudeln"]}, {"t": "ACHTUNG: HIMMEL.", "zu": "da", "do": ["set:anzeige_himmel"]}]},
	"da": {"t": "Die Blättchen rattern. Drei Leute bleiben stehen, dann zehn. Einer liest es laut vor, für die hinten.", "do": ["set:anzeige_da", "xp:60"], "a": [{"t": "(Weitergehen, als wäre nichts.)", "zu": ""}]},
	"danach": {"t": "Deine Zeile steht noch da. Darunter: S 7 nach Potsdam, ca. 25 Minuten später.", "a": [{"t": "Typisch.", "zu": ""}]}},
"a_archiv": {
	"erst": {"t": "Regale bis zur Decke. Hundesteuer, Falschparker, Hochzeiten. Die unteren drei Reihen sind Pappmaché, die oberen riechen noch nach Behörde.", "a": [
		{"t": "Formular 27b suchen, zwischen Hundesteuer und Weltuntergang.", "wenn": ["quest:haeuser:1", "!hat:formular:1"], "probe": ["kopf", 5], "zu": "formular", "nein": "staub"},
		{"t": "Etwas zum Lesen einstecken.", "wenn": ["!fundbuch_da"], "zu": "fund"},
		{"t": "Leise wieder gehen.", "zu": ""}]},
	"staub": {"t": "Du findest einen Antrag auf Verlängerung des Sommers 2048. Abgelehnt. 27b findest du nicht.", "a": [{"t": "Dann eben das Grundbuch.", "zu": ""}]},
	"formular": {"t": "Da. 27b, dritte Ausfertigung, rosa. Jemand hat ein Butterbrotpapier als Lesezeichen hineingelegt. Sommer 2049.", "do": ["gib:formular:1", "xp:50"], "a": [{"t": "Einstecken.", "zu": ""}]},
	"fund": {"t": "»Liste der Fundsachen, 2048 bis 2049.« Handgeschrieben, mit kleinen Zeichnungen. Genau das Richtige für jemanden, der schon alles gelesen hat.", "do": ["gib:fundbuch:1", "set:fundbuch_da", "xp:20"], "a": [{"t": "Mitnehmen.", "zu": ""}]}},
"a_altar": {
	"erst": {"t": "Der Altar strahlt so hell, dass man die Augen zukneift. Es ist warm davor. Eigentlich sehr warm. Irgendwo surrt ein Lüfter.", "a": [
		{"t": "Hinter das Tuch sehen.", "probe": ["auge", 5], "zu": "scheinwerfer", "nein": "geblendet"}, {"t": "Kurz die Hände wärmen.", "zu": "waerme"}, {"t": "Weitergehen.", "zu": ""}]},
	"geblendet": {"t": "Du siehst eine Weile nur grüne Flecken. Sie sind auch ganz schön.", "a": [{"t": "(Blinzeln.)", "zu": ""}]},
	"waerme": {"t": "Neben dir hält jemand die Hände ebenso hin. Ihr nickt euch zu.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"scheinwerfer": {"t": "Ein Theaterscheinwerfer, zweitausend Watt, mit einem Aufkleber: Eigentum der Volksbühne. Das Kabel führt unter den Bänken hindurch direkt zu Stulles Generator.", "do": ["set:altar_gesehen", "xp:40"], "a": [{"t": "Darüber sollte man reden.", "zu": ""}]},
	"danach": {"t": "Zweitausend Watt Erleuchtung. Der Lüfter surrt.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"a_plakat": {
	"erst": {"t": "An der Säule kleben Zettel über Zetteln:\n»Musik gesucht. Rosa, Berolinahaus.« — »Gegner gesucht. Kongresshalle, über den Kanal, nach Jupp fragen.« — »Mehl gesucht. Wanda, Rosenthaler Straße.« — »Wer im Kaufhaus war: bitte melden.«", "a": [
		{"t": "Weiterlesen.", "zu": "zwei"}, {"t": "Danke, das reicht.", "zu": ""}]},
	"zwei": {"t": "»Amt für Wiederauftauchen, Rotes Rathaus. Sprechzeit: immer.« — »Kommt zum Licht. Marienkirche, täglich.« — »Brennt im Hotel bei euch auch nachts Licht? Hinweise an Bolle.« — Und ganz unten, in Kinderschrift: »Wer hat den Zähler angemacht. Bitte ausmachen.«", "do": ["einmal:plakat_gelesen:xp:15"], "a": [{"t": "Ich versuche es.", "zu": ""}]}},
}

## Neue Antworten fuer die alten Berliner. "an" = vor der letzten Antwort des Knotens, "neu" = zusaetzliche Knoten
const FRAGEN := {
	"bolle": {"an": {
		"wieder": [{"t": "Im Hotel brennt nachts Licht.", "wenn": ["quest:spaeher:0"], "zu": "hotel"}, {"t": "Im Hotel saßen Vesnas Späher. Sie sind weg.", "wenn": ["quest:spaeher:2"], "zu": "hotel2"}]},
		"neu": {
			"hotel": {"t": "Haste dit ooch jesehn? Seit sechs Nächten. Da wohnt keener, da is ja nich ma 'n Klo. Ick kann hier nich weg, ick bin die Wache. Kiekste mal rin?", "do": ["quest:spaeher:1"], "a": [{"t": "Mache ich.", "zu": ""}]},
			"hotel2": {"t": "Vesnas Leute, sechshundert Meter von meene Oma! Ick werd nich mehr. Hier, vierzig Watt aus der Wachkasse. Und die Oma strickt dir wat.", "do": ["geld:40", "quest:spaeher:9", "xp:60"], "a": [{"t": "Grüß die Oma.", "zu": ""}]}}},
	"hatice": {"an": {
		"wieder": [{"t": "Wenn es hell wird, kommt das Wasser zurück. Zwei Finger im Jahr.", "wenn": ["wissen_pegel", "!hatice_pegel"], "zu": "pegel"}, {"t": "Quast gibt die trockenen Häuser frei.", "wenn": ["haeuser_frei", "!hatice_haus"], "zu": "haus"}],
		"himmel": [{"t": "Bruder Lumen bringt seine ganze Gemeinde freiwillig in die Kugel.", "wenn": ["lumen_klug"], "zu": "ueberzeugt"}]},
		"neu": {
			"pegel": {"t": "Zwei Finger. Im Jahr. … Weißt du, wie schnell es damals kam? Ein Stockwerk am Tag. Zwei Finger, das ist kein Untergang, das ist eine Hausaufgabe. Das können wir. Treppen bauen können wir. Aber danke, dass du es sagst. Die meisten hätten es weggelassen.", "do": ["set:hatice_pegel", "xp:50"], "a": [{"t": "Ich sage es auch dem, der den Hebel hat.", "zu": ""}]},
			"haus": {"t": "Quast? Unser Quast? Der hat mir mal ein Formular gegeben, weil ich ihn gegrüßt habe. … Ich habe heute Nacht zum ersten Mal die Tür der Kugel zugemacht, und es war noch Platz zum Umdrehen. Hier. Von allen.", "do": ["set:hatice_haus", "geld:50", "gib:tran:1", "xp:40"], "a": [{"t": "Schlaft gut.", "zu": ""}]}}},
	"zange": {"an": {
		"wieder": [{"t": "Wie komme ich durch das Störfeld am Teufelsberg?", "wenn": ["weiss_teufelsberg", "!war_teufelsberg", "!zange_guertel"], "zu": "guertel"}]},
		"neu": {"guertel": {"t": "Gar nicht. Das kocht dir den Anzug weich, und dich gleich mit. Es sei denn, du schirmst ihn ab. Kupferdraht, Schaltkreise und ein Spiegelkern. Das Letzte ist das Problem. So was steckt in Dingern, die mal im All waren. Am Brandenburger Tor ist einer runtergekommen, hab ich gehört. Die Krabben haben ihn auch gehört.", "do": ["set:zange_guertel", "quest:guertel:1", "set:weiss_quadriga", "gib:draht:3", "gib:schaltung:1"], "a": [{"t": "Dann hole ich ihn mir.", "zu": ""}]}}},
	"horcher": {"an": {
		"wahl": [{"t": "Wird es hell, steigt das Meer wieder. Hast du das gewusst?", "wenn": ["wissen_pegel", "!horcher_pegel"], "zu": "pegel"}]},
		"neu": {"pegel": {"t": "Zwei Finger im Jahr, ja. Es steht auf Seite viertausend, ganz unten. Ich habe es hingeschrieben und dann den Kaffee daraufgestellt. Ihr bekommt entweder die Straße oder den Himmel. Beides zusammen gibt es nur für eine Weile. Aber eine Weile, Strippe, ist ziemlich viel.", "do": ["set:horcher_pegel", "xp:40"], "a": [{"t": "Dann reden wir weiter.", "zu": "wahl"}]}}},
	"krause": {"an": {
		"wieder": [{"t": "Ihr Bus steht noch unten, mit Licht. In der Tür hing das hier.", "wenn": ["krause_foto", "!foto_da"], "zu": "foto"}, {"t": "Die Musiktruhe spielt wieder.", "wenn": ["musik_an", "!krause_lied"], "zu": "lied"}]},
		"neu": {"foto": {"t": "Dit is Lore. … Endstation Zoo, da hab ick jewartet, zwee Umläufe lang, bis se einsteigt. Und die Hunderter hat noch Licht? Natürlich hat se Licht. Ick hab ja nie abjeschlossen. Hier, nimm meene Nadel. Fünfundzwanzig Jahre unfallfrei. Pass uff, dass et so bleibt.", "do": ["set:foto_da", "fert:schleichen:4", "fert:reden:4", "xp:120"], "a": [{"t": "Versprochen.", "zu": ""}]}, "lied": {"t": "Ick weeß. Ick war da. … Lore hat immer jesacht: Heinz, wenn der Hunderter wirklich ma ans Meer fährt, sitz ick vorne. Und denn kam dit Meer zu uns. Se hätt jelacht, die Olle. Hier, dit is meene Mütze-Kasse. Nimm wat. Keene Widerrede.", "do": ["set:krause_lied", "geld:20", "xp:40"], "a": [{"t": "Danke, Herr Krause.", "zu": ""}]}}},
	"milo": {"an": {
		"danach": [{"t": "In den trockenen Häusern ist jetzt Platz.", "wenn": ["haus_kinder", "!milo_haus"], "zu": "haus"}]},
		"neu": {"haus": {"t": "Ich weiß! Wir haben ein Fenster gekriegt! Ein richtiges, zum Aufmachen! Frieda steht drin und guckt raus und alle, die vorbeigehen, sagen: Schau mal, eine Blume.", "do": ["set:milo_haus", "xp:30"], "a": [{"t": "Schau mal, eine Blume.", "zu": ""}]}}},
}

## Zusaetze zu den Schlussbildern von Berlin: [Bedingung, Text bei hellem Himmel, Text bei dunklem]
const NACHKLANG := [
	[["haeuser_frei"], "In der Rathauspassage zieht jemand die Vorhänge auf. Dann merkt er, dass er keine hat, und dass das zum ersten Mal ein Problem ist.", "In den drei Häusern am Alex brennt jede Nacht Licht. Herr Quast hat dafür eine Akte angelegt. Sie heißt: bewohnt."],
	[["pegel_bauen"], "Auf dem Dach vom Haus des Lehrers bauen neun Kinder eine Treppe, die schwimmen kann. Sie haben ausgerechnet, dass sie vierzig Jahre Zeit haben. Sie wollen in drei Wochen fertig sein.", "Das Wasser fällt weiter, zwei Finger im Jahr. Die Treppe, die schwimmen kann, bauen die Kinder trotzdem. Man weiß ja nie."],
	[["lumen_klug"], "Sechzig Leute nehmen die Augenbinden ab, einer nach dem anderen. »Gelb«, sagt Bruder Lumen. Mehr sagt er an diesem Tag nicht.", "In der Marienkirche brennen zwölf Lampen. Niemand wartet mehr auf null. Sie kommen trotzdem, jeden Abend."],
	[["lumen_getroffen", "!lumen_klug"], "Die Gemeinde zum Licht hat draußen gewartet, mit offenen Augen. Danach lernen die Kinder am Alex, wie man jemanden über die Straße führt.", ""],
	[["musik_an"], "Aus der Bar im Berolinahaus kommt Musik. Mit einem Kratzer, immer an derselben Stelle, und alle singen ihn mit.", "Aus der Bar im Berolinahaus kommt Musik. Mit einem Kratzer, immer an derselben Stelle, und alle singen ihn mit."]]
