class_name Reise extends RefCounted
## Was zwischen zwei Staedten passiert: Begegnungen auf dem Meer, Naechte im Kormoran und was deine Begleiter von dir halten.

## {id: {"n" Titel, "u" Untertitel, "bed" Bedingungen, "por" Portraet, "ab" Mindestflugzeit}}
const EREIGNIS := {
	"e_weiss": {"n": "Etwas auf dem Flügel", "u": "Neunhundert Meter über dem Meer", "bed": ["!lore_frei", "!ab3_vorbei"], "ab": 4},
	"r_boot": {"n": "Ein Rettungsboot", "u": "Leer, aber das Licht brennt"},
	"r_flasche": {"n": "Flaschenpost", "u": "Schlägt gegen den Schwimmer"},
	"r_piraten": {"n": "Ein Netz über dem Wasser", "u": "Und Leute, die daran ziehen", "por": "hai", "ab": 4},
	"r_wal": {"n": "Etwas Großes", "u": "Atmet neben dem Kormoran", "ab": 5},
	"r_sturm": {"n": "Wetter", "u": "Von allen Seiten", "ab": 6},
	"r_funk": {"n": "Kanal 16", "u": "Eine Stimme, sehr weit weg", "ab": 8},
	"r_drohne": {"n": "Eine Drohne im Wasser", "u": "Sie blinkt noch"},
	"r_insel": {"n": "Oyelaran & Tochter", "u": "Laden auf einer Insel aus Plastik", "ab": 4},
	"r_kopfgeld": {"n": "Zwei Boote", "u": "Mit deinem Bild am Mast", "bed": ["_verhasst"], "por": "schuetze"},
	"r_dank": {"n": "Ein Boot mit Lampions", "u": "Es hupt", "bed": ["_beliebt"]},
	"r_tanker": {"n": "Ein Tanker ohne Mannschaft", "u": "Treibt seit 2049", "ab": 5},
	"r_schule": {"n": "Das Schulboot", "u": "Zwölf Schwimmwesten, eine Lehrerin", "ab": 3},
	"r_brief": {"n": "Post aus Berlin", "u": "Von Hatice, per Kurierdrohne", "bed": ["!hatice_tot"]},
	"r_traum": {"n": "Drei Uhr nachts", "u": "Der Motor brummt, du schläfst", "ab": 8},
	"r_motor": {"n": "Stille", "u": "Das ist kein gutes Zeichen", "ab": 5},
	"r_kira1": {"n": "Nachtwache", "u": "Kira, vorn auf dem Bug", "wer": "kira", "por": "kira"},
	"r_kira2": {"n": "Nachtwache", "u": "Kira, vorn auf dem Bug", "wer": "kira", "por": "kira", "bed": ["seen_r_kira1"], "nah": 4},
	"r_zehn1": {"n": "Nachtwache", "u": "Nummer zehn sitzt aufrecht", "wer": "zehn", "por": "zehn"},
	"r_zehn2": {"n": "Nachtwache", "u": "Nummer zehn sitzt aufrecht", "wer": "zehn", "por": "zehn", "bed": ["seen_r_zehn1"], "nah": 4},
	"r_pip1": {"n": "Nachtwache", "u": "Pip kann nicht schlafen", "wer": "pip", "por": "pip"},
	"r_pip2": {"n": "Nachtwache", "u": "Pip kann nicht schlafen", "wer": "pip", "por": "pip", "bed": ["seen_r_pip1"], "nah": 4}}

## Wer auf dem Wrack steht, wenn du dort landest
const BESATZUNG := {
	"piraten": {"p2": "pirat", "p3": "pirat", "g1": "piratin", "g3": "piratin", "p5": "pirat"},
	"kopfgeld": {"p2": "jaeger", "g1": "piratin", "g3": "piratin", "p3": "pirat"},
	"tanker": {"p1": "krabbe", "p5": "krabbe", "g3": "krabbe", "g2": "krabbe"}}
const FIGUREN := {
	"pirat": {"n": "Treibgutfischer", "u": "Alles, was schwimmt, gehört ihm", "bild": "hai_5", "por": "hai", "grp": "beute", "feind": ["beute_feind"], "mut": 62, "hp": 42, "ap": 7, "waffe": "axt", "s": [8, 13], "wap": 4, "rw": 1, "fert": 63, "aus": 6, "rs": 2, "flink": 5, "xp": 65, "ton": "blech", "beute": [["tang", 1, .5], ["schrott", 1, .6]]},
	"piratin": {"n": "Netzwerferin", "u": "Trifft auch bei Seegang", "bild": "schuetze_7", "por": "schuetze", "grp": "beute", "feind": ["beute_feind"], "mut": 58, "hp": 34, "ap": 7, "waffe": "nagler", "s": [6, 11], "wap": 3, "rw": 9, "fert": 64, "aus": 9, "rs": 1, "flink": 6, "xp": 65, "ton": "nagler", "beute": [["naegel", 14, 1], ["leucht", 4, .5]]},
	"jaeger": {"n": "Kopfgeldjäger", "u": "Hat dein Bild gefaltet in der Tasche", "bild": "horcher_2", "por": "schuetze", "wer": true, "grp": "beute", "feind": ["beute_feind"], "mut": 999, "hp": 72, "ap": 8, "waffe": "haken", "s": [9, 15], "wap": 3, "rw": 2, "fert": 70, "aus": 8, "rs": 4, "flink": 5, "xp": 180, "ton": "blitz", "beute": [["mantel", 1, .6], ["tran", 2, 1]]},
	"oyelaran": {"n": "Oyelaran & Tochter", "u": "Alles aus dem Meer, nichts gewaschen", "por": "", "bild": "frau_0", "grp": "see"}}
const LADEN := {"oyelaran": [["tran", 4], ["tang", 6], ["bolzen", 16], ["naegel", 40], ["leucht", 14], ["muenze", 3], ["haken2", 1], ["mantel", 1], ["schrott", 4]]}
const TRUHE := {"kiste_a": {"n": "Kiste auf der Brücke", "drin": [["tran", 2], ["schrott", 2], ["bolzen", 8]], "geld": 60}, "kiste_b": {"n": "Kiste im Bug", "schloss": 55, "drin": [["leucht", 8], ["muenze", 2], ["tang", 2]], "geld": 90}}

