extends RefCounted
## Die Abwrackwerft: Im Rumpf des letzten Tankers klopft jemand
const FIGUREN := {
	"farhan": {"n": "Farhan Sheikh", "u": "Vorarbeiter der Abwracker", "wer": true, "bild": "farhan_5", "por": "farhan", "grp": "mumbai", "mut": 75, "hp": 60, "ap": 7, "waffe": "axt", "s": [9, 15], "wap": 4, "rw": 1, "fert": 62, "aus": 4, "rs": 2, "flink": 4, "xp": 45, "ton": "blech", "beute": [["axt", 1, 1]]},
	"vasanti": {"n": "Vasanti", "u": "Köchin, zuletzt auf der Samudra", "wer": true, "bild": "vasanti_0", "por": "vasanti", "grp": "mumbai", "mut": 95, "hp": 30, "ap": 6, "s": [4, 9], "wap": 3, "rw": 1, "fert": 50, "aus": 3, "rs": 0, "flink": 3, "xp": 15, "beute": [["tee", 1, 1]]},
	"abwracker": {"n": "Abwracker", "u": "Sechzig Mann, ein Schiff", "bild": "arbeiter_0", "por": "arbeiter", "grp": "mumbai", "bummelt": true, "mut": 45, "hp": 40, "ap": 7, "s": [4, 9], "wap": 3, "rw": 1, "fert": 52, "aus": 4, "rs": 1, "flink": 4, "xp": 15, "beute": [["schrott", 1, .7]]},
	"aufseher": {"n": "Aufseher", "u": "Raos Leute, zählen Stunden", "bild": "kabelwolf_2", "por": "kabelwolf", "grp": "werftwache", "feind": ["werftwache_feind"], "mut": 60, "hp": 46, "ap": 7, "waffe": "haken", "s": [8, 14], "wap": 3, "rw": 2, "fert": 64, "aus": 8, "rs": 2, "flink": 5, "xp": 80, "ton": "blitz", "beute": [["schrott", 1, .6], ["tang", 1, .5]]},
}
const DINGE := {"zum_werft": "Zur Abwrackwerft"}
const VIERTEL := {"mumbai_werft": {"n": "Darukhana, Abwrackwerft", "u": "Hier gehen Schiffe zu Fuß an Land", "musik": "mumbai", "sonne": Color(1.03, .98, .97), "schatten": Color(.80, .75, .82),
	"BESETZUNG": {"p1": "farhan", "p4": "abwracker", "p5": "abwracker", "p6": "abwracker", "g3": "abwracker", "g4": "abwracker", "g1": "aufseher", "g2": "aufseher", "p3": "aufseher"},
	"DINGE": {"klappe": "Zugeschweißte Luke", "winde": "Die große Winde", "tafel": "Lohntafel", "dosen": "Sechs Dosen für sechzig Mann", "zum_haupt": "Zur Bootsstadt"}}}
const GAST := {"mumbai_werft": {"p2": ["vasanti", ["vasanti_draussen"]]}}
const DIALOGDINGE := {"klappe": "mu_klappe", "winde": "mu_winde", "tafel": "mu_tafel", "dosen": "mu_dosen"}
const WICHTIG := {"klappe": ["quest:mu_klopfen:1"], "tafel": ["quest:mu_klopfen:1", "!tafel_gelesen"]}
const HINWEISE := {}
const FORT := {"mumbai_werft/aufseher": ["werft_frei"]}
const SPRUECHE := {
	"abwracker": [[["werft_streik"], "»Tag vier vom Streik. Halb eins kommt die Dose. Ich habe noch nie so pünktlich nichts getan.«"], [["werft_erlass"], "»Null. Da steht null. Ich habe meinen Sohn geweckt, damit er es mir vorliest.«"], "»Ein Schiff ist in sechzig Tagen weg. Ein Mann in sechzig Jahren. Meistens schneller.«", "»Hörst du es auch? Drei kurz, Pause, drei kurz. Die Aufseher sagen, das ist das Metall.«", "»Ich habe mal eine ganze Kapelle zersägt. Kreuzfahrtschiff. Ich habe vorher angeklopft.«"],
	"aufseher": [[["!werft_frei"], "»Es klopft nicht. Es knackt. Schreib auf: Es knackt.«"], [["!werft_frei"], "»Wer redet, schneidet nicht. Wer nicht schneidet, schuldet.«"]],
	"bootsfrau": [[["!farhan_getroffen"], "»In Darukhana klopft ein Schiff. Von innen. Durch das grüne Tor, wenn du dich traust.«"], [["werft_erlass"], "»Rao hat seine Mutter wieder. Er isst jetzt zu Mittag im Sitzen. Man hat ihn lächeln sehen, es war ihm peinlich.«"]]}
