class_name Spree extends RefCounted
## Die Reisekarte von Berlin: was dort versteckt liegt, wer einem begegnet, und wie das Boot faehrt.

const MASSE := Vector2(3200, 1800)
const NX := 160
const NY := 90
## Pixel je Stunde auf offenem Wasser, zwischen Ruinen, ueber Land gezogen
const TEMPO := [118.0, 84.0, 46.0]
const GUERTEL := 232.0

## Lage der Schauplaetze auf der Karte und was man wissen muss, damit sie eingezeichnet sind
const LAGE := {"alex": Vector2(1970, 800), "quadriga": Vector2(1310, 935), "kuppel": Vector2(1220, 655), "oberbaum": Vector2(2510, 1230), "teufelsberg": Vector2(460, 1090)}
const WISSEN := {"alex": [[]], "quadriga": [["weiss_quadriga"], ["ab:dach:1"], ["war_quadriga"]], "kuppel": [["weiss_kuppel"], ["ab:kuppel:1"], ["war_kuppel"]], "oberbaum": [["ab:juno:1"], ["weiss_oberbaum"], ["war_oberbaum"]], "teufelsberg": [["weiss_teufelsberg"], ["ab:zaehler:2"], ["war_teufelsberg"]]}

## Fundorte: Name, Untertitel, Lage
const FUNDE := {
	"f_saeule": ["Siegessäule", "Oben steht noch jemand", Vector2(1005, 850)],
	"f_zoo": ["Zoologischer Garten", "Alle Türen offen", Vector2(850, 985)],
	"f_zahn": ["Der hohle Zahn", "Schon einmal stehen geblieben", Vector2(785, 1100)],
	"f_funkturm": ["Funkturm", "Klein, schief, unter Strom", Vector2(690, 1235)],
	"f_stadion": ["Olympiastadion", "Ein Ring voll stillem Wasser", Vector2(268, 850)],
	"f_gaso": ["Gasometer", "Ein Käfig ohne Tier", Vector2(1235, 1290)],
	"f_flugfeld": ["Tempelhofer Feld", "Gate 1 bis 4: annulliert", Vector2(1770, 1500)],
	"f_sterne": ["Planetarium am Insulaner", "Eintritt frei, Himmel innen", Vector2(1200, 1610)],
	"f_garten": ["Glashaus in Dahlem", "Es ist warm. Warum ist es warm?", Vector2(870, 1625)],
	"f_rad": ["Das Riesenrad", "Dreht sich, wenn keiner hinsieht", Vector2(2800, 1470)],
	"f_glocke": ["Taucherglocke Nummer zwei", "Jemand liest Namen vor", Vector2(1040, 985)],
	"f_ubahn": ["Bahnhof Mehringdamm", "Unter Wasser, und jemand klopft", Vector2(1640, 1235)],
	"f_flak": ["Bunker im Humboldthain", "Drei Meter Beton, eine Tür", Vector2(1560, 335)],
	"f_charite": ["Charité, Bettenhaus", "Zwanzig Stockwerke, neun davon trocken", Vector2(1475, 545)],
	"f_ring": ["Zug der Ringbahn", "Hängt seit 2049 in der Kurve", Vector2(2520, 640)],
	"f_kranich": ["Rumpf des Kranich", "Den kennst du", Vector2(2255, 1575)],
	"f_boje": ["Eine Boje", "Sie blinkt in deinem Takt", Vector2(985, 425)],
	"f_insel": ["Eine Insel aus Schuhen", "Alles linke", Vector2(3010, 1050)]}

## Begegnungen: Bedingungen, Gewicht
const EREIGNIS := {
	"e_haie": {"n": "Drei Boote ohne Licht", "u": "Dann gehen alle Lichter gleichzeitig an", "por": "hai", "bed": ["!vesna_freund", "!haie_tot"], "g": 3},
	"e_krabben": {"n": "Etwas kratzt am Rumpf", "u": "Von unten", "bed": [], "g": 3, "oft": true},
	"e_mettke": {"n": "Mettkes Kahn", "u": "An- und Verkauf, auch Gerüchte", "bed": [], "g": 3, "oft": true},
	"e_floss": {"n": "Ein Floß", "u": "Drei Kinder, ein Besen als Mast", "bed": [], "g": 2},
	"e_regen": {"n": "Silberregen", "u": "Es klingt wie Radio", "bed": [], "g": 2, "oft": true},
	"e_zaehldrohne": {"n": "Eine Drohne bleibt stehen", "u": "Genau über dir", "bed": [], "g": 2},
	"e_bus": {"n": "Licht unter Wasser", "u": "Zwei Scheinwerfer, vier Meter tief", "bed": [], "g": 2},
	"e_raeuber": {"n": "Ein Seil über dem Kanal", "u": "In Halshöhe", "por": "hai", "bed": [], "g": 3, "oft": true},
	"e_kahn": {"n": "Ein Kahn treibt quer", "u": "Der Mann darin rudert nicht mehr", "bed": [], "g": 2},
	"e_kanal9": {"n": "Kanal 9", "u": "Jemand summt", "bed": ["log_gelesen"], "g": 3},
	"e_nebel": {"n": "Weiß", "u": "In alle Richtungen", "bed": [], "g": 1},
	"e_wels": {"n": "Der alte Wels", "u": "Größer als dein Boot", "bed": [], "g": 2}}

const FIGUREN := {
	"seilmann": {"n": "Wegelagerer", "u": "Nimmt Zoll, stellt keine Quittung aus", "bild": "hai_5", "por": "hai", "grp": "beute", "feind": ["beute_feind"], "mut": 58, "hp": 30, "ap": 7, "waffe": "axt", "s": [6, 11], "wap": 4, "rw": 1, "fert": 57, "aus": 4, "rs": 1, "flink": 4, "xp": 50, "ton": "blech", "beute": [["keramik", 2, .7], ["schrott", 1, .6], ["tang", 1, .4]]},
	"seilfrau": {"n": "Wegelagererin", "u": "Hält das andere Ende vom Seil", "bild": "schuetze_7", "por": "schuetze", "grp": "beute", "feind": ["beute_feind"], "mut": 54, "hp": 25, "ap": 7, "waffe": "nagler", "s": [4, 8], "wap": 3, "rw": 9, "fert": 57, "aus": 7, "rs": 0, "flink": 5, "xp": 50, "ton": "nagler", "beute": [["naegel", 12, 1], ["schaltung", 1, .6], ["zelle", 1, .5]]},
	"mettke": {"n": "Frau Mettke", "u": "An- und Verkauf", "por": "", "bild": "frau_0", "grp": "see"}}
const BESATZUNG := {"seil": {"p2": "seilmann", "p5": "seilmann", "g1": "seilfrau"}, "krabben": {"p1": "krabbe", "p5": "krabbe", "g2": "krabbe"}}
const LADEN := {"mettke": [["draht", 10], ["gewebe", 8], ["zelle", 6], ["keramik", 6], ["schaltung", 5], ["naegel", 40], ["tang", 4], ["wasser", 4]]}