const D := {
	"e_weiss": {
		"erst": {"t": "Etwas läuft auf dem Flügel. Es läuft gegen den Wind, elf Schritte, Pause, elf Schritte. Dann klopft es an die Scheibe, höflich, mit einem Ring aus Stahl. Im Helm brennt weißes Licht.", "do": ["set:ab3_gesehen"], "a": [
			{"t": "(Den Kormoran auf den Rücken legen.)", "probe": ["flink", 7], "zu": "rolle", "nein": "scheibe"},
			{"t": "Lore. Heinz steht noch am Alex. (Und die Scheibe aufschieben.)", "wenn": ["krause_weiss", "!lore_tot", "!krause_tot"], "zu": "lore"},
			{"t": "(Die Scheinwerfer auf Überlast legen.)", "probe": ["mechanik", 52], "zu": "licht", "nein": "scheibe"},
			{"t": "Die Intendantin hat mich zum Tee eingeladen. Sie stören.", "wenn": ["haus_einladung"], "zu": "tee"},
			{"t": "(Die Tür aufreißen und zutreten.)", "zu": "tritt"}]},
		"rolle": {"t": "Einen Moment lang ist das Meer oben. Der Weiße läuft noch drei Schritte weiter, weil ihm niemand gesagt hat, dass der Boden jetzt woanders ist. Dann wird er sehr klein.", "do": ["set:ab3_vorbei", "xp:200"], "a": [{"t": "(Wieder richtig herum fliegen.)", "zu": ""}]},
		"scheibe": {"t": "Die Scheibe bekommt einen Riss, dann einen zweiten. Ein Handschuh greift herein und hat dich am Kragen, bevor du einen Satz zu Ende denken kannst. Du beißt hinein. Es schmeckt nach Strom.", "do": ["schaden:14"], "a": [{"t": "(Zutreten.)", "zu": "tritt"}]},
		"tritt": {"t": "Es ist, als würdest du gegen einen Kühlschrank treten, der dich mitnehmen will. Ihr hängt beide halb aus der Tür. Irgendetwas reißt, zum Glück an ihm. Er fällt lautlos, die Arme ausgestreckt, und sieht dabei die ganze Zeit zu dir hoch.", "do": ["schaden:16", "set:ab3_vorbei", "xp:180", "gib:zelle:3"], "a": [{"t": "(Die Tür zumachen. Beim dritten Versuch.)", "zu": ""}]},
		"licht": {"t": "Vier Scheinwerfer, doppelte Spannung, eine halbe Sekunde. Er hebt beide Hände vor den Helm, wie jemand, der nachts die Küche betritt. Dann lässt er los.", "do": ["set:ab3_vorbei", "xp:200"], "a": [{"t": "(Sicherungen zählen.)", "zu": ""}]},
		"tee": {"t": "Der Ring hält inne. Im Helm flackert es, als würde jemand in einem Kalender blättern. »Vermerkt«, sagt die Stimme. Dann setzt er sich auf den Flügel, die Hände auf den Knien, und fliegt ein Stück mit. Irgendwann, zwischen zwei Wolken, ist er nicht mehr da.", "do": ["set:ab3_vorbei", "xp:160"], "a": [{"t": "(Weiterfliegen.)", "zu": ""}]},
		"lore": {"t": "Der Ring sinkt. Hinter dem Glas ist auf einmal ein Gesicht, sehr alt, sehr wach. »Der Bus?«, fragt sie. Du nickst. Sie dreht sich um, damit du an die zwei Hebel kommst. Es ist eng zu dritt im Kormoran. Sie schläft bis zur Landung, mit offenem Mund, und hält dabei deinen Ärmel fest.", "do": ["set:lore_frei", "set:lore_erkannt", "set:ab3_vorbei", "set:lore_flug", "xp:320"], "a": [{"t": "(Den leeren Anzug aus der Tür schieben.)", "zu": ""}]}},
	"r_boot": {
		"erst": {"t": "Ein orangefarbenes Rettungsboot, zwanzig Sitze, alle leer. Vorn brennt eine Lampe, als hätte sie jemand gerade erst angemacht. Auf einem Sitz steht ein Teller mit einem Fischbrötchen. Es ist noch warm.", "a": [
			{"t": "Genau hinsehen.", "probe": ["auge", 6], "zu": "gesehen", "nein": "leer"},
			{"t": "Das Brötchen essen.", "zu": "essen"},
			{"t": "Die Vorräte mitnehmen und weiter.", "zu": "vorrat"},
			{"t": "Nichts anfassen. Weiterfliegen.", "zu": ""}]},
		"gesehen": {"t": "Unter der Plane bewegt sich eine Zehe. Du sagst nichts. Du legst zwei Verbände neben den Teller, laut genug, dass man es hört. Als ihr abhebt, winkt eine Hand aus der Plane. Dann eine zweite. Dann neunzehn.", "do": ["xp:140", "set:reise_boot"], "a": [{"t": "(Zurückwinken.)", "zu": ""}]},
		"leer": {"t": "Niemand. Nur das Gefühl, dass jemand die Luft anhält.", "a": [{"t": "Die Vorräte mitnehmen.", "zu": "vorrat"}, {"t": "Weiterfliegen.", "zu": ""}]},
		"essen": {"t": "Es ist ausgezeichnet. Während du kaust, sagt eine sehr kleine Stimme unter der Plane: »Das war meins.«", "a": [{"t": "Entschuldigung! Hier, Tee.", "wenn": ["hat:tee:1"], "zu": "tee", "do": ["nimm:tee:1"]}, {"t": "Entschuldigung!", "zu": "gesehen"}, {"t": "(Schnell abheben.)", "zu": ""}]},
		"tee": {"t": "Die Plane geht hoch. Zwanzig Leute, ein Becher. Sie reichen ihn herum, bis er leer ist, und jeder sagt, er sei noch heiß.", "do": ["xp:180"], "a": [{"t": "Gute Fahrt euch.", "zu": ""}]},
		"vorrat": {"t": "Vier Flaschen, zwei Verbände. Als du den Deckel schließt, seufzt das Boot. Boote seufzen nicht.", "do": ["gib:wasser:4", "gib:tang:2"], "a": [{"t": "(Nicht umdrehen.)", "zu": ""}]}},
	"r_flasche": {
		"erst": {"t": "»An alle, die das finden: Uns geht es gut. Wir haben einen Baum. Es ist ein kleiner Baum. Bitte kommt nicht her, sonst kommen alle, und dann ist es kein kleiner Baum mehr, sondern kein Baum.« Darunter eine Zeichnung und, sehr klein, eine Position.", "a": [
			{"t": "Die Position auswendig lernen und den Zettel essen.", "zu": "gegessen"},
			{"t": "Eine Antwort schreiben.", "zu": "antwort"},
			{"t": "Die Position verkaufen. Jemand zahlt sicher.", "zu": "verkauft"}]},
		"gegessen": {"t": "Schmeckt nach Salz und Bleistift. Du wirst nie jemandem davon erzählen. Aber an schlechten Tagen wirst du daran denken, dass es irgendwo einen Baum gibt, der klein ist, weil alle still waren.", "do": ["set:reise_baum", "xp:120"], "a": [{"t": "(Kauen.)", "zu": ""}]},
		"antwort": {"t": "»Danke für die Nachricht. Wir kommen nicht. Wie heißt er?« Du wirfst die Flasche zurück. Es ist unwahrscheinlich, dass sie je ankommt. Es war auch unwahrscheinlich, dass sie dich gefunden hat.", "do": ["set:reise_baum", "xp:140"], "a": [{"t": "Gute Reise.", "zu": ""}]},
		"verkauft": {"t": "Der nächste Funker zahlt hundertfünfzig, ohne zu verhandeln. Das ist das Unangenehme daran.", "do": ["geld:150", "set:reise_baum_weg"], "a": [{"t": "(Zählen.)", "zu": ""}]}},
	"r_piraten": {
		"erst": {"t": "Ein Netz spannt sich zwischen zwei Wracks, genau in eurer Flughöhe. Der Kormoran hängt darin wie eine Fliege. Auf dem Tanker nebenan stehen fünf Leute und sehen zufrieden aus. »Treibgut!«, ruft einer. »Alles, was in unserem Netz hängt, ist Treibgut! Das ist Seerecht!«", "a": [
			{"t": "Seerecht, Artikel vier: Wer Treibgut birgt, zahlt den Eigentümer aus.", "probe": ["reden", 54], "zu": "recht", "nein": "gelacht"},
			{"t": "(Das Halteseil durchschießen.)", "probe": ["schiessen", 60], "zu": "seil", "nein": "daneben"},
			{"t": "Sechzig Watt, und ihr flickt das Netz selbst.", "wenn": ["geld:60"], "zu": "zahlt", "do": ["geld:-60"]},
			{"t": "Dann kommt und holt es euch. (Kampf)", "zu": "", "do": ["see:piraten"]}]},
		"gelacht": {"t": "»Artikel vier! Hast du gehört? Der hat Artikel!« Sie lachen so sehr, dass einer ins Wasser fällt. Danach lachen sie nicht mehr.", "a": [{"t": "Sechzig Watt.", "wenn": ["geld:60"], "zu": "zahlt", "do": ["geld:-60"]}, {"t": "Also gut. (Kampf)", "zu": "", "do": ["see:piraten"]}]},
		"daneben": {"t": "Der Schuss trifft den Kochtopf. Es wird sehr ruhig auf dem Tanker. Das war das Mittagessen.", "a": [{"t": "Oh. (Kampf)", "zu": "", "do": ["see:piraten"]}]},
		"recht": {"t": "Sie beraten sich. Einer holt ein sehr nasses Buch. »Da steht … Mist. Da steht das wirklich.« Sie zahlen dir vierzig Watt aus und entschuldigen sich für das Netz. Das Buch behalten sie im Auge.", "do": ["geld:40", "xp:180"], "a": [{"t": "Ordnung muss sein.", "zu": ""}]},
		"seil": {"t": "Ein Schuss, ein Ton wie eine gerissene Saite, und das Netz fällt den fünf Leuten genau auf die Köpfe. Von oben sieht es aus wie ein guter Fang.", "do": ["xp:180"], "a": [{"t": "Alles, was im Netz hängt!", "zu": ""}]},
		"zahlt": {"t": "»Angenehmer Kunde«, sagt der Größte und schneidet euch los. »Sag's weiter.«", "do": ["xp:40"], "a": [{"t": "Lieber nicht.", "zu": ""}]}},
	"r_wal": {
		"erst": {"t": "Neben euch taucht ein Rücken auf, länger als der Kormoran, dann länger als zwei. Kabel sind darin eingewachsen, und hinter dem Auge sitzt ein Kasten mit einer Seriennummer. Er schwimmt genau so schnell wie ihr. Er schaut.", "a": [
			{"t": "Den Kasten über Funk abschalten.", "probe": ["hacken", 56], "zu": "frei", "nein": "nein"},
			{"t": "Landen und die Kabel herausschneiden, eins nach dem anderen.", "probe": ["heilen", 48], "zu": "frei2", "nein": "nein"},
			{"t": "Nur danebenfliegen. Eine Weile.", "zu": "weile"}]},
		"nein": {"t": "Er zuckt, einmal, und das Meer zuckt mit. Dann schaut er wieder. Er wirkt nicht böse. Er wirkt, als hätte er das schon öfter erlebt.", "a": [{"t": "Dann eben nur danebenfliegen.", "zu": "weile"}]},
		"frei": {"t": "Der Kasten piept, blinkt und wird dunkel. Achtundvierzig Jahre Messwerte hören auf. Der Wal holt Luft, als wäre es das erste Mal, und taucht senkrecht ab. Es dauert sehr lange, bis die Wasseroberfläche wieder zu ist.", "do": ["xp:220", "set:reise_wal", "gib:schrott:2"], "a": [{"t": "Mach's gut, Nummer 0031.", "zu": ""}]},
		"frei2": {"t": "Du stehst bis zur Hüfte in einem Tier. Er hält still, die ganze Stunde, beim letzten Kabel zittert er. Danach drückt er den Kormoran mit der Stirn an, ganz sacht, wie jemand, der eine Tür schließt, hinter der jemand schläft.", "do": ["xp:260", "set:reise_wal", "heile"], "a": [{"t": "(Die Hand auf die Stirn legen.)", "zu": ""}]},
		"weile": {"t": "Zwanzig Minuten lang fliegt ihr nebeneinander her. Niemand sagt etwas. Als er abdreht, merkst du, dass du die ganze Zeit im gleichen Takt geatmet hast.", "do": ["xp:90", "heile"], "a": [{"t": "(Weiteratmen.)", "zu": ""}]}},
	"r_sturm": {
		"erst": {"t": "Der Horizont ist weg. Wo er war, steht eine Wand aus Wasser, und dahinter noch eine. Der Kormoran klappert mit allem, was er hat.", "a": [
			{"t": "Zwischen den Wellen hindurch. Tief, ganz tief.", "probe": ["flink", 7], "zu": "durch", "nein": "treffer"},
			{"t": "Die Klappen auf Handbetrieb, volle Kraft gegen den Wind.", "probe": ["mechanik", 52], "zu": "durch2", "nein": "treffer"},
			{"t": "Kira, übernimm.", "wenn": ["begleiter"], "zu": "kira"},
			{"t": "Zehn, halt den Flügel fest.", "wenn": ["mit_zehn"], "zu": "zehn"},
			{"t": "Umfliegen. Dauert eben länger.", "zu": "umweg"}]},
		"durch": {"t": "Links Wasser, rechts Wasser, oben Wasser. Eine Möwe fliegt einen Moment lang neben euch her und sieht genauso überrascht aus. Dann ist es vorbei, und du merkst, dass du schreist, vor Freude.", "do": ["xp:200"], "a": [{"t": "NOCH MAL!", "zu": ""}]},
		"durch2": {"t": "Der Kormoran steht in der Luft wie ein Drachen. Dreißig Minuten lang schiebst du eine Klappe gegen einen Ozean. Deine Arme erzählen dir davon noch am nächsten Tag.", "do": ["xp:200"], "a": [{"t": "Braves Boot.", "zu": ""}]},
		"kira": {"t": "Sie sagt kein Wort. Sie schiebt dich nur zur Seite, klemmt die Harpune quer ins Steuer und fliegt eine Kurve, die es nicht geben dürfte. »Mein Vater ist so gefahren«, sagt sie danach. »Und danach bin ich so gefahren, damit ich nicht so ende wie mein Vater. Verstehst du?«", "do": ["xp:140", "nah:kira:2"], "a": [{"t": "Ja.", "zu": ""}]},
		"zehn": {"t": "Nummer zehn steigt hinaus, hält sich mit einer Hand am Rumpf fest und mit der anderen den Flügel gerade. Er steht so eine Stunde lang im Sturm. »ICH HABE ERFAHRUNG MIT STEHEN«, sagt er, als er tropfend wieder hereinkommt.", "do": ["xp:140", "nah:zehn:2"], "a": [{"t": "Hier, ein Handtuch.", "zu": ""}]},
		"treffer": {"t": "Die dritte Welle war näher, als sie aussah. Als du wieder oben und unten unterscheiden kannst, fehlt eine Kiste, und dein Bein zeigt in eine ungewohnte Richtung.", "do": ["wunde:bein", "xp:60"], "a": [{"t": "Au. Weiter.", "zu": ""}]},
		"umweg": {"t": "Acht Stunden am Rand entlang. Es ist langweilig, trocken und vollkommen richtig.", "do": ["zeit:8", "xp:40"], "a": [{"t": "Weiter.", "zu": ""}]}},
	"r_funk": {
		"erst": {"t": "»Leuchtturm Süd, Leuchtturm Süd. Ich frage alle Schiffe. Ist da jemand? Ich frage nur so.« Pause. »Ist da jemand?« Der Stimme nach fragt sie das jede Nacht.", "a": [
			{"t": "Hier Kormoran. Ich bin da.", "zu": "da"},
			{"t": "(Zuhören, ohne zu antworten.)", "zu": "still"},
			{"t": "(Kanal wechseln.)", "zu": ""}]},
		"da": {"t": "Sehr lange nur Rauschen. Dann: »Oh.« Und dann: »Moment. Ich setze mich. … Ich hatte mir für diesen Fall etwas aufgeschrieben, aber der Zettel ist neun Jahre alt und handelt von Kartoffeln.«", "a": [
			{"t": "Erzähl von den Kartoffeln.", "zu": "kartoffeln"}, {"t": "Ich muss leider weiter.", "zu": "kurz"}]},
		"kartoffeln": {"t": "Ihr redet bis zum Morgen. Über Kartoffeln, über Lampenöl, über einen Mann, der 2061 mit einem Boot losgefahren ist, um Salz zu holen. Als der Empfang schwächer wird, sagt sie: »Du hörst gut zu. Das ist schwerer als Reden. Ich habe es neun Jahre lang geübt.«", "do": ["fert:reden:5", "xp:160", "set:reise_funk"], "a": [{"t": "Gute Nacht, Leuchtturm Süd.", "zu": ""}]},
		"kurz": {"t": "»Natürlich, natürlich. Es war sehr schön. Danke, dass Sie da waren.« Es klingt, als würde jemand einen Zettel wieder falten.", "do": ["xp:40"], "a": [{"t": "(Weiterfliegen.)", "zu": ""}]},
		"still": {"t": "Sie fragt noch viermal. Dann sagt sie: »Na dann, bis morgen«, und es wird still. Du warst da. Du hast es nur nicht gesagt.", "a": [{"t": "Hier Kormoran.", "zu": "da"}, {"t": "(Weiterfliegen.)", "zu": ""}]}},
	"r_drohne": {
		"erst": {"t": "Eine Schwarmdrohne treibt auf dem Rücken, die drei Beine in der Luft. Sie muss von oben gefallen sein. Als der Schatten des Kormorans auf sie fällt, geht ihr Licht an. »HIER EINHEIT 4117. ICH HABE MEINEN PLATZ VERLOREN. KÖNNEN SIE MIR SAGEN, WO MEIN PLATZ IST?«", "a": [
			{"t": "Du musst nicht zurück. Du bist fertig.", "zu": "fertig"},
			{"t": "(Aufschrauben. Da sind gute Teile drin.)", "zu": "teile"},
			{"t": "Was siehst du da oben, wenn du über den Wolken bist?", "zu": "oben"}]},
		"fertig": {"t": "»FERTIG.« Sie lässt das Wort eine Weile im Kreis laufen. »DAS STEHT NICHT IN MEINER LISTE. DARF ICH ES HINZUFÜGEN?« Dann geht das Licht aus, diesmal langsam.", "do": ["xp:110", "nah:zehn:1"], "a": [{"t": "Gute Arbeit, 4117.", "zu": ""}]},
		"teile": {"t": "Vier gute Platinen, eine Handvoll Zellen. Beim letzten Kabel sagt sie: »ACH, DA IST ER JA.« Du weißt nicht, was sie meint. Hoffentlich den Platz.", "do": ["gib:schrott:4", "geld:40", "nah:zehn:-2"], "a": [{"t": "(Weiter.)", "zu": ""}]},
		"oben": {"t": "»OBEN IST ES BLAU. JEDEN TAG. ICH DACHTE, DAS WISSEN ALLE.« Pause. »HAT IHNEN DAS NIEMAND GESAGT?«", "do": ["set:reise_blau", "xp:160", "nah:kira:1", "nah:pip:1"], "a": [{"t": "Nein. Danke.", "zu": "fertig"}]}},
	"r_insel": {
		"erst": {"t": "Eine Insel aus Plastikflaschen, Netzen und Kühlschränken, groß wie ein Fußballfeld. Darauf ein Laden mit Vordach und Klingel. »Wir haben alles«, sagt die Frau an der Kasse. »Wir haben es uns nicht ausgesucht, aber wir haben es.«", "a": [
			{"t": "Zeigen Sie mal.", "zu": "", "do": ["laden:oyelaran"]},
			{"t": "Und Ihre Tochter?", "zu": "tochter"},
			{"t": "Ein andermal.", "zu": ""}]},
		"tochter": {"t": "»Hinten. Sie baut die Insel weiter. Vierzig Zentimeter am Tag, Richtung Westen. Sie sagt, irgendwann stößt sie an Amerika, und dann ist sie zu Fuß da.«", "do": ["einmal:reise_insel:xp:40"], "a": [{"t": "Zeigen Sie mir Ihre Ware.", "zu": "", "do": ["laden:oyelaran"]}, {"t": "Grüßen Sie sie.", "zu": ""}]}},
	"r_kopfgeld": {
		"erst": {"t": "Sie warten auf einem treibenden Tanker, mit dem Wind im Rücken. Am Mast hängt ein Bild von dir. Es ist kein gutes Bild, aber es ist ein guter Preis. »Nichts Persönliches«, ruft der im Anzug. »Doch, ein bisschen. Mein Cousin wohnt da.«", "a": [
			{"t": "Was zahlen sie? Ich zahle zwanzig mehr.", "wenn": ["geld:140"], "probe": ["handeln", 50], "zu": "gekauft", "nein": "teurer"},
			{"t": "Er hat recht, dein Cousin. Sag ihm, dass es mir leidtut.", "probe": ["reden", 62], "zu": "leid", "nein": "teurer"},
			{"t": "Dann los. (Kampf)", "zu": "", "do": ["see:kopfgeld"]}]},
		"teurer": {"t": "»Schön gesagt. Wir schießen trotzdem.«", "a": [{"t": "(Kampf)", "zu": "", "do": ["see:kopfgeld"]}]},
		"gekauft": {"t": "»Hundertvierzig? Dann haben wir Sie heute leider nicht angetroffen.« Er hängt das Bild ab, faltet es und gibt es dir. »Zur Erinnerung. Sie gucken komisch darauf.«", "do": ["geld:-140", "xp:120"], "a": [{"t": "Das ist mein Gesicht.", "zu": ""}]},
		"leid": {"t": "Er senkt die Waffe nicht, aber er schaut an ihr vorbei. »Das hätte er gern selbst gehört.« Er denkt nach. »Schreiben Sie es auf. Ich bringe es ihm. Das ist mehr wert als der Preis, und wenn nicht, finde ich Sie wieder.«", "do": ["xp:240", "set:reise_reue"], "a": [{"t": "(Schreiben. Es dauert.)", "zu": ""}]}},
	"r_dank": {
		"erst": {"t": "Ein schmales Boot, behängt mit Lampions, hupt sich die Seele aus dem Leib. »Bist du die Strippe? Bist du's? Meine Oma sagt, du hast bei uns …« Der Rest geht im Hupen unter. Dann kommt ein Korb an einer Angel herüber.", "a": [
			{"t": "Vielen Dank!", "zu": "korb"},
			{"t": "Ich habe nur Kabel gezogen.", "zu": "nur"}]},
		"korb": {"t": "Warmes Brot, zwei Klarsaft, eine selbst gestrickte Mütze mit einem Loch für die Antenne. Und ein Zettel: »Komm mal wieder vorbei, wenn nichts kaputt ist.«", "do": ["gib:brot:2", "gib:tran:2", "xp:80"], "a": [{"t": "(Die Mütze aufsetzen.)", "zu": ""}]},
		"nur": {"t": "»Das hat meine Oma auch gesagt! Dass du das sagst! Sie hat gewettet!« Aus dem Korb wird ein zweiter Korb. Offenbar hat die Oma gewonnen.", "do": ["gib:brot:3", "gib:tran:2", "gib:tee:2", "xp:110"], "a": [{"t": "Grüß deine Oma.", "zu": ""}]}},
	"r_tanker": {
		"erst": {"t": "Ein Tanker, halb gesunken, ganz still. Am Heck brennt Licht, aber es ist nur eine Lampe, die niemand ausgemacht hat. Über das Deck laufen Dinge mit zu vielen Beinen.", "a": [
			{"t": "Landen und das Deck durchsuchen.", "zu": "", "do": ["see:tanker"]},
			{"t": "Die Tanks von oben anbohren und Treibstoff nehmen.", "probe": ["mechanik", 50], "zu": "sprit", "nein": "nein"},
			{"t": "Weiterfliegen.", "zu": ""}]},
		"sprit": {"t": "Zweihundert Liter, achtundvierzig Jahre gereift. Der Kormoran rülpst einmal und fliegt dann, als wäre er zwanzig Jahre jünger.", "do": ["geld:80", "zeit:-3", "xp:120"], "a": [{"t": "Zum Wohl.", "zu": ""}]},
		"nein": {"t": "Der Bohrer trifft Ballastwasser. Und einen Aal. Der Aal nimmt es persönlich.", "a": [{"t": "Doch lieber landen.", "zu": "", "do": ["see:tanker"]}, {"t": "Weiterfliegen.", "zu": ""}]}},
	"r_schule": {
		"erst": {"t": "»Kinder, das ist ein Flugboot. Wer weiß, wie es fliegt?« Zwölf Arme gehen hoch, zwei davon aus Chrom. Die Lehrerin lächelt müde herüber. »Sie haben eine Frage frei«, sagt sie zu ihnen. Sie beraten sich lange. Dann fragt die Kleinste: »Was ist eigentlich über den Wolken?«", "a": [
			{"t": "Blau. Jeden Tag. Ich habe es von jemandem, der dort war.", "wenn": ["reise_blau"], "zu": "blau"},
			{"t": "Die Sonne. Sie ist noch da. Sie ist nur gerade nicht zu sehen.", "zu": "sonne"},
			{"t": "Ich weiß es nicht. Ich bin unterwegs, um es herauszufinden.", "zu": "ehrlich"},
			{"t": "Noch mehr Wolken.", "zu": "wolken"}]},
		"blau": {"t": "Zwölf Köpfe gehen nach oben. »Blau wie mein Eimer?« »Blauer«, sagst du. Als ihr abhebt, haben sie den Eimer auf den Mast gestellt und salutieren ihm.", "do": ["xp:200", "set:reise_kinder"], "a": [{"t": "(Salutieren.)", "zu": ""}]},
		"sonne": {"t": "»Wie eine Lampe, die jemand zugedeckt hat?« »Genau so.« »Und warum deckt sie keiner auf?« Die Lehrerin schaut dich an, als wollte sie das auch gern wissen.", "do": ["xp:150", "set:reise_kinder"], "a": [{"t": "Daran arbeite ich.", "zu": ""}]},
		"ehrlich": {"t": "Das gefällt ihnen am besten. Ein Erwachsener, der etwas nicht weiß! Sie schreiben es auf. Die Kleinste gibt dir eine Murmel mit, »für wenn du's weißt«.", "do": ["xp:180", "gib:muenze:1", "set:reise_kinder"], "a": [{"t": "Ich komme und sage es euch.", "zu": ""}]},
		"wolken": {"t": "»Siehste«, sagt ein Junge zu einem anderen. Der andere sagt nichts. Er schaut noch einmal hoch und dann nicht mehr.", "do": ["nah:kira:-1", "nah:pip:-1"], "a": [{"t": "(Weiterfliegen.)", "zu": ""}]}},
	"r_brief": {
		"erst": {"t": "»Strippe. Hier läuft alles. Das ist gelogen, aber es läuft. @berlin Zange fragt, ob du seinen großen Schraubenschlüssel hast. Ich habe Nein gesagt. Hast du ihn? Komm heil zurück. Hatice.«", "a": [
			{"t": "(Unter dem Sitz nachsehen.)", "zu": "schluessel"}, {"t": "(Den Brief einstecken.)", "zu": ""}]},
		"schluessel": {"t": "Da liegt er. Du schickst ihn mit der Kurierdrohne zurück, zusammen mit einer Entschuldigung und etwas Tee. Die Drohne schwankt stark.", "do": ["xp:60", "nah:kira:1"], "a": [{"t": "Grüße an alle.", "zu": ""}]}},
	"r_traum": {
		"erst": {"t": "@traum", "a": [{"t": "(Aufwachen.)", "zu": "wach"}]},
		"wach": {"t": "Der Motor brummt. Das Wasser ist schwarz, der Himmel ist schwarz, und dazwischen fliegt ihr, zwei Meter hoch, als wäre das genug Platz.", "do": ["heile", "xp:50"], "a": [{"t": "Es ist genug.", "zu": ""}]}},
	"r_motor": {
		"erst": {"t": "Der Motor macht ein Geräusch wie ein Löffel in einer Teetasse, dann gar keins mehr. Der Kormoran setzt auf und schaukelt. Rundherum: Wasser, in alle Richtungen gleich viel.", "a": [
			{"t": "Ausbauen, reinigen, gut zureden.", "probe": ["mechanik", 46], "zu": "heil", "nein": "pech"},
			{"t": "Rudern.", "probe": ["kraft", 7], "zu": "rudern", "nein": "pech"},
			{"t": "Pip, du bist König. Tu etwas.", "wenn": ["mit_pip"], "zu": "pip"},
			{"t": "Warten, bis jemand vorbeikommt.", "zu": "pech"}]},
		"heil": {"t": "Es war eine Möwenfeder im Ansaugstutzen. Du steckst sie an den Kompass. Er zeigt seitdem ein bisschen besser.", "do": ["xp:140"], "a": [{"t": "Weiter geht's.", "zu": ""}]},
		"rudern": {"t": "Sechs Stunden. Deine Arme gehören dir nicht mehr. Aber kurz vor dem Hafen springt der Motor von allein an, aus Scham.", "do": ["zeit:6", "xp:160"], "a": [{"t": "ACH, JETZT.", "zu": ""}]},
		"pip": {"t": "Pip steigt auf den Rumpf und hält eine Rede. Es geht um Treue, Dichtungen und die Würde kleiner Motoren. Beim Wort »Knecht« springt er an. Pip ist mehr überrascht als alle anderen und sagt es niemandem. Doch, er sagt es allen.", "do": ["xp:120", "nah:pip:3"], "a": [{"t": "Lang lebe der König.", "zu": ""}]},
		"pech": {"t": "Es wird Abend, Nacht, Morgen. Dann kommt ein Fischer, haut einmal mit der flachen Hand auf die Haube, und alles läuft. Er will dafür zwanzig Watt und dass du nie jemandem erzählst, wo er gehauen hat.", "do": ["zeit:14", "geld:-20", "xp:40"], "a": [{"t": "Danke.", "zu": ""}]}},
	"r_kira1": {
		"erst": {"t": "Kira ölt die Harpune, die schon geölt ist. »Juno hat gefunkt. Sie sagt, sie schläft wieder durch.« Sie wischt sich die Hände ab. »Ich nicht. Komisch, oder? Eine Woche lang wollte ich nur, dass sie rauskommt. Jetzt ist sie raus, und ich sitze am anderen Ende der Welt und passe auf jemand anderen auf.«", "a": [
			{"t": "Du musst nicht auf mich aufpassen.", "zu": "muss"},
			{"t": "Ich schlafe besser, wenn du wach bist.", "zu": "gut"},
			{"t": "Und wer passt auf dich auf?", "zu": "wer"}]},
		"muss": {"t": "»Doch. Hast du dich mal laufen sehen?« Aber sie lächelt dabei, und zwar in die richtige Richtung.", "do": ["nah:kira:1"], "a": [{"t": "Gute Wache.", "zu": ""}]},
		"gut": {"t": "Sie sagt lange nichts. »Mein Vater hat das auch immer gesagt. Zu meiner Mutter.« Dann schiebt sie dir ihre Decke hinüber, ohne hinzusehen.", "do": ["nah:kira:3", "heile"], "a": [{"t": "(Einschlafen.)", "zu": ""}]},
		"wer": {"t": "»Die Harpune.« Pause. »Das war ein Witz.« Pause. »Glaube ich.«", "do": ["nah:kira:2"], "a": [{"t": "Ab jetzt wechseln wir uns ab.", "zu": ""}]}},
	"r_kira2": {
		"erst": {"t": "»Ich zeige dir was.« Sie stellt sich hinter dich, dreht deine Schultern, schiebt deinen Ellbogen einen Finger breit nach unten. »Mein Vater ist hinausgefahren, weil er nicht warten konnte. Ich habe lange gedacht, das sei Mut. Es war nur Ungeduld. Zielen ist das Gegenteil davon. Atme. Und jetzt nicht schießen.«", "do": ["fert:schiessen:10", "set:kira_vertraut", "xp:120"], "a": [
			{"t": "Nicht schießen?", "zu": "nicht"}]},
		"nicht": {"t": "»Genau. Wenn du das kannst, triffst du alles andere von allein.« Ihr steht noch eine Weile so da und schießt nicht. Es ist erstaunlich schwer.", "a": [{"t": "Danke, Kira.", "zu": ""}]}},
	"r_zehn1": {
		"erst": {"t": "Nummer zehn sitzt so gerade, dass der Kormoran davon gerade fliegt. »DARF ICH ETWAS FRAGEN. ICH HABE HEUTE VIERMAL ENTSCHIEDEN, WOHIN ICH SCHAUE. LINKS, LINKS, OBEN, LINKS. IST DAS DIE ÜBLICHE MENGE?«", "a": [
			{"t": "Manche schaffen an einem Tag keine einzige.", "zu": "keine"},
			{"t": "Du kannst so oft, wie du willst.", "zu": "viele"},
			{"t": "Warum viermal links?", "zu": "links"}]},
		"keine": {"t": "»DANN WAR ES EIN GUTER TAG.« Er schaut nach oben. »FÜNF.«", "do": ["nah:zehn:3"], "a": [{"t": "Gute Nacht, Zehn.", "zu": ""}]},
		"viele": {"t": "»OHNE LIMIT.« Etwas in ihm läuft hörbar schneller. »ICH WERDE DAS LANGSAM ANGEHEN.«", "do": ["nah:zehn:2"], "a": [{"t": "Vernünftig.", "zu": ""}]},
		"links": {"t": "»LINKS SASSEN SIE. ICH WOLLTE SEHEN, OB SIE NOCH DA SIND.«", "do": ["nah:zehn:3"], "a": [{"t": "Ich sage dir Bescheid, bevor ich gehe.", "zu": ""}]}},
	"r_zehn2": {
		"erst": {"t": "»ICH HABE ÜBER DR. SHIRANE NACHGEDACHT. SIE HAT MIR ETWAS FALSCHES GESAGT, DAMIT ICH BLEIBE. SIE HABEN MIR ETWAS RICHTIGES GESAGT, UND ICH BIN AUCH GEBLIEBEN. NUR WOANDERS.« Er öffnet eine Klappe an seinem Arm und nimmt eine Panzerplatte heraus. »ICH BRAUCHE SIE NICHT MEHR SO DICK. ICH STEHE JA NICHT MEHR ALLEIN HERUM.«", "do": ["set:zehn_vertraut", "gib:panzer3:1", "xp:140"], "a": [
			{"t": "Das ist ein Stück von dir.", "zu": "stueck"}]},
		"stueck": {"t": "»JA. ICH HABE NACHGELESEN. SO MACHT MAN DAS.«", "a": [{"t": "Danke, Zehn.", "zu": ""}]}},
	"r_pip1": {
		"erst": {"t": "»Es ist so verdammt groß hier draußen.« Pip hält sich am Sitz fest. »In der Tube hört man immer eine Wand. Wenn man pfeift, kommt es zurück. Hier pfeife ich, und weg ist es.« Er pfeift. Es ist weg.", "a": [
			{"t": "(Zurückpfeifen.)", "zu": "pfeifen"},
			{"t": "Du wolltest doch die Welt sehen.", "zu": "welt"},
			{"t": "Ein König fürchtet sich nicht.", "zu": "koenig"}]},
		"pfeifen": {"t": "Er schaut dich an. Pfeift noch einmal, zwei Töne höher. Du auch. Nach einer Weile ist es fast ein Lied und das Meer fast ein Zimmer.", "do": ["nah:pip:3"], "a": [{"t": "(Weiterpfeifen.)", "zu": ""}]},
		"welt": {"t": "»Ich wollte, dass die Welt mich sieht. Das ist etwas völlig anderes, das merke ich gerade.«", "do": ["nah:pip:1"], "a": [{"t": "Sie sieht dich.", "zu": ""}]},
		"koenig": {"t": "»Könige fürchten sich ununterbrochen, mein Lieber. Wir haben bloß bessere Hüte.«", "do": ["nah:pip:2"], "a": [{"t": "Schlaf gut, Majestät.", "zu": ""}]}},
	"r_pip2": {
		"erst": {"t": "Pip zählt etwas unter der Decke, es klimpert. »Der Zoll. Zwanzig Jahre Treppe und Geländer. Ich habe nie etwas davon ausgegeben. Weißt du, warum ich kassiert habe? Damit sie jeden Tag bei mir vorbeimüssen. Fünf Watt für ein ›Morgen, Pip‹. Das war günstig, wenn du mich fragst.«", "a": [
			{"t": "Morgen, Pip.", "zu": "morgen"}, {"t": "Gib es ihnen zurück.", "zu": "zurueck"}]},
		"morgen": {"t": "Er lacht, dann nicht mehr, dann doch wieder. »Hier. Für dich, zum Ausgeben. Und ich zeige dir, wie man jemandem Geld abnimmt, ohne dass er es übel nimmt. Es liegt am Hut. Nein, wirklich.«", "do": ["geld:180", "fert:handeln:10", "set:pip_vertraut", "xp:120"], "a": [{"t": "Kostet das Geländer extra?", "zu": ""}]},
		"zurueck": {"t": "»Allen dreihundert? Mit einem Zettel dazu? ›Morgen. Pip.‹« Er schaut den Beutel an, als wäre er gerade leichter geworden. »Du bist ein teurer Umgang. Komm her, ich zeige dir das mit dem Hut.«", "do": ["fert:handeln:14", "set:pip_vertraut", "set:pip_zoll", "xp:180"], "a": [{"t": "Majestät.", "zu": ""}]}}}