const KISTEN := {
	"mumbai_werft/kiste_a": {"n": "Seemannskiste", "drin": [["buch_mu", 1], ["tee", 1]]},
	"mumbai_werft/kiste_b": {"n": "Werkzeug der Aufseher", "schloss": 55, "drin": [["beil2", 1]], "geld": 50},
	"mumbai_werft/kiste_c": {"n": "Fundsachen aus elf Schiffen", "drin": [["muenze", 3], ["schrott", 2]]}}
const NEBEN := {"mu_klopfen": ["Drei kurz", {
	1: "In der Abwrackwerft von Mumbai soll heute der Tanker Samudra zerschnitten werden. Aus dem Rumpf klopft es. Die Aufseher sagen, es sei das Metall. Vorarbeiter Farhan weiß es besser, aber seine sechzig Leute stehen bei Rao in der Kreide und bekommen nur Geld, wenn das Schiff bis morgen weg ist.",
	2: "Im Rumpf verstecken sich zwölf Leute, die ihre Schulden bei Rao nicht zahlen konnten, und eine alte Köchin namens Vasanti. Man könnte sie nachts wegbringen, die Aufseher verjagen oder die ganze Werft zum Streik bringen, wenn jemand sechzig Leute satt macht. Und Vasanti hat etwas an sich, das dir bekannt vorkommt.",
	9: "Es klopft nicht mehr."}]}
const NEBEN_PERSON := {"mu_klopfen": "farhan"}
const SIEG := {"werftwache": ["set:werft_frei", "xp:150", "ruf:4"]}
const TATEN := {
	"mu_streik": {"t": "In Mumbai haben sechzig Abwracker die Arbeit hingelegt, und fünftausend Boten haben ihnen das Mittagessen gebracht.", "s": "»Gestreikt! In Darukhana! Und um halb eins kamen die Dosen, jeden Tag! Meine Schwester trägt da mit.«", "w": 7},
	"mu_mutter": {"t": "In Mumbai hat Vikram Rao alle Schulden gestrichen. Seine Mutter stand daneben.", "s": "»Stimmt das mit Rao? Dass die Alte ihn am Ohr gezogen hat? Vor allen? Sag, dass das stimmt.«", "w": 9},
	"mu_nacht": {"t": "In Mumbai sind dreizehn Leute aus einem Schiff verschwunden, in der Nacht bevor es zersägt wurde.", "s": "»Dreizehn Leute, ein Netzboot, kein Mond. Meera sagt, sie war im Bett. Meera schläft nie.«", "w": 4},
	"mu_verrat": {"t": "In Mumbai hast du dreizehn Leute aus ihrem Versteck geholt und den Aufsehern übergeben.", "s": "»Die Köchin hat geklopft, weil sie dachte, du hilfst. Das erzählt man sich. Mehr muss man nicht erzählen.«", "w": -14}}
const MEINUNG := {
	"mu_streik": {"kira": [2, "Sechzig Mann, die Arme verschränkt. Ich hätte gern ein Foto gehabt."], "zehn": [2, "SIE HABEN AUFGEHÖRT, UND NIEMAND WURDE ABGESCHALTET."], "pip": [1, "Als Arbeitgeber bin ich entsetzt. Als Mensch habe ich mitgesungen."]},
	"mu_mutter": {"kira": [3, "Der ganze Strombaron, zack, sieben Jahre alt. Ich bezahle Eintritt, wenn das noch mal kommt."], "zehn": [2, "ER HAT SICH DIE HÄNDE GEWASCHEN, BEVOR ER SICH SETZTE."], "pip": [2, "Gegen Mütter gibt es keine Zölle. Hab ich probiert."]},
	"mu_nacht": {"kira": [2, "Kein Laut. Nur einer musste niesen, und das war ich."], "pip": [1, "Dreizehn Leute geschmuggelt, und keiner hat Schmiergeld verlangt. Diese Stadt macht mich fertig."]},
	"mu_verrat": {"kira": [-6, "Sie haben GEKLOPFT. … Fass mich gerade nicht an."], "zehn": [-6, "ICH HABE DIE LUKE GEÖFFNET. SIE HABEN MIR GEDANKT."], "pip": [-4, "Das ist eine Tür, durch die man nicht wieder zurückkommt, mein Freund. Ich weiß, wovon ich rede."]}}
