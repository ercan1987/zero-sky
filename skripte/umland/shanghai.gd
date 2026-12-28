extends RefCounted
## Suzhou: Im Garten der eigenen Haende bezahlt immer einer fuer die anderen
const FIGUREN := {
	"lin": {"n": "Dr. Lin Baozhen", "u": "Nimmt Implantate ab, sehr behutsam", "wer": true, "bild": "lin_0", "por": "lin", "grp": "shanghai", "mut": 45, "hp": 36, "ap": 8, "s": [4, 8], "wap": 3, "rw": 1, "fert": 54, "aus": 8, "rs": 0, "flink": 6, "xp": 20, "beute": [["tran", 2, 1]]},
	"tao": {"n": "Tao", "u": "Malt mit den Füßen", "wer": true, "bild": "tao_0", "por": "tao", "grp": "shanghai", "mut": 55, "hp": 40, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 5, "xp": 15, "beute": [["wasser", 1, 1]]},
	"gartenleute": {"n": "Gartengast", "u": "Lernt gerade seine Hände neu", "bild": "arbeiter_0", "por": "arbeiter", "grp": "shanghai", "bummelt": true, "mut": 35, "hp": 34, "ap": 7, "s": [3, 6], "wap": 3, "rw": 1, "fert": 48, "aus": 4, "rs": 0, "flink": 4, "xp": 10, "beute": [["tang", 1, .4]]},
	"sucher": {"n": "Pfänder auf Streife", "u": "Sucht eine Hand", "bild": "pfaender_0", "por": "pfaender", "grp": "gartenpfaender", "feind": ["gartenpfaender_feind"], "mut": 75, "hp": 50, "ap": 7, "waffe": "haken", "s": [9, 14], "wap": 3, "rw": 2, "fert": 65, "aus": 6, "rs": 3, "flink": 5, "xp": 85, "ton": "blitz", "hack": 1, "beute": [["schrott", 2, .7], ["tang", 1, .5]]},
}
const DINGE := {"zum_garten": "Zum Garten von Suzhou"}
const VIERTEL := {"shanghai_garten": {"n": "Suzhou, Garten der eigenen Hände", "u": "Hier legt man ab, was einem nicht gehört", "musik": "shanghai", "sonne": Color(.98, 1.02, 1.0), "schatten": Color(.74, .82, .82),
	"BESETZUNG": {"p1": "lin", "p2": "tao", "p3": "gartenleute", "p4": "gartenleute", "p5": "gartenleute", "p6": "gartenleute", "g2": "sucher", "g1": "sucher"},
	"DINGE": {"tisch": "Arbeitstisch", "becken": "Das Becken der Hände", "kartei": "Patientenkartei", "bild": "Ein Bild am Boden", "zum_haupt": "Zum Perlenturm"}}}
const DIALOGDINGE := {"tisch": "sh_tisch", "becken": "sh_becken", "kartei": "sh_kartei", "bild": "sh_bild"}
const WICHTIG := {"kartei": ["quest:sh_garten:1"], "bild": ["quest:sh_bild:1", "!hat:bildrolle:1"]}
const HINWEISE := {}
const FORT := {"shanghai_garten/sucher": ["sucher_weg"], "shanghai_garten/lin": ["lin_weg"]}
const SPRUECHE := {
	"gartenleute": [[["garten_geister"], "»Die Pfänder waren da und haben nach einem Herrn Mo gefragt. Herr Mo ist seit elf Jahren tot. Wir haben ihnen sein Grab gezeigt. Sie haben ihm eine Mahnung hingelegt.«"], [["garten_wissen"], "»Wir halten jetzt abwechselnd Wache. Einer hat die Glocke, einer hat den Tee. Der mit dem Tee ist wichtiger.«"], "»Heute habe ich ein Ei gehalten. Morgen: aufschlagen.«", "»Mit der alten Hand konnte ich vier Tonnen heben. Mit der hier kann ich eine Wange anfassen. Ich habe lange überlegt.«", "»Jede Woche geht einer nach Hause. Komisch, dass keiner schreibt.«"],
	"sucher": [[["!sucher_weg"], "»GESUCHT WIRD: LINKE HAND, SERIE NEUN. TRÄGER ZWEITRANGIG.«"]],
	"arbeiter": [[["!lin_getroffen"], "»In Suzhou nimmt dir eine Ärztin die geliehene Hand ab und gibt dir deine zurück. Grünes Tor. Sag keinem, von wem du das hast.«"], [["garten_geister"], "»Meine Cousine war in Suzhou. Sie hat jetzt zwei linke Hände. Eigene! Sie sagt, sie waren immer beide links.«"]]}