## Was Begleiter zu deinen Taten sagen: {tat: {wer: [Naehe, Satz]}}
const MEINUNG := {
	"ny_streik": {"kira": [2, "Vierhundert Leute, ein Buch. So geht das also auch."], "pip": [1, "Dreimal verkauft! Ich hätte viermal geschafft."]},
	"ny_kauf": {"kira": [-1, "Du hast ihm Geld gegeben. Dem."], "pip": [1, "Guter Preis für ein Stück Himmel."]},
	"ld_glocke": {"kira": [1, "Trocken und unter Leuten. Das ist schon viel."], "zehn": [1, "DIE GLOCKE HAT MICH GEGRÜSST."]},
	"ps_brot": {"kira": [2, "Wenn wir je wieder streiten, erinnere mich an diese Kruste."], "zehn": [1, "ICH HABE EIN STÜCK GEHALTEN. ES WAR WARM."], "pip": [1, "Ein König isst zuerst. Also zuletzt. Ist noch was da?"]},
	"ps_verrat": {"kira": [-4, "Sechzig Leute mit Geburtstag. Ich will heute nicht mit dir reden."], "zehn": [-3, "ER HAT NUR GEBACKEN."], "pip": [-2, "Man verrät keinen Bäcker. Das ist die einzige Regel, die ich habe."]},
	"is_kai": {"kira": [2, "Einundvierzig Jahre am falschen Kai. Sag Juno, ich rufe sie an."], "zehn": [2, "SIE HABEN BEIDE GEWARTET. ICH KENNE DAS."], "pip": [1, "Ich habe nicht geweint. Das ist Gischt."]},
	"ka_loch": {"kira": [-3, "Das stand da seit viereinhalbtausend Jahren. Nichts steht so lange. Außer das."], "zehn": [-3, "SIE HATTE ZEIT. JETZT HAT SIE EIN LOCH."], "pip": [-1, "Tja. Durchzug."]},
	"ka_antwort": {"zehn": [2, "SIE STEHT AUCH GERN. WIR HABEN UNS VERSTANDEN."], "kira": [1, "Du hast mit einer Statue diskutiert und gewonnen."]},
	"du_gaeste": {"kira": [2, "Zweihundert Leute in echten Betten. Ich halte noch mal die Harpune, geh du in den Pool."], "zehn": [2, "KARIM UND ICH HABEN ÜBER HANDTÜCHER GESPROCHEN. ER IST SEHR GUT."], "pip": [1, "Kein Zoll? An so einer Tür? Verschwendung. Schöne Verschwendung."]},
	"du_schlaf": {"kira": [-3, "Zweihundert Betten hinter der Tür, und wir sind einfach wieder raus."], "zehn": [-3, "KARIM HAT DIE TÜR WIEDER GESCHLOSSEN. ICH HABE IHN NICHT GEFRAGT, WARUM."], "pip": [-1, "Eine Tür, die zubleibt. Das kenne ich. Von der anderen Seite."]},
	"mu_dosen": {"kira": [1, "Halb eins. Auf die Minute. Ich heirate diese Stadt."], "pip": [1, "Fünftausend Leute, und keiner klaut eine Dose. Unheimlich."]},
	"mu_schatten": {"kira": [-3, "Du hast ihm den Schatten verkauft. Den SCHATTEN."], "zehn": [-1, "WER BEZAHLT, WENN ES NACHT IST?"], "pip": [1, "Das ist teuflisch. Schreibst du mir das auf?"]},
	"sh_haende": {"kira": [2, "Ich habe heute meine Quittung überkritzeln lassen. War schön."], "zehn": [2, "SIE HABEN IHRE HÄNDE ANGESEHEN. ICH AUCH MEINE."], "pip": [1, "Neunzigtausend Arme verschenkt. Mir wird schwindlig."]},
	"sh_name": {"kira": [-4, "Eine Unterschrift. Du hast nicht mal gezittert."], "zehn": [-3, "ER HATTE HEUTE NOCH SEINE HÄNDE."], "pip": [-2, "Einen aus der eigenen Schicht? Das macht man nicht."]},
	"ri_bass": {"kira": [2, "Ich habe nicht getanzt. Und du hast nichts gesehen."], "pip": [2, "Ich habe eine Dame kennengelernt! Sie war eine Box."], "zehn": [1, "DER BODEN WAR SEHR FREUNDLICH."]},
	"tk_robos": {"kira": [2, "Der eine hat mir die Harpune getragen. Ganz vorsichtig."], "zehn": [4, "VIER. NEUN. SIE HABEN MICH ERKANNT."], "pip": [1, "Acht Untertanen auf einen Schlag. Du kannst das."]},
	"tk_opfer": {"kira": [-2, "Der Motor summt. Hörst du das nicht?"], "zehn": [-8, "DAS WAREN MEINE KOLLEGEN."]},
	"tk_zug": {"kira": [1, "Eine Station. Und alle haben geheult. Ich auch, aber leiser."], "pip": [3, "Ein ZUG! Unter Tage hatte ich nur die Schienen!"]},
	"tk_rat": {"kira": [2, "Kein Chef. Mal sehen, wie lange. Ich hoffe, lange."], "pip": [-1, "Ein Rat. In meinem Reich gab es das nicht. In meinem Reich gab es … na ja."]},
	"tk_rika": {"kira": [0, "Sie ist hart. Aber sie friert nicht für sich allein."], "zehn": [-1, "SIE HAT MICH FRÜHER GEÖLT. SIE WAR DAMALS LEISER."]},
	"tk_okabe": {"kira": [-3, "Zweihundert Watt. Ich merke mir die Zahl."], "zehn": [-2, "ICH HABE GEDACHT, SIE SIND NICHT KÄUFLICH. ENTSCHULDIGUNG."], "pip": [0, "Zweihundert? Ich hätte dreihundert genommen. Und mich auch geschämt."]},
	"tk_sato": {"kira": [-5, "Einen Arzt. Wenn du mich mal verkaufst, sag mir vorher den Preis."], "zehn": [-4, "ER HAT SEINE SCHUHE AUSGEZOGEN, UM NIEMANDEN ZU WECKEN."], "pip": [-3, "Nein. Nein, das ist nicht lustig."]},
	"tk_zehn": {"kira": [2, "Du hast es ihm gesagt. Ich hätte weggesehen."]}}
