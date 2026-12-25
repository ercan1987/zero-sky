extends RefCounted
## Das Sperrwerk: Wer das Tor schliesst, macht London trocken und ein Dorf nass
const FIGUREN := {
	"marsh": {"n": "Edwina Marsh", "u": "Torwartin am Sperrwerk", "wer": true, "bild": "marsh_0", "por": "marsh", "grp": "london", "mut": 80, "hp": 50, "ap": 7, "waffe": "haken", "s": [7, 13], "wap": 3, "rw": 2, "fert": 60, "aus": 4, "rs": 2, "flink": 4, "xp": 40, "ton": "blitz", "beute": [["haken", 1, 1], ["wasser", 1, 1]]},
	"fenn": {"n": "Tobias Fenn", "u": "Muschelbauer, spricht für die Marsch", "wer": true, "bild": "fenn_0", "por": "fenn", "grp": "london", "mut": 55, "hp": 44, "ap": 7, "s": [4, 9], "wap": 3, "rw": 1, "fert": 54, "aus": 5, "rs": 1, "flink": 4, "xp": 20, "beute": [["fisch", 3, 1]]},
	"marschleute": {"n": "Marschbauer", "u": "Wohnt flussabwärts", "bild": "lotse_0", "por": "lotse", "grp": "london", "bummelt": true, "mut": 35, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 1, .7]]},
}
const DINGE := {"zum_sperrwerk": "Zum Sperrwerk in der Themse"}
const VIERTEL := {"london_sperrwerk": {"n": "Sperrwerk Themse", "u": "Fünf Tore, eins davon klemmt seit 2049", "musik": "london", "sonne": Color(.96, 1.0, 1.0), "schatten": Color(.72, .80, .82),
	"BESETZUNG": {"p1": "marsh", "p3": "fenn", "p2": "marschleute", "p4": "marschleute", "p6": "marschleute", "g4": "marschleute", "g2": "marschleute"},
	"DINGE": {"tor6": "Steuerung von Tor 6", "gezeiten": "Gezeitenuhr", "funk": "Funkgerät mit Schachbrett", "zum_haupt": "Zum Uhrturm"}}}
const DIALOGDINGE := {"tor6": "ld_tor", "gezeiten": "ld_gezeiten", "funk": "ld_funk"}
const WICHTIG := {"tor6": ["quest:ld_tor:1", "tor_getriebe"], "gezeiten": ["ld_takt_idee", "!ld_uhr_richtig"], "funk": ["quest:ld_schach:2"]}
const HINWEISE := {}
const SPRUECHE := {
	"marschleute": [[["tor_zu", "!tor_takt", "!marsch_tube"], "»Mein Haus hatte Stelzen von zwei Metern. Das Wasser hatte zwei Meter zehn.«"], [["marsch_tube"], "»Achtzehn Grad, immer! Und kein Wind! Meine Frau hat Kopfschmerzen von der Stille.«"], [["tor_takt"], "»Zweimal am Tag geht das Tor auf und zu, auf die Minute. Die Muscheln haben sich dran gewöhnt. Mein Mann noch nicht.«"], "»In der Stadt sagen sie Mündung. Wir sagen zu Hause.«", "»Muscheln merken alles. Wenn die zugehen, gehst du auch besser zu.«", "»Die Alte am Tor grüßt jeden Morgen. Sie winkt mit der ganzen Laterne.«"],
	"lotse": [[["!marsh_getroffen"], "»Am Sperrwerk klemmt Tor sechs. Seit achtundvierzig Jahren. Grünes Tor, dann flussabwärts, bitte rechts halten.«"], [["tor_zu"], "»Haben Sie das gesehen? Eine Bordsteinkante! Mitten auf der Straße! Ich habe mich draufgesetzt.«"], [["tor_takt"], "»Die Uhr geht richtig. Zwölf Minuten! Ich weiß gar nicht, was ich mit denen anfangen soll.«"]]}
const KISTEN := {
	"london_sperrwerk/kiste_a": {"n": "Werkzeugkiste der Ingenieure", "drin": [["walze", 1], ["schrott", 2]]},
	"london_sperrwerk/kiste_b": {"n": "Wartungskasten Pfeiler 4", "schloss": 54, "drin": [["haken2", 1], ["tran", 1]], "geld": 40},
	"london_sperrwerk/kiste_c": {"n": "Seekiste", "drin": [["buch_ld", 1], ["fisch", 2]]}}