const D := {
	"f_saeule": {
		"erst": {"t": "Siebenundsechzig Meter Säule, die Hälfte davon unter Wasser. Oben steht eine goldene Frau und hält einen Kranz in den Himmel, als wollte sie ihn einhängen. Auf ihrer Schulter hat ein Vogel genistet. Das Nest ist leer. Es ist aus Draht.", "a": [
			{"t": "Hinaufklettern.", "probe": ["flink", 6], "zu": "oben", "nein": "rutsch"}, {"t": "Die Wendeltreppe nehmen, durchs Wasser.", "zu": "treppe"}, {"t": "Das Nest in Ruhe lassen. Weiter.", "zu": ""}]},
		"rutsch": {"t": "Gold ist glatt. Das steht in keinem Handbuch, weil in Tiefhall niemand auf Gold klettert.", "a": [{"t": "Dann eben die Treppe.", "zu": "treppe"}]},
		"treppe": {"t": "Zweihundertfünfundachtzig Stufen, die ersten hundert schwimmend. An der Wand haben Leute ihre Namen eingeritzt, und jeder Name hat ein Datum. Das letzte ist der Tag vor dem Einschlag. Da war das Wetter offenbar gut.", "do": ["einmal:f_s1:xp:30"], "a": [{"t": "Weiter hinauf.", "zu": "oben"}]},
		"oben": {"t": "Von hier siehst du alles: die Kugel am Alex, die violette Kuppel, weit im Westen einen Hügel mit weißen Pilzen. Du zeichnest es ab, so gut es geht. Dann nimmst du das Nest auseinander. Die goldene Frau sagt nichts dazu.", "do": ["set:fund_f_saeule", "sicht:1005:850:620", "set:weiss_kuppel", "set:weiss_quadriga", "gib:draht:5", "xp:60"], "a": [{"t": "(Noch einen Moment bleiben.)", "zu": ""}]}},
	"f_zoo": {
		"erst": {"t": "Ein Elefant aus Stein bewacht ein Tor, hinter dem nichts mehr zu bewachen ist. Alle Gehege stehen offen. An der letzten Tür hängt ein laminiertes Blatt: »Wir haben sie rausgelassen. Es schien uns das Mindeste. Die Pfleger.«", "a": [
			{"t": "Im Futterhaus suchen.", "zu": "futter"}, {"t": "In den Bärengraben steigen. Da glitzert etwas.", "probe": ["kraft", 6], "zu": "graben", "nein": "steil"}, {"t": "Das Blatt hängen lassen und gehen.", "zu": ""}]},
		"steil": {"t": "Der Graben ist gebaut, damit ein Bär nicht herauskommt. Das hat man gründlich gemacht.", "a": [{"t": "Im Futterhaus suchen.", "zu": "futter"}]},
		"futter": {"t": "Leere Säcke, eine Waage, ein Kalender. In einer Kiste mit der Aufschrift »Spielzeug, Schimpansen« liegt ein Stoffhase. Er hat nur noch ein Auge, und das schaut sehr geduldig.", "do": ["set:fund_f_zoo", "tove:t_hase", "gib:gewebe:4"], "a": [{"t": "Komm, du.", "zu": ""}]},
		"graben": {"t": "Unten liegt eine Schiffsladung Schutzplatten, noch verschnürt. Irgendwer wollte hier einziehen und ist dann nicht gekommen. Auf dem Rückweg findest du im Futterhaus einen Stoffhasen. Du weißt sofort, für wen.", "do": ["set:fund_f_zoo", "gib:keramik:5", "gib:gewebe:2", "tove:t_hase"], "a": [{"t": "Komm, du.", "zu": ""}]}},
	"f_zahn": {
		"erst": {"t": "Ein abgebrochener Kirchturm. Er war schon vor dem Einschlag abgebrochen, die Leute hatten ihn absichtlich so gelassen, zur Erinnerung. Der Meteorit hat ihn nicht einmal angesehen.", "a": [
			{"t": "Die Glocke läuten.", "zu": "glocke"}, {"t": "Durch die Risse einsteigen.", "zu": "innen"}, {"t": "Weiter.", "zu": ""}]},
		"glocke": {"t": "Ein Ton, tief und ein bisschen beleidigt. Er rollt über das Wasser. Nach einer Weile antwortet irgendwo eine zweite Glocke, und dann, sehr weit weg, eine dritte. Du hattest gedacht, da draußen sei niemand.", "do": ["einmal:f_z1:xp:60", "sicht:785:1100:420"], "a": [{"t": "Durch die Risse einsteigen.", "zu": "innen"}]},
		"innen": {"t": "Mosaik an der Decke, Kerzen auf dem Boden, frisch. In einer Nische liegt ein Stapel gefalteter Filtermasken mit einem Zettel: »Nimm, was du brauchst. Lass, was du kannst.«", "a": [
			{"t": "Drei nehmen und zwanzig Watt dalassen.", "wenn": ["geld:20"], "zu": "gut", "do": ["geld:-20"]}, {"t": "Drei nehmen.", "zu": "drei"}, {"t": "Alle nehmen.", "zu": "alle"}]},
		"gut": {"t": "Als du gehst, steht jemand im Boot nebenan und nickt. Er sagt: »Unter dem Riesenrad im Osten. Falls du Keramik suchst.« Mehr sagt er nicht.", "do": ["set:fund_f_zahn", "gib:gewebe:4", "xp:70", "sicht:2800:1470:200"], "a": [{"t": "Danke.", "zu": ""}]},
		"drei": {"t": "Du nimmst drei. Es fühlt sich an wie eine Prüfung, und du weißt nicht, ob du bestanden hast.", "do": ["set:fund_f_zahn", "gib:gewebe:4"], "a": [{"t": "Weiter.", "zu": ""}]},
		"alle": {"t": "Elf Stück. Beim Hinausklettern geht eine Kerze aus. Es war sicher der Wind.", "do": ["set:fund_f_zahn", "set:zahn_leer", "gib:gewebe:9"], "a": [{"t": "Sicher der Wind.", "zu": ""}]}},
	"f_funkturm": {
		"erst": {"t": "Ein kleiner Bruder vom Fernsehturm, schief und voller Antennen. Das ganze Gestänge summt. Deine Zähne summen mit. Hier endet der Störgürtel vom Teufelsberg, du siehst es am Wasser: Auf der einen Seite sind Wellen, auf der anderen nicht.", "do": ["set:weiss_teufelsberg", "set:guertel_gesehen"], "a": [
			{"t": "Die Sicherungen ziehen, eine nach der anderen.", "probe": ["mechanik", 38], "zu": "strom", "nein": "schlag"},
			{"t": "Das Signal am Gestänge mitlesen.", "probe": ["hacken", 38], "zu": "lesen", "nein": "schlag"},
			{"t": "Einfach hinaufklettern und hoffen.", "zu": "schlag"}, {"t": "Im Wärterhäuschen am Fuß nachsehen.", "wenn": ["!turm_wachbuch"], "zu": "wachbuch"}, {"t": "Nicht heute.", "zu": ""}]},
		"wachbuch": {"t": "Ein Stuhl, ein Kalender, ein Wachbuch. Der letzte Eintrag ist sauber geschrieben: »Sonderfahrt zum Teufelsberg durchgelassen, Bus der Linie 100. Ansage am Tor korrekt: Nächster Halt Morgenrot.« Darunter hat jemand eine Sonne gemalt und wieder durchgestrichen.", "do": ["set:turm_wachbuch", "set:losung", "xp:60"], "a": [{"t": "Nächster Halt Morgenrot.", "zu": ""}]},
		"schlag": {"t": "Du siehst kurz sehr viel Licht. Als du wieder weißt, wer du bist, liegst du im Boot und riechst nach Toast.", "do": ["schaden:16"], "a": [{"t": "Noch einmal, diesmal mit Gummistiefeln.", "wenn": ["min:kopf:4"], "zu": "strom"}, {"t": "Später.", "zu": ""}]},
		"lesen": {"t": "Unter dem Summen liegt eine Zahl, die jede Sekunde um eins kleiner wird. Und darunter, ganz leise, ein Rufzeichen. Es fragt nach einer Kennung. Du weißt jetzt, wonach du suchen musst, und oben im Verteiler sitzt der Rest.", "do": ["xp:60"], "a": [{"t": "Den Verteiler ausbauen.", "zu": "strom"}]},
		"strom": {"t": "Als die letzte Sicherung draußen ist, wird es still, und du merkst erst jetzt, wie laut es war. Im Verteilerkasten steckt, zwischen Vogelmist und Kupfer, ein Spiegelkern. Er zeigt dein Gesicht zwölfmal, und jedes sieht anders müde aus.", "do": ["set:fund_f_funkturm", "gib:spiegelkern:1", "gib:draht:4", "gib:schaltung:2", "xp:80"], "a": [{"t": "Einpacken.", "zu": ""}]}},
	"f_stadion": {
		"erst": {"t": "Ein Ring aus Stein, groß genug für ein ganzes Tiefhall mit Zuschauern. Innen steht das Wasser vollkommen still. Keine Welle, kein Fisch. Auf der Anzeigetafel leuchtet noch ein Ergebnis: 2 zu 2.", "a": [
			{"t": "Quer hinüberfahren.", "zu": "mitte"}, {"t": "Außen herum, in die Kabinen.", "zu": "kabine"}, {"t": "Lieber nicht.", "zu": ""}]},
		"mitte": {"t": "In der Mitte hältst du an und rufst etwas. Es kommt siebenmal zurück, und beim achten Mal klingt es nicht mehr nach dir.", "do": ["einmal:f_o1:xp:50"], "a": [{"t": "In die Kabinen. Schnell.", "zu": "kabine"}, {"t": "Weg hier.", "zu": ""}]},
		"kabine": {"t": "Achtzehn Schließfächer. In siebzehn liegen Schuhe. Im achtzehnten liegt eine Wärmedecke, eine Rolle Verband und ein Brief an eine Mannschaft, die verlängern sollte.", "do": ["set:fund_f_stadion", "gib:gewebe:3", "gib:zelle:3", "gib:tang:2", "xp:30"], "a": [{"t": "Unentschieden.", "zu": ""}]}},
	"f_gaso": {
		"erst": {"t": "Ein Käfig aus Stahl, achtzig Meter hoch, und in seiner Mitte hängt an dreißig Seilen ein Haus. Ein ganzes Haus, mit Balkon. Auf dem Balkon steht ein Mann und gießt eine Plastikpalme. »Besuch!«, ruft er. »Entweder raufkommen oder Rätsel!«", "a": [
			{"t": "Rätsel.", "zu": "raetsel"}, {"t": "Raufkommen.", "probe": ["flink", 6], "zu": "rauf", "nein": "raetsel"}, {"t": "Weder noch.", "zu": ""}]},
		"raetsel": {"t": "»Was wird kürzer, wenn man etwas anhängt?« Er lehnt sich vor. Die Palme lehnt sich mit.", "a": [
			{"t": "Kurz.", "zu": "richtig"}, {"t": "Die Zeit.", "zu": "falsch"}, {"t": "Dein Seil.", "zu": "falsch"}]},
		"falsch": {"t": "»Poetisch! Falsch!« Er wirft dir trotzdem etwas herunter. »Fürs Mitmachen. Sonst kommt ja keiner wieder.«", "do": ["set:fund_f_gaso", "gib:draht:4"], "a": [{"t": "Kommt sonst jemand?", "zu": "allein"}]},
		"richtig": {"t": "»Kurz! Kürzer! Ha! Elf Jahre habe ich darauf gewartet, dass das einer sagt.« Ein Eimer kommt an einem Seil herunter, und er ist nicht leer.", "do": ["set:fund_f_gaso", "gib:draht:6", "gib:schaltung:3", "xp:80"], "a": [{"t": "Elf Jahre?", "zu": "allein"}]},
		"rauf": {"t": "Er ist so überrascht, dass er dir seinen Stuhl anbietet. Es ist der einzige. Dann zeigt er dir sein Seillager, und du darfst nehmen, was nichts hält. »Das da nicht. Das da ist das Wohnzimmer.«", "do": ["set:fund_f_gaso", "gib:draht:8", "gib:schaltung:2", "xp:90"], "a": [{"t": "Wohnen Sie hier allein?", "zu": "allein"}]},
		"allein": {"t": "»Allein? Nein. Mit der Aussicht. Früher wohnte ich mit meiner Frau, die wollte immer höher. Jetzt ist sie ganz oben.« Er zeigt zum Himmel, sieht dein Gesicht und lacht. »Auf dem Dach! Sie repariert die Antenne!«", "a": [{"t": "Grüßen Sie sie.", "zu": ""}]}},
	"f_flugfeld": {
		"erst": {"t": "Zwei Landebahnen, trocken wie ein Tisch. Darauf stehen elf Flugzeuge in einer Reihe, die Nasen nach Osten, als hätten sie sich verabredet. Zwischen den Rädern bewegt sich Blech.", "a": [
			{"t": "Die Flugzeuge ausschlachten, leise.", "probe": ["schleichen", 36], "zu": "leise", "nein": "laut"}, {"t": "Einmal die ganze Bahn hinunterrennen. Einfach, weil es geht.", "zu": "rennen"}, {"t": "Weiterfahren.", "zu": ""}]},
		"rennen": {"t": "Zweitausend Meter. In Tiefhall gibt es keinen Raum, in dem man länger als vier Sekunden rennen kann. Du rennst, bis dir schlecht wird, und dann rennst du zurück.", "do": ["einmal:f_t1:xp:80"], "a": [{"t": "(Keuchen.) Und jetzt die Flugzeuge.", "probe": ["schleichen", 36], "zu": "leise", "nein": "laut"}, {"t": "Das reicht für heute.", "zu": ""}]},
		"leise": {"t": "Du arbeitest dich von Triebwerk zu Triebwerk. Die Krabben schlafen in den Rädern, zusammengeklappt wie Regenschirme. Im letzten Cockpit sitzt noch die Mütze des Piloten.", "do": ["set:fund_f_flugfeld", "gib:keramik:6", "gib:zelle:4", "gib:schaltung:2", "xp:60"], "a": [{"t": "Die Mütze bleibt hier.", "zu": ""}]},
		"laut": {"t": "Ein Blech fällt. Es fällt sehr lange, jedenfalls klingt es so. Dann klappen sich überall Beine aus.", "do": ["set:fund_f_flugfeld", "gib:keramik:3", "gib:zelle:2"], "a": [{"t": "Zum Boot! (Kampf)", "zu": "", "do": ["see:krabben"]}]}},
	"f_sterne": {
		"erst": {"t": "Eine Kuppel auf einem Hügel aus altem Schutt. Innen dreihundert Sessel, alle nach hinten gekippt, und in der Mitte eine Maschine mit zwei Köpfen. Neben dem Schalter steht: »Bitte nicht im Dunkeln weinen, die Akustik ist sehr gut.«", "a": [
			{"t": "Einschalten.", "probe": ["mechanik", 34], "zu": "himmel", "nein": "kurbel"}, {"t": "Zurückgehen.", "zu": ""}]},
		"kurbel": {"t": "Kein Strom. Aber hinten ist eine Kurbel, und an der Kurbel klebt ein Zettel: »Für Notfälle und Schulklassen.« Du kurbelst zwanzig Minuten.", "a": [{"t": "(Weiterkurbeln.)", "zu": "himmel"}]},
		"himmel": {"t": "Dann gehen sie an. Alle auf einmal. Du kennst Sterne nur als Liste, mit Entfernungen. Niemand hat gesagt, dass es so viele sind, wenn man sie alle gleichzeitig ansieht. Ganz links unten steht ein roter Punkt. Da wohnst du.", "do": ["einmal:f_h1:xp:120", "heile"], "a": [{"t": "(Sitzen bleiben, bis die Kurbel ausläuft.)", "zu": "karte"}]},
		"karte": {"t": "Als es wieder dunkel ist, findest du unter dem Pult eine Karte vom ganzen Himmel, zusammengefaltet auf die Größe einer Hand. Jemand hat den roten Punkt mit dem Daumen berührt. Der Abdruck ist noch da.", "do": ["set:fund_f_sterne", "tove:t_sterne", "gib:schaltung:3"], "a": [{"t": "Den zeige ich ihr.", "zu": ""}]}},
	"f_garten": {
		"erst": {"t": "Ein Haus aus Glas, und die Scheiben sind beschlagen. Von innen. Jemand heizt hier. Drinnen hustet es, ein kleiner, trockener, sehr höflicher Husten.", "a": [
			{"t": "Anklopfen.", "zu": "klopf"}, {"t": "Durch ein Loch spähen.", "zu": "blick"}, {"t": "Weiter.", "zu": ""}]},
		"blick": {"t": "Ein alter Mann in einem Wintermantel sitzt vor einem Topf. Im Topf ist Erde, und in der Erde ist nichts. Er redet mit ihr.", "a": [{"t": "Anklopfen.", "zu": "klopf"}, {"t": "Ihn in Ruhe lassen.", "zu": ""}]},
		"klopf": {"t": "»Herein, aber schnell, die Wärme!« Er zeigt dir seine Töpfe, vierzig Stück, alle leer. »Sie schlafen nur. Man muss ihnen sagen, dass jemand da ist.« Er sieht deine Stiefel an. »Sie haben echten Dreck an den Schuhen. Darf ich?«", "a": [
			{"t": "Natürlich. (Die Stiefel hinhalten.)", "zu": "dreck"}, {"t": "Hier, Filterwasser für die Töpfe.", "wenn": ["hat:wasser:1"], "zu": "wasser", "do": ["nimm:wasser:1"]}, {"t": "Ich brauche den Dreck selbst.", "zu": "nein"}]},
		"dreck": {"t": "Er kratzt ihn mit einem Löffel ab, als wäre es Gold, und verteilt ihn auf vierzig Töpfe. Es reicht für elf. »Elf«, sagt er. »Das ist eine gute Zahl.« Zum Dank bekommst du einen Stein, warm und leicht. Darin sitzt eine Fliege und wartet.", "do": ["set:fund_f_garten", "tove:t_stein", "gib:gewebe:3", "xp:70"], "a": [{"t": "Gute Nacht, ihr elf.", "zu": ""}]},
		"wasser": {"t": "Er gibt jedem Topf einen Fingerhut. Es dauert eine Stunde, und du hältst die Flasche. Zum Dank bekommst du einen Stein, warm und leicht. Darin sitzt eine Fliege, vierzig Millionen Jahre alt. »Sehen Sie«, sagt er. »Die hat auch gewartet.«", "do": ["set:fund_f_garten", "tove:t_stein", "gib:gewebe:3", "xp:90", "heile"], "a": [{"t": "Alles Gute den Töpfen.", "zu": ""}]},
		"nein": {"t": "»Ja. Ja, natürlich.« Er dreht sich zu den Töpfen um. »Er braucht ihn selbst«, erklärt er ihnen. Auf dem Weg hinaus liegt auf dem Fensterbrett ein Bernstein. Er sagt, du sollst ihn nehmen, er habe zwei. Er hat keine zwei.", "do": ["set:fund_f_garten", "tove:t_stein"], "a": [{"t": "(Gehen.)", "zu": ""}]}},
	"f_rad": {
		"erst": {"t": "Vierzig Gondeln, und keine hängt gerade. Zwei Saurier aus Kunststoff stehen bis zum Hals im Wasser und sehen dir entgegen. Als du näher kommst, dreht sich das Rad ein Stück. Es ist windstill.", "a": [
			{"t": "Einsteigen.", "zu": "fahrt"}, {"t": "Im Maschinenhaus nachsehen, wer da dreht.", "zu": "haus"}, {"t": "Den Sauriern zunicken und weiterfahren.", "zu": ""}]},
		"haus": {"t": "Niemand. Nur ein Motor, der alle vierzig Minuten von selbst anspringt, weil ihm 2049 keiner gesagt hat, dass Feierabend ist. Um ihn herum liegt das Ersatzteillager, komplett.", "do": ["set:fund_f_rad", "gib:keramik:4", "gib:zelle:4", "gib:draht:3", "xp:40"], "a": [{"t": "(Den Motor anlassen.)", "zu": "fahrt"}, {"t": "(Den Motor abstellen.) Feierabend.", "zu": "aus"}]},
		"aus": {"t": "Er läuft noch einen Moment nach. Dann ist es im Osten der Stadt zum ersten Mal seit achtundvierzig Jahren wirklich still.", "do": ["xp:40"], "a": [{"t": "Gute Nacht.", "zu": ""}]},
		"fahrt": {"t": "Es geht aufwärts, ruckelnd, bis ganz nach oben, und dort bleibt es stehen. Unter dir liegt der ganze Osten. Du zeichnest mit. Nach vierzig Minuten geht es weiter, als wäre nichts gewesen.", "do": ["einmal:f_r1:xp:60", "sicht:2800:1470:560"], "a": [{"t": "Ins Maschinenhaus.", "wenn": ["!fund_f_rad"], "zu": "haus"}, {"t": "Aussteigen, beide Füße zuerst.", "zu": ""}]}},
	"f_ubahn": {
		"erst": {"t": "Nur das Schild schaut heraus, ein weißes U auf Blau. Darunter eine Treppe ins Schwarze. Du legst das Ohr ans Geländer. Dreimal kurz, dreimal lang, dreimal kurz. Pause. Und noch einmal.", "a": [
			{"t": "Zurückklopfen.", "zu": "antwort"}, {"t": "Tauchen.", "zu": "tauchen"}, {"t": "Das ist nur ein loses Rohr. Weiter.", "zu": ""}]},
		"antwort": {"t": "Stille. Dann klopft es viel schneller, und es ist kein Rohr. Es ist ein Mensch, der sich freut.", "a": [{"t": "Tauchen.", "zu": "tauchen"}]},
		"tauchen": {"t": "Vierzig Stufen hinab. Hinter der Sperre steht eine Luftblase unter der Decke, so groß wie ein Zimmer, und darin sitzt eine Taucherin mit einem eingeklemmten Fuß. »Ich zähle seit zwei Tagen Fliesen«, sagt sie. »Es sind tausendvierhundertzwölf.«", "a": [
			{"t": "Den Balken anheben.", "probe": ["kraft", 6], "zu": "frei", "nein": "hebel"}, {"t": "Den Fuß verbinden und sie herausziehen.", "probe": ["heilen", 34], "zu": "frei", "nein": "hebel"}, {"t": "Mit einer Eisenstange hebeln, so lange es eben dauert.", "zu": "hebel"}]},
		"hebel": {"t": "Es dauert sechs Stunden. Zwischendurch wird die Luft knapp, und sie erzählt dir, um nicht daran zu denken, den ganzen Fahrplan der Linie 6. Dann gibt der Balken nach.", "do": ["zeit:6"], "a": [{"t": "Und jetzt raus hier.", "zu": "frei"}]},
		"frei": {"t": "Oben hustet sie Wasser, lacht und schenkt dir alles, was sie in zwei Tagen eingesammelt hat. »Ich war wegen der Schaltkreise hier. Nimm sie. Ich fasse nie wieder etwas an, das unter einer Straße liegt.«", "do": ["set:fund_f_ubahn", "set:taucherin_frei", "gib:schaltung:7", "gib:zelle:3", "xp:140"], "a": [{"t": "Tausendvierhundertzwölf?", "zu": "zahl"}]},
		"zahl": {"t": "»Und eine mit einem Sprung.«", "a": [{"t": "Komm gut heim.", "zu": ""}]}},
	"f_flak": {
		"erst": {"t": "Ein Klotz aus einem Krieg, der länger her ist als deiner. Drei Meter Beton, und niemand hat ihn je kaputt bekommen, auch der Himmel nicht. Die Tür ist neu. Jemand hat ein Zahlenschloss eingebaut und darunter geschrieben: »Geburtstag vom Chef.«", "a": [
			{"t": "Das Schloss auslesen.", "probe": ["hacken", 42], "zu": "drin", "nein": "alarm"}, {"t": "Die Scharniere aufbohren.", "probe": ["mechanik", 42], "zu": "drin", "nein": "alarm"}, {"t": "Den Chef raten.", "zu": "raten"}, {"t": "Ein andermal.", "zu": ""}]},
		"raten": {"t": "Du probierst den Tag des Einschlags. Das Schloss piept und geht auf. Es gibt Menschen, die an so einem Tag geboren wurden, und einer von ihnen ist hier der Chef.", "a": [{"t": "(Leise hinein.)", "zu": "drin2"}]},
		"alarm": {"t": "Drinnen fällt ein Stuhl um. Dann noch einer. Es sind offenbar mehrere Stühle besetzt gewesen.", "a": [{"t": "Kommt raus! (Kampf)", "zu": "", "do": ["set:fund_f_flak", "gib:keramik:2", "see:seil"]}, {"t": "Ins Boot, schnell.", "zu": ""}]},
		"drin": {"t": "Ein Lager, sauber beschriftet, und niemand da. Regale voller Platten, Zellen, Waffenfett. An der Wand eine Liste: »Wer uns Zoll schuldet.« Es stehen sehr viele Namen darauf. Deiner ist der letzte, mit Bleistift.", "do": ["set:fund_f_flak", "gib:keramik:7", "gib:zelle:4", "gib:naegel:20", "xp:90"], "a": [{"t": "(Den Namen ausradieren.)", "zu": ""}]},
		"drin2": {"t": "Ein Lager, sauber beschriftet, und niemand da. Du nimmst dir, was du tragen kannst, und schreibst auf die Tafel: »Alles Gute nachträglich.«", "do": ["set:fund_f_flak", "gib:keramik:7", "gib:zelle:4", "gib:naegel:20", "xp:120"], "a": [{"t": "(Tür leise zu.)", "zu": ""}]}},
	"f_charite": {
		"erst": {"t": "Ein Hochhaus voller Betten. Die unteren elf Stockwerke gehören den Fischen. Im zwölften brennt eine Notleuchte, und an der Tür zur Station steht mit Lippenstift: »Hier ist keiner mehr. Medikamente im Kühlraum. Seid lieb.«", "a": [
			{"t": "In den Kühlraum.", "zu": "kuehl"}, {"t": "Die Krankenakten durchsehen.", "probe": ["kopf", 6], "zu": "akten", "nein": "akten2"}, {"t": "Umkehren.", "zu": ""}]},
		"akten2": {"t": "Lateinische Wörter, Fieberkurven, Kaffeeflecken. Du verstehst nur die Kaffeeflecken.", "a": [{"t": "In den Kühlraum.", "zu": "kuehl"}]},
		"akten": {"t": "Die Fäden tauchen zum ersten Mal 2051 auf. Zwei Jahre nach dem Einschlag, nicht vorher. Eine Ärztin hat danebengeschrieben: »Das ist nicht vom Himmel gefallen. Das hat jemand hinaufgebracht.« Die nächsten zehn Seiten fehlen, sauber herausgetrennt.", "do": ["set:faeden_hinauf", "xp:110"], "a": [{"t": "In den Kühlraum.", "zu": "kuehl"}]},
		"kuehl": {"t": "Vier Flaschen Klarsaft, ein Kasten Verbände, steriles Gewebe in Rollen. Auf einem Tisch steht ein Tablett mit einer Tasse. Der Tee darin ist zu einem Stein geworden, und daneben liegt noch der Keks.", "do": ["set:fund_f_charite", "gib:tran:3", "gib:tang:3", "gib:gewebe:5", "xp:40"], "a": [{"t": "(Den Keks liegen lassen.)", "zu": ""}]}},
	"f_ring": {
		"erst": {"t": "Die Ringbahn. Der vordere Wagen hängt über dem Wasser, der letzte steht noch brav im Gleis. Auf der Anzeige steht: »Verspätung wegen« und dann nichts mehr.", "a": [
			{"t": "Durch den Zug nach vorn gehen.", "zu": "vorn"}, {"t": "Nur den letzten Wagen durchsuchen.", "zu": "hinten"}, {"t": "Weiter.", "zu": ""}]},
		"hinten": {"t": "Taschen, Schirme, ein Fahrrad. Unter den Sitzen liegen die Heizspulen offen. Du brauchst eine Stunde und einen Schraubendreher.", "do": ["set:fund_f_ring", "gib:draht:5", "gib:gewebe:2"], "a": [{"t": "Bitte zurückbleiben.", "zu": ""}]},
		"vorn": {"t": "Mit jedem Wagen neigt sich der Boden etwas mehr. Im vordersten sitzt eine Schaffnerpuppe aus Stroh auf dem Fahrersitz, mit Mütze. Jemand hat ihr eine Lampe in die Hand gebunden und hält die Lampe seit Jahren geladen, damit nachts niemand gegen den Zug fährt.", "a": [
			{"t": "Eine neue Zelle einsetzen.", "wenn": ["hat:zelle:1"], "zu": "lampe", "do": ["nimm:zelle:1"]}, {"t": "Die Zelle ausbauen.", "zu": "dunkel"}, {"t": "Der Puppe salutieren und hinten nachsehen.", "zu": "hinten"}]},
		"lampe": {"t": "Sie wird heller. Als du zurück ins Boot steigst, liegt darin ein Beutel, der vorher nicht da war, und das Wasser neben dir schaukelt noch. Wer immer das war, kann sehr leise rudern.", "do": ["set:fund_f_ring", "gib:draht:6", "gib:schaltung:3", "gib:keramik:2", "xp:120"], "a": [{"t": "(In die Nacht winken.)", "zu": ""}]},
		"dunkel": {"t": "Die Lampe geht aus. Es ist eine sehr gute Zelle. Du hoffst, dass heute Nacht niemand mehr unterwegs ist.", "do": ["set:fund_f_ring", "set:ring_dunkel", "gib:zelle:4", "gib:draht:3"], "a": [{"t": "(Schnell weg.)", "zu": ""}]}},
	"f_kranich": {
		"erst": {"t": "Ein Stück Rumpf, aufgerissen wie eine Dose, und auf der Seite ein Vogel in Weiß. Ein Kranich. Den Schnabel hast du selbst gemalt, an einem Dienstag, und alle haben gesagt, er sehe aus wie eine Ente. Es ist euer Schiff. Es ist ein Viertel von eurem Schiff.", "a": [
			{"t": "Hineingehen.", "zu": "innen"}, {"t": "Noch nicht. Nicht heute.", "zu": ""}]},
		"innen": {"t": "Der Gang steht schief. Deine Koje ist da, Ivos Koje ist da, die Decke liegt noch so, wie er sie hingeworfen hat. An der Küchenwand hängt der Putzplan. Heute wäre Ragna dran.", "do": ["einmal:f_k1:xp:60"], "a": [
			{"t": "Den Flugschreiber suchen.", "zu": "schreiber"}, {"t": "Den Spiegelkern aus der Antenne bauen.", "zu": "kern"}]},
		"schreiber": {"t": "Der Schreiber hat bis zuletzt mitgezählt. Um 03:12 hat jemand die Rettungskapseln von Hand ausgelöst, alle elf, vier Sekunden bevor der Rumpf brach. Vier Sekunden vorher wusste noch niemand, dass er bricht. Daneben steht kein Name. Nur: Brücke.", "do": ["set:kapseln_von_hand", "xp:120"], "a": [{"t": "Den Spiegelkern aus der Antenne bauen.", "zu": "kern"}]},
		"kern": {"t": "Er lässt sich leicht lösen. Zu leicht, als hätte schon jemand daran gedreht und es sich anders überlegt. Den Putzplan nimmst du auch mit. Man weiß ja nie.", "do": ["set:fund_f_kranich", "gib:spiegelkern:1", "gib:gewebe:3", "gib:schaltung:4", "xp:60"], "a": [{"t": "(Dem Kranich über den Schnabel streichen.)", "zu": ""}]}},
	"f_boje": {
		"erst": {"t": "Eine gelbe Boje, die hier nicht hingehört. Sie blinkt. Du brauchst einen Moment, bis du merkst, warum dir so komisch ist: Sie blinkt genau dann, wenn dein Herz schlägt.", "a": [
			{"t": "Aufschrauben.", "probe": ["mechanik", 36], "zu": "auf", "nein": "zu"}, {"t": "Die Hand darauflegen.", "zu": "hand"}, {"t": "Sehr schnell weiterfahren.", "zu": ""}]},
		"zu": {"t": "Keine Schrauben, keine Naht. Wer das gebaut hat, wollte nicht, dass man es öffnet.", "a": [{"t": "Die Hand darauflegen.", "zu": "hand"}]},
		"hand": {"t": "Sie wird warm. Auf der Unterseite leuchtet eine Zeile auf: »REIN. NICHT BEFALLEN. MELDUNG ABGESETZT.« Dann hört sie auf zu blinken. Für immer, wie es aussieht. Du wüsstest gern, wem sie das gemeldet hat.", "do": ["set:fund_f_boje", "set:boje_gemeldet", "gib:zelle:3", "gib:schaltung:2", "xp:110"], "a": [{"t": "(Sich umdrehen. Da ist niemand.)", "zu": ""}]},
		"auf": {"t": "Innen sitzt eine Röhre mit silbernen Fäden, und die Fäden bewegen sich auf dich zu, bis zum Glas, und dann von dir weg. Auf dem Typenschild steht ein Baujahr: 2088. Die Boje ist neun Jahre alt. Du hattest gedacht, hier baut niemand mehr etwas Neues.", "do": ["set:fund_f_boje", "set:boje_offen", "gib:zelle:4", "gib:schaltung:3", "xp:130"], "a": [{"t": "(Den Deckel sehr vorsichtig wieder zu.)", "zu": ""}]}},
	"f_insel": {
		"erst": {"t": "Eine Insel, zehn Schritte breit, und sie besteht ganz aus Schuhen. Es sind alles linke. In der Mitte sitzt eine Frau auf einem Thron aus Gummistiefeln. »Rechte nehme ich nicht«, sagt sie. »Fragen Sie erst gar nicht.«", "a": [
			{"t": "Warum nur linke?", "zu": "warum"}, {"t": "(Den eigenen linken Stiefel anbieten.)", "zu": "stiefel"}, {"t": "Natürlich nicht. Schönen Tag noch.", "zu": ""}]},
		"warum": {"t": "»Weil mein Mann drüben die rechten sammelt.« Sie zeigt über das Wasser. Am Horizont liegt noch eine Insel. »Wir haben uns gestritten. 2071.«", "a": [
			{"t": "Ich könnte ihm etwas ausrichten.", "zu": "ausrichten"}, {"t": "(Den eigenen linken Stiefel anbieten.)", "zu": "stiefel"}, {"t": "Viel Glück.", "zu": ""}]},
		"ausrichten": {"t": "Sie denkt sehr lange nach. »Sagen Sie ihm: Größe zweiundvierzig, braun, Schnürsenkel fehlt.« Drüben liest ein alter Mann den Zettel, geht wortlos nach hinten und kommt mit dem passenden rechten wieder. Er zieht seine gute Jacke an.", "do": ["set:fund_f_insel", "zeit:3", "gib:keramik:3", "gib:gewebe:5", "xp:160"], "a": [{"t": "(Ihn hinüberfahren.)", "zu": ""}]},
		"stiefel": {"t": "Sie hält ihn gegen das Licht, riecht daran und ist den Tränen nahe. »Vom Mars! Einen vom Mars habe ich noch nicht.« Du bekommst dafür einen anderen linken, der fast passt, und so viel Gewebe, wie du tragen kannst.", "do": ["set:fund_f_insel", "gib:gewebe:7", "xp:80"], "a": [{"t": "(Davonhinken.)", "zu": ""}]}},
	"e_haie": {
		"erst": {"t": "»Na, wer hat sich denn da verfahren?« Drei Boote, sechs Lampen, ein sehr großer Haken. »Das hier ist Vesnas Wasser. Du kannst Zoll zahlen, oder du kannst schwimmen. Schwimmen ist umsonst.«", "a": [
			{"t": "Wie viel?", "zu": "zoll"}, {"t": "Ich fahre zu Vesna. Wollt ihr ihr erklären, warum ich zu spät komme?", "probe": ["reden", 42], "zu": "durch", "nein": "zoll"}, {"t": "Licht aus und Vollgas.", "probe": ["flink", 6], "zu": "weg", "nein": "haken"}]},
		"zoll": {"t": "»Dreißig. Oder etwas Hübsches aus deiner Tasche.«", "a": [{"t": "Dreißig Watt. Hier.", "wenn": ["geld:30"], "zu": "gezahlt", "do": ["geld:-30"]}, {"t": "Zwei Pufferzellen.", "wenn": ["hat:zelle:2"], "zu": "gezahlt", "do": ["nimm:zelle:2"]}, {"t": "Ich habe nichts.", "zu": "haken"}]},
		"gezahlt": {"t": "»Siehste. Zivilisation.« Sie lotsen dich sogar ein Stück, und einer zeigt dir, wo die Untiefen sind.", "do": ["set:weiss_oberbaum", "sicht:2300:1150:320", "xp:20"], "a": [{"t": "Reizend.", "zu": ""}]},
		"durch": {"t": "Es wird still auf drei Booten. »Zu Vesna. Äh. Da lang. Und sag, wir waren freundlich.«", "do": ["set:weiss_oberbaum", "xp:80"], "a": [{"t": "Ausgesprochen.", "zu": ""}]},
		"weg": {"t": "Du nimmst die Lücke zwischen zwei Schornsteinen, in die kein Boot passt. Deins passt. Hinter dir passt eins nicht.", "do": ["xp:70"], "a": [{"t": "(Nicht umdrehen.)", "zu": ""}]},
		"haken": {"t": "Der Haken fliegt, der Haken trifft. Sie nehmen sich, was oben liegt, klopfen dir auf die Schulter und fahren singend davon. Deine Schulter tut noch lange weh.", "do": ["schaden:10", "geld:-15"], "a": [{"t": "(Fluchen, marsianisch.)", "zu": ""}]}},
	"e_krabben": {
		"erst": {"t": "Es kratzt, dann hebt sich das Boot ein Stück, dann noch ein Stück. Unter dir liegt ein halb versunkenes Dach, und auf dem Dach leben Krabben. Sie haben dich gerade zu ihrem Dach gerechnet.", "a": [
			{"t": "Aussteigen und kämpfen. (Kampf)", "zu": "", "do": ["see:krabben"]}, {"t": "Ganz stillhalten, bis sie das Interesse verlieren.", "probe": ["schleichen", 32], "zu": "still", "nein": "gezwickt"}, {"t": "Ihnen einen Fisch hinwerfen.", "wenn": ["hat:fisch:1"], "zu": "fisch", "do": ["nimm:fisch:1"]}]},
		"still": {"t": "Eine klettert über dein Bein, bleibt auf deinem Knie sitzen und putzt sich. Dann gehen sie. Auf dem Dach bleibt etwas Glänzendes zurück.", "do": ["xp:50", "gib:keramik:2"], "a": [{"t": "(Ausatmen.)", "zu": ""}]},
		"gezwickt": {"t": "Du niest. In Tiefhall gibt es keinen Staub, du bist das nicht gewohnt. Bis das Boot frei ist, haben sie dich dreimal erwischt.", "do": ["schaden:12", "xp:20"], "a": [{"t": "Weg da!", "zu": ""}]},
		"fisch": {"t": "Sie prügeln sich darum wie Verwandte beim Erben. Du gleitest leise vom Dach.", "do": ["xp:40", "gib:keramik:1"], "a": [{"t": "Guten Appetit.", "zu": ""}]}},
	"e_mettke": {
		"erst": {"t": "Ein Kahn, beladen bis zur Reling, und obendrauf eine Frau mit Kopftuch und Kassenbuch. »Mettke, An- und Verkauf. Ich habe alles, was andere verloren haben, und zwar sortiert.«", "a": [
			{"t": "Zeigen Sie mal.", "zu": "", "do": ["laden:mettke"]}, {"t": "Irgendwas gehört?", "zu": "geruecht"}, {"t": "Heute nicht.", "zu": ""}]},
		"geruecht": {"t": "@mettke", "a": [{"t": "Zeigen Sie mal Ihre Ware.", "zu": "", "do": ["laden:mettke"]}, {"t": "Danke, gute Fahrt.", "zu": ""}]}},
	"e_floss": {
		"erst": {"t": "»Halt! Wir sind Piraten!« Das Floß besteht aus Türen. Der Größte ist vielleicht zwölf und trägt eine Augenklappe auf der Stirn, damit er besser sieht. »Entweder Schatz oder Rätsel oder du musst uns was erzählen!«", "a": [
			{"t": "Ich erzähle euch, wo ich herkomme.", "zu": "mars"}, {"t": "Hier, ein Schatz. (10 Watt)", "wenn": ["geld:10"], "zu": "schatz", "do": ["geld:-10"]}, {"t": "Ich ergebe mich!", "zu": "ergeben"}]},
		"mars": {"t": "Du erzählst von Lampen statt Sonne, von zweitausendvierhundert Leuten und davon, dass bei euch sogar das Wasser gezählt wird. Sie hören mit offenem Mund zu. Dann sagt die Kleinste: »Also ist es da wie hier, nur ohne Schwimmen.«", "do": ["xp:80", "set:kinder_mars"], "a": [{"t": "Ja. Genau so.", "zu": "tipp"}]},
		"schatz": {"t": "Sie beißen auf die Zellen, um zu prüfen, ob sie echt sind. Einer bekommt einen Schlag und ist jetzt der Held.", "do": ["xp:40"], "a": [{"t": "Gute Beute!", "zu": "tipp"}]},
		"ergeben": {"t": "Damit hat offenbar noch nie jemand gerechnet. Sie beraten sich lange und lassen dich gegen dein Ehrenwort frei.", "do": ["xp:60"], "a": [{"t": "Marsehrenwort.", "zu": "tipp"}]},
		"tipp": {"t": "»Wir verraten dir auch was. Im Norden, bei den hohen Häusern, blinkt nachts eine Boje. Aber anders als die anderen. Die blinkt, wie wenn man rennt.«", "do": ["sicht:985:425:190"], "a": [{"t": "Danke, Käpt'n.", "zu": ""}]}},
	"e_regen": {
		"erst": {"t": "Zuerst hörst du ihn, ein Knistern wie ein Radio zwischen zwei Sendern. Dann siehst du ihn: Regen, und in jedem Tropfen ein silberner Faden. Dr. Voss hat gesagt: Kragen zu.", "a": [
			{"t": "Unter einer Brücke warten. (3 Stunden)", "zu": "warten"}, {"t": "Kragen zu und durch.", "zu": "durch"}, {"t": "Mit dem Filtergewebe eine Plane spannen.", "wenn": ["hat:gewebe:2"], "zu": "plane", "do": ["nimm:gewebe:1"]}]},
		"warten": {"t": "Unter der Brücke sitzen schon zwei Fremde und ein Hund. Der Hund ist aus Blech, wedelt aber. Niemand sagt etwas, und als es aufhört, sagt jeder: »Na dann.«", "do": ["zeit:3", "xp:30"], "a": [{"t": "Na dann.", "zu": ""}]},
		"durch": {"t": "Es brennt auf der Haut und schmeckt nach Münzen. Am anderen Ende hustest du zum ersten Mal in deinem Leben, und du denkst nicht darüber nach. Du denkst sehr angestrengt nicht darüber nach.", "do": ["schaden:9", "xp:30"], "a": [{"t": "(Räuspern.)", "zu": ""}]},
		"plane": {"t": "Es hält. Du sitzt unter deinem kleinen Dach, hörst zu und denkst an Tove. Ja. Er ist laut. Aber es gibt verschiedene Arten von laut.", "do": ["xp:60"], "a": [{"t": "(Zuhören.)", "zu": ""}]}},
	"e_zaehldrohne": {
		"erst": {"t": "Eine Wachdrohne hängt über dir, drei Beine, ein Auge. »EINS«, sagt sie. Sie sieht unter deine Bank. »EINS«, sagt sie noch einmal, enttäuscht.", "a": [
			{"t": "Wen suchst du?", "zu": "wen"}, {"t": "Ihr ein Kabel in den Rücken stecken.", "probe": ["hacken", 38], "zu": "hack", "nein": "zapp"}, {"t": "(Sehr langsam weiterfahren.)", "zu": "weg"}]},
		"wen": {"t": "»ELF ERWARTET. EINS GEFUNDEN. ZEHN AUSSTEHEND.« Das Auge geht kurz aus und wieder an. »FRAGE: SIND SIE VIELLEICHT MEHRERE?«", "do": ["set:elf_erwartet", "xp:70"], "a": [{"t": "Leider nein.", "zu": "weg"}, {"t": "Wer hat elf erwartet?", "zu": "wer"}]},
		"wer": {"t": "»AUFTRAG VOM DREIZEHNTEN. ABSENDER: GELÖSCHT.« Ihr seid am sechzehnten gefallen. Jemand hat drei Tage vorher gewusst, dass ihr kommt, und gewusst, dass ihr elf sein würdet.", "do": ["set:elf_am_dreizehnten", "xp:90"], "a": [{"t": "(Ihr nachsehen, bis sie im Dunst verschwindet.)", "zu": ""}]},
		"hack": {"t": "Sie wird ganz schlaff und lässt sich ausräumen wie ein Weihnachtstier. In ihrem Speicher steht nur ein Satz: »Elf erwartet.« Abgeschickt am dreizehnten. Ihr seid am sechzehnten gefallen.", "do": ["set:elf_am_dreizehnten", "gib:schaltung:4", "gib:zelle:2", "xp:90"], "a": [{"t": "Moment. Am dreizehnten?", "zu": ""}]},
		"zapp": {"t": "»UNSACHGEMÄSSE BERÜHRUNG.« Danach riecht es verbrannt, und das bist du.", "do": ["schaden:12"], "a": [{"t": "(Weiter, mit Abstand.)", "zu": ""}]},
		"weg": {"t": "Sie begleitet dich noch ein Stück. »EINS«, sagt sie ab und zu, leise, wie jemand, der einen Schlüssel sucht.", "do": ["xp:20"], "a": [{"t": "(Weiter.)", "zu": ""}]}},
	"e_bus": {
		"erst": {"t": "Da unten steht ein gelber Bus, Linie 100, Türen offen, Licht an. Die Batterie muss für die Ewigkeit gebaut worden sein. In der Fahrertür hängt eine Tasche.", "a": [
			{"t": "Hinuntertauchen.", "probe": ["kraft", 5], "zu": "unten", "nein": "luft"}, {"t": "Mit dem Haken angeln.", "zu": "angeln"}, {"t": "Ihm nachwinken und weiter.", "zu": ""}]},
		"luft": {"t": "Vier Meter sind viel für jemanden, der in einer Höhle ohne Schwimmbad aufgewachsen ist. Bei drei kehrst du um.", "do": ["schaden:4"], "a": [{"t": "Dann mit dem Haken.", "zu": "angeln"}]},
		"angeln": {"t": "Beim elften Versuch hängt etwas am Haken. Es ist nicht die Tasche, es ist ein Stück Kabelbaum. Man soll nicht undankbar sein.", "do": ["gib:draht:3", "gib:schaltung:1", "xp:30"], "a": [{"t": "Weiter.", "zu": ""}]},
		"unten": {"t": "In der Tasche: eine Brotdose, ein Dienstplan, ein Foto von einem jungen Krause neben einer Frau, die lacht. Auf der Rückseite steht »Lore, Endstation Zoo«. Du nimmst das Foto mit und die Batterie auch.", "do": ["set:krause_foto", "gib:zelle:5", "gib:draht:2", "xp:80"], "a": [{"t": "Das wird er haben wollen.", "zu": ""}]}},
	"e_raeuber": {
		"erst": {"t": "Du siehst das Seil im letzten Moment. Es ist quer über den Kanal gespannt, und an beiden Enden steht jemand und hat sich darauf gefreut. »Guten Tag! Maut!«", "a": [
			{"t": "Maut wofür?", "zu": "wofuer"}, {"t": "Das Seil kappen.", "probe": ["nahkampf", 44], "zu": "kappen", "nein": "nass"}, {"t": "Maut gibt es aufs Maul. (Kampf)", "zu": "", "do": ["see:seil"]}]},
		"wofuer": {"t": "»Fürs Seil. Das war teuer.« Er meint es offenbar ernst. »Fünfundzwanzig, dann heben wir es hoch.«", "a": [{"t": "Hier, fünfundzwanzig.", "wenn": ["geld:25"], "zu": "hoch", "do": ["geld:-25"]}, {"t": "Ich verkaufe euch ein besseres Seil.", "probe": ["handeln", 38], "zu": "handel", "nein": "nass"}, {"t": "Dann eben so. (Kampf)", "zu": "", "do": ["see:seil"]}]},
		"hoch": {"t": "Sie heben es hoch, und du fährst darunter durch wie durch ein Spalier. »Beehren Sie uns bald wieder!«", "do": ["xp:15"], "a": [{"t": "Bestimmt nicht.", "zu": ""}]},
		"handel": {"t": "Am Ende zahlen sie dir zwanzig Watt für drei Meter Kupferdraht und halten sich für schlau. Du lässt sie in dem Glauben.", "do": ["geld:20", "xp:90"], "a": [{"t": "Ein Vergnügen.", "zu": ""}]},
		"kappen": {"t": "Ein Schnitt, ein Ton wie eine Gitarre, und zwei Leute sitzen im Wasser und sehen einander an.", "do": ["gib:draht:3", "xp:80"], "a": [{"t": "Maut bezahlt.", "zu": ""}]},
		"nass": {"t": "Das Seil trifft dich quer über die Brust. Der Himmel ist grau, das Wasser auch, und einen Moment lang weißt du nicht, was oben ist.", "do": ["schaden:8"], "a": [{"t": "Das reicht. (Kampf)", "zu": "", "do": ["see:seil"]}, {"t": "(Untertauchen und mit dem Boot davonziehen.)", "zu": ""}]}},
	"e_kahn": {
		"erst": {"t": "Er sitzt aufrecht, die Hände an den Rudern. Er muss schon eine Weile so sitzen. Auf der Bank gegenüber liegt ein Paket mit einer Adresse: Kugel am Alex, dritte Koje von links. Und ein Sack.", "a": [
			{"t": "Ihn zudecken und das Paket mitnehmen.", "zu": "paket"}, {"t": "Den Sack nehmen.", "zu": "sack"}, {"t": "Ihn dem Wasser übergeben. Mit ein paar Worten.", "zu": "worte"}]},
		"paket": {"t": "Du versprichst es ihm, obwohl er nicht zuhört. Im Sack ist Draht, und du findest, dass er nichts dagegen hätte.", "do": ["set:paket_alex", "gib:draht:4", "xp:70"], "a": [{"t": "Dritte Koje von links.", "zu": ""}]},
		"sack": {"t": "Draht, Platten, zwei Zellen. Als du dich noch einmal umdrehst, sieht er dich an. Das liegt an der Strömung.", "do": ["gib:draht:4", "gib:keramik:3", "gib:zelle:2"], "a": [{"t": "Das liegt an der Strömung.", "zu": ""}]},
		"worte": {"t": "Du kennst nur die Worte aus Tiefhall. »Wir geben dich dem Stein, denn er hat dich gehalten.« Hier gibt es keinen Stein. Du sagst: »Wir geben dich dem Wasser.« Es klingt auch richtig.", "do": ["xp:110", "set:paket_alex"], "a": [{"t": "(Das Paket mitnehmen.)", "zu": ""}]}},
	"e_kanal9": {
		"erst": {"t": "Dein Funk rauscht. Dann summt jemand. Es sind sechs Töne, dann eine Pause, dann dieselben sechs. Du kennst sie. Jeder in Tiefhall kennt sie: Es ist das Lied, mit dem man bei euch die Lampen ausmacht.", "a": [
			{"t": "Hier Kranich. Wer ist da?", "zu": "frage"}, {"t": "(Mitsummen.)", "zu": "summen"}]},
		"frage": {"t": "Das Summen hört sofort auf. Vier Sekunden Stille. Dann sagt eine Stimme, sehr leise und sehr deutlich: »Nicht diesen Namen.« Und der Kanal ist leer.", "do": ["set:kanal9_warnung", "xp:120"], "a": [{"t": "(Den Kanal offen lassen, die ganze Nacht.)", "zu": ""}]},
		"summen": {"t": "Ihr summt es zusammen zu Ende. Am Schluss, wo die Kinder immer kichern, holt jemand Luft, als wollte er etwas sagen. Dann knackt es. Aber jetzt weißt du es: Einer von den zehn ist nicht weit weg.", "do": ["set:kanal9_nah", "xp:140", "heile"], "a": [{"t": "Lampen aus.", "zu": ""}]}},
	"e_nebel": {
		"erst": {"t": "Der Nebel kommt nicht, er ist plötzlich da. Du siehst deine Hand, dann nur noch den Handschuh, dann nur noch, dass da etwas war. Irgendwo läutet es.", "a": [
			{"t": "Anker werfen und warten. (4 Stunden)", "zu": "warten"}, {"t": "Dem Läuten nach.", "zu": "treiben"}, {"t": "Nach Kompass weiter.", "probe": ["auge", 6], "zu": "kompass", "nein": "treiben"}]},
		"warten": {"t": "Vier Stunden lang ist die Welt so groß wie dein Boot. Es ist nicht das Schlechteste.", "do": ["zeit:4", "xp:30"], "a": [{"t": "(Weiter.)", "zu": ""}]},
		"treiben": {"t": "Das Läuten ist mal links, mal rechts, mal unter dir. Als der Nebel reißt, bist du ganz woanders, und deine Karte hat eine Ecke mehr.", "do": ["treibe:1", "xp:50"], "a": [{"t": "Wo bin ich?", "zu": ""}]},
		"kompass": {"t": "Der Kompass dreht sich zweimal im Kreis, schämt sich und zeigt wieder nach Norden. Du hältst Kurs.", "do": ["xp:60"], "a": [{"t": "Braves Ding.", "zu": ""}]}},
	"e_wels": {
		"erst": {"t": "Ein Schatten zieht unter dem Boot durch. Er braucht dafür ziemlich lange. Dann kommt ein Maul an die Oberfläche, mit Bartfäden so dick wie Arme, und auf der Stirn steckt ein Straßenschild: Schleusenufer.", "a": [
			{"t": "Das Schild herausziehen.", "probe": ["kraft", 6], "zu": "schild", "nein": "nass"}, {"t": "Ihm etwas zu essen geben.", "wenn": ["hat:fisch:1"], "zu": "futter", "do": ["nimm:fisch:1"]}, {"t": "Nicht bewegen.", "zu": "still"}]},
		"schild": {"t": "Es sitzt fest, und dann sitzt es nicht mehr fest. Der Wels schüttelt sich, dass du bis auf die Haut nass wirst. Dann schiebt er dein Boot an, eine halbe Stunde lang, schneller, als der Motor es je könnte.", "do": ["zeit:-3", "gib:keramik:2", "xp:120"], "a": [{"t": "Danke, Schleusenufer!", "zu": ""}]},
		"nass": {"t": "Er hält es für Streicheln und möchte mehr davon. Es dauert, bis du wieder im Boot bist.", "do": ["schaden:5", "xp:40"], "a": [{"t": "(Wringen.)", "zu": ""}]},
		"futter": {"t": "Der Fisch ist für ihn ungefähr das, was für dich ein Krümel ist. Er nimmt ihn sehr vorsichtig. Dann spuckt er dir etwas ins Boot. Offenbar ist das ein Tausch.", "do": ["gib:zelle:3", "gib:keramik:2", "xp:80"], "a": [{"t": "Guter Handel.", "zu": ""}]},
		"still": {"t": "Ihr seht euch an. Er ist älter als die Katastrophe, du bist jünger als sein Straßenschild. Dann geht er wieder, ohne Eile, wie jemand, dem hier alles gehört.", "do": ["xp:50"], "a": [{"t": "(Weiteratmen.)", "zu": ""}]}},
	"e_guertel": {
		"erst": {"t": "Das Wasser hört auf, sich zu bewegen. Der Motor verschluckt sich. In deinem Visier laufen Zeichen rückwärts, deine Handschuhe knistern, und dein Herz macht einen Schlag zu viel. Vor dir liegt der Hügel mit den weißen Kuppeln. Zwischen dir und ihm steht die Luft wie eine Wand.", "do": ["set:weiss_teufelsberg", "set:guertel_gesehen", "quest:guertel:1", "schaden:6", "zeit:2"], "a": [
			{"t": "Was braucht man, um da durchzukommen?", "zu": "was"}, {"t": "Zurück, schnell.", "zu": ""}]},
		"was": {"t": "Zwei Dinge, wenn du dem Knistern glaubst. Erstens fragt da etwas nach einer Kennung, und zwar sehr unhöflich. Zweitens kocht dir das Feld den Anzug weich, solange er nicht abgeschirmt ist. Dafür brauchst du einen Spiegelkern. So etwas steckt in allem, was einmal im All war.", "a": [{"t": "Kennung. Spiegelkern. Verstanden.", "zu": ""}]}},
}
const METTKE := [[["!fund_f_kranich"], "»Im Südosten ist was Großes runtergekommen, in der Nacht, als es Lichter geregnet hat. Mit einer Ente drauf. Ich fahre da nicht hin, da ist noch was drin.«"], [["!fund_f_ubahn"], "»Am Mehringdamm klopft es seit zwei Tagen. Die Leute sagen, das ist die U-Bahn. Die U-Bahn klopft nicht, junges Ding.«"], [["!fund_f_sterne"], "»Auf dem Schuttberg im Süden steht ein Haus, da kann man die Sterne einschalten. Kein Witz. Ich war mal drin. Danach habe ich drei Tage nichts verkauft.«"],
	[["!fund_f_garten"], "»In Dahlem wohnt einer im Glashaus und unterhält sich mit leeren Töpfen. Der ist nicht verrückt, der ist Botaniker.«"], [["!fund_f_flak"], "»Die mit dem Seil haben ihr Lager im Humboldthain. Den Code kennt jeder, der weiß, wann ihr Chef Geburtstag hat. Und der redet von nichts anderem.«"], [["!fund_f_boje"], "»Da schwimmt neuerdings eine Boje im Norden. Neu! Wer baut denn heute was Neues?«"], [[], "»Nichts gehört. Und das ist kein gutes Zeichen, sonst höre ich immer was.«"]]