## Und zu dem, was es in jeder Stadt gibt
const MEINUNG_JEDE := {
	"offen_b": {"kira": [1, "Alle drin, bevor es losging. So macht man das."], "zehn": [1, "NIEMAND FEHLT. ICH HABE GEZÄHLT."], "pip": [1, "Himmel weg, Leute noch da. Sauber."]},
	"offen_n": {"kira": [-4, "Die standen da draußen. Du hast sie gesehen, und du hast den Hebel umgelegt."], "zehn": [-3, "ICH HÄTTE SIE GEWARNT, WENN SIE GEFRAGT HÄTTEN."], "pip": [-3, "Man sagt doch Bescheid. Sogar ich sage Bescheid."]},
	"zu": {"kira": [0, "Also grau. Na gut. Grau kenne ich."], "zehn": [0, "DANN BLEIBT NOCH ETWAS, WORAUF MAN WARTEN KANN."], "pip": [1, "Deckel drauf. Ich fühle mich gleich wohler."]},
	"blut": {"kira": [-3, "Das waren Leute. Keine Bande. Leute."], "zehn": [-4, "SIE HABEN AUFGEHÖRT. ICH HABE GEWARTET, OB SIE WIEDER ANFANGEN."], "pip": [-4, "Ich kann kein Blut sehen. Ich dachte, du auch nicht."]}}