const LADEN := {"fenn": [["fisch", 10], ["wasser", 4], ["tang", 4], ["bolzen", 14], ["naegel", 40], ["harpune2", 1]]}
const NEBEN := {
	"ld_tor": ["Tor sechs", {
		1: "Tor 6 im Themse-Sperrwerk klemmt seit dem Einschlag offen. Schließt man es, sinkt das Wasser in London um einen Meter: trockener Boden, zum ersten Mal seit achtundvierzig Jahren, und Luft für die Tube. Flussabwärts staut es sich dann, und das Marschdorf mit seinen hundertzwanzig Leuten geht unter. Torwartin Marsh will schließen, Tobias Fenn will leben.",
		9: "Tor 6 hat sich bewegt oder nicht. Beides war eine Entscheidung."}],
	"ld_schach": ["Ein Zug pro Woche", {
		1: "Edwina Marsh spielt seit neunzehn Jahren über Funk Schach mit einem Mann, den sie nur als »Leuchtturm« kennt. Seit elf Wochen ist die Frequenz tot, und sie ist am Zug: Springer auf e5. Sein Turm steht in Alexandria.",
		2: "Idris in Alexandria hat geantwortet: Läufer schlägt d3. Außerdem hat er dir gesagt, dass sie in drei Zügen matt ist, und dich gebeten, es nicht zu verraten.",
		9: "Die Partie geht weiter."}]}
const NEBEN_PERSON := {"ld_tor": "marsh", "ld_schach": "marsh"}
const TATEN := {
	"ld_takt": {"t": "In London gehen die Tore jetzt mit den Gezeiten auf und zu, und niemand wird mehr nass, der es nicht will.", "s": "»Stimmt es, dass Imogen ihre Uhr verstellt hat? Zwölf Minuten? Imogen?!«", "w": 7},
	"ld_umzug": {"t": "In London ist ein ganzes Dorf in die U-Bahn gezogen, damit die Stadt trocken wird.", "s": "»Die Marschleute wohnen jetzt unter der Erde. Sie sagen, es ist schön. Sie sagen es sehr oft.«", "w": 4},
	"ld_flut": {"t": "In London ist es trockener geworden. Gefragt, wohin das Wasser ging, hat keiner.", "s": "»Hundertzwanzig Leute auf Booten, die nirgends anlegen dürfen. Aber hübsche Straßen habt ihr jetzt.«", "w": -11}}
const MEINUNG := {
	"ld_takt": {"kira": [2, "Zwölf Minuten Hochmut, und alles war gelöst. Ich denke darüber nach, bei wem das noch so ist."], "zehn": [2, "ZWEIMAL AM TAG WARTEN SIE. UND ZWEIMAL AM TAG GEHT ES WEITER."], "pip": [2, "Mein Königreich hat jetzt trockene Kellertreppen! Und Muscheln!"]},
	"ld_umzug": {"kira": [0, "Sie haben die Muscheln in Eimern mitgenommen. Das hat mich fertiggemacht."], "pip": [1, "Hundertzwanzig neue Untertanen. Ohne Zoll. Ich werde alt."]},
	"ld_flut": {"kira": [-4, "Du hast ihnen das Wasser vor die Tür gestellt und bist gegangen."], "zehn": [-4, "SIE HABEN GEWUNKEN. ICH GLAUBE NICHT, DASS ES EIN GRUSS WAR."], "pip": [-3, "Ich habe Zoll genommen. Ich habe nie den Fluss genommen."]}}
const NACHKLANG := [
	[["tor_takt"], "Zweimal am Tag hebt sich Tor 6, und zweimal senkt es sich, und dazwischen gehört die Straße den Londonern und das Watt den Muschelbauern. Imogens Uhr geht seitdem richtig. Sie nennt es »vorläufig«."],
	[["tor_zu", "marsch_tube"], "In der Tube gibt es jetzt eine Haltestelle, die nach Tang riecht. Tobias Fenn zeigt den Kindern an der Wand, bis wohin zu Hause das Wasser stand."],
	[["tor_zu"], "In London geht man wieder über Pflaster. An klaren Abenden sieht man draußen in der Mündung ein paar Lichter treiben. Man hat sich angewöhnt, nicht hinzusehen."],
	[["tor_auf"], "Tor 6 klemmt weiter. Edwina Marsh ölt es jeden Morgen, damit es wenigstens leise klemmt, und winkt dem Dorf mit der Laterne."]]