static func text(t: String) -> String:
	if not t.contains("@mettke"): return t
	for m in METTKE: if Spiel.pruefe(m[0]): return m[1]
	return t

static func bekannt(o: String) -> bool: return WISSEN[o].any(func(b): return Spiel.pruefe(b))
static func erledigt(f: String) -> bool: return Spiel.f("fund_" + f) or (f == "f_glocke" and Spiel.f("anselm_vorbei"))
static func zu_sehen(f: String) -> bool: return sichtbar(FUNDE[f][2]) and (f != "f_glocke" or Spiel.quest("kanal9") > 0)

# --- Was schon zu sehen ist ---------------------------------------------------------------
static var _g := PackedByteArray()
static func gelaende(p: Vector2) -> int:
	if _g.is_empty(): _g = (JSON.parse_string(FileAccess.get_file_as_string("res://karten/berlin_gelaende.json")).g as String).to_ascii_buffer()
	return _g[clampi(int(p.y / 20), 0, NY - 1) * NX + clampi(int(p.x / 20), 0, NX - 1)] - 48

static func vorbereiten() -> void:
	if Spiel.aufgedeckt.length() != NX * NY: Spiel.aufgedeckt = "0".repeat(NX * NY); decke_auf(LAGE.alex, 260)
	if Spiel.boot.is_empty(): Spiel.boot = [LAGE.alex.x, LAGE.alex.y]
	for o: String in LAGE: if o != "alex" and bekannt(o): decke_auf(LAGE[o], 90)

