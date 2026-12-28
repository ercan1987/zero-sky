extends Node
## Alle Spielwerte: Attribute, Fertigkeiten, Gegenstaende, Figuren, Orte.

const ATTRIBUTE := {
	"kraft": ["Kraft", "Lebenspunkte und Schaden im Nahkampf"],
	"flink": ["Reflexe", "Aktionspunkte, Reihenfolge, Ausweichen, Schleichen"],
	"auge": ["Optik", "Trefferchance und kritische Treffer"],
	"kopf": ["Cortex", "Hacken, Technik, Heilen und mehr Punkte pro Stufe"],
	"stimme": ["Schnauze", "Reden, Handeln und besondere Antworten"],
}

const FERTIGKEITEN := {
	"schiessen": ["Schießen", "Nadler, Railharpune, Thermopistole"],
	"nahkampf": ["Nahkampf", "Klinge, Schockstange, Trennaxt und Fäuste"],
	"hacken": ["Hacken", "Drohnen, Schlösser und Implantate, auch im Kampf"],
	"reden": ["Reden", "Überzeugen, lügen, beruhigen"],
	"mechanik": ["Technik", "Schlösser, Pulte, Maschinen"],
	"heilen": ["Heilen", "Nanogel wirkt stärker"],
	"schleichen": ["Schleichen", "Gegner bemerken dich später"],
	"handeln": ["Handeln", "Bessere Preise"],
}

## Eigenheiten sind eingebaute Implantate
const TALENTE := {
	"windleser": ["Ballistikauge", "Gegenwind schadet deinen Schüssen nicht, Rückenwind zählt doppelt."],
	"salzhaut": ["Subdermalpanzer", "Du nimmst aus jedem Treffer 2 Schaden weniger."],
	"seebeine": ["Magnetsohlen", "Nasser Boden kostet dich keine zusätzlichen Aktionspunkte."],
	"taktgefuehl": ["Stimmmodulator", "+15 auf Reden und Handeln."],
	"zaeh": ["Zweitherz", "+14 Lebenspunkte."],
	"wache": ["Reflexbooster", "Du handelst im Kampf immer zuerst und hast +1 Aktionspunkt."],
	"kielholer": ["Schockknöchel", "Nahkampftreffer rauben dem Gegner 1 Aktionspunkt."],
	"feinmech": ["Cortexbuchse", "+15 auf Hacken und Technik."],
}

## Spaetere Implantate: staerker, aber jedes will etwas dafuer. [Name, Vorteil, Nebenwirkung]
const IMPLANTATE := {
	"schattenhaut": ["Schattenhaut", "+25 auf Schleichen.", "Dünn wie Papier: −8 Lebenspunkte."],
	"adrenalin": ["Adrenalinpumpe", "Unter halbem Leben hast du +2 Aktionspunkte.", "Heilmittel wirken ein Viertel schwächer."],
	"eisenlunge": ["Eisenlunge", "Feuer und Strom schaden dir nur halb.", "Man hört dich atmen: −12 auf Schleichen."],
	"kaltauge": ["Kaltes Auge", "+15 % kritische Treffer.", "Du blinzelst nie: −10 auf Reden."],
	"traumauge": ["Traumauge", "+20 auf Hacken.", "Manchmal siehst du Leute, die nicht da sind."],
	"marktader": ["Marktader", "Alles kostet dich ein Sechstel weniger.", "Man merkt es: Dein Ruf steigt langsamer."],
	"hydraulik": ["Hydraulikgriff", "+4 Schaden im Nahkampf, und du zählst als 2 Punkte kräftiger.", "Zu grob für Feines: −12 auf Technik."],
	"spiegelhaut": ["Spiegelhaut", "Jeder fünfte Schuss prallt von dir ab.", "Du glänzt: −25 auf Schleichen."],
	"nanoblut": ["Nanoblut", "Im Kampf heilst du 3 Punkte pro Runde.", "Es braucht Platz: −10 Lebenspunkte."],
	"klettfinger": ["Klettfinger", "Schlösser sind für dich 15 Punkte leichter, und beim Stehlen sieht keiner hin.", "Alles bleibt kleben: −8 % Treffer mit Schusswaffen."],
	"ballast": ["Ballastknochen", "+3 Schutz.", "Schwer: −1 Aktionspunkt."],
	"totmann": ["Totmannschalter", "Einmal pro Kampf überlebst du den letzten Treffer mit 1 Punkt.", "Der Schalter zuckt: −6 % Treffer."],
	"zweitstimme": ["Zweite Stimme", "Einmal pro Gespräch darfst du eine misslungene Probe wiederholen, mit +12.", "Sie mischt sich ein: −12 auf Handeln."],
}
static func implantat(t: String) -> String:
	return "%s: %s" % TALENTE[t] if TALENTE.has(t) else ("%s: %s Nebenwirkung: behoben, in Suzhou." % IMPLANTATE[t].slice(0, 2) if Spiel.f("mild_" + t) else "%s: %s Nebenwirkung: %s" % IMPLANTATE[t])