const NACHKLANG := [
	[["werft_erlass"], "In Darukhana steht der Name Rao jetzt über einer Kantine. Es gibt hundertelf Gerichte. In keinem sind Zwiebeln, und niemand fragt, warum der Wirt sich jedes Mal die Hände wäscht."],
	[["werft_streik"], "Die Samudra liegt noch in Darukhana. Auf dem Vordeck trocknet Wäsche. Sie haben sie nicht zerschnitten, sie sind eingezogen."],
	[["werft_nacht"], "Von der Samudra ist ein Anker übrig. Draußen vor der Bootsstadt wohnen seit einer Weile dreizehn Leute mehr. Man hat sie nicht gezählt, man hat nur mehr gekocht."],
	[["werft_verrat"], "In Darukhana klopft es manchmal noch. Die Abwracker hören dann kurz auf und machen dann weiter. Es ist nur das Metall."]]
const START := {
	"farhan": [[["werft_verrat"], "verrat"], [["werft_fertig"], "danach"], [["farhan_getroffen"], "wieder"]],
	"vasanti": [[["werft_erlass"], "danach_rao"], [["werft_fertig"], "danach"]],
	"mu_klappe": [[["werft_fertig"], "leer"], [["klappe_kontakt"], "wieder"]],
	"mu_tafel": [[["werft_erlass"], "null"], [["tafel_gelesen"], "danach"]],
	"mu_winde": [[["werft_fertig"], "danach"]],
	"mu_dosen": [[["werft_streik"], "voll"]]}