static func decke_auf(p: Vector2, r: float) -> bool:
	var b := Spiel.aufgedeckt.to_ascii_buffer(); var neu := false
	if b.size() != NX * NY: return false
	for j in range(maxi(0, int((p.y - r) / 20)), mini(NY - 1, int((p.y + r) / 20)) + 1): for i in range(maxi(0, int((p.x - r) / 20)), mini(NX - 1, int((p.x + r) / 20)) + 1):
		if b[j * NX + i] == 48 and Vector2(i * 20 + 10, j * 20 + 10).distance_to(p) < r: b[j * NX + i] = 49; neu = true
	if neu: Spiel.aufgedeckt = b.get_string_from_ascii()
	return neu

static func sichtbar(p: Vector2) -> bool:
	var i := clampi(int(p.y / 20), 0, NY - 1) * NX + clampi(int(p.x / 20), 0, NX - 1)
	return i < Spiel.aufgedeckt.length() and Spiel.aufgedeckt[i] == "1"

static func tempo(p: Vector2) -> float: return TEMPO[gelaende(p)] * Ausbau.boot("motor")
static func dauer(a: Vector2, b: Vector2) -> int:
	var l := a.distance_to(b); var h := 0.0; var n := maxi(1, int(l / 20))
	for i in n: h += l / n / tempo(a.lerp(b, (i + .5) / n))
	return maxi(1, ceili(h))

## Zufaellige Begegnung, neue zuerst
static func waehle() -> String:
	var topf: Array = []
	for e: String in EREIGNIS:
		var d: Dictionary = EREIGNIS[e]; var war: bool = Spiel.f("seen_" + e)
		if (war and not d.get("oft", false)) or not Spiel.pruefe(d.bed): continue
		for i in int(d.g) * (1 if war else 3): topf.append(e)
	return topf.pick_random() if not topf.is_empty() else ""
