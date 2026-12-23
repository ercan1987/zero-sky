extends RefCounted
## Shanghai: Geliehene Hände
const STADT := {"nr": 8, "n": "Shanghai", "u": "Perlenturm und Fabrikboote", "lage": Vector2(121.5, 31.2), "musik": "shanghai", "sonne": Color(1.02, .98, 1.02), "schatten": Color(.80, .76, .88), "leute": "Shanghai"}
const KIRA := "Mein linker Arm ist bezahlt. Ich habe die Quittung sogar tätowiert. Auf dem rechten."
const FIGUREN := {
	"shen": {"n": "Direktorin Shen Yulan", "u": "Neun-Hände-Gesellschaft", "wer": true, "bild": "shen_4", "por": "shen", "grp": "pfaender", "feind": ["pfaender_feind"], "mut": 75, "hp": 62, "ap": 9, "waffe": "pistole", "s": [9, 15], "wap": 4, "rw": 8, "fert": 72, "aus": 12, "rs": 3, "flink": 7, "xp": 180, "ton": "leucht", "beute": [["leucht", 10, 1], ["tran", 2, 1]]},
	"wei": {"n": "Wei", "u": "Schicht vier, zwei geliehene Arme", "wer": true, "bild": "wei_5", "por": "wei", "grp": "shanghai", "mut": 75, "hp": 56, "ap": 7, "waffe": "axt", "s": [9, 16], "wap": 4, "rw": 1, "fert": 64, "aus": 4, "rs": 2, "flink": 4, "xp": 55, "ton": "blech", "beute": [["axt", 1, 1], ["schrott", 2, 1]]},
	"arbeiter": {"n": "Schichtarbeiter", "u": "Shanghai", "bild": "arbeiter_0", "por": "arbeiter", "grp": "shanghai", "bummelt": true, "mut": 45, "hp": 36, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 52, "aus": 4, "rs": 1, "flink": 4, "xp": 15, "beute": [["schrott", 1, .6]]},
	"pfaender": {"n": "Pfänder", "u": "Holt Glieder zurück", "bild": "pfaender_2", "por": "pfaender", "grp": "pfaender", "feind": ["pfaender_feind"], "mut": 80, "hp": 50, "ap": 7, "waffe": "haken", "s": [9, 14], "wap": 3, "rw": 2, "fert": 66, "aus": 6, "rs": 3, "flink": 5, "xp": 85, "ton": "blitz", "hack": 1, "beute": [["schrott", 2, .7], ["tang", 1, .5]]},
}
const BESETZUNG := {"p1": "shen", "p2": "wei", "p4": "arbeiter", "p5": "arbeiter", "g4": "arbeiter", "p3": "arbeiter", "g1": "pfaender", "g2": "pfaender", "p6": "pfaender"}
const DINGE := {"server": "Schuldenserver", "werkbank": "Werkbank für Glieder"}
const DIALOGDINGE := {"server": "sh_server", "werkbank": "sh_werkbank"}
const WICHTIG := {"server": ["quest:shanghai:1", "!shanghai_zugang"]}
const HINWEISE := {}
const SPRUECHE := {
	"arbeiter": ["»Noch elf Jahre, dann gehört mir der Daumen.«", "»Schicht drei träumt, Schicht vier arbeitet. Wir teilen uns ein Bett.«", "»Meine Hand hat gestern ohne mich gewinkt. Das steht im Kleingedruckten.«", "»Die Perle da oben? Früher ein Aussichtsturm. Was gab es denn zu sehen?«"],
	"pfaender": ["»ZAHLUNG ODER RÜCKGABE.«", "»IHR ARM IST NICHT IN UNSEREM SYSTEM. NOCH NICHT.«"]}
const KISTEN := {
	"shanghai/kiste_a": {"n": "Ersatzteilkoffer", "drin": [["schrott", 3], ["tang", 2]]},
	"shanghai/kiste_b": {"n": "Koffer der Direktion", "schloss": 60, "diebstahl": "pfaender", "drin": [["vertrag", 1]], "geld": 80},
	"shanghai/kiste_c": {"n": "Koffer am Anleger", "drin": [["bolzen", 8], ["tran", 1]]}}