const KISTEN := {
	"shanghai_garten/kiste_a": {"n": "Teekiste", "drin": [["buch_sh", 1], ["tee", 2]]},
	"shanghai_garten/kiste_b": {"n": "Medikamentenschrank", "schloss": 54, "drin": [["tran", 3], ["tang", 2]]},
	"shanghai_garten/kiste_c": {"n": "Kiste mit Ersatzfingern", "drin": [["schrott", 3], ["muenze", 1]]}}
const NEBEN := {
	"sh_garten": ["Einer pro Woche", {
		1: "In einem alten Garten bei Suzhou nimmt Dr. Lin den Leuten die geliehenen Glieder ab und hilft ihnen, die eigenen Hände neu zu lernen. Seltsam nur, dass die Pfänder den Garten in Ruhe lassen. Und dass jede Woche jemand »nach Hause« geht und nie schreibt. In ihrer Kartei könnte stehen, warum.",
		2: "In der Kartei ist jede Woche ein Name rot markiert. Lin meldet ihn der Neun-Hände-Gesellschaft, damit die anderen bleiben dürfen. Man kann es Tao und den Gästen sagen. Man kann mit ihr reden. Oder man gibt den Pfändern Namen, die ihnen nichts nützen: Auf Shens Schuldenserver stehen auch Tote.",
		9: "Aus dem Garten verschwindet niemand mehr, oder jeder weiß, warum."}],
	"sh_bild": ["Zwei Brüder", {
		1: "Tao malt mit den Füßen, seit ihm die Pfänder die Hände genommen haben. Sein Bruder Wei arbeitet in Shanghai noch die Schulden dafür ab. Tao hat ihm ein Bild gemalt und traut sich nicht, es zu schicken.",
		9: "Das Bild ist angekommen."}]}
const NEBEN_PERSON := {"sh_garten": "lin", "sh_bild": "tao"}
const SIEG := {"gartenpfaender": ["set:sucher_weg", "xp:150", "ruf:4"]}
const TATEN := {
	"sh_geister": {"t": "In Shanghai jagen die Pfänder seit Wochen lauter Tote. Die Namen haben sie von dir.", "s": "»Die Pfänder haben bei meinem Uropa geklingelt. Der ist seit 2051 tot. Er schuldet ihnen jetzt offiziell einen Daumen.«", "w": 7},
	"sh_wahrheit": {"t": "Im Garten von Suzhou weiß jetzt jeder, was die Ärztin getan hat. Von dir.", "s": "»Sie hat einen pro Woche verkauft, um dreißig zu behalten. Und du hast es ihnen gesagt. Hart. Aber ich hätte es auch wissen wollen.«", "w": 3},
	"sh_stumm": {"t": "Im Garten von Suzhou geht weiter jede Woche jemand nach Hause. Du weißt, wohin.", "s": "»Du warst in Suzhou? Kennst du meine Frau? Kleine Narbe am Kinn. Sie wollte letzte Woche heimkommen.«", "w": -11}}
const MEINUNG := {
	"sh_geister": {"kira": [2, "Du hast sie zu Leichen geschickt. Mit Aktenzeichen. Ich bewundere dich gegen meinen Willen."], "zehn": [2, "DIE TOTEN HABEN NICHTS DAGEGEN. ICH HABE GEFRAGT."], "pip": [2, "Tote als Schuldner! Dass ich darauf nie gekommen bin!"]},
	"sh_wahrheit": {"kira": [1, "Sie hat geweint. Die anderen auch. Und dann hat einer Tee gemacht. Menschen."], "zehn": [1, "JETZT WISSEN ALLE DASSELBE. DAS IST EIN ANFANG."]},
	"sh_stumm": {"kira": [-5, "Einer pro Woche. Und du hast genickt."], "zehn": [-5, "ICH HABE DIE NAMEN GELESEN. ICH KANN SIE NICHT LÖSCHEN."], "pip": [-3, "Ich habe auch mal nichts gesagt. Zwanzig Jahre lang. Mach das nicht."]}}