var GEGENSTAENDE := {
	"watt": {"n": "Watt", "art": "geld", "wert": 1, "txt": "Geladene Zellen. Das Geld der Stadt."},
	"faust": {"n": "Fäuste", "art": "waffe", "s": [2, 5], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 0, "wert": 0, "ton": "treffer"},
	"messer": {"n": "Vibroklinge", "art": "waffe", "s": [4, 8], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 1, "wert": 20, "ton": "treffer", "txt": "Schneidet Kabel, Tau und Argumente. Summt leise dabei."},
	"haken": {"n": "Schockstange", "art": "waffe", "s": [6, 12], "ap": 3, "rw": 2, "f": "nahkampf", "spr": 2, "wert": 45, "ton": "blitz", "txt": "Zwei Meter Rohr, vorn 9000 Volt. Trifft auch über ein Feld hinweg."},
	"axt": {"n": "Trennaxt", "art": "waffe", "s": [10, 19], "ap": 4, "rw": 1, "f": "nahkampf", "spr": 5, "wert": 110, "ton": "blech", "txt": "Die Klinge glüht. Gebaut, um Schiffsrümpfe zu zerlegen."},
	"nagler": {"n": "Nadler", "art": "waffe", "s": [4, 8], "ap": 3, "rw": 9, "f": "schiessen", "spr": 7, "mun": "naegel", "wert": 95, "ton": "nagler", "txt": "Verschießt Stahlnadeln mit Druckluft. Baustellenwerkzeug mit Karriere."},
	"harpune": {"n": "Railharpune", "art": "waffe", "s": [18, 29], "ap": 5, "rw": 13, "f": "schiessen", "spr": 3, "mun": "bolzen", "wert": 190, "ton": "harpune", "txt": "Magnetspulen, ein Bolzen, keine zweite Meinung."},
	"pistole": {"n": "Thermopistole", "art": "waffe", "s": [12, 19], "ap": 4, "rw": 8, "f": "schiessen", "spr": 4, "mun": "leucht", "brand": 3, "wert": 130, "ton": "leucht", "txt": "Setzt Ziele drei Runden lang in Brand. Auch im Regen."},
	"klinge2": {"n": "Monoklinge", "art": "waffe", "s": [9, 15], "ap": 2, "rw": 1, "f": "nahkampf", "spr": 1, "wert": 190, "ton": "treffer", "txt": "Ein Molekül breit. Die Scheide ist das Teure daran."},
	"haken2": {"n": "Blitzlanze", "art": "waffe", "s": [12, 20], "ap": 3, "rw": 2, "f": "nahkampf", "spr": 2, "wert": 230, "ton": "blitz", "txt": "Was in London vom Blitzableiter übrig blieb. Zwei Meter Argument."},
	"beil2": {"n": "Plasmabeil", "art": "waffe", "typ": "hitze", "s": [25, 38], "ap": 4, "rw": 1, "f": "nahkampf", "spr": 5, "wert": 320, "ton": "blech", "txt": "Schneidet Stahl wie Brot. Brot schneidet es zu schnell."},
	"nagler2": {"n": "Doppelnadler", "art": "waffe", "s": [9, 16], "ap": 3, "rw": 10, "f": "schiessen", "spr": 7, "mun": "naegel", "wert": 260, "ton": "nagler", "txt": "Zwei Läufe, ein Abzug. Taucher setzen damit Pfeiler."},
	"harpune2": {"n": "Gaußharpune", "art": "waffe", "s": [26, 40], "ap": 5, "rw": 15, "f": "schiessen", "spr": 3, "mun": "bolzen", "wert": 420, "ton": "harpune", "txt": "Man hört sie erst, wenn sie schon da war."},
	"pistole2": {"n": "Magmapistole", "art": "waffe", "s": [20, 31], "ap": 4, "rw": 9, "f": "schiessen", "spr": 4, "mun": "leucht", "brand": 4, "wert": 300, "ton": "leucht", "txt": "Setzt Ziele vier Runden lang in Brand. Nicht in die Tasche stecken, solange sie leuchtet."},
	"naegel": {"n": "Stahlnadeln", "art": "munition", "wert": 1, "txt": "Munition für den Nadler."},
	"bolzen": {"n": "Railbolzen", "art": "munition", "wert": 5, "txt": "Munition für die Railharpune."},
	"leucht": {"n": "Thermopatronen", "art": "munition", "wert": 7, "txt": "Munition für die Thermopistole."},
	"tang": {"n": "Nanoverband", "art": "heilung", "heil": 16, "wert": 14, "txt": "Heilt 16 Punkte und mehr, je besser du heilen kannst."},
	"tran": {"n": "Klarsaft", "art": "heilung", "heil": 34, "wert": 32, "txt": "Heilt 34 Punkte. Leuchtet im Dunkeln, du danach auch ein bisschen."},
	"fisch": {"n": "Spreefisch am Draht", "art": "heilung", "heil": 8, "wert": 6, "txt": "Heilt 8 Punkte. Nicht nach den Augen fragen."},
	"wasser": {"n": "Filterwasser", "art": "heilung", "heil": 12, "wert": 18, "txt": "Heilt 12 Punkte. Überall Wasser, und das hier kann man trinken."},
	"erde": {"n": "Eine Handvoll Erde", "art": "quest", "wert": 0, "ico": "schrott", "txt": "Schwarz, krümelig, riecht nach Regen. Zwei Würmer, einer heißt Norbert. Für Tiefhall."},
	"vogelbuch": {"n": "Vogelbuch", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "»Heimische Vögel«, 1987. Auf Seite 40 der Kranich, auf 112 die Schwalbe, auf 118 der Storch. Vorn steht: Gehört Ada Lindow. Bitte zurückgeben."},
	"tee": {"n": "Heißer Tee", "art": "heilung", "heil": 20, "wert": 14, "ico": "wasser", "txt": "Heilt 20 Punkte. Heiß, süß und aus einem echten Glas."},
	"brot": {"n": "Warmes Brot", "art": "heilung", "heil": 28, "wert": 20, "ico": "fisch", "txt": "Heilt 28 Punkte. Oder jemandes Laune."},
	"kassenbuch": {"n": "Kassenbuch der Obergeschoss AG", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Jedes Stockwerk steht dreimal darin, mit drei verschiedenen Namen."},
	"dichtung": {"n": "Pumpendichtung", "art": "quest", "wert": 0, "ico": "spule", "txt": "Ein Gummiring, so groß wie ein Steuerrad. Passt nur an eine Pumpe der Welt."},
	"brief": {"n": "Alter Brief", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Nie abgeschickt. Die Ts stehen schräg."},
	"schl_rot": {"n": "Schlüssel mit rotem Band", "art": "quest", "wert": 0, "ico": "schluessel", "txt": "Die eine Hälfte von Station 4."},
	"schl_blau": {"n": "Schlüssel mit blauem Band", "art": "quest", "wert": 0, "ico": "schluessel", "txt": "Die andere Hälfte von Station 4."},
	"stele": {"n": "Steintafel", "art": "quest", "wert": 0, "ico": "chip", "txt": "Sieht viertausend Jahre alt aus. Unten steht: 2047."},
	"sprengsatz": {"n": "Sprengsatz", "art": "quest", "wert": 0, "ico": "leucht", "txt": "Von Yunus. Handgemacht, mit Schleife."},
	"rechnung": {"n": "Hotelrechnung", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Achtundvierzig Jahre, vierzig Zimmer, Frühstück nicht eingenommen."},
	"dose_a": {"n": "Leichte Blechdose", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Riecht nach Limette und Fisch."},
	"dose_b": {"n": "Schwere Blechdose", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Es klappert darin. Maschinenöl und Kardamom."},
	"dose_c": {"n": "Warme Blechdose", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Viel Butter. KEINE ZWIEBELN!!!"},
	"vertrag": {"n": "Urvertrag", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Neun Paragrafen. Der letzte ist handschriftlich."},
	"robo_akku": {"n": "Warme Akkus", "art": "quest", "wert": 0, "ico": "spule", "txt": "Acht Stück. Auf jedem steht mit Filzstift eine Zahl. Sie sind wärmer, als sie sein müssten."},
	"notzelle": {"n": "Notstromzelle", "art": "quest", "wert": 0, "ico": "spule", "txt": "Fabrikneu, mit Staub. Herr Okabe hat sie für schlechte Zeiten zurückgelegt. Für seine."},
	"quittung": {"n": "Okabes Kassenbuch", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Vierzehn Zahlungen an »R. T., Sicherheit«, jede in der Nacht vor einem Auszug."},
	"schild10": {"n": "Namensschild", "art": "quest", "wert": 0, "ico": "chip", "txt": "Dr. A. Shirane, Station 10. Jemand hat es sehr oft poliert."},
	"kern7": {"n": "Kern von Sieben", "art": "quest", "wert": 0, "ico": "chip", "txt": "Eine Kugel, die leise zählt. Sie ist bei 4212."},
	"fett": {"n": "Dose Schweinefett", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Von Goro. Schmiert Nudeln, Gelenke und Weichen."},
	"tonband": {"n": "Tonband", "art": "quest", "wert": 0, "ico": "folie", "txt": "Auf dem Etikett: Ansagen, A. Shirane. Letzte Aufnahme."},
	"muenze": {"n": "Alte Münze", "art": "kram", "wert": 15, "ico": "watt", "txt": "Hundert von irgendetwas. Automaten lieben sie."},
	"riemen": {"n": "Antriebsriemen", "art": "quest", "wert": 0, "ico": "spule", "txt": "Gefettet und ohne Riss. Vibriert noch ein bisschen im Takt."},
	"folie": {"n": "Rolle Spiegelfolie", "art": "quest", "wert": 25, "txt": "Wirft Licht zurück. Zange braucht drei davon."},
	"spule": {"n": "Startspule", "art": "quest", "wert": 90, "txt": "Kupfer, sauber gewickelt. Das Herz einer Startrampe für Schwarmdrohnen."},
	"protokoll": {"n": "Protokoll von Station 9", "art": "quest", "wert": 0, "txt": "Achtundvierzig Jahre Messwerte. Seit zwölf Jahren steht dort: Ozon normal."},
	"chip": {"n": "Zugangschip Teufelsberg", "art": "quest", "wert": 0, "txt": "Trägt die Kennung der Station. Drohnen halten dich damit für Personal."},
	"walze": {"n": "Stiftwalze", "art": "quest", "wert": 0, "ico": "spule", "txt": "Messing, unterarmlang, viele kleine Stifte. Eingraviert: Eigentum Coney Island, Rückgabe Montag."},
	"samen": {"n": "Tütchen aus Versailles", "art": "quest", "wert": 0, "ico": "folie", "txt": "Weizen, Linse und eins, auf dem steht: Unbekannt, bitte abwarten. Nicht reinniesen."},
	"ausweis": {"n": "Dienstausweis", "art": "quest", "wert": 0, "ico": "chip", "txt": "Petit, Aurèle. Aufsicht, Saal neun. Das Foto schaut sehr streng und sehr freundlich."},
	"kupfer": {"n": "Kupferspule", "art": "quest", "wert": 0, "ico": "spule", "txt": "Schwer, blank und auf dem Weg in einen Leuchtturm."},
	"eiskern": {"n": "Stück Eiskern", "art": "quest", "wert": 0, "ico": "chip", "txt": "Achtundvierzig Jahre Luft in einem Zylinder. Nicht streicheln."},
	"totenliste": {"n": "Liste der Toten", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Zweiundfünfzig Namen mit neuer Anschrift. Keiner von ihnen wird sich beschweren."},
	"bildrolle": {"n": "Taos Bild", "art": "quest", "wert": 0, "ico": "folie", "txt": "Ein Mann von hinten. Wo die Arme wären, ist Licht."},
	"buch_ny": {"n": "Handbuch für Achterbahnen", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Kapitel eins: Alle wollen schreien. Geben Sie ihnen einen Grund und einen Bügel."},
	"buch_ld": {"n": "Gezeitentafel 2049", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Ab September mit Bleistift weitergerechnet, bis heute."},
	"buch_ps": {"n": "Tanzschritte für Ungelenke", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Mit Fußabdrücken zum Ausschneiden. Zwei linke fehlen."},
	"buch_is": {"n": "Zweihundert Katzennamen", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Efendi, Şeker, Minister. Und 197 weitere."},
	"buch_du": {"n": "Grönland für Einsteiger", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Seite eins: Bringen Sie eine Jacke mit. Seite zwei: Eine wärmere."},
	"buch_mu": {"n": "Kochen ohne Zwiebeln", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Hundertelf Rezepte von V. Rao. Unter jedem steht: KEINE ZWIEBELN!!!"},
	"buch_sh": {"n": "Wörterbuch der Gesten", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Für Leute, die ihre Hände neu lernen. »Danke« ist eine sehr kleine Bewegung."},
	"buch_ri": {"n": "Die Bäume der Tijuca", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Mit gepressten Blättern. Bei elf Bäumen steht: zuletzt gesehen heute."},
	"schrott": {"n": "Brauchbare Platine", "art": "kram", "wert": 12, "txt": "Zange nimmt so etwas immer."},
}

## "grp" haelt zusammen, "mut" 0..100 entscheidet mit der Staerke ueber Kampf oder Flucht (999 = flieht nie), "bildk" ist das bewaffnete Bild
var FIGUREN := {
	"hatice": {"n": "Hatice Brandt", "u": "Kugelwartin am Alex", "bild": "hatice_0", "bildk": "hatice_4", "por": "hatice", "grp": "alex", "mut": 75, "hp": 44, "ap": 8, "waffe": "pistole", "s": [7, 12], "wap": 4, "rw": 8, "fert": 58, "aus": 8, "rs": 1, "flink": 5, "xp": 40, "ton": "leucht", "beute": [["pistole", 1, 1], ["leucht", 5, 1], ["tran", 1, 1]]},
	"zange": {"n": "Zange", "u": "Schrauber und Händler", "bild": "zange_0", "por": "zange", "grp": "alex", "mut": 65, "hp": 52, "ap": 7, "waffe": "axt", "s": [9, 16], "wap": 4, "rw": 1, "fert": 58, "aus": 4, "rs": 2, "flink": 3, "xp": 40, "ton": "blech", "beute": [["axt", 1, 1], ["naegel", 30, 1], ["bolzen", 6, 1], ["schrott", 3, 1]]},
	"linh": {"n": "Dr. Linh Voss", "u": "Implantatärztin", "bild": "linh_0", "por": "linh", "grp": "alex", "mut": 15, "hp": 30, "ap": 7, "s": [3, 6], "wap": 3, "rw": 1, "fert": 46, "aus": 8, "rs": 0, "flink": 5, "xp": 15, "beute": [["tang", 4, 1], ["tran", 2, 1]]},
	"kira": {"n": "Kira Nowak", "u": "Harpunierin", "bild": "kira_3", "bildk": "kira_7", "por": "kira", "grp": "alex", "mut": 95, "xp": 60, "ton": "harpune", "beute": [["harpune", 1, 1], ["bolzen", 8, 1]], "hp": 46, "ap": 8, "waffe": "harpune", "fert": 66, "aus": 6, "rs": 2, "flink": 6},
	"milo": {"n": "Milo", "u": "Junge aus den Containern", "bild": "milo_0", "por": "milo", "grp": "alex", "kind": true, "mut": 0, "hp": 18, "ap": 9, "flink": 8},
	"bolle": {"n": "Bolle", "u": "Hafenwache", "bild": "bolle_2", "por": "bolle", "grp": "alex", "mut": 85, "hp": 48, "ap": 7, "waffe": "haken", "s": [6, 12], "wap": 3, "rw": 2, "fert": 62, "aus": 6, "rs": 2, "flink": 4, "xp": 40, "ton": "blitz", "beute": [["haken", 1, 1], ["oelzeug", 1, 1], ["fisch", 1, 1]]},
	"stulle": {"n": "Stulle", "u": "Herr über den Generator", "bild": "stulle_0", "bildk": "stulle_2", "por": "stulle", "grp": "alex", "mut": 45, "hp": 46, "ap": 7, "waffe": "haken", "s": [6, 11], "wap": 3, "rw": 2, "fert": 54, "aus": 2, "rs": 1, "flink": 3, "xp": 30, "ton": "blitz", "beute": [["haken", 1, 1], ["wasser", 2, 1], ["schrott", 2, 1]]},
	"krause": {"n": "Opa Krause", "u": "Letzter Busfahrer Berlins", "bild": "krause_6", "por": "krause", "grp": "alex", "mut": 55, "hp": 24, "ap": 5, "s": [4, 8], "wap": 3, "rw": 1, "fert": 45, "aus": 0, "rs": 0, "flink": 1, "xp": 10, "beute": [["fisch", 1, 1]]},
	"frau": {"n": "Netzläuferin", "u": "Alex", "bild": "frau_0", "por": "frau", "grp": "alex", "mut": 22, "hp": 28, "ap": 8, "s": [2, 6], "wap": 3, "rw": 1, "fert": 48, "aus": 10, "rs": 0, "flink": 6, "xp": 10, "beute": [["schrott", 1, 0.6], ["fisch", 1, 0.5]]},
	"mann": {"n": "Kabelträger", "u": "Alex", "bild": "mann_0", "por": "mann", "grp": "alex", "mut": 45, "hp": 36, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 52, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["wasser", 1, 0.6], ["naegel", 5, 0.5]]},
	"juno": {"n": "Juno Nowak", "u": "Codeleserin, 23", "bild": "juno_0", "por": "juno", "grp": "alex", "mut": 30, "hp": 28, "ap": 8, "s": [2, 5], "wap": 3, "rw": 1, "fert": 44, "aus": 10, "rs": 0, "flink": 6, "xp": 10, "beute": [["schrott", 1, 1]]},
	"edda": {"n": "Edda Falk", "u": "Kuppelgärtnerin", "bild": "edda_0", "bildk": "edda_2", "por": "edda", "grp": "kuppel", "mut": 60, "hp": 40, "ap": 7, "waffe": "haken", "s": [6, 11], "wap": 3, "rw": 2, "fert": 55, "aus": 4, "rs": 0, "flink": 4, "xp": 30, "ton": "treffer", "beute": [["wasser", 3, 1], ["tran", 1, 1], ["folie", 1, 1]]},
	"gaertner": {"n": "Kuppelgärtner", "u": "Reichstagskuppel", "bild": "gaertner_0", "bildk": "gaertner_1", "por": "gaertner", "grp": "kuppel", "mut": 38, "hp": 32, "ap": 7, "waffe": "messer", "s": [4, 8], "wap": 2, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["wasser", 1, 1], ["messer", 1, 0.6]]},
	"krabbe": {"n": "Schrottkrabbe", "u": "Trägt Elektronik als Panzer", "bild": "krabbe_0", "grp": "krabbe", "mut": 999, "hp": 27, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 58, "aus": 8, "rs": 1, "flink": 5, "xp": 45, "ton": "krabbe", "hack": 1, "beute": [["fisch", 1, .4], ["schrott", 1, .5]]},
	"hai": {"n": "Spreehai", "u": "Vesnas Bande", "bild": "hai_5", "por": "hai", "grp": "haie", "mut": 72, "hp": 36, "ap": 7, "waffe": "axt", "s": [7, 13], "wap": 4, "rw": 1, "fert": 60, "aus": 6, "rs": 2, "flink": 4, "xp": 60, "ton": "blech", "beute": [["tang", 1, .5], ["fisch", 1, .5], ["schrott", 1, .4]]},
	"haiklinge": {"n": "Spreehai", "u": "Vesnas Bande", "bild": "hai_1", "por": "klinge", "grp": "haie", "mut": 58, "hp": 30, "ap": 8, "waffe": "messer", "s": [5, 9], "wap": 3, "rw": 1, "fert": 64, "aus": 10, "rs": 1, "flink": 6, "xp": 50, "ton": "treffer", "beute": [["messer", 1, .4], ["naegel", 8, .5]]},
	"schuetze": {"n": "Brückenschützin", "u": "Vesnas Bande", "bild": "schuetze_7", "por": "schuetze", "grp": "haie", "mut": 55, "hp": 27, "ap": 7, "waffe": "nagler", "s": [5, 9], "wap": 3, "rw": 9, "fert": 62, "aus": 8, "rs": 0, "flink": 5, "xp": 60, "ton": "nagler", "beute": [["naegel", 14, 1], ["nagler", 1, .5]]},
	"vesna": {"n": "Vesna Stahl", "u": "Chefin der Spreehaie", "bild": "vesna_5", "por": "vesna", "grp": "haie", "mut": 999, "hp": 74, "ap": 9, "waffe": "axt", "s": [9, 17], "wap": 4, "rw": 1, "fert": 76, "aus": 12, "rs": 3, "flink": 7, "xp": 180, "ton": "blech", "beute": [["axt", 1, 1], ["kette", 1, 1], ["tran", 1, 1]]},
	"drohne": {"n": "Wachdrohne", "u": "Station Teufelsberg", "bild": "drohne_0", "grp": "drohne", "mut": 999, "hp": 48, "ap": 7, "s": [6, 11], "wap": 3, "rw": 9, "fert": 60, "aus": 0, "rs": 4, "flink": 3, "xp": 90, "ton": "boje", "blech": true, "hack": 2, "beute": [["schrott", 2, 1], ["leucht", 4, .5]]},
	"horcher": {"n": "Der Horcher", "u": "Letzter Techniker von Station 9", "bild": "horcher_2", "por": "horcher", "grp": "horcher", "mut": 999, "hp": 95, "ap": 8, "waffe": "haken", "s": [9, 16], "wap": 4, "rw": 2, "fert": 72, "aus": 4, "rs": 5, "flink": 4, "xp": 220, "ton": "blitz", "beute": [["taucher", 1, 1], ["protokoll", 1, 1], ["chip", 1, 1]]},
}

var ORTE := {
	"alex": {"n": "Alexanderplatz", "u": "Aufgetaucht, trockengepumpt, bewohnt", "pos": Vector2(985, 385), "musik": "stadt",
		"sonne": Color(1.0, 1.0, 1.02), "schatten": Color(.74, .80, .88)},
	"quadriga": {"n": "Brandenburger Tor", "u": "Nur die Quadriga ragt noch heraus", "pos": Vector2(655, 465), "musik": "wildnis",
		"sonne": Color(.96, 1.0, 1.04), "schatten": Color(.72, .80, .88)},
	"kuppel": {"n": "Reichstagskuppel", "u": "Letzter Garten der Stadt", "pos": Vector2(610, 325), "musik": "stadt",
		"sonne": Color(.98, 1.0, 1.02), "schatten": Color(.74, .78, .90)},
	"oberbaum": {"n": "Oberbaumbrücke", "u": "Revier der Spreehaie", "pos": Vector2(1255, 610), "musik": "wildnis",
		"sonne": Color(1.0, .96, 1.02), "schatten": Color(.76, .74, .88)},
	"teufelsberg": {"n": "Teufelsberg", "u": "Alte Abhörstation, neun Kuppeln, ein Signal", "pos": Vector2(230, 545), "musik": "wildnis",
		"sonne": Color(.97, 1.0, 1.02), "schatten": Color(.72, .79, .86)},
}
## Fahrtzeit in Stunden
const WEGE := {"alex-quadriga": 8, "alex-kuppel": 8, "alex-oberbaum": 10, "alex-teufelsberg": 22, "quadriga-kuppel": 3, "quadriga-oberbaum": 12, "quadriga-teufelsberg": 16, "kuppel-oberbaum": 14, "kuppel-teufelsberg": 16, "oberbaum-teufelsberg": 26}

var LADEN := {
	"zange": [["haken", 1], ["nagler", 1], ["harpune", 1], ["naegel", 60], ["bolzen", 16], ["leucht", 10], ["pistole", 1], ["oelzeug", 1], ["kette", 1], ["spule", 1]],
	"linh": [["tang", 8], ["tran", 4], ["wasser", 4], ["fisch", 5]],
	"edda": [["fisch", 4], ["wasser", 8], ["tang", 4], ["tran", 2]],
}

var KISTEN := {
	"alex/kiste_a": {"n": "Werkzeugkoffer", "drin": [["naegel", 12], ["schrott", 1], ["wickel", 1], ["rauchdose", 2]]},
	"alex/kiste_b": {"n": "Koffer mit Schloss", "schloss": 35, "drin": [["leucht", 4], ["zuender", 1], ["tang", 2], ["helm", 1]], "geld": 25},
	"alex/kiste_c": {"n": "Koffer hinter der Schule", "drin": [["fisch", 2], ["schrott", 1], ["gummistiefel", 1], ["schlagring", 1]]},
	"quadriga/folie": {"n": "Rollen vom Fährwrack", "drin": [["folie", 2]]},
	"quadriga/kiste_a": {"n": "Frachtkoffer der Linie", "drin": [["bolzen", 6], ["gummiharpune", 1], ["tran", 1]], "geld": 20},
	"quadriga/kiste_b": {"n": "Koffer mit Codeschloss", "schloss": 45, "drin": [["pistole", 1], ["leucht", 6], ["schockkugel", 2]], "geld": 30},
	"kuppel/kiste_a": {"n": "Koffer am Landeplatz", "drin": [["wasser", 2], ["naegel", 10]]},
	"kuppel/kiste_b": {"n": "Saatkoffer", "schloss": 40, "drin": [["tran", 1], ["tang", 2]], "geld": 20},
	"oberbaum/kiste_a": {"n": "Beutekoffer", "drin": [["naegel", 20], ["nagelbombe", 2], ["wasser", 2]], "geld": 45, "diebstahl": true},
	"oberbaum/kiste_b": {"n": "Vorratskoffer", "drin": [["tang", 3], ["fangnetz", 2], ["fisch", 2]], "diebstahl": true},
	"oberbaum/kiste_c": {"n": "Koffer am Waggon", "schloss": 50, "drin": [["spule", 1], ["bolzen", 6]], "diebstahl": true},
	"oberbaum/folie": {"n": "Zeltplane aus Spiegelfolie", "drin": [["folie", 1]], "diebstahl": true},
	"teufelsberg/kiste_a": {"n": "Wartungskoffer", "drin": [["tran", 2], ["bolzen", 5], ["naegel", 15]]},
	"teufelsberg/kiste_b": {"n": "Spind am Container", "schloss": 40, "drin": [["taucher", 1], ["wasser", 2]]},
	"teufelsberg/kiste_c": {"n": "Serverschrank", "schloss": 45, "drin": [["schrott", 3]], "geld": 40},
}

## Wer fuer einen Auftrag gebraucht wird. Stirbt die Person, ist er gescheitert.
var QUEST_PERSON := {"juno": "juno", "dach": "zange", "stromdieb": "stulle", "spaeher": "bolle", "kuppel": "edda", "warnung": "hatice"}
var GRUPPEN := {"alex": "Der Alex", "kuppel": "Die Kuppel", "haie": "Vesnas Bande", "drohne": "Die Station", "horcher": "Der Horcher", "krabbe": "Der Schwarm"}
const RUFE_KAMPF := {"alex": ["Finger weg von uns!", "Alle zusammen!", "Das bereust du!", "Bist du irre?"], "kuppel": ["Nicht in meinem Garten!", "Raus hier!"], "haie": ["Den holen wir uns!", "Zu den Waffen!"]}
const RUFE_FLUCHT := ["Hilfe!", "Weg hier!", "Bitte nicht!", "Lauft!"]

var QUESTS := {
	"schirm": ["Die zehn anderen", {
		1: "Station 9 war eine von elf. Zehn andere halten den Himmel über der Welt zu, und solange sie laufen, schließen sie jede Lücke. Flieg mit dem Kormoran in die Städte und entscheide dort, an jedem Pult: freigeben oder halten.",
		9: "Alle elf Stationen sind entschieden."}],
	"crew": ["Elf Vögel", {
		1: "Elf Kapseln sind gefallen, deine ist nur eine davon. Die anderen sind weitergeflogen, jede in eine andere Richtung: Cass, Ivo, Sanne, Elim, Nuri, Ragna, Jaro, Wen, Mika und Anselm. Juno hat in der Nacht mitgehört. Vielleicht weiß auch der etwas, der auf dem Teufelsberg sendet.",
		2: "Zehn Lampen blinken auf dem Pult im Teufelsberg, eine für jede Stadt mit einer Station. Dort müssen die Kapseln liegen. Juno rechnet die genauen Orte noch aus. Bis dahin: Augen auf, in jeder Stadt.",
		3: "In jeder Stadt ist eine Kapsel heruntergekommen, und Haus Stille sucht mit. Wer zuerst da ist, hat jemanden gefunden. Manche kommen mit, manche bleiben, und wer bleibt, kann sich ans Pult seiner Stadt setzen.",
		9: "Alle elf Vögel sind gezählt."}],
	"erde": ["Eine Handvoll Erde", {
		1: "Tiefhall braucht lebende Erde, und der Erdkasten ist leer. Rund um den Alex gibt es nur Schlamm voller Salz und Asche. Aber irgendwo in dieser Stadt baut jemand Gemüse an, angeblich unter violetten Lampen in der Reichstagskuppel.",
		9: "Eine Handvoll schwarze Erde mit zwei Würmern liegt im Erdkasten. Einer heißt Norbert."}],
	"zaehler": ["Der Zähler", {
		1: "Seit deinem Absturz läuft in jedem Implantat der Stadt derselbe Zähler rückwärts. Kugelwartin Hatice will wissen, was bei null passiert. Codeleserin Juno könnte es herausfinden, aber sie sitzt an der Oberbaumbrücke fest.",
		2: "Juno hat das Signal gelesen: SCHIRM ENDE. Es kommt vom Teufelsberg, aus der alten Abhörstation.",
		3: "Der Horcher von Station 9 hat es bestätigt: Der Himmel ist nicht mehr von allein zu. Ein Drohnenschwarm hält die Asche oben. Nun liegt die Entscheidung bei dir.",
		9: "Entschieden."}],
	"juno": ["Die Codeleserin", {
		1: "Vesnas Spreehaie halten Juno an der Oberbaumbrücke gefangen. Freikaufen, überreden, befreien: Hauptsache, sie kommt heim.",
		9: "Juno ist frei."}],
	"dach": ["Ein Dach aus Spiegeln", {
		1: "Zange könnte den Alex mit Spiegelfolie überdachen, falls je wieder Sonne kommt. Er braucht drei Rollen. Am Brandenburger Tor liegt eine Ladung, die Spreehaie haben auch eine.",
		9: "Über dem Alex hängt ein Dach aus Spiegeln."}],
	"stromdieb": ["Wer zapft nachts?", {
		1: "Am Generator fehlen jede Nacht zehn Kilowattstunden. Stulle will den Dieb. Vor dem Generator könnte es Spuren geben.",
		2: "Jemand hat ein dünnes Kabel angeklemmt, in Kniehöhe. Kinderhöhe. Milo spielt oft hier.",
		3: "Milo hält mit dem Strom eine Sonnenblume am Leben. Seit Kurzem dreht sie sich von der Lampe weg, zum Himmel. Was sagst du Stulle?",
		9: "Erledigt."}],
	"kuppel": ["Licht für die Kuppel", {
		1: "Drei Wachdrohnen vom Teufelsberg haben Eddas Landeplattform besetzt. Zerstören, oder über den Laderegler an den Solarpaneelen abschalten.",
		9: "Die Plattform der Kuppelgärtner ist frei."}],
	"guertel": ["Der Störgürtel", {
		1: "Um den Teufelsberg liegt ein Störfeld, das jeden Motor abwürgt und jeden Anzug kocht. Du brauchst eine Kennung: Juno kann das Signal lesen, und Opa Krause behauptet, er wüsste noch eine. Und du brauchst einen abgeschirmten Anzug. Den baust du in der Tasche an der Werkbank, aber dafür fehlt ein Spiegelkern. Einer soll am Brandenburger Tor liegen, bei den Krabben. Andere stecken in Antennen und in allem, was im All war.",
		9: "Der Gürtel lässt dich durch."}],
	"warnung": ["Alle in die Kugel", {
		1: "Wenn der Himmel aufreißt, kommen Sturm und ein Licht, das niemand mehr gewohnt ist. Überzeuge Hatice, die Leute in die Kugel zu holen.",
		9: "Der Alex zieht in die Kugel."}],
}


## Aufstellung der Banden: wer in der Gruppe welche Aufgabe hat (in der Reihenfolge der Marken, Anfuehrer zaehlen nicht mit)
const TRUPP := {"raeumer": ["", "schuetze"], "werftwache": ["", "hacker", "sani"], "gartenpfaender": ["", "sani"], "makler": ["", "schuetze", "sani"], "ratten": ["", "hacker", ""], "lichtgarde": ["", "sani", "schuetze"], "kaperer": ["schuetze", "", "sani"], "graeber": ["", "hacker"], "hotel": ["", "hacker", ""], "kabelwoelfe": ["", "hacker", "sani"], "pfaender": ["", "sani", "hacker"], "ritter": ["", "schuetze"], "pranken": ["", "sani", "schuetze"], "haie": ["", "sani", "", ""], "beute": ["", "schuetze", "sani", "hacker"]}
const ROLLEN := {
	"sani": {"zusatz": "Sanitäter", "u": "Heilt die anderen", "hp": .9},
	"hacker": {"zusatz": "Störer", "u": "Raubt dir Aktionspunkte über Funk", "hp": .85},
	"schuetze": {"zusatz": "Schütze", "u": "Sucht Deckung und schießt", "rw": 9, "wap": 4, "ton": "nagler", "s": [6, 11], "hp": .85}}

# --- Die Welt: zehn Staedte, je eine Datei in skripte/staedte -----------------------------
const REIHE := ["newyork", "london", "paris", "istanbul", "kairo", "dubai", "mumbai", "shanghai", "tokio", "rio"]
const BERLIN := Vector2(13.4, 52.5)
var STAEDTE := {}
var SPRUECHE := {}
var SIEG := {}
var START := {}
## Gruppen, die erst auf Anlass feindlich werden: {gruppe: stadt}
var FEINDGRUPPEN := {}
## Stadtviertel mit eigener Karte: {viertel: stadt}
var HEIMAT := {}
## Taten, die sich herumsprechen: {id: {"t": Meldung, "s": Gerücht, "w": Wirkung auf dein Ansehen anderswo}}
var TATEN := {}
## Was die Begleiter zu Taten sagen (aus reise.gd und dem Umland)
var MEINUNG := Reise.MEINUNG.duplicate()
## Auftraege abseits des Pults: {id: stadt}
var NEBEN := {}
## Zusaetzliche Personen, die erst auf Anlass da sind: {karte: {marke: [id, bedingungen]}}
var GAST := {}
## Wer unter welchen Bedingungen weg ist: {"karte/person": bedingungen}
var FORT := {}

func _init() -> void:
	for o: String in REIHE:
		var c := Umland.stadt(o); STAEDTE[o] = c; MEINUNG.merge(c.get("MEINUNG", {}))
		ORTE[o] = c.STADT.duplicate(); ORTE[o].pos = karte_punkt(c.STADT.lage) + {"london": Vector2(-14, -12), "paris": Vector2(0, 6)}.get(o, Vector2.ZERO)
		FIGUREN.merge(c.FIGUREN); KISTEN.merge(c.KISTEN); LADEN.merge(c.LADEN); SPRUECHE.merge(c.SPRUECHE); SIEG.merge(c.SIEG); START.merge(c.START)
		QUESTS[o] = c.QUEST; GRUPPEN[o] = c.STADT.leute; GRUPPEN.merge(c.get("GRUPPEN", {})); GEGENSTAENDE.merge(c.get("GEGENSTAENDE", {}))
		TATEN.merge(c.get("TATEN", {})); FORT.merge(c.get("FORT", {}))
		for k in c.get("GAST", {}): GAST.get_or_add(k, {}).merge(c.GAST[k])
		for v: String in c.get("VIERTEL", {}):
			HEIMAT[v] = o; ORTE[v] = ORTE[o].duplicate(); ORTE[v].merge(c.VIERTEL[v], true)
		QUEST_PERSON.merge(c.get("NEBEN_PERSON", {}))
		for q in c.get("NEBEN", {}): QUESTS[q] = c.NEBEN[q]; NEBEN[q] = o
		for i in c.FIGUREN:
			if c.FIGUREN[i].has("feind"): FEINDGRUPPEN[c.FIGUREN[i].grp] = o
	FIGUREN.merge(Reise.FIGUREN); LADEN.merge(Reise.LADEN); FIGUREN.merge(Spree.FIGUREN); LADEN.merge(Spree.LADEN); FEINDGRUPPEN["beute"] = "see"; GRUPPEN["see"] = "Das Meer"; GRUPPEN["beute"] = "Die Treibgutfischer"
	ORTE["see"] = {"n": "Treibendes Wrack", "u": "Irgendwo auf dem Meer", "musik": "wildnis", "nr": 0, "pos": Vector2.ZERO, "sonne": Color(.92, .98, 1.04), "schatten": Color(.66, .76, .86)}
	for k in Reise.TRUHE: KISTEN["see/" + k] = Reise.TRUHE[k]
	_alex(); _folgen(); _akte(); Tracht.fuelle(LADEN); Waffen.fuelle(LADEN); Implantate.fuelle(LADEN); FIGUREN["fass"] = {"n": "Ölfass", "u": "Randvoll", "bild": "fass_0", "grp": "fass", "fass": true, "mut": 999, "hp": 5, "ap": 0, "aus": -10}

## Der grosse Alexanderplatz (siehe alexander.gd)
func _alex() -> void:
	GEGENSTAENDE.merge(Ausbau.GEGENSTAENDE); GEGENSTAENDE.merge(Tracht.gegenstaende()); GEGENSTAENDE.merge(Waffen.GEGENSTAENDE); GEGENSTAENDE.merge(Implantate.gegenstaende())
	for t in Ausbau.TOVE: GEGENSTAENDE[t] = {"n": Ausbau.TOVE[t][0], "art": "tove", "wert": 0, "txt": Ausbau.TOVE[t][2]}
	GEGENSTAENDE.merge(Alexander.GEGENSTAENDE); GEGENSTAENDE.merge(Nacht.GEGENSTAENDE); GEGENSTAENDE.merge(Nachlass.GEGENSTAENDE); FIGUREN.merge(Alexander.FIGUREN); FIGUREN.merge(Nacht.FIGUREN); QUESTS.merge(Nacht.QUESTS); FORT.merge(Nacht.FORT); START.merge(Nacht.START); LADEN.merge(Alexander.LADEN); KISTEN.merge(Alexander.KISTEN); QUESTS.merge(Alexander.QUESTS); QUEST_PERSON.merge(Alexander.QUEST_PERSON)
	SPRUECHE.merge(Alexander.SPRUECHE); SIEG.merge(Alexander.SIEG); START.merge(Alexander.START); FORT.merge(Alexander.FORT); GRUPPEN.merge(Alexander.GRUPPEN); GAST["alex"] = Alexander.GAST.duplicate()
	for g in Alexander.GRUPPEN: FEINDGRUPPEN[g] = "alex"

## Akt 2 bis 4, die Mannschaft und Haus Stille
## Seit man sich Teil fuer Teil anzieht, halten die Grossen mehr aus und schlagen haerter zu: [Leben, Schaden]
const BOSS_MASS := {"grossmutter": [1.5, 1.45], "kiel": [1.55, 1.22], "kielhai": [1.15, 1.25], "abholer_zwei": [1.9, 1.55], "drohne_ida": [1.35, 1.4], "lampe": [1.5, 1.0], "anzug": [1.3, 1.1], "pfeife": [1.35, 1.0]}
func _akte() -> void:
	FIGUREN.merge(Alexander.AKTLEUTE); FIGUREN.merge(Crew.figuren()); FIGUREN.merge(Haus.FIGUREN)
	for m in [Akt2, Akt3, Akt4, Haus]: QUESTS.merge(m.QUESTS)
	GEGENSTAENDE.merge(Akt3.GEGENSTAENDE); GEGENSTAENDE.merge(Akt4.GEGENSTAENDE)
	for m in [Akt2.START, Akt3.START, Haus.START]: for i in m: START[i] = m[i] + START.get(i, [])
	for i in Crew.REIHE: START[i] = [[[i + "_geholt", i + "_vomstuhl"], "haus2"], [[i + "_geholt"], "haus"]] + Crew.start(i)
	ORTE["hausstille"] = Haus.ORT.duplicate(); ORTE.hausstille.pos = karte_punkt(Haus.ORT.lage); GRUPPEN["hausstille"] = "Haus Stille"
	KISTEN.merge(Haus.KISTEN); FORT.merge(Haus.FORT); GAST["hausstille"] = Haus.GAST
	for i: String in BOSS_MASS:
		if not FIGUREN.has(i): continue
		var f: Dictionary = FIGUREN[i].duplicate(true); var m: Array = BOSS_MASS[i]; f.hp = int(f.hp * m[0]); if f.has("s"): f.s = [int(f.s[0] * m[1]), int(f.s[1] * m[1])]
		FIGUREN[i] = f
	GAST.get_or_add("alex", {})["anselm"] = ["anselm", ["anselm_mit"]]
	for o in Crew.PLATZ: var i: String = Crew.PLATZ[o][0]; GAST.get_or_add(o, {})["crew_" + i] = [i, ["!" + i + "_geholt", "!" + i + "_heil", "!" + i + "_tot"]]

## Was eine grosse Stadt ueber ihre Haeuser und Plaetze weiss: Untertitel, Ziele fuer den Plan, Wegweiser, zusaetzliche Marken
func gross(o: String) -> Dictionary:
	if o == "alex": return {"HAEUSER": Alexander.HAEUSER, "MARKEN": Alexander.MARKEN.merged(Nacht.MARKEN), "WEGWEISER": Nacht.WEGWEISER + Alexander.WEGWEISER, "ZIELE": Ortsplan.ZIELE, "PLAETZE": Ortsplan.PLAETZE, "KURZ": Ortsplan.KURZ, "FEHLT": {}}
	var c := stadt(o); var r := {"WEGWEISER": c.get("WEGWEISER", [])}
	for k in ["HAEUSER", "MARKEN", "ZIELE", "PLAETZE", "KURZ", "FEHLT"]: r[k] = c.get(k, {})
	return r

## Folgen ueber Staedte hinweg (siehe folgen.gd)
func _folgen() -> void:
	FIGUREN.merge(Folgen.FIGUREN); LADEN.merge(Folgen.LADEN); FORT.merge(Folgen.FORT); TATEN.merge(Folgen.TATEN)
	for k in Folgen.GAST: GAST.get_or_add(k, {}).merge(Folgen.GAST[k])
	for o: String in REIHE:
		for a: String in Folgen.JEDE:
			var j: Array = Folgen.JEDE[a]; TATEN["%s_%s" % [o, a]] = {"t": j[0] % ORTE[o].n, "s": j[1] % ORTE[o].n, "w": j[2]}

## Laenge und Breite auf die Weltkarte (1600 x 900)
static func karte_punkt(l: Vector2) -> Vector2:
	return Vector2(60 + (l.x + 170) / 350.0 * 1480, 610 - l.y * 5.15)

## Bilder liegen als png (Berlin) oder webp (Staedte) vor
static func bild(p: String) -> String:
	return p + ".webp" if ResourceLoader.exists(p + ".webp") else p + ".png"

static func icon(ding: String) -> String:
	var p := "res://icons/%s.png" % ding
	return p if ResourceLoader.exists(p) else "res://icons/%s.png" % Daten.GEGENSTAENDE[ding].get("ico", ding)

## Die Stadt, zu der eine Karte gehoert
func heimat(o: String) -> String: return HEIMAT.get(o, o)
func stadt(o: String) -> Dictionary: return STAEDTE.get(heimat(o), {})
func in_welt(o: String) -> bool: return STAEDTE.has(heimat(o))
## Alle Karten einer Stadt
func karten(o: String) -> Array: return [o] + STAEDTE.get(o, {}).get("VIERTEL", {}).keys()