## Was Zehn und Pip von den Staedten halten (Kira hat ihre Saetze in den Stadtdateien)
const LAGE := {
	"zehn": {"newyork": "ALLE SCHAUEN NACH OBEN, UM PREISE ZU LESEN. ICH HABE NACH OBEN GESCHAUT, UM NACH OBEN ZU SCHAUEN.", "london": "HIER STELLT MAN SICH AN. ICH HABE MICH ANGESTELLT. ES GAB NICHTS. ES WAR SCHÖN.", "paris": "EINE STUNDE LICHT FÜR JEDEN. ICH HABE MEINE VERSCHENKT. ICH LEUCHTE SELBST.", "istanbul": "MAN HAT MIR TEE GEGEBEN. ICH HABE IHN GEHALTEN, BIS ER KALT WAR. DER WIRT HAT GENICKT.", "kairo": "SIE SITZT SEIT VIEREINHALBTAUSEND JAHREN. ICH HABE SIE GEFRAGT, OB MAN SICH DARAN GEWÖHNT. SIE SAGT: NEIN.", "dubai": "KARIM IST SEHR HÖFLICH. ICH FÜHLE MICH NEBEN IHM WIE EIN KRAN.", "mumbai": "ZWEIHUNDERTTAUSEND DOSEN. JEDE KOMMT AN. ICH HABE DREI JAHRZEHNTE GEBRAUCHT, UM NICHT ANZUKOMMEN.", "shanghai": "HIER FRAGT MAN MICH, WEM ICH GEHÖRE. ICH HABE GESAGT: ICH SCHAUE GERADE.", "tokio": "MAN HAT MICH GEGRÜSST. MIT NAMEN. FRÜHER HABE NUR ICH GEGRÜSST.", "rio": "ICH HABE MICH BEWEGT, OHNE DASS ES NÖTIG WAR. MEHRMALS. BITTE SAGEN SIE ES NIEMANDEM."},
	"pip": {"newyork": "Treppen ohne Zoll! Achtzig Stockwerke! Diese Stadt ist eine Beleidigung und eine Goldgrube.", "london": "Zu Hause. Riecht nach Zug und Tee. Sag Imogen, ich hätte zugenommen, das ärgert sie.", "paris": "Eine Schlange für Licht. Ich habe einem den Platz vor mir verkauft. Und dann zurückgegeben. Ich weiß auch nicht, was mit mir los ist.", "istanbul": "Zwei Fähren, ein Kai, und niemand kassiert. Ich lerne hier viel über verpasste Gelegenheiten.", "kairo": "Das da ist eine Königin, oder? Diese Haltung! Dieses Kinn! Ich habe mich verbeugt. Von Kollege zu Kollegin.", "dubai": "Zweitausend Handtücher. Mit Monogramm. Nur nicht meinem.", "mumbai": "Ich habe eine Dose bekommen, die nicht für mich war. Ich habe sie zurückgebracht! Wer bin ich eigentlich?", "shanghai": "Geliehene Arme. Und ich dachte, ich sei ein Halsabschneider.", "tokio": "Kapseln! Zwei mal vier Meter! Endlich eine Stadt, die weiß, wie groß ein Zimmer sein muss.", "rio": "Zu hell, zu laut, zu warm. Ich gehe hier nie wieder weg. Doch. Aber ungern."}}