const NACHKLANG := [
	[["garten_geister"], "Im Garten von Suzhou lernen jetzt zweihundert Leute, ein Ei zu halten. Dr. Lin führt eine neue Kartei. Rot heißt darin: Geburtstag."],
	[["garten_wissen"], "Den Garten von Suzhou führen die Gäste selbst. Lin darf bleiben. Sie wäscht das Geschirr. Es hat lange gedauert, bis ihr jemand eine Tasse hingestellt hat."],
	[["garten_stumm"], "Im Garten von Suzhou ist es sehr still und sehr schön. Jede Woche wird ein Bett frei."]]
const START := {
	"lin": [[["garten_geister"], "danach"], [["garten_wissen"], "bereut"], [["garten_stumm"], "komplize"], [["lin_getroffen"], "wieder"]],
	"tao": [[["quest:sh_bild:9"], "danach"], [["tao_getroffen"], "wieder"]],
	"sh_kartei": [[["garten_fertig"], "danach"], [["kartei_gelesen"], "nochmal"]],
	"sh_bild": [[["quest:sh_bild:9"], "neu"], [["hat:bildrolle:1"], "weg"], [["quest:sh_bild:1"], "nehmen"]]}
const FRAGEN := {
	"wei": {"an": {
		"wieder": [{"t": "Das ist von deinem Bruder.", "wenn": ["hat:bildrolle:1"], "zu": "bild"}],
		"frei": [{"t": "Das ist von deinem Bruder.", "wenn": ["hat:bildrolle:1"], "zu": "bild"}],
		"danach": [{"t": "Das ist von deinem Bruder.", "wenn": ["hat:bildrolle:1"], "zu": "bild"}],
		"verraten": [{"t": "Das ist von deinem Bruder.", "wenn": ["hat:bildrolle:1"], "zu": "bild_spaet"}]},
		"neu": {
			"bild": {"t": "Von Tao? Der malt? … Das bin ich. Das bin ich, von hinten, wie ich zur Schicht gehe. Er hat mir die Arme nicht gemalt. Da ist einfach nur Licht, wo sie wären. Weißt du, ich zahle seit sechs Jahren für seine Hände. Und er braucht sie gar nicht. Der Blödmann braucht sie gar nicht!", "do": ["nimm:bildrolle:1"], "a": [
				{"t": "Er traut sich nicht, es dir zu sagen.", "zu": "bild2"}]},
			"bild2": {"t": "Sechs Jahre. Ich habe gedacht, wenn ich genug bezahle, ist es wieder gut. Und er sitzt da und malt mit den Zehen Licht. Sag ihm, ich komme am Ruhetag. Sag ihm, er soll mir das beibringen. Ich habe zwei sehr teure Füße, die können gar nichts.", "do": ["quest:sh_bild:9", "xp:190", "ruf:6", "gib:harpune2:1"], "a": [{"t": "Ich sage es ihm.", "zu": ""}]},
			"bild_spaet": {"t": "Er nimmt es mit den Händen, die sie heute Abend holen, und hält es weit weg, damit nichts daraufkommt. »Er hat mir keine Arme gemalt«, sagt er. »Siehst du das? Er hat es schon gewusst.« Dann rollt er es zusammen und gibt dir nichts, und das ist auch richtig so.", "do": ["nimm:bildrolle:1", "quest:sh_bild:9", "xp:60"], "a": [{"t": "(Gehen.)", "zu": ""}]}}},
	"sh_server": {"an": {
		"erst": [{"t": "Dem Garten in Suzhou eine Liste mit Toten zuordnen.", "wenn": ["kartei_gelesen", "!garten_liste"], "probe": ["hacken", 50], "zu": "tote", "nein": "nein"}],
		"leer": [{"t": "Dem Garten in Suzhou eine Liste mit Toten zuordnen.", "wenn": ["kartei_gelesen", "!garten_liste"], "probe": ["hacken", 40], "zu": "tote", "nein": "nein_gruen"}]},
		"neu": {
			"tote": {"t": "Viertausend Schuldner sind gestorben und nie ausgetragen worden. Sie zahlen Zinsen. Du suchst zweiundfünfzig davon aus, einen für jede Woche, und gibst ihnen eine neue Anschrift: Garten, Suzhou. Einem Herrn Mo wünschst du dabei leise alles Gute.", "do": ["set:garten_liste", "gib:totenliste:1", "xp:110"], "a": [{"t": "Die Liste ausdrucken.", "zu": ""}]},
			"nein_gruen": {"t": "Der Server ist grün und zufrieden und versteht die Frage nicht.", "a": [{"t": "Später.", "zu": ""}]}}}}