const LADEN := {"wei": [["schrott", 4], ["tang", 6], ["tran", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["beil2", 1], ["harpune2", 1], ["panzer3", 1]]}
const STATION := {"zu": "Das Pult erkennt nur registrierte Hände. Deine sind es nicht. Es bietet dir einen Mietvertrag an.", "frei": [["shanghai_zugang"], ["shen_tot"]]}
const QUEST := ["Geliehene Hände", {
	1: "In Shanghai verleiht die Neun-Hände-Gesellschaft Implantate, und wer nicht zahlt, bekommt Besuch von den Pfändern. Station 8 gehorcht nur Direktorin Shen. Arbeiter Wei meint, mit dem Schuldenserver oder dem Urvertrag aus ihrem Koffer ließe sich das ändern.",
	2: "Das Pult akzeptiert jetzt deine Hände. Dort entscheidest du über den Himmel von Shanghai.",
	9: "Station 8 ist entschieden."}]
const SIEG := {"pfaender": ["set:shanghai_zugang", "quest:shanghai:2", "xp:120"]}
const START := {
	"shen": [[["shanghai_frei"], "pleite"], [["shanghai_zugang"], "danach"], [["shen_getroffen"], "wieder"]],
	"wei": [[["wei_verraten"], "verraten"], [["shanghai_zugang", "!shanghai_bereit"], "frei"], [["shanghai_zugang"], "danach"], [["wei_getroffen"], "wieder"]],
	"sh_server": [[["shanghai_frei"], "leer"]]}
const D := {
"shen": {
	"erst": {"t": "Zeigen Sie mir Ihre Hände. Eigene, wie altmodisch. Shen, Direktion. Wir haben dieser Stadt neunzigtausend Arme geliehen, als sie mit bloßen Fingern im Wasser stand. Seither höre ich das Wort Danke erstaunlich selten.", "do": ["set:shen_getroffen", "quest:shanghai:1"], "a": [
		{"t": "Ich muss an Station 8.", "zu": "station"},
		{"t": "Die Leute zahlen ihr Leben lang für ihre eigenen Finger.", "zu": "zahlen"},
		{"t": "Guten Tag.", "zu": ""}]},
	"zahlen": {"t": "Sie zahlen für Wartung, Ersatzteile, Strom und dafür, dass jemand nachts um drei kommt, wenn der Daumen brennt. Ohne uns hätten sie keine Schulden. Und keine Finger.", "a": [{"t": "Ich muss an Station 8.", "zu": "station"}, {"t": "Man kann beides sein, nützlich und grausam.", "zu": ""}]},
	"station": {"t": "Gern. Eine Hand wäscht die andere. Der Arbeiter Wei hat Schicht vier zum Streik angestiftet, ich brauche nur seinen Namen auf einer Aussage. Sie unterschreiben, das Pult kennt Ihre Hände.", "a": [
		{"t": "Ich unterschreibe.", "zu": "verrat"},
		{"t": "Freie Leute arbeiten schneller und kaufen Ihre Arme, statt sie zu hassen. Rechnen Sie nach.", "probe": ["reden", 66], "zu": "rechnung", "nein": "nein"},
		{"t": "Was halten Sie von diesem Urvertrag?", "wenn": ["hat:vertrag:1"], "zu": "vertrag"},
		{"t": "Ich nehme lieber Ihre Hände. (Kampf)", "zu": "", "do": ["kampf:pfaender"]},
		{"t": "Nein.", "zu": ""}]},
	"verrat": {"t": "Schöne Schrift. Danke. Die Pfänder holen ihn nach der Schicht, wir sind keine Unmenschen. Das Pult ist frei für Sie.", "do": ["set:wei_verraten", "set:shanghai_zugang", "quest:shanghai:2", "xp:160", "geld:150"], "a": [{"t": "Nach der Schicht. Verstehe.", "zu": ""}]},
	"nein": {"t": "Ich habe nachgerechnet. Hass ist im Preis enthalten.", "a": [{"t": "Schade.", "zu": ""}]},
	"rechnung": {"t": "Moment. Kaufen statt mieten … weniger Pfänder, weniger Sabotage, keine Schicht, die absichtlich langsam ist. Das ist … Das ist mehr. Das ist ärgerlich viel mehr. Setzen Sie sich ans Pult, ich muss ein Unternehmen umbauen.", "do": ["set:shanghai_zugang", "set:shanghai_bereit", "quest:shanghai:2", "xp:270", "gib:pistole2:1"], "a": [{"t": "Viel Erfolg, Direktorin.", "zu": ""}]},
	"vertrag": {"t": "Woher haben Sie … Paragraf neun. »Geht die Notlage vorüber, gehören alle Glieder ihren Trägern.« Meine Mutter hat das hineingeschrieben. Ich habe diesen Koffer nie geöffnet. Ich wusste, warum.", "a": [
		{"t": "Die Notlage ist vorbei, wenn ich am Pult war.", "zu": "vertrag2"}]},
	"vertrag2": {"t": "Und bis dahin? Ach was. Meine Mutter war klüger als ich. Und netter. Nehmen Sie das Pult. Ich sage es den Leuten selbst, ich will ihre Gesichter sehen. Das erste Mal seit Jahren.", "do": ["nimm:vertrag:1", "set:shanghai_zugang", "set:shanghai_bereit", "set:shanghai_frei", "quest:shanghai:2", "xp:290", "gib:pistole2:1"], "a": [{"t": "Danke, Direktorin.", "zu": ""}]},
	"wieder": {"t": "Zeit ist auch nur geliehen. Fassen Sie sich kurz.", "a": [
		{"t": "Ich muss an Station 8.", "zu": "station"}, {"t": "Bin schon weg.", "zu": ""}]},
	"pleite": {"t": "Neunzigtausend Arme, und keiner gehört mir. Jemand hat mir heute gewunken. Ich glaube, es war freundlich gemeint.", "a": [{"t": "Winken Sie zurück.", "zu": ""}]},
	"danach": {"t": "Das Pult ist dort. Ihre Hände sind registriert. Fassen Sie nichts anderes an.", "a": [{"t": "Versprochen.", "zu": ""}]}},
"wei": {
	"erst": {"t": "Gib mir mal den Schlüssel. Nein, mit der anderen Hand, ich will sehen, ob du auch zahlst. Wei, Schicht vier. Der linke Arm gehört der Gesellschaft, der rechte auch. Der Kopf, das prüfen sie noch.", "do": ["set:wei_getroffen", "quest:shanghai:1"], "a": [
		{"t": "Was passiert, wenn du nicht zahlst?", "zu": "zahlen"},
		{"t": "Ich muss an Station 8.", "zu": "station"},
		{"t": "Pass auf dich auf.", "zu": ""}]},
	"zahlen": {"t": "Dann kommen die Pfänder. Sehr höflich, sehr gründlich. Mein Bruder hat jetzt wieder seine eigenen Hände, also keine. Er malt mit den Füßen. Besser als ich vorher, übrigens.", "a": [{"t": "Ich muss an Station 8.", "zu": "station"}]},
	"station": {"t": "Die hört nur auf Shen. Aber alle Schulden liegen auf dem Server neben dem Pult, und in Shens Koffer liegt der Urvertrag. Den hat noch nie jemand gelesen. Allein das macht mich neugierig.", "a": [{"t": "Mich auch.", "zu": ""}]},
	"wieder": {"t": "Leise, die Wände sind auch nur geliehen.", "a": [
		{"t": "Hast du Teile für mich?", "zu": "", "do": ["laden:wei"]},
		{"t": "Kannst du mich reparieren?", "zu": "flick"},
		{"t": "Ich muss an Station 8.", "zu": "station"},
		{"t": "Schon gut.", "zu": ""}]},
	"flick": {"t": "Setz dich auf die Werkbank. Was ist Fleisch, was ist Blech? Ich will nichts Falsches löten.", "do": ["heile"], "a": [{"t": "Danke, Wei.", "zu": ""}]},
	"frei": {"t": "Du bist am Pult registriert? Dann hängt der Himmel jetzt an deinen Händen. Eigenartiges Gefühl, oder?", "a": [
		{"t": "Vielleicht kommt Sturm. Bring alle Schichten in die Fabrikboote.", "zu": "warnung"},
		{"t": "Hast du Teile für mich?", "zu": "", "do": ["laden:wei"]}, {"t": "Ziemlich.", "zu": ""}]},
	"warnung": {"t": "Alle Schichten gleichzeitig? Das gab es noch nie. Drei wird Vier kennenlernen. Die schlafen seit Jahren im selben Bett.", "do": ["set:shanghai_bereit", "xp:80"], "a": [{"t": "Höchste Zeit.", "zu": ""}]},
	"danach": {"t": "Ich habe heute Morgen meinen Arm angesehen und gedacht: mein Arm. Einfach so. Probier das mal.", "a": [
		{"t": "Hast du Teile für mich?", "zu": "", "do": ["laden:wei"]}, {"t": "Mein Arm. Stimmt, das ist gut.", "zu": ""}]},
	"verraten": {"t": "Nach der Schicht, haben sie gesagt. Ich arbeite heute sehr langsam. Geh bitte, ich möchte meine Hände noch ein bisschen ansehen.", "a": [{"t": "Wei, ich …", "zu": ""}]}},
"sh_server": {
	"erst": {"t": "Drei Schränke voller Verträge. Jede kleine Lampe ist ein Mensch. Rot heißt: im Rückstand. Es ist sehr rot.", "do": ["quest:shanghai:1"], "a": [
		{"t": "Alle Schulden löschen.", "probe": ["hacken", 64], "zu": "loesch", "nein": "nein"},
		{"t": "Nur deine Hände am Pult eintragen.", "probe": ["hacken", 52], "zu": "hand", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Der Server notiert deinen Versuch und berechnet dir eine Gebühr.", "a": [{"t": "Natürlich.", "zu": ""}]},
	"loesch": {"t": "Neunzigtausend rote Lampen. Dann neunzigtausend grüne. Erst ist es still, dann hörst du von irgendwo Applaus, blechern und sehr laut, von Händen, die gerade ihren Besitzer gewechselt haben.", "do": ["set:shanghai_zugang", "set:shanghai_frei", "quest:shanghai:2", "xp:280", "gib:beil2:1"], "a": [{"t": "Stecker drin lassen und gehen.", "zu": ""}]},
	"hand": {"t": "Du trägst dich ein, als Hand Nummer 90.001. Niemand hat etwas bemerkt. Es hat auch niemand etwas davon.", "do": ["set:shanghai_zugang", "quest:shanghai:2", "xp:190"], "a": [{"t": "Weitergehen.", "zu": ""}]},
	"leer": {"t": "Alle Lampen sind grün.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"sh_werkbank": {
	"erst": {"t": "Arme, Hände, ein halber Fuß, alles ordentlich beschriftet: ZURÜCKGEHOLT. An einem Finger steckt noch ein Ring.", "a": [
		{"t": "Von den Teilen etwas lernen.", "wenn": ["!werkbank_gelernt"], "zu": "lernen"},
		{"t": "Weitergehen.", "zu": ""}]},
	"lernen": {"t": "Du nimmst eine Hand auseinander und setzt sie wieder zusammen. Beim dritten Mal kannst du es ohne hinzusehen.", "do": ["set:werkbank_gelernt", "fert:mechanik:6", "xp:40"], "a": [{"t": "Die Hand zurücklegen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Shanghai lernt Schicht drei endlich Schicht vier kennen, in einem Fabrikboot, während der Sturm darüber hinweggeht. Draußen halten danach neunzigtausend Leute ihre Hände ins Licht und drehen sie hin und her.",
	"offen": "In Shanghai hält die Schicht nicht an, als der Sturm kommt, weil niemand das Signal gibt. Die Pfänder sammeln später Hände ein. Sie finden viele.",
	"zu": "In Shanghai wechselt die Schicht. Der Himmel bleibt grau, die Lampen bleiben an, und jemand poliert seinen linken Arm."}