const NAH := [[8, "vertraut dir"], [3, "mag dich"], [-2, "schaut noch"], [-99, "zweifelt an dir"]]

static func naehe_wort(id: String) -> String:
	var n := int(Spiel.naehe.get(id, 0))
	for z in NAH: if n >= z[0]: return z[1]
	return ""

## Sucht eine Begegnung fuer diesen Flug aus ("" = ruhiger Flug)
static func waehle(stunden: int) -> String:
	var nacht: Array = []; var tag: Array = []
	for e: String in EREIGNIS:
		var d: Dictionary = EREIGNIS[e]
		if Spiel.f("seen_" + e) or stunden < int(d.get("ab", 2)): continue
		if d.has("wer") and (not d.wer in Spiel.team or int(Spiel.naehe.get(d.wer, 0)) < int(d.get("nah", -99))): continue
		var gut := true
		for b: String in d.get("bed", []):
			if b == "_verhasst": gut = gut and Daten.REIHE.any(func(o): return Spiel.ansehen(o) <= -35)
			elif b == "_beliebt": gut = gut and Daten.REIHE.any(func(o): return Spiel.ansehen(o) >= 30)
			else: gut = gut and Spiel.pruefe([b])
		if not gut: continue
		if d.has("wer"): nacht.append(e)
		else: tag.append(e)
	if "e_weiss" in tag: tag.erase("e_weiss"); if Spiel.entschieden() >= 4 or Spiel.f("angebot_ja"): return "e_weiss" # Haus Stille schickt noch einmal jemanden
	if stunden >= 8 and not nacht.is_empty() and randf() < .45: return nacht.pick_random()
	if "r_kopfgeld" in tag and randf() < .5: return "r_kopfgeld"
	if tag.is_empty() or randf() > .8: return ""
	return tag.pick_random()