const D := {
"lin": {
	"erst": {"t": "Bitte die Schuhe ausziehen und die Hände zeigen. In dieser Reihenfolge. Lin. Ich nehme ab, was drückt, und bringe Ihnen bei, was darunter war. Sie haben Implantate, ich höre sie. Eines davon knirscht.", "do": ["set:lin_getroffen"], "a": [
		{"t": "Was passiert hier?", "zu": "hier"},
		{"t": "Können Sie es einstellen?", "zu": "einstellen"},
		{"t": "(Schuhe ausziehen.)", "zu": ""}]},
	"hier": {"t": "Die Leute kommen aus Shanghai, nachts, zu Fuß. Ich schneide die geliehene Hand ab, und dann lernen sie sechs Wochen lang, wie man mit der eigenen einen Knopf zumacht. Es sind immer dreißig. Mehr Betten habe ich nicht.", "do": ["quest:sh_garten:1"], "a": [
		{"t": "Und die Pfänder lassen Sie einfach?", "zu": "pfaender"},
		{"t": "Was wird aus denen, die gehen?", "zu": "gehen"},
		{"t": "Eine gute Arbeit.", "zu": ""}]},
	"pfaender": {"t": "Es ist ein stiller Ort. Man übersieht uns. … Achten Sie auf die Stufe.", "a": [{"t": "Und was wird aus denen, die gehen?", "zu": "gehen"}, {"t": "(Auf die Stufe achten.)", "zu": ""}]},
	"gehen": {"t": "Sie gehen nach Hause. Jede Woche einer. Ich begleite sie selbst bis zum Mondtor.", "a": [{"t": "Und dann?", "zu": "dann"}]},
	"dann": {"t": "Dann gehe ich zurück. Entschuldigen Sie mich, ich habe Wasser aufgesetzt.", "a": [{"t": "(Es kocht gar kein Wasser.)", "zu": ""}]},
	"einstellen": {"t": "Jedes Implantat will etwas dafür, dass es Ihnen etwas gibt. Das ist keine Natur, das ist schlechte Arbeit. Ich kann die Nebenwirkung wegnehmen. Die Wirkung bleibt. Hundertachtzig Watt, für das Material. Welches?", "a": [
		{"t": "Die Schattenhaut.", "wenn": ["talent:schattenhaut", "!mild_schattenhaut", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:schattenhaut"]},
		{"t": "Die Adrenalinpumpe.", "wenn": ["talent:adrenalin", "!mild_adrenalin", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:adrenalin"]},
		{"t": "Die Eisenlunge.", "wenn": ["talent:eisenlunge", "!mild_eisenlunge", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:eisenlunge"]},
		{"t": "Das Kalte Auge.", "wenn": ["talent:kaltauge", "!mild_kaltauge", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:kaltauge"]},
		{"t": "Das Traumauge.", "wenn": ["talent:traumauge", "!mild_traumauge", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:traumauge"]},
		{"t": "Die Marktader.", "wenn": ["talent:marktader", "!mild_marktader", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:marktader"]},
		{"t": "Den Hydraulikgriff.", "wenn": ["talent:hydraulik", "!mild_hydraulik", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:hydraulik"]},
		{"t": "Die Spiegelhaut.", "wenn": ["talent:spiegelhaut", "!mild_spiegelhaut", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:spiegelhaut"]},
		{"t": "Das Nanoblut.", "wenn": ["talent:nanoblut", "!mild_nanoblut", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:nanoblut"]},
		{"t": "Die Klettfinger.", "wenn": ["talent:klettfinger", "!mild_klettfinger", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:klettfinger"]},
		{"t": "Die Ballastknochen.", "wenn": ["talent:ballast", "!mild_ballast", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:ballast"]},
		{"t": "Den Totmannschalter.", "wenn": ["talent:totmann", "!mild_totmann", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:totmann"]},
		{"t": "Die Zweite Stimme.", "wenn": ["talent:zweitstimme", "!mild_zweitstimme", "geld:180"], "zu": "fertig", "do": ["geld:-180", "mild:zweitstimme"]},
		{"t": "Heute nicht.", "zu": ""}]},
	"fertig": {"t": "Nicht bewegen. … Atmen. … So. Es knirscht nicht mehr. Sie werden es eine Weile vermissen, das tun alle.", "do": ["heile"], "a": [{"t": "Danke, Doktor.", "zu": ""}, {"t": "Noch eins.", "zu": "einstellen"}]},
	"wieder": {"t": "Schuhe. … Danke. Was kann ich für Sie tun?", "a": [
		{"t": "Was passiert hier eigentlich?", "wenn": ["quest:sh_garten:0"], "zu": "hier"},
		{"t": "Ich habe Ihre Kartei gelesen. Die roten Punkte.", "wenn": ["kartei_gelesen"], "zu": "rot"},
		{"t": "Können Sie ein Implantat einstellen?", "zu": "einstellen"},
		{"t": "Setzen Sie mir eins ein? Oder nehmen eins heraus?", "zu": "", "do": ["einbau:lin"]},
		{"t": "Können Sie mich behandeln? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Nichts. Es ist schön hier.", "zu": ""}]},
	"ruhe": {"t": "Trinken Sie das. Legen Sie sich unter den Bambus. Wenn Sie aufwachen, ist es entweder besser oder Mittwoch.", "do": ["ruhe"], "a": [{"t": "(Unter den Bambus legen.)", "zu": ""}]},
	"rot": {"t": "Sie stellt die Schale sehr langsam ab. »Vor fünf Jahren standen sie am Tor«, sagt sie. »Alle dreißig sollten mit. Die Frau mit dem Klemmbrett fragte, ob ich verhandeln will. Einen pro Woche, freiwillig gemeldet, dafür bleibt das Tor zu. Ich habe Ja gesagt, bevor sie den Satz beendet hatte. Ich suche die aus, die allein sind.«", "a": [
		{"t": "Hier sind zweiundfünfzig Namen. Alle tot, alle verschuldet.", "wenn": ["hat:totenliste:1"], "zu": "geister"},
		{"t": "Die Schulden sind gelöscht. Niemand muss mehr gemeldet werden.", "wenn": ["shanghai_frei"], "zu": "frei"},
		{"t": "Die anderen müssen es wissen.", "zu": "wissen"},
		{"t": "Es ist besser, als alle dreißig zu verlieren.", "zu": "stumm"},
		{"t": "Hören Sie auf damit.", "probe": ["reden", 60], "zu": "aufhoeren", "nein": "rot_nein"},
		{"t": "(Nichts sagen und gehen.)", "zu": ""}]},
	"rot_nein": {"t": "Und dann? Ich habe jede Nacht »und dann« gesagt, fünf Jahre lang. Wenn Sie eine Antwort haben, bringen Sie sie mit.", "a": [{"t": "Ich bringe eine mit.", "zu": ""}]},
	"aufhoeren": {"t": "Ja. … Ja. Ich habe darauf gewartet, dass es jemand sagt, der nicht ich ist. Aber ich muss ihnen am Freitag einen Namen geben. Irgendeinen. Gibt es Namen, die niemandem gehören?", "do": ["set:lin_bereit", "xp:80"], "a": [{"t": "Auf Shens Server stehen Tote. Tausende.", "zu": ""}]},
	"geister": {"t": "Mo, Jianguo. Gestorben 2053. Schuldet einen Daumen. … Sie werden ihn suchen. Sie werden sehr gründlich suchen. Sie werden Formulare ausfüllen. Einer pro Woche, ein ganzes Jahr. Entschuldigung, ich lache nicht. Ich habe nur vergessen, wie man aufhört.", "do": ["nimm:totenliste:1", "set:garten_geister", "set:garten_fertig", "set:sucher_weg", "quest:sh_garten:9", "tat:sh_geister", "ruf:12", "xp:340", "einmal:lin_dank:gib:tran:2"], "a": [
		{"t": "Und die von vorher?", "zu": "vorher"}]},
	"vorher": {"t": "Zweihundertsechzig. Ich kenne jeden Namen. Ich werde sie suchen, einen pro Woche. Das ist das Tempo, das ich kann. Danke. Bitte sagen Sie nicht »gern geschehen«.", "a": [{"t": "(Nicken.)", "zu": ""}]},
	"frei": {"t": "Gelöscht? Alle? Seit wann? … Dann habe ich am Freitag … Dann habe ich letzten Freitag noch jemanden zum Tor gebracht, und es war gar nicht mehr … Setzen Sie sich zu mir. Nein. Gehen Sie. Nein. Setzen Sie sich.", "do": ["set:garten_geister", "set:garten_fertig", "set:sucher_weg", "quest:sh_garten:9", "ruf:8", "xp:240"], "a": [{"t": "(Sich setzen.)", "zu": ""}]},
	"wissen": {"t": "Ja. Vermutlich haben Sie recht. Lassen Sie mich nur noch den Verband bei Bett neun wechseln. Dann rufe ich sie. Oder rufen Sie sie. Ich weiß nicht, ob meine Stimme das kann.", "a": [
		{"t": "(Die Glocke am Pavillon läuten.)", "zu": "wissen2"}, {"t": "Noch nicht.", "zu": ""}]},
	"wissen2": {"t": "Dreißig Leute sitzen um den Teich. Sie sagt es selbst. Sie nennt alle Namen, zweihundertsechzig, es dauert fast eine Stunde. Niemand schreit. Dann steht einer auf, geht zum Mondtor, macht es zu und lehnt sich mit dem Rücken dagegen. Dann noch einer. »Am Freitag«, sagt Tao, »sollen sie mal klopfen.«", "do": ["set:garten_wissen", "set:garten_fertig", "quest:sh_garten:9", "tat:sh_wahrheit", "ruf:7", "xp:230"], "a": [{"t": "(Sich dazustellen.)", "zu": ""}]},
	"stumm": {"t": "Das ist genau der Satz. Ich sage ihn mir auch. Er wird nicht leichter, er wird nur kürzer. … Wenn Sie wollen, stelle ich Ihnen eins Ihrer Implantate umsonst ein. Ich weiß nicht, wie man sich sonst bedankt für so etwas.", "do": ["set:garten_stumm", "set:garten_fertig", "quest:sh_garten:9", "tat:sh_stumm", "ruf:-4", "geld:180", "xp:60"], "a": [{"t": "(Das Geld nehmen.)", "zu": ""}]},
	"danach": {"t": "Heute wurde Herr Mo abgeholt. Sie hatten einen kleinen Bagger dabei. Schuhe, bitte.", "a": [
		{"t": "Können Sie ein Implantat einstellen?", "zu": "einstellen"},
		{"t": "Setzen Sie mir eins ein? Oder nehmen eins heraus?", "zu": "", "do": ["einbau:lin"]},
		{"t": "Können Sie mich behandeln? (heilt vollständig)", "zu": "ruhe"}, {"t": "Möge er in Frieden ruhen.", "zu": ""}]},
	"bereut": {"t": "Ich darf noch operieren. Einer steht immer daneben. Das ist gut. Das hätte immer so sein sollen.", "a": [
		{"t": "Können Sie ein Implantat einstellen?", "zu": "einstellen"},
		{"t": "Setzen Sie mir eins ein? Oder nehmen eins heraus?", "zu": "", "do": ["einbau:lin"]},
		{"t": "Können Sie mich behandeln? (heilt vollständig)", "zu": "ruhe"}, {"t": "Bis bald.", "zu": ""}]},
	"komplize": {"t": "Es sind wieder dreißig. Bett neun ist neu. Er hat niemanden, sagt er. … Schuhe, bitte.", "a": [
		{"t": "Können Sie ein Implantat einstellen?", "zu": "einstellen"},
		{"t": "Setzen Sie mir eins ein? Oder nehmen eins heraus?", "zu": "", "do": ["einbau:lin"]},
		{"t": "Können Sie mich behandeln? (heilt vollständig)", "zu": "ruhe"}, {"t": "(Gehen.)", "zu": ""}]}},
"tao": {
	"erst": {"t": "Nicht auf das Blaue treten, das ist noch der Himmel. Doch, von da darfst du. Tao. Ich würde dir die Hand geben, aber das ist eine längere Geschichte. Nimm den Fuß.", "do": ["set:tao_getroffen"], "a": [
		{"t": "(Den Fuß schütteln.)", "zu": "fuss"},
		{"t": "Bist du Weis Bruder?", "wenn": ["wei_getroffen"], "zu": "wei"},
		{"t": "Schöner Himmel.", "zu": ""}]},
	"fuss": {"t": "Fester Griff. Die meisten lachen. Die Pfänder kamen vor sechs Jahren, an einem Dienstag. Sehr höflich. Ich hatte die Hände auf Raten, für die Fabrik. Danach habe ich ein Jahr gar nichts gemacht und dann aus Versehen mit dem Zeh einen Strich.", "a": [
		{"t": "Und jetzt malst du.", "zu": "malen"}, {"t": "Bist du Weis Bruder?", "wenn": ["wei_getroffen"], "zu": "wei"}]},
	"malen": {"t": "Jetzt male ich. Besser als vorher. Das ist das Peinliche: Ich will sie gar nicht mehr zurück. Und mein Bruder steht in Shanghai an der Werkbank und bezahlt sie ab. Seit sechs Jahren. Wie sagt man das jemandem?", "do": ["quest:sh_bild:1"], "a": [
		{"t": "Ein Bild wäre kürzer als ein Brief.", "zu": "bild"}]},
	"wei": {"t": "Du kennst Wei! Hat er noch diese Art, dich etwas halten zu lassen, damit du nicht merkst, dass er dich prüft? … Er zahlt meine Hände ab. Seit sechs Jahren. Und ich will sie gar nicht mehr. Wie sagt man das jemandem?", "do": ["quest:sh_bild:1"], "a": [
		{"t": "Ein Bild wäre kürzer als ein Brief.", "zu": "bild"}]},
	"bild": {"t": "Das liegt schon da. Neben dir. Seit vier Monaten. Es ist er, wie er zur Schicht geht. Ich habe die Arme weggelassen und dann gedacht: Das kann ich ihm nicht schicken. Nimm du es. Wenn du gehst, dreh dich nicht um, sonst überlege ich es mir.", "a": [{"t": "Ich dreh mich nicht um.", "zu": ""}]},
	"wieder": {"t": "Vorsicht, da trocknet ein Fluss.", "a": [
		{"t": "Woran arbeitest du?", "wenn": ["quest:sh_bild:0"], "zu": "malen"},
		{"t": "Kommt es dir seltsam vor, dass keiner schreibt, der heimgeht?", "wenn": ["quest:sh_garten:1"], "zu": "keiner"},
		{"t": "(Über den Fluss steigen.)", "zu": ""}]},
	"keiner": {"t": "Jede Woche. Ich habe sie alle gemalt, zum Abschied. Zweihundertsechzig. Weißt du, was die gemeinsam haben? Keiner von ihnen hatte jemanden. Ich dachte erst, das ist Zufall. Lin hat eine Kartei. Ich komme an die Schublade nicht ran, aus Gründen.", "a": [{"t": "Ich schon.", "zu": ""}]},
	"danach": {"t": "Er war da! Er hat auf dem Boden gesessen, mit seinen teuren Füßen, und einen Vogel gemalt. Es war ein furchtbarer Vogel. Ich habe ihn aufgehängt.", "a": [
		{"t": "Kommt es dir seltsam vor, dass keiner schreibt, der heimgeht?", "wenn": ["quest:sh_garten:1"], "zu": "keiner"},
		{"t": "(Den Vogel bewundern.)", "zu": ""}]}},
"sh_kartei": {
	"erst": {"t": "Zwölf Schubladen, alphabetisch, sehr sauber. Nur die unterste hat ein Schloss.", "a": [
		{"t": "Das Schloss öffnen.", "probe": ["mechanik", 46], "zu": "lesen", "nein": "nein"},
		{"t": "Warten, bis Lin Tee kocht, und den Schlüssel aus dem Kittel nehmen.", "probe": ["schleichen", 44], "zu": "lesen", "nein": "nein"},
		{"t": "Privat ist privat.", "zu": ""}]},
	"nein": {"t": "Hinter dir räuspert sich jemand und schenkt dir Tee ein. Der Tee ist sehr gut. Es ist sehr unangenehm.", "a": [{"t": "Schöne Schublade.", "zu": ""}]},
	"lesen": {"t": "Zweihundertsechzig Karten. Auf jeder ein Name, eine Bettnummer, ein Datum, immer ein Freitag, und ein roter Punkt. Darunter, in winziger Schrift: »Keine Angehörigen. Abgeholt 6:10. Hat nicht gefragt.« Die letzte Karte ist noch ohne Punkt. Darauf steht: »Bett neun«.", "do": ["set:kartei_gelesen", "quest:sh_garten:2", "xp:90"], "a": [{"t": "Die Schublade leise schließen.", "zu": ""}]},
	"nochmal": {"t": "Du brauchst sie nicht noch einmal zu öffnen. Du weißt die Uhrzeit auswendig. 6:10.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"danach": {"t": "Die unterste Schublade steht offen und ist leer. Auf dem Boden liegt ein einzelner roter Stift, zerbrochen.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"sh_becken": {
	"erst": {"t": "Ein Steinbecken voller Wasser. Darin liegen Hände, metallene, dutzende, die Finger nach oben. Sie bewegen sich nicht, aber bei Wind sieht es aus, als würden sie winken. Am Rand steht: LEG AB, WAS DICH HÄLT.", "a": [
		{"t": "Die eigene Hand hineinhalten.", "zu": "hand"}, {"t": "Zurückwinken.", "zu": ""}]},
	"hand": {"t": "Das Wasser ist wärmer als die Luft. Eine der Hände schließt sich um deine, ganz leicht, ein Rest Strom vielleicht. Dann lässt sie los.", "do": ["einmal:becken_hand:xp:30"], "a": [{"t": "Abtrocknen.", "zu": ""}]}},
"sh_tisch": {
	"erst": {"t": "Ein weißer Tisch, drei Metallarme, sehr feines Werkzeug. Alles hat seinen Platz. In einer Schale liegt ein einzelner Knopf. Daneben ein Zettel: »Bett 4, heute dreimal zugemacht!!«", "a": [
		{"t": "Vom Werkzeug lernen.", "wenn": ["!tisch_gelernt"], "zu": "lernen"}, {"t": "Weitergehen.", "zu": ""}]},
	"lernen": {"t": "Du legst jedes Werkzeug einmal in die Hand. Danach weißt du mehr darüber, wie ein Mensch zusammengehalten wird, als dir lieb ist.", "do": ["set:tisch_gelernt", "fert:heilen:6", "xp:40"], "a": [{"t": "Alles zurücklegen, genau so.", "zu": ""}]}},
"sh_bild": {
	"erst": {"t": "Papier auf dem Boden, vier Töpfe Farbe. Ein Mann von hinten, auf dem Weg irgendwohin. Wo die Arme wären, ist das Papier leer, und die Leere leuchtet.", "a": [{"t": "Leise weitergehen.", "zu": ""}]},
	"nehmen": {"t": "Der Mann von hinten. Es ist trocken. Tao schaut sehr konzentriert auf einen Bambus.", "a": [
		{"t": "Zusammenrollen und einstecken.", "zu": "genommen"}, {"t": "Noch nicht.", "zu": ""}]},
	"genommen": {"t": "Du gehst. Du drehst dich nicht um. Hinter dir sagt jemand sehr leise: »Mist. Na gut.«", "do": ["gib:bildrolle:1"], "a": [{"t": "(Nicht umdrehen.)", "zu": ""}]},
	"weg": {"t": "Ein heller Fleck im Gras, rechteckig. Tao hat schon ein neues Blatt hingelegt. Es ist noch leer.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"neu": {"t": "Zwei Bilder. Das eine ist ein Fluss, in dem man das Wasser hört. Das andere ist vermutlich ein Vogel.", "a": [{"t": "Vermutlich.", "zu": ""}]}}}