const START := {
	"marsh": [[["tor_fertig"], "danach"], [["marsh_getroffen"], "wieder"]],
	"fenn": [[["tor_takt"], "froh"], [["marsch_tube", "tor_zu"], "unten"], [["tor_zu"], "nass"], [["tor_auf"], "danach"], [["fenn_getroffen"], "wieder"]],
	"ld_tor": [[["tor_fertig"], "danach"], [["tor_getriebe"], "wahl"]],
	"ld_gezeiten": [[["ld_uhr_richtig"], "danach"]],
	"ld_funk": [[["quest:ld_schach:9"], "danach"], [["quest:ld_schach:2"], "zug"]]}
const FRAGEN := {
	"imogen": {"an": {
		"wieder": [{"t": "Ihre Uhr geht zwölf Minuten vor. Ich bräuchte sie genau.", "wenn": ["ld_takt_idee", "!ld_uhr_richtig"], "zu": "uhr"}],
		"frei": [{"t": "Ihre Uhr geht zwölf Minuten vor. Ich bräuchte sie genau.", "wenn": ["ld_takt_idee", "!ld_uhr_richtig"], "zu": "uhr"}],
		"danach": [{"t": "Ihre Uhr geht zwölf Minuten vor. Ich bräuchte sie genau.", "wenn": ["ld_takt_idee", "!ld_uhr_richtig"], "zu": "uhr"}]},
		"neu": {
			"uhr": {"t": "Genau? Mein Kind, diese Uhr geht vor, seit ich hier bin. Damit wir rechtzeitig fertig sind, falls etwas ist. Es ist nie etwas gewesen. Das spricht doch für die Uhr.", "a": [
				{"t": "Das Sperrwerk hängt an Ihrem Schlag. Mit zwölf Minuten Fehler ertrinkt ein Dorf.", "zu": "uhr2"},
				{"t": "Schon gut.", "zu": ""}]},
			"uhr2": {"t": "Ein Dorf. … Wissen Sie, was das Schwierige ist? Alle leben danach. Wenn ich sie richtig stelle, habe ich allen achtundvierzig Jahre lang zwölf Minuten gestohlen. Jeden Tag.", "a": [
				{"t": "Oder Sie schenken sie ihnen jetzt zurück.", "probe": ["reden", 48], "zu": "uhr3", "nein": "uhr_nein"},
				{"t": "Niemand wird böse sein. Alle werden heute zwölf Minuten länger schlafen.", "probe": ["stimme", 6], "zu": "uhr3", "nein": "uhr_nein"},
				{"t": "Ich könnte das Werk nachts selbst verstellen. (Leise.)", "probe": ["schleichen", 50], "zu": "uhr_heimlich", "nein": "uhr_nein"},
				{"t": "Denken Sie darüber nach.", "zu": ""}]},
			"uhr_nein": {"t": "Sie meinen es gut. Das haben die mit der Sommerzeit auch.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
			"uhr3": {"t": "Sie zieht einen Schlüssel aus dem Kragen, steigt eine Leiter hinauf, die sie nicht mehr steigen sollte, und dann steht London still. Zwölf Minuten lang schlägt nichts. Dann schlägt es. »So«, sagt sie. »Jetzt ist es, wie spät es ist.«", "do": ["set:ld_uhr_richtig", "xp:140", "ruf:4", "ton:glocke"], "a": [{"t": "Danke, Imogen.", "zu": ""}]},
			"uhr_heimlich": {"t": "In der Nacht hältst du das Pendel mit zwei Fingern an und zählst zwölf Minuten lang deinen eigenen Atem. Am Morgen steht sie vor dem Zifferblatt, sehr lange. Dann sagt sie, ohne sich umzudrehen: »Danke. Ich hätte mich nicht getraut.«", "do": ["set:ld_uhr_richtig", "xp:150"], "a": [{"t": "(Nichts gewesen sein lassen.)", "zu": ""}]}}},
	"pip": {"an": {
		"wieder": [{"t": "Hätten Sie Platz für hundertzwanzig Leute aus der Marsch?", "wenn": ["quest:ld_tor:1", "!marsch_tube"], "zu": "marsch"}],
		"danach": [{"t": "Hätten Sie Platz für hundertzwanzig Leute aus der Marsch?", "wenn": ["quest:ld_tor:1", "!marsch_tube"], "zu": "marsch"}]},
		"neu": {
			"marsch": {"t": "Aus der Marsch? Die mit den nassen Stiefeln? Ich habe einen leeren Bahnsteig auf der Bakerloo, trocken, zugfrei, mit Plakat. Was zahlen die?", "a": [
				{"t": "In Muscheln.", "probe": ["handeln", 40], "zu": "marsch_ja", "nein": "marsch_nein"},
				{"t": "Nichts. Sie sind König, also benehmen Sie sich.", "probe": ["reden", 52], "zu": "marsch_ja", "nein": "marsch_nein"},
				{"t": "Vergessen Sie es.", "zu": ""}]},
			"marsch_nein": {"t": "Ein König verschenkt keinen Bahnsteig. Ein König vermietet ihn, und zwar überhöht.", "a": [{"t": "Majestät.", "zu": ""}]},
			"marsch_ja": {"t": "Muscheln. Ich hatte seit der Schule keine Muscheln. Sagen Sie denen, der König lässt das Licht an. Und die sollen ihre Stiefel ausziehen, wir haben Teppich.", "do": ["set:marsch_tube", "xp:100"], "a": [{"t": "Ich richte es aus.", "zu": ""}]}}}}
const D := {
"marsh": {
	"erst": {"t": "Halt dich links, rechts fehlt das Geländer. Ich weiß es auch erst seit gestern. Marsh, Edwina. Ich bin die Torwartin. Ja, den Witz kenne ich. Fünf Tore, vier gehen, das sechste klemmt. Frag nicht, wo das fünfte ist.", "do": ["set:marsh_getroffen"], "a": [
		{"t": "Was passiert, wenn das sechste zugeht?", "zu": "tor"},
		{"t": "Wo ist das fünfte?", "zu": "fuenf"},
		{"t": "Links, verstanden.", "zu": ""}]},
	"fuenf": {"t": "Zählfehler im Bauplan. Zwei Jahre haben sie danach gesucht. Einer behauptet, er hätte es gefunden, aber der war auch Taucher und hatte Fieber.", "a": [{"t": "Und das sechste?", "zu": "tor"}]},
	"tor": {"t": "Dann hält das Sperrwerk zum ersten Mal wieder dicht. Das Wasser in London sinkt um einen Meter. Weißt du, was unter dem Wasser ist? Straße. Man könnte wieder über eine Straße gehen. Und die Tube würde aufhören zu schwitzen.", "do": ["quest:ld_tor:1"], "a": [
		{"t": "Und wohin geht das Wasser?", "zu": "wohin"}, {"t": "Warum tun Sie es dann nicht?", "zu": "klemmt"}]},
	"wohin": {"t": "Da runter. Auf die Seite, von der jeden Morgen jemand zurückwinkt. Hundertzwanzig Leute auf Stelzen. Ich habe ihnen gesagt, dass ich es eines Tages tue. Ich sage es ihnen seit zehn Jahren. Dann winke ich.", "a": [{"t": "Und was hält Sie auf?", "zu": "klemmt"}]},
	"klemmt": {"t": "Offiziell das Getriebe. Es braucht jemanden mit schmalen Händen und zwei Platinen. Inoffiziell weiß ich gar nicht, was ich täte, wenn es liefe. Reparier es, wenn du willst. Aber dann stehst du vor dem Rad, nicht ich.", "do": ["set:tor_auftrag"], "a": [
		{"t": "Ich sehe es mir an.", "zu": ""}]},
	"wieder": {"t": "Vier zu, eins offen, Wasser zwölf Grad. Also alles wie immer. Und bei dir?", "a": [
		{"t": "Was passiert, wenn das sechste Tor zugeht?", "wenn": ["quest:ld_tor:0"], "zu": "tor"},
		{"t": "Das Getriebe läuft. Und jetzt?", "wenn": ["tor_getriebe"], "zu": "undjetzt"},
		{"t": "Spielen Sie gegen sich selbst Schach?", "wenn": ["quest:ld_schach:0"], "zu": "schach"},
		{"t": "»Läufer schlägt d3«, soll ich sagen.", "wenn": ["quest:ld_schach:2"], "zu": "antwort"},
		{"t": "Kann ich mich aufwärmen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Alles wie immer.", "zu": ""}]},
	"ruhe": {"t": "Das Kabuff hat einen Ofen und einen Sessel. Der Sessel ist meiner, aber ich habe Schicht. Seit neunzehnhundert… egal.", "do": ["ruhe"], "a": [{"t": "Danke.", "zu": ""}]},
	"undjetzt": {"t": "Jetzt drehst du oder du drehst nicht. Ich habe mal gedacht, es gibt noch etwas dazwischen. Auf bei Ebbe, zu bei Flut, zweimal am Tag, auf die Minute. Dann hätte die Stadt ihren Meter und das Dorf sein Watt. Aber dafür müsste man die Tore an eine Uhr hängen, die stimmt. In dieser Stadt gibt es genau eine große Uhr, und die lügt.", "do": ["set:ld_takt_idee"], "a": [
		{"t": "Zwölf Minuten. Ich rede mit Imogen.", "zu": ""}, {"t": "Ich denke nach.", "zu": ""}]},
	"schach": {"t": "Gegen den Leuchtturm. Er funkt aus Alexandria, ich funke aus dem Kabuff, ein Zug pro Woche, neunzehn Jahre. Ich weiß nicht mal, wie er heißt. Er spielt wie jemand, der viel allein ist. Seit elf Wochen ist die Frequenz tot. Und ich bin dran!", "do": ["quest:ld_schach:1"], "a": [
		{"t": "Was wäre Ihr Zug?", "zu": "zug"}]},
	"zug": {"t": "Springer auf e5. Ich habe elf Wochen darüber nachgedacht, es ist ein großartiger Zug. Du hast doch ein Flugboot. Alexandria liegt bei Kairo. Klopf an den Turm und sag nur das. Springer e5. Er weiß dann schon.", "a": [{"t": "Springer e5. Merke ich mir.", "zu": ""}]},
	"antwort": {"t": "Läufer schlägt … Oh, dieser elende, wunderbare Mann. Warte. Warte! Er lebt also. Er lebt und nimmt mir den Bauern. Wie sieht er aus?", "a": [
		{"t": "Rote Mütze, weißer Bart, sehr freundliche Augen.", "zu": "antwort2"}]},
	"antwort2": {"t": "Rote Mütze. Neunzehn Jahre habe ich mir einen Hut vorgestellt. Hat er noch etwas gesagt?", "a": [
		{"t": "Dass Sie in drei Zügen matt sind.", "zu": "matt"},
		{"t": "Dass es ein großartiger Zug war.", "zu": "luege"}]},
	"matt": {"t": "In drei! … Tatsächlich. Hier, hier und da. Dann ist die Partie in drei Wochen vorbei, und dann? … Dann fangen wir eben eine neue an. Er bekommt Weiß. Danke, dass du es mir gesagt hast. Er hätte es mir nie gesagt. Er hätte absichtlich verloren.", "do": ["quest:ld_schach:9", "xp:200", "ruf:4", "gib:mantel:1", "set:schach_wahr"], "a": [{"t": "Rufen Sie ihn an. Der Kormoran hat ein Funkgerät.", "zu": "funk"}]},
	"luege": {"t": "Das hat er gesagt? Er hat neunzehn Jahre lang nichts gelobt, nicht mal meine Rochade. … Du bist ein schlechter Lügner, und ein netter. Ich sehe es ja selbst, Kind. In drei Zügen. Ich wollte nur wissen, ob du es mir sagst.", "do": ["quest:ld_schach:9", "xp:160", "gib:mantel:1"], "a": [{"t": "Rufen Sie ihn an. Der Kormoran hat ein Funkgerät.", "zu": "funk"}]},
	"funk": {"t": "Anrufen? Mit Stimme? Wir haben neunzehn Jahre lang gemorst. Was soll ich denn sagen? … Hallo? Meinst du, man sagt einfach Hallo?", "a": [{"t": "Das reicht für den Anfang.", "zu": ""}]},
	"danach": {"t": "So. Jetzt ist es entschieden, und ich weiß morgens nicht, wohin mit den Händen. Schöner Zustand. Ungewohnt.", "a": [
		{"t": "Spielen Sie gegen sich selbst Schach?", "wenn": ["quest:ld_schach:0"], "zu": "schach"},
		{"t": "»Läufer schlägt d3«, soll ich sagen.", "wenn": ["quest:ld_schach:2"], "zu": "antwort"},
		{"t": "Kann ich mich aufwärmen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Sie gewöhnen sich dran.", "zu": ""}]}},
"fenn": {
	"erst": {"t": "Riechst du das? Schlick, Salz und ein kleines bisschen Tod. Das ist gute Luft. Fenn. Wir ziehen hier Muscheln, wo früher ein Golfplatz war. Die Alte da oben am Tor schickt dich, oder du hast dich verlaufen.", "do": ["set:fenn_getroffen"], "a": [
		{"t": "Was wird aus euch, wenn sie das Tor schließt?", "zu": "dorf"},
		{"t": "Was hast du im Angebot?", "zu": "", "do": ["laden:fenn"]},
		{"t": "Verlaufen.", "zu": ""}]},
	"dorf": {"t": "Ein Meter Wasser mehr. Unsere Stelzen haben achtzig Zentimeter Luft. Ich bin kein Ingenieur, aber das kann ich. Sie sagt es uns jedes Jahr, sehr anständig. Und jedes Jahr sagen wir: Danke für die Warnung, wir haben gerade Saison.", "do": ["quest:ld_tor:1"], "a": [
		{"t": "In der Stadt würden dreihundert Leute aufatmen.", "zu": "stadt"},
		{"t": "Ihr könntet in die Tube ziehen.", "zu": "tube"},
		{"t": "Ich lasse das Tor, wie es ist.", "zu": "bleibt"}]},
	"stadt": {"t": "Glaube ich gern. Und sie werden uns ein Denkmal bauen, aus Muscheln. Weißt du, was mich ärgert? Dass sie recht haben und wir auch. Mit bösen Leuten wäre das leichter.", "a": [{"t": "Vielleicht gibt es etwas dazwischen.", "zu": "zwischen"}, {"t": "Ihr könntet in die Tube ziehen.", "zu": "tube"}]},
	"zwischen": {"t": "Zweimal am Tag kommt das Wasser, zweimal geht es. Mehr braucht eine Muschel nicht. Mehr brauchen wir auch nicht. Wenn das Tor das lernen könnte, würde ich der Alten einen Eimer pro Woche vor die Tür stellen.", "do": ["set:ld_takt_idee"], "a": [{"t": "Ich rede mit ihr.", "zu": ""}]},
	"tube": {"t": "Unter die Erde? Wo der Boden stillhält? Da wird mir schlecht. … Wenn es sein muss. Aber erst, wenn es dort wirklich einen Platz gibt, mit Namen an der Tür. Versprochen haben sie uns schon viel, meistens trockene Füße.", "a": [
		{"t": "Marlow lässt euch auf einen ganzen Bahnsteig.", "wenn": ["marsch_tube"], "zu": "packen"},
		{"t": "Ich kümmere mich darum.", "zu": ""}]},
	"packen": {"t": "Der Tubenkönig? Umsonst? Dann ist die Welt wirklich untergegangen. Gut. Ich sage es den anderen. Wir nehmen die Netze mit und die Eimer. Eine Muschel hält zwei Wochen ohne Meer. Mal sehen, wie lange wir.", "do": ["set:marsch_packt", "xp:60"], "a": [{"t": "Es tut mir leid um das Dorf.", "zu": ""}]},
	"bleibt": {"t": "Das ist nett. Dann winkt sie morgen wieder und wir auch. Aber schau nicht so zufrieden. In London steht heute Nacht wieder jemand bis zum Knie in der Küche.", "a": [{"t": "Dann lasse ich es klemmen.", "zu": "bleibt2"}, {"t": "Ich denke noch nach.", "zu": ""}]},
	"bleibt2": {"t": "Er gibt dir die Hand. Sie ist nass und kalt und sehr fest. »Weißt du, was das Beste an einem kaputten Tor ist?«, fragt er. »Dass keiner es zumacht.«", "do": ["set:tor_auf", "set:tor_fertig", "quest:ld_tor:9", "ruf:-3", "xp:90"], "a": [{"t": "Gute Saison.", "zu": ""}]},
	"wieder": {"t": "Ebbe in zwei Stunden. Falls du Gummistiefel hast, zieh sie an. Falls nicht, zieh sie auch an.", "a": [
		{"t": "Reden wir über das Tor.", "zu": "dorf"},
		{"t": "Was hast du im Angebot?", "zu": "", "do": ["laden:fenn"]},
		{"t": "Bis zur Ebbe.", "zu": ""}]},
	"froh": {"t": "Zweimal am Tag, auf die Minute! Ich habe der Alten einen Eimer vor die Tür gestellt. Sie hat ihn leer zurückgestellt, mit einem Zettel: Mehr Knoblauch.", "a": [
		{"t": "Was hast du im Angebot?", "zu": "", "do": ["laden:fenn"]}, {"t": "Sie hat recht.", "zu": ""}]},
	"unten": {"t": "Ich bin nur zum Holzholen hier. Das ist noch mein Dach, da, das im Wasser. Unten haben sie uns Tee gegeben. Alle waren sehr freundlich. Ich schlafe in Stiefeln, ich weiß auch nicht, warum.", "a": [
		{"t": "Was hast du im Angebot?", "zu": "", "do": ["laden:fenn"]}, {"t": "Pass auf dich auf, Tobias.", "zu": ""}]},
	"nass": {"t": "Du hast nicht mal vorher geklopft. Sie hat uns zehn Jahre lang jeden Herbst gewarnt. Und du drehst einfach. Geh. Nein, nicht auf den Steg, der hält nicht mehr.", "a": [{"t": "(Gehen.)", "zu": ""}]},
	"danach": {"t": "Klemmt noch. Schönes Geräusch, findest du nicht? So ein Tor, das nichts tut.", "a": [
		{"t": "Was hast du im Angebot?", "zu": "", "do": ["laden:fenn"]}, {"t": "Sehr beruhigend.", "zu": ""}]}},
"ld_tor": {
	"erst": {"t": "Ein grüner Schaltschrank und ein Rad, so groß wie ein Wagenrad. Fünf Lampen grün, eine rot. Hinter der Klappe sitzt ein Getriebe, in dem seit 2049 derselbe Schraubenschlüssel steckt.", "do": ["quest:ld_tor:1"], "a": [
		{"t": "Den Schlüssel herausfummeln und das Getriebe richten.", "probe": ["mechanik", 50], "zu": "laeuft", "nein": "nein"},
		{"t": "Zwei Platinen einsetzen und die Automatik neu starten. (2 Platinen)", "wenn": ["hat:schrott:2"], "zu": "platinen"},
		{"t": "Mit aller Kraft am Rad drehen.", "probe": ["kraft", 8], "zu": "laeuft", "nein": "nein"},
		{"t": "Lassen.", "zu": ""}]},
	"nein": {"t": "Das Rad bewegt sich einen Finger breit. Dann bewegt es sich einen Finger breit zurück.", "a": [{"t": "Anders versuchen.", "zu": "erst"}, {"t": "Aufgeben.", "zu": ""}]},
	"platinen": {"t": "Der Schrank blinkt, räuspert sich und spuckt den Schraubenschlüssel aus. Er verfehlt dich knapp.", "do": ["nimm:schrott:2"], "a": [{"t": "Danke für nichts.", "zu": "laeuft"}]},
	"laeuft": {"t": "Es läuft. Das Rad dreht sich leicht, viel zu leicht für das, was daran hängt. Tausendfünfhundert Tonnen Stahl warten auf deine Hand. Unten am Fluss hängt jemand Wäsche auf.", "do": ["set:tor_getriebe", "xp:90"], "a": [
		{"t": "Erst mit Marsh und Fenn reden.", "zu": ""}, {"t": "Entscheiden.", "zu": "wahl"}]},
	"wahl": {"t": "Das Rad. Ganz links steht ZU, ganz rechts AUF. In der Mitte hat jemand mit Bleistift ein Fragezeichen gemalt.", "a": [
		{"t": "An die Turmuhr koppeln: auf bei Ebbe, zu bei Flut.", "wenn": ["ld_uhr_richtig"], "zu": "takt"},
		{"t": "Schließen. Das Dorf ist schon unterwegs in die Tube.", "wenn": ["marsch_packt"], "zu": "zu_tube"},
		{"t": "Schließen. Sofort.", "wenn": ["!marsch_packt"], "zu": "zu"},
		{"t": "Offen lassen und den Schraubenschlüssel zurückstecken.", "zu": "auf"},
		{"t": "Noch nicht.", "zu": ""}]},
	"takt": {"t": "Kabel vom Funkmast zum Glockenturm, vom Glockenturm zum Tor. Dann wartet ihr. Um sechs Uhr vier schlägt Imogen, und Tor 6 hebt sich aus dem Fluss, langsam, tropfend, voller Tang. Sechs Stunden später senkt es sich wieder. Auf der einen Seite steht eine alte Frau und winkt mit der Laterne. Auf der anderen winken hundertzwanzig zurück.", "do": ["set:tor_takt", "set:tor_fertig", "quest:ld_tor:9", "tat:ld_takt", "ruf:14", "xp:340", "ton:glocke"], "a": [{"t": "(Zurückwinken.)", "zu": ""}]},
	"zu_tube": {"t": "Tor 6 sinkt. Es dauert elf Minuten. In London taucht erst ein Laternenpfahl auf, dann eine Bank, dann ein Zebrastreifen. Flussabwärts verschwindet ein Steg nach dem anderen. Keiner ruft. Sie haben alles mitgenommen, was sich tragen ließ, und die Tür abgeschlossen.", "do": ["set:tor_zu", "set:tor_fertig", "quest:ld_tor:9", "tat:ld_umzug", "ruf:8", "xp:240"], "a": [{"t": "(Das Rad loslassen.)", "zu": ""}]},
	"zu": {"t": "Tor 6 sinkt. In London taucht eine Straße auf, und irgendwo jubelt jemand. Flussabwärts jubelt keiner. Einer steht auf seinem Dach und schaut herüber, ganz ruhig, als wollte er sich merken, wie du aussiehst.", "do": ["set:tor_zu", "set:tor_fertig", "quest:ld_tor:9", "tat:ld_flut", "ruf:-6", "xp:120"], "a": [{"t": "(Wegsehen.)", "zu": ""}]},
	"auf": {"t": "Du steckst den Schraubenschlüssel zurück, genau dorthin, wo er achtundvierzig Jahre lang war. Das Getriebe seufzt. Marsh schaut dir zu und sagt nichts. Dann sagt sie: »Na, dann winke ich eben weiter.«", "do": ["set:tor_auf", "set:tor_fertig", "quest:ld_tor:9", "xp:90"], "a": [{"t": "Bis morgen früh.", "zu": ""}]},
	"danach": {"t": "Das Rad. Es ist nur ein Rad.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ld_gezeiten": {
	"erst": {"t": "Eine Uhr mit zwei Zeigern für das Wasser und einem für die Zeit. Das Wasser stimmt. Die Zeit bekommt sie über Funk vom großen Uhrturm, und deshalb steht auf dem Glas ein Zettel: GEHT VOR. BITTE MITDENKEN.", "a": [
		{"t": "Könnte man die Tore an diese Uhr hängen?", "zu": "idee"}, {"t": "Mitdenken.", "zu": ""}]},
	"idee": {"t": "Man könnte. Die Buchse ist sogar da, mit einem Schild »später«. Nur müsste der Uhrturm richtig gehen. Zwölf Minuten zu früh, und das Tor hebt sich mitten in der Flut.", "do": ["set:ld_takt_idee"], "a": [{"t": "Ich kenne die Frau mit dem Schlüssel.", "zu": ""}]},
	"danach": {"t": "Alle drei Zeiger stimmen. Jemand hat den Zettel umgedreht. Auf der Rückseite steht: GEHT.", "a": [{"t": "Na also.", "zu": ""}]}},
"ld_funk": {
	"erst": {"t": "Ein Funkgerät, ein Notizbuch, ein Schachbrett mit einer Partie, die schon sehr lange dauert. Schwarz hat noch acht Figuren. Weiß hat einen Tee getrunken.", "a": [
		{"t": "Die Frequenz absuchen.", "probe": ["hacken", 40], "zu": "such", "nein": "rausch"},
		{"t": "Nichts anfassen.", "zu": ""}]},
	"rausch": {"t": "Rauschen, ein Wetterbericht (»grau«), Rauschen.", "a": [{"t": "Abschalten.", "zu": ""}]},
	"such": {"t": "Weit hinten, unter dem Rauschen, klopft jemand. Kurz, kurz, lang. Dreimal dieselbe Folge, dann Pause. Es ist zu leise zum Verstehen, aber es ist kein Zufall. Jemand sucht zurück.", "do": ["einmal:funk_gehoert:xp:50"], "a": [{"t": "Das sollte Marsh wissen.", "zu": ""}]},
	"zug": {"t": "Auf dem Brett steht noch der weiße Springer auf e5. Der schwarze Läufer wartet.", "a": [{"t": "Läufer schlägt d3. (Die Figur ziehen lassen soll sie selbst.)", "zu": ""}]},
	"danach": {"t": "Das Brett ist neu aufgestellt. Neben dem Gerät liegt ein zweites Paar Kopfhörer, noch eingepackt. Jemand spricht gern lange.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