static func text(t: String) -> String:
	if t.contains("@berlin"): t = t.replace("@berlin", "Der Himmel ist wieder zu, aber jeden Morgen um sieben stehen welche auf dem Steg und schauen nach." if Spiel.f("berlin_offen") else "Es ist ruhig, seit der Zähler weg ist. Manche vermissen ihn. Sie sagen, man wusste wenigstens, worauf man wartet.")
	if t.contains("@traum"):
		var s := "Du hängst an einem Seil. Es kommt aus den Wolken und hört nicht auf. Am anderen Ende zieht jemand, ganz vorsichtig."
		if Spiel.morde() > 0: s = "Du gehst durch ein Zimmer voller Leute. Sie rücken zur Seite, höflich. Du kennst sie alle. Keiner von ihnen lebt noch. Einer sagt: »Pass auf die Stufe auf.«"
		elif Spiel.f("tk_sato_verraten") or Spiel.f("wei_verraten") or Spiel.f("bastien_verraten"): s = "Jemand klopft. Du machst auf, und da ist niemand, nur ein Paar Schuhe, sehr ordentlich nebeneinander. Sie sind noch warm."
		elif Spiel.f("reise_baum"): s = "Du sitzt unter einem Baum. Er reicht dir bis zum Knie. Es ist der größte Baum der Welt, und du passt genau darunter."
		elif Spiel.offene() >= 5: s = "Über dir ist ein Riss, so breit wie ein Finger. Du steckst die Hand hindurch. Auf der anderen Seite ist es warm, und jemand hält sie fest."
		t = t.replace("@traum", s)
	return t