const FRAGEN := {
	"anaya": {"an": {
		"wieder": [{"t": "Sechzig Abwracker wollen streiken. Sie haben Hunger.", "wenn": ["farhan_streik", "!anaya_dosen"], "zu": "streik"}],
		"frei": [{"t": "Sechzig Abwracker wollen streiken. Sie haben Hunger.", "wenn": ["farhan_streik", "!anaya_dosen"], "zu": "streik"}],
		"danach": [{"t": "Sechzig Abwracker wollen streiken. Sie haben Hunger.", "wenn": ["farhan_streik", "!anaya_dosen"], "zu": "streik"}]},
		"neu": {
			"streik": {"t": "In Darukhana? Gegen Rao? Sechzig Portionen am Tag, wer zahlt das?", "a": [
				{"t": "Niemand. Jede Köchin tut einen Löffel mehr in jede dritte Dose. Dann sind es sechzig.", "probe": ["kopf", 7], "zu": "streik_ja", "nein": "streik_nein"},
				{"t": "Ein Fehler auf sechs Millionen. Und wenn es morgens in Darukhana klopft und keiner macht auf, dann ist das einer.", "probe": ["reden", 50], "zu": "streik_ja", "nein": "streik_nein"},
				{"t": "Ich. Für den Anfang. (120 Watt)", "wenn": ["geld:120"], "zu": "streik_geld"},
				{"t": "Schon gut.", "zu": ""}]},
			"streik_nein": {"t": "Schön gesagt. Schön macht nicht satt. Komm wieder, wenn du gerechnet hast.", "a": [{"t": "Ich rechne.", "zu": ""}]},
			"streik_geld": {"t": "Hundertzwanzig. Das reicht zwei Tage. Bis dahin schäme ich mich so, dass wir es umsonst machen.", "do": ["geld:-120", "set:anaya_dosen", "xp:70"], "a": [{"t": "Danke, Anaya.", "zu": ""}]},
			"streik_ja": {"t": "… Ein Löffel mehr. In jede dritte. Das merkt keiner, und alle wissen es. Gut. Halb eins. Sag Farhan, wenn seine Leute die leeren Dosen nicht spülen, ist der Streik vorbei.", "do": ["set:anaya_dosen", "xp:120"], "a": [{"t": "Ich richte es aus.", "zu": ""}]}}},
	"rao": {"an": {
		"wieder": [{"t": "Ihre Mutter lässt fragen, ob Sie ordentlich essen.", "wenn": ["vasanti_mutter", "!werft_fertig"], "zu": "mutter"}],
		"danach": [{"t": "Ihre Mutter lässt fragen, ob Sie ordentlich essen.", "wenn": ["vasanti_mutter", "!werft_fertig"], "zu": "mutter"}]},
		"neu": {
			"mutter": {"t": "Meine Mutter ist seit neun Jahren … Wer hat Ihnen das gesagt? Wer hat Ihnen gesagt, dass sie das immer gefragt hat?", "a": [
				{"t": "Sie sitzt im Rumpf der Samudra. Mit zwölf Leuten, die Ihnen Geld schulden.", "zu": "mutter2"}]},
			"mutter2": {"t": "Im … in dem Schiff? Das heute? DAS HEUTE ZERSCHNITTEN WIRD? HALT! ALLES ANHALTEN! STROM AUS! … Warum ist sie nicht zu mir gekommen?", "a": [
				{"t": "Weil sie sich vor den Leuten versteckt, die Sie schicken.", "zu": "mutter3"}]},
			"mutter3": {"t": "Eine Stunde später steht Vikram Rao in Darukhana im Schlamm, mit sauberen Händen. Vasanti klettert aus der Luke, sieht ihn von oben bis unten an und sagt: »Dünn.« Dann zeigt sie auf die Lohntafel. Er wischt sie ab. Selbst. Mit dem Ärmel seines guten Anzugs. Alle sechzig Zeilen, und dann noch zwölf.", "do": ["set:werft_erlass", "set:werft_frei", "set:werft_fertig", "set:vasanti_draussen", "quest:mu_klopfen:9", "tat:mu_mutter", "ruf:16", "xp:380"], "a": [{"t": "(Leise Platz machen.)", "zu": ""}]}}},
	"meera": {"an": {
		"satt": [{"t": "Passen dreizehn Leute in dein Netzboot?", "wenn": ["quest:mu_klopfen:2", "!meera_boot"], "zu": "boot"}],
		"erst": [{"t": "Passen dreizehn Leute in dein Netzboot?", "wenn": ["quest:mu_klopfen:2", "!meera_boot"], "zu": "boot"}]},
		"neu": {"boot": {"t": "Fische oder Leute? Leute. Hm. Unter die Netze passen dreizehn, wenn sie sich mögen. Und danach riechen sie eine Woche. Heute Nacht ist kein Mond. Sag ihnen, sie sollen leise Schuhe anziehen.", "do": ["set:meera_boot", "xp:60"], "a": [{"t": "Danke, Meera.", "zu": ""}]}}}}
const D := {
"farhan": {
	"erst": {"t": "Kopf runter, da oben fliegt gleich was. … So. Sheikh, Vorarbeiter. Das war ein Schornstein. Bis morgen früh ist das hier kein Schiff mehr, sondern achttausend Tonnen in handlichen Stücken. Wenn du etwas daraus willst, sag es jetzt.", "do": ["set:farhan_getroffen", "quest:mu_klopfen:1"], "a": [
		{"t": "Was klopft da?", "zu": "klopft"},
		{"t": "Warum die Eile?", "zu": "eile"},
		{"t": "Ich halte den Kopf unten.", "zu": ""}]},
	"klopft": {"t": "Das Metall. … Das sage ich, wenn die Herren mit den gelben Lampen in der Nähe sind. Drei kurz, Pause, drei kurz. Metall kann nicht bis drei zählen. Aber wenn ich das laut sage, steht die Winde still, und wenn die Winde stillsteht, zahlen sechzig Mann Strafe für Stillstand.", "a": [
		{"t": "An wen?", "zu": "eile"}, {"t": "Ich sehe nach.", "zu": ""}]},
	"eile": {"t": "Rao. Jeder hier hat bei ihm unterschrieben. Für Schuhe, für die Fähre, für ein Fieber. Die Schulden stehen auf der Tafel, die wachsen schneller als wir schneiden. Ist das Schiff bis morgen weg, steht da bei jedem ein bisschen weniger. Ist es nicht weg, steht da mehr.", "a": [
		{"t": "Was klopft da eigentlich?", "zu": "klopft"},
		{"t": "Und wenn einfach alle aufhören?", "zu": "aufhoeren"},
		{"t": "Verstehe.", "zu": ""}]},
	"aufhoeren": {"t": "Habe ich mal gerechnet. Ohne Essen halten wir vier Tage durch, Rao hält vierzig. Es müsste uns jemand füttern. Wer füttert sechzig Mann umsonst, jeden Tag, pünktlich?", "do": ["set:farhan_streik"], "a": [
		{"t": "Ich kenne da fünftausend Leute.", "zu": ""}]},
	"wieder": {"t": "Schau nicht zur Luke. Die Lampen schauen, wohin du schaust.", "a": [
		{"t": "Da drin sind dreizehn Leute.", "wenn": ["klappe_kontakt", "!farhan_weiss"], "zu": "dreizehn"},
		{"t": "Was wäre, wenn alle aufhören?", "wenn": ["!farhan_streik"], "zu": "aufhoeren"},
		{"t": "Anaya schickt Mittagessen. Jeden Tag, halb eins.", "wenn": ["anaya_dosen"], "zu": "streik"},
		{"t": "Meera wartet mit dem Boot. Heute Nacht.", "wenn": ["meera_boot", "klappe_kontakt"], "zu": "nacht"},
		{"t": "Kannst du mich verarzten?", "zu": "flick"},
		{"t": "(Woanders hinschauen.)", "zu": ""}]},
	"flick": {"t": "Ich habe Verbandszeug für sechzig Mann und genug Übung für hundert. Halt still. Finger zählen: Sind es zehn? Glückwunsch.", "do": ["heile"], "a": [{"t": "Danke, Farhan.", "zu": ""}]},
	"dreizehn": {"t": "Dreizehn. Ich hatte gehofft, es ist einer. Einen hätte ich in einer Werkzeugkiste … Zwölf davon kenne ich vermutlich. Die Namen fehlen seit dem Monsun auf der Tafel. Ich dachte, sie seien ertrunken. Ich habe Kerzen angezündet, verdammt.", "do": ["set:farhan_weiss", "quest:mu_klopfen:2", "xp:50"], "a": [
		{"t": "Was machen wir?", "zu": "machen"}]},
	"machen": {"t": "Nachts raus, wenn du ein Boot findest, das keine Fragen stellt. Oder wir hören alle auf, wenn du Essen findest. Oder jemand erklärt den Herren mit den Lampen, dass Feierabend ist. Such es dir aus. Aber bis morgen.", "do": ["set:farhan_streik"], "a": [
		{"t": "Ich erkläre es ihnen. (Kampf)", "zu": "", "do": ["kampf:werftwache"]},
		{"t": "Ich finde etwas.", "zu": ""}]},
	"streik": {"t": "Halb eins? Heute schon? … Weißt du, wie lange keiner mehr gefragt hat, ob wir gegessen haben? MÄNNER! SCHNEIDER AUS! … Hört ihr das? Das ist Stille. Die hatten wir hier noch nie.", "a": [
		{"t": "Macht die Luke auf.", "zu": "streik2"}]},
	"streik2": {"t": "Sechzig Mann stehen im Schlamm, die Arme verschränkt. Die Aufseher schreien erst, dann telefonieren sie, dann setzen sie sich hin. Um halb eins kommt eine lange Reihe Boten über den Damm, jeder mit einer Dose auf dem Kopf. Farhan schneidet die Luke auf, ganz vorsichtig, und reicht als Erstes eine Dose hinein.", "do": ["set:werft_streik", "set:werft_fertig", "set:werft_frei", "set:vasanti_draussen", "quest:mu_klopfen:9", "tat:mu_streik", "ruf:14", "xp:340"], "a": [{"t": "(Guten Appetit.)", "zu": ""}]},
	"nacht": {"t": "Heute Nacht. Ich fange um zwei an der Winde an zu singen. Falsch und laut. Solange ich singe, hört keiner die Luke. Mein Repertoire reicht für zwanzig Minuten. Du musst sie führen.", "a": [
		{"t": "(Dreizehn Leute im Dunkeln durch die Werft führen.)", "probe": ["schleichen", 48], "zu": "nacht2", "nein": "nacht_nein"},
		{"t": "Noch nicht.", "zu": ""}]},
	"nacht_nein": {"t": "Einer tritt auf ein Blech. Eine gelbe Lampe schwenkt herum. Alle zurück in den Rumpf, alle, schnell. »Metall«, ruft Farhan. »Nur das Metall!« Morgen Nacht, wenn es ein Morgen gibt.", "do": ["zeit:12"], "a": [{"t": "Noch mal, leiser.", "zu": ""}]},
	"nacht2": {"t": "Farhan singt. Es ist schlimmer, als er versprochen hat. Unter der dritten Strophe gehen dreizehn Leute barfuß durch den Schlamm, einer hinter dem anderen, jeder die Hand auf der Schulter des Vordermanns. Am Ende geht eine alte Frau, die einen Kochtopf trägt. Am Morgen zerschneiden sie ein leeres Schiff.", "do": ["set:werft_nacht", "set:werft_fertig", "quest:mu_klopfen:9", "tat:mu_nacht", "ruf:8", "xp:260", "zeit:8"], "a": [{"t": "(Dem Boot nachsehen.)", "zu": ""}]},
	"danach": {"t": "Ich habe heute geschlafen, bis es hell war. Also, bis es weniger dunkel war. Das hatte ich zuletzt als Junge.", "a": [
		{"t": "Kannst du mich verarzten?", "zu": "flick"}, {"t": "Schlaf weiter.", "zu": ""}]},
	"verrat": {"t": "Du bekommst hier nichts. Kein Verband, kein Wort. Das Schiff ist weg, auf der Tafel steht ein bisschen weniger. Meine Leute haben nicht gejubelt.", "a": [{"t": "(Gehen.)", "zu": ""}]}},
"vasanti": {
	"erst": {"t": "Du bist also die Stimme von draußen. Ich hatte dich mir größer vorgestellt und besser genährt.", "a": [{"t": "Guten Tag, Vasanti.", "zu": ""}]},
	"danach": {"t": "Sechzig Leute, und keiner von ihnen kann Reis kochen. Ich habe zu tun. Setz dich, iss, steh nicht im Dampf.", "do": ["einmal:vasanti_essen:gib:tee:2"], "a": [{"t": "Keine Zwiebeln?", "zu": "zwiebeln"}, {"t": "Danke.", "zu": ""}]},
	"zwiebeln": {"t": "In meiner Küche nie. Mein Junge hat davon immer geweint. Beim Essen, nicht beim Schneiden! So ein Kind war das.", "a": [{"t": "(Essen.)", "zu": ""}]},
	"danach_rao": {"t": "Er kommt jetzt jeden Tag um halb eins. Er sagt, geschäftlich. Er bringt seinen eigenen Löffel mit. Weißt du, was er mich gefragt hat? Ob ich böse bin. Neun Jahre, und dann fragt er, ob ich böse bin!", "do": ["einmal:vasanti_essen:gib:tee:2"], "a": [{"t": "Sind Sie es?", "zu": "boese"}]},
	"boese": {"t": "Furchtbar. Ich sage es ihm jeden Tag. Er isst dann immer zwei Portionen.", "a": [{"t": "(Auch zwei Portionen essen.)", "zu": ""}]}},
"mu_klappe": {
	"erst": {"t": "Eine runde Luke, frisch zugeschweißt. Du legst die Hand darauf. Drei kurz, Pause, drei kurz. Dann nichts, als würde auf der anderen Seite jemand ebenfalls die Hand darauflegen.", "do": ["quest:mu_klopfen:1"], "a": [
		{"t": "Zurückklopfen. Drei kurz.", "zu": "klopfen"},
		{"t": "Weitergehen.", "zu": ""}]},
	"klopfen": {"t": "Stille. Dann eine Stimme, gedämpft und sehr ungeduldig: »Na endlich. Ich klopfe seit gestern. Bist du von denen mit den Lampen, oder hast du Manieren?«", "do": ["set:klappe_kontakt", "xp:60"], "a": [
		{"t": "Ich habe Manieren. Wer sind Sie?", "zu": "wer"},
		{"t": "Ich bin nicht von denen.", "zu": "wer"}]},
	"wer": {"t": "»Vasanti. Ich war hier Köchin, bis das Schiff auf Grund lief. Bei mir sind zwölf Leute, die bei einem gewissen Herrn Schulden haben und keine Lust mehr. Wir haben Wasser, wir haben Reis, und seit heute früh haben wir einen Schneidbrenner über dem Kopf. Es wäre nett, wenn den jemand ausmacht.«", "do": ["quest:mu_klopfen:2"], "a": [
		{"t": "Bei Rao, meinen Sie?", "zu": "rao"},
		{"t": "Ich finde einen Weg.", "zu": ""}]},
	"rao": {"t": "Eine lange Pause. »Den Namen kenne ich«, sagt die Stimme dann, anders als vorher. »Isst er ordentlich?«", "a": [
		{"t": "Warme Dose, viel Butter, auf dem Boden ein Zettel: KEINE ZWIEBELN!!!", "wenn": ["rao_satt"], "zu": "mutter"},
		{"t": "Ich habe ein Kochbuch gefunden. »Kochen ohne Zwiebeln, von V. Rao«.", "wenn": ["hat:buch_mu:1"], "zu": "mutter"},
		{"t": "Ich habe Ihr Kochbuch gelesen. Es steht jetzt in Alexandria.", "wenn": ["bib_mu"], "zu": "mutter"},
		{"t": "Sie fragen wie eine Mutter.", "probe": ["stimme", 7], "zu": "mutter", "nein": "rao_nein"},
		{"t": "Keine Ahnung.", "zu": ""}]},
	"rao_nein": {"t": "»Ich frage wie eine Köchin«, sagt sie. Aber sie hat einen Moment zu lang gewartet.", "a": [{"t": "Wie Sie meinen.", "zu": ""}]},
	"mutter": {"t": "»… Vikram. Ja. Er war ein weicher Junge. Dann kam das Wasser, und er hat beschlossen, nie wieder derjenige zu sein, der friert. Ich habe ihm vor neun Jahren gesagt, dass ich so ein Geld nicht esse, und bin gegangen. Er denkt, ich sei tot. Sag es ihm nicht. … Oder sag ihm, ich frage, ob er ordentlich isst. Dann weiß er es.«", "do": ["set:vasanti_mutter", "xp:120"], "a": [{"t": "Das frage ich ihn.", "zu": ""}]},
	"wieder": {"t": "»Und? Ich will nicht drängeln. Doch. Ich will drängeln.«", "a": [
		{"t": "Kennen Sie einen Herrn Rao?", "wenn": ["!vasanti_mutter"], "zu": "rao"},
		{"t": "Die Aufseher sind weg. Farhan, mach auf!", "wenn": ["werft_frei"], "zu": "auf"},
		{"t": "(Den Aufsehern ein Zeichen geben. Dreizehn Leute sind hundertfünfzig Watt wert.)", "zu": "verrat"},
		{"t": "Ich arbeite daran.", "zu": ""}]},
	"auf": {"t": "Der Schneidbrenner malt einen Kreis, und der Deckel fällt in den Schlamm. Einer nach dem anderen klettert heraus und blinzelt in das Grau, als wäre es grell. Vasanti kommt zuletzt, mit dem Topf. »Es riecht nach Chai«, sagt sie streng. »Mit zu wenig Kardamom.« Das Schiff wird erst eine Woche später zerschnitten. Bis dahin schläft darin, wer will.", "do": ["set:werft_nacht", "set:werft_fertig", "set:vasanti_draussen", "quest:mu_klopfen:9", "tat:mu_nacht", "ruf:9", "xp:240"], "a": [{"t": "(Den Topf abnehmen.)", "zu": ""}]},
	"verrat": {"t": "Du hebst die Hand. Zwei gelbe Lampen drehen sich zu dir. Hinter der Luke fragt die Stimme: »Was war das? Ist jemand gekommen?« Du könntest noch etwas sagen.", "a": [
		{"t": "»Ja. Jemand ist gekommen.«", "zu": "verrat2"}, {"t": "(Die Hand herunternehmen.)", "zu": ""}]},
	"verrat2": {"t": "Sie holen sie einzeln heraus. Die alte Frau trägt einen Kochtopf und lässt ihn nicht los. Sie sucht mit den Augen nach dem, zu dem die Stimme gehört. Sie findet dich. Sie nickt dir sogar zu, weil sie Manieren hat.", "do": ["set:werft_verrat", "set:werft_fertig", "quest:mu_klopfen:9", "tat:mu_verrat", "ruf:-18", "geld:150", "xp:60"], "a": [{"t": "(Das Geld zählen.)", "zu": ""}]},
	"leer": {"t": "Ein rundes Loch, darin ein leerer Raum mit dreizehn Schlafplätzen. An der Wand stehen Striche. Jemand hat sie immer zu dritt gemacht.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"mu_tafel": {
	"erst": {"t": "Sechzig Namen, sechzig Zahlen. Hinter jedem Namen steht, wofür: Schuhe. Fähre. Fieber. Fieber. Beerdigung. Die Zahlen sind mit Kreide geschrieben, aber die Kreide ist wetterfest.", "a": [
		{"t": "Nachrechnen.", "probe": ["handeln", 36], "zu": "rechnen", "nein": "rechnen_nein"}, {"t": "Weitergehen.", "zu": ""}]},
	"rechnen_nein": {"t": "Es stimmt alles, irgendwie. Das ist das Unheimliche.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"rechnen": {"t": "Du rechnest drei Zeilen nach. Bei einem Mann namens Iqbal haben sich ein Paar Schuhe in elf Jahren in ein halbes Haus verwandelt. Zwölf Namen sind durchgestrichen, mit dem Vermerk: »verschwunden, offen«. Verschwunden ist offenbar kein Grund.", "do": ["set:tafel_gelesen", "xp:60"], "a": [{"t": "Farhan darauf ansprechen.", "zu": ""}]},
	"danach": {"t": "Heute steht bei Iqbal wieder etwas mehr.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"null": {"t": "Die Tafel ist sauber gewischt. In der Ecke steht klein, in einer sehr ordentlichen Handschrift: »Wer Hunger hat, sagt Bescheid. V. R.«", "a": [{"t": "Welcher V. R.?", "zu": ""}]}},
"mu_winde": {
	"erst": {"t": "Eine Winde, die einen Tanker an Land ziehen kann. Das Seil ist armdick und stramm wie eine Saite. Am anderen Ende hängt die Samudra, und in der Samudra klopft es.", "a": [
		{"t": "Einen Zahn aus dem Getriebe nehmen.", "probe": ["mechanik", 44], "zu": "zahn", "nein": "nein"}, {"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Du nimmst etwas heraus. Es war nur Dreck.", "a": [{"t": "Dreck zurücklegen.", "zu": ""}]},
	"zahn": {"t": "Ein kleines Stück Stahl in deiner Hand, und achttausend Tonnen bewegen sich nicht mehr. Der Aufseher flucht, tritt dagegen und humpelt davon. Das verschafft allen ein paar Stunden.", "do": ["einmal:winde_zahn:xp:80"], "a": [{"t": "Einstecken.", "zu": ""}]},
	"danach": {"t": "Die Winde ist still. In der Trommel nistet ein Vogel, den hier noch keiner gesehen hat.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"mu_dosen": {
	"erst": {"t": "Sechs Blechdosen für sechzig Mann. Der Reis darin ist abgezählt. Auf einem Deckel steht: »Ich hatte heute schon. Farhan.« Du glaubst es ihm nicht.", "a": [
		{"t": "Etwas dazulegen. (1 Fisch)", "wenn": ["hat:fisch:1"], "zu": "fisch"}, {"t": "Weitergehen.", "zu": ""}]},
	"fisch": {"t": "Du legst einen Fisch auf die sechste Dose. Als du dich umdrehst, ist er in zehn gleiche Teile geschnitten.", "do": ["nimm:fisch:1", "einmal:dosen_fisch:ruf:3"], "a": [{"t": "Guten Appetit.", "zu": ""}]},
	"voll": {"t": "Sechzig Dosen, sauber gespült und nach Farben gestapelt. Halb eins war gerade.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
