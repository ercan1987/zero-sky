extends RefCounted
## Alexandria: Der Leuchtturm brennt Buecher, damit die Boote heimfinden
const FIGUREN := {
	"idris": {"n": "Idris", "u": "Wärter des Leuchtturms", "wer": true, "bild": "idris_0", "por": "idris", "grp": "kairo", "mut": 60, "hp": 44, "ap": 6, "s": [5, 10], "wap": 3, "rw": 1, "fert": 52, "aus": 3, "rs": 0, "flink": 3, "xp": 20, "beute": [["wasser", 1, 1]]},
	"layla": {"n": "Layla Mansour", "u": "Bibliothekarin von Alexandria", "wer": true, "bild": "layla_0", "por": "layla", "grp": "kairo", "mut": 70, "hp": 36, "ap": 8, "s": [4, 8], "wap": 3, "rw": 1, "fert": 54, "aus": 8, "rs": 0, "flink": 5, "xp": 20, "beute": [["tee", 1, 1]]},
	"fischer": {"n": "Fischer", "u": "Alexandria", "bild": "fellache_0", "por": "fellache", "grp": "kairo", "bummelt": true, "mut": 40, "hp": 36, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 2, .8]]},
}
const DINGE := {"zum_alexandria": "Nach Alexandria"}
const VIERTEL := {"kairo_alexandria": {"n": "Alexandria", "u": "Ein Turm, ein Feuer, einunddreißigtausend Bücher", "musik": "kairo", "sonne": Color(1.02, .97, .98), "schatten": Color(.78, .74, .82),
	"BESETZUNG": {"p1": "idris", "p2": "layla", "p3": "fischer", "p4": "fischer", "p6": "fischer", "g4": "fischer"},
	"DINGE": {"regal": "Die Regale", "karren": "Bücherkarren", "linse": "Die alte Linse", "brett": "Funkgerät mit Schachbrett", "zum_haupt": "Zu den Pyramiden"}}}
const DIALOGDINGE := {"regal": "ka_regal", "karren": "ka_karren", "linse": "ka_linse", "brett": "ka_brett"}
const WICHTIG := {"linse": ["quest:ka_feuer:2"], "karren": ["quest:ka_feuer:1"]}
const HINWEISE := {}
const SPRUECHE := {
	"fischer": [[["leuchtturm_licht"], "»Das neue Licht ist so hell, dass die Fische rückwärts schwimmen. Wir fangen sie von hinten.«"], [["leuchtturm_buch"], "»Gestern hat ›Geschichte des Zollwesens, Band vier‹ gebrannt. Ich bin sehr gut heimgekommen.«"], [["leuchtturm_aus"], "»Wir fahren nur noch so weit, wie man rufen kann.«"], "»Drei Nächte ohne Feuer. Yusuf ist nicht zurück. Sein Bruder steht auf dem Steg und pfeift.«", "»Ich kann nicht lesen. Aber ich habe Bücher gesehen, auf vier Meilen Entfernung.«", "»Der Turm und die Bibliothek reden nicht mehr miteinander. Dabei steht nur eine Mauer dazwischen.«"],
	"fellache": [[["!idris_getroffen"], "»Seit drei Nächten kommt kein Licht aus Alexandria. Hinter dem grünen Tor legt das Boot dorthin ab.«"], [["samen_kairo"], "»Es ist gekeimt! Drei Finger hoch! Frau Doktor hat eine Schnur drumgespannt und ein Schild: Bitte nicht begeistert sein.«"]]}
const KISTEN := {
	"kairo_alexandria/kiste_a": {"n": "Fischkiste", "drin": [["fisch", 4], ["tang", 1]]},
	"kairo_alexandria/kiste_b": {"n": "Giftschrank der Bibliothek", "schloss": 56, "drin": [["pistole2", 1], ["tee", 2]]},
	"kairo_alexandria/kiste_c": {"n": "Kiste von Yusuf", "drin": [["bolzen", 10], ["muenze", 1]]}}
const NEBEN := {
	"ka_feuer": ["Vierzig Bücher pro Nacht", {
		1: "Der Leuchtturm von Alexandria brennt mit Büchern, vierzig pro Nacht, weil es nichts anderes mehr gibt. Bibliothekarin Layla hat jetzt die Tür verriegelt. Seit drei Nächten ist es dunkel, und ein Boot fehlt. Wärter Idris und Layla reden nicht mehr miteinander.",
		2: "Im Sand steht noch die alte Linse des Turms. Mit einer Kupferspule, etwas Technik und Strom von Station 5 bräuchte der Turm nie wieder ein Buch. Kupfer hat Yunus in Kairo. Oder die Station selbst.",
		9: "Über Alexandria ist entschieden, was brennt."}],
	"ka_regal": ["Die Bibliothek der ganzen Welt", {
		1: "Layla sammelt, was von der Welt noch lesbar ist. In jeder Gegend rund um die Städte müsste es mindestens ein Buch geben, das jemand nicht weggeworfen hat. Acht freie Plätze sind im Regal.",
		9: "Das Regal in Alexandria ist voll. Es sind keine wichtigen Bücher. Es sind die, die jemand behalten wollte."}]}
const NEBEN_PERSON := {"ka_feuer": "idris", "ka_regal": "layla"}
const TATEN := {
	"ka_licht": {"t": "Der Leuchtturm von Alexandria brennt wieder, und zwar ohne ein einziges Buch.", "s": "»Man sieht ihn bis Zypern! Mein Schwager hat angelegt, obwohl er gar nicht nach Alexandria wollte!«", "w": 8},
	"ka_asche": {"t": "In Alexandria verbrennen sie Bücher, damit Boote heimfinden, und du hast die Streichhölzer gehalten.", "s": "»Vierzig pro Nacht. Ich habe nie eins gelesen. Trotzdem ist mir komisch, seit ich es weiß.«", "w": -3},
	"ka_dunkel": {"t": "In Alexandria sind alle Bücher noch da. Von den Booten kann man das nicht sagen.", "s": "»Einunddreißigtausend Bücher und kein Licht. Wer soll die denn lesen? Die Fischer?«", "w": -8},
	"ka_welt": {"t": "In Alexandria steht ein Regal mit acht Büchern aus acht Ländern. Du hast sie einzeln hingetragen.", "s": "»Unser Kochbuch steht in Alexandria! Das mit den Fettflecken! Meine Mutter ist Weltliteratur!«", "w": 7}}
const MEINUNG := {
	"ka_licht": {"kira": [2, "Juno hätte das Ding in einer Stunde gebaut. Du in drei. Ich sag's ihr nicht."], "zehn": [2, "ES LEUCHTET, DAMIT JEMAND HEIMKOMMT. EINE GUTE ARBEIT."], "pip": [1, "Ein Licht, das man bis Zypern sieht, und kein Pfennig Leuchtgebühr. Schön blöd. Schön."]},
	"ka_asche": {"kira": [-1, "Boote sind mir lieber als Bücher. Aber ich habe weggeguckt."], "zehn": [-2, "ICH HABE VORHER JEDES AUFGESCHLAGEN. IN EINEM STAND EIN NAME."]},
	"ka_dunkel": {"kira": [-3, "Man fährt raus und verlässt sich drauf. Das ist der ganze Vertrag."], "zehn": [-2, "DER BRUDER PFEIFT NOCH."]},
	"ka_welt": {"kira": [1, "Achterbahnen, Katzennamen und Kochen ohne Zwiebeln. Mehr muss man über uns nicht wissen."], "zehn": [2, "ICH HABE ALLE GELESEN. DAS MIT DEN KATZEN ZWEIMAL."], "pip": [1, "Dass jemand Bücher SAMMELT. Ich habe mal eins besessen. Es hat gewackelt, dann hatte ich einen geraden Tisch."]}}
const NACHKLANG := [
	[["leuchtturm_licht", "quest:ka_regal:9"], "In Alexandria leuchtet der Turm, und darunter liest Layla den Fischern vor. Heute aus dem »Handbuch für Achterbahnen«. Sie wollen wissen, wie es ausgeht."],
	[["leuchtturm_licht"], "In Alexandria sind an jedem Abend sechzig Boote draußen und an jedem Morgen sechzig zurück. Idris hat mit Lesen angefangen. Er ist bei A."],
	[["leuchtturm_buch"], "In Alexandria ist das dritte Regal leer. Layla hat jeden Titel abgeschrieben, bevor er in den Turm ging. Die Liste ist inzwischen ein eigenes Buch."],
	[["leuchtturm_aus"], "In Alexandria ist es nachts still. Einunddreißigtausend Bücher stehen im Trockenen. Auf dem Steg pfeift jemand."]]
const START := {
	"idris": [[["leuchtturm_licht"], "froh"], [["leuchtturm_aus"], "dunkel"], [["idris_getroffen"], "wieder"]],
	"layla": [[["leuchtturm_buch"], "asche"], [["layla_getroffen"], "wieder"]],
	"ka_karren": [[["leuchtturm_fertig"], "danach"], [["layla_liste"], "liste"]],
	"ka_linse": [[["leuchtturm_licht"], "weg"], [["quest:ka_feuer:2"], "bau"]],
	"ka_regal": [[["quest:ka_regal:9"], "voll"]],
	"ka_brett": [[["ab:ld_schach:2"], "danach"]]}
const FRAGEN := {
	"yunus": {"an": {
		"wieder": [{"t": "Ich brauche eine Kupferspule. Für einen Leuchtturm.", "wenn": ["quest:ka_feuer:2", "!hat:kupfer:1"], "zu": "kupfer"}],
		"danach": [{"t": "Ich brauche eine Kupferspule. Für einen Leuchtturm.", "wenn": ["quest:ka_feuer:2", "!hat:kupfer:1"], "zu": "kupfer"}]},
		"neu": {"kupfer": {"t": "Für einen … Leuchtturm? Mein Vater hat gefischt. Vor Alexandria. Er sagte immer, das Feuer dort riecht nach Leder, wenn es ein gutes Buch ist. Siebzig Watt. Nein, warte. Hatte dein Turm drei Nächte kein Licht? Dann sechzig.", "a": [
				{"t": "Hier. (60 Watt)", "wenn": ["geld:60"], "zu": "kupfer2"},
				{"t": "Dein Vater hätte sie verschenkt.", "probe": ["reden", 50], "zu": "kupfer3", "nein": "kupfer_nein"},
				{"t": "Später.", "zu": ""}]},
			"kupfer_nein": {"t": "Mein Vater hatte sieben Kinder und ein Loch im Boot. Sechzig.", "a": [{"t": "Verstehe.", "zu": ""}]},
			"kupfer2": {"t": "Beste Ware. Frag nicht, woher, sonst wird sie schlechter.", "do": ["geld:-60", "gib:kupfer:1"], "a": [{"t": "Ich frage nicht.", "zu": ""}]},
			"kupfer3": {"t": "… Hätte er. Er hätte sie verschenkt, und dann hätte er den ganzen Heimweg darüber geschimpft. Nimm. Und wenn das Licht wieder brennt, mach es zweimal kurz. Er mochte das.", "do": ["gib:kupfer:1", "xp:70"], "a": [{"t": "Zweimal kurz.", "zu": ""}]}}},
	"sphinx": {"an": {"danach": [{"t": "Hast du eine Kupferspule übrig? Für einen Leuchtturm.", "wenn": ["quest:ka_feuer:2", "!hat:kupfer:1"], "zu": "kupfer"}]},
		"neu": {"kupfer": {"t": "ICH HABE ACHT TONNEN. ICH HABE NIE GEWUSST, WOFÜR. EIN LEUCHTTURM SAGT IMMER NUR EINEN SATZ. HIER IST LAND. ICH FINDE, DAS IST EIN GUTER SATZ. NEHMEN SIE.", "do": ["gib:kupfer:1", "xp:60"], "a": [{"t": "Danke.", "zu": ""}]}}},
	"samira": {"an": {
		"wieder": [{"t": "Saatgut aus Versailles. Für die Uferbauern.", "wenn": ["hat:samen:1", "!samen_kairo"], "zu": "samen"}],
		"frei": [{"t": "Saatgut aus Versailles. Für die Uferbauern.", "wenn": ["hat:samen:1", "!samen_kairo"], "zu": "samen"}]},
		"neu": {"samen": {"t": "Saat… geben Sie her, nicht atmen. Weizen. Linse. Und das hier heißt »Unbekannt, bitte abwarten«. Ich habe mein Leben lang Dinge aus dem Boden geholt. Ich glaube, ich habe noch nie etwas hineingetan.", "a": [
				{"t": "Es ist einfacher. Man muss nur gießen.", "wenn": ["!samen_rio"], "zu": "samen1"},
				{"t": "Es ist einfacher. In Rio hat es auch geklappt.", "wenn": ["samen_rio"], "zu": "samen2"}]},
			"samen1": {"t": "Und warten. Warten kann ich. Ich habe schon auf Dynastien gewartet.", "do": ["nimm:samen:1", "set:samen_kairo", "quest:ps_samen:2", "xp:110", "ruf:6"], "a": [{"t": "Gutes Gelingen.", "zu": ""}]},
			"samen2": {"t": "Dann steht das jetzt an drei Orten der Welt. Wissen Sie, was das ist? Das ist das Gegenteil von Archäologie.", "do": ["nimm:samen:1", "set:samen_kairo", "quest:ps_samen:9", "tat:ps_samen", "xp:200", "ruf:6"], "a": [{"t": "Solange wird sich freuen.", "zu": ""}]}}}}
const D := {
"idris": {
	"erst": {"t": "Vorsicht, die Stufe da ist ein Lexikon. L bis M. Hält gut. Idris, ich bin der Wärter. Mein Vater war der Wärter, sein Vater auch. Wir hatten Öl, dann hatten wir Holz, dann hatten wir Möbel. Und dann hatten wir nur noch Nachbarn.", "do": ["set:idris_getroffen", "quest:ka_feuer:1"], "a": [
		{"t": "Ihr verbrennt die Bücher von nebenan?", "zu": "buecher"},
		{"t": "Warum ist das Feuer so klein?", "zu": "dunkel_"},
		{"t": "(Von der Stufe steigen.)", "zu": ""}]},
	"buecher": {"t": "Vierzig pro Nacht. Ich nehme die mit den nassen Rücken zuerst. Draußen sind sechzig Boote, auf jedem sitzen drei, vier Leute. Rechne es dir aus. Ich habe es mir ausgerechnet: Ein Buch, fünf Menschen. Das ist ein guter Preis. Es ist trotzdem ein Preis.", "a": [
		{"t": "Und jetzt?", "zu": "dunkel_"}]},
	"dunkel_": {"t": "Layla hat verriegelt. Seit drei Nächten brenne ich, was ich noch habe: meinen Stuhl, mein Bett, die Tür. Das reicht für eine Stunde. Gestern ist Yusuf nicht heimgekommen. Ich höre seinen Bruder pfeifen. Ich bin nicht böse auf sie. Das ist ja das Schlimme.", "a": [
		{"t": "Gibt es wirklich nichts anderes, das brennt?", "zu": "anderes"},
		{"t": "Ich rede mit ihr.", "zu": ""}]},
	"anderes": {"t": "Früher brannte da oben gar nichts. Da drehte sich eine Lampe. Die Linse steht noch im Sand, ich putze sie samstags. Aber eine Lampe braucht eine Spule und die Spule braucht Kupfer und Kupfer gibt es in Kairo, bei Leuten, die lieber sprengen als verkaufen.", "do": ["quest:ka_feuer:2"], "a": [{"t": "Eine Spule. Ich sehe zu, was ich finde.", "zu": ""}]},
	"wieder": {"t": "Setz dich auf den Atlas. Vorsicht, Afrika wackelt.", "a": [
		{"t": "Gibt es nichts anderes, das brennt?", "wenn": ["quest:ka_feuer:1"], "zu": "anderes"},
		{"t": "Ich soll etwas ausrichten. Springer auf e5.", "wenn": ["quest:ld_schach:1"], "zu": "schach"},
		{"t": "Kann ich mich hier ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Ich stehe lieber.", "zu": ""}]},
	"ruhe": {"t": "Das Bett ist verbrannt. Aber der Steinboden ist noch warm davon.", "do": ["ruhe"], "a": [{"t": "Danke, Idris.", "zu": ""}]},
	"schach": {"t": "Springer … e5. … Sie lebt. Die Glocke lebt! Ich nenne sie die Glocke, weil bei ihr immer eine schlägt. Mein Gerät ist hin, die Röhre, ich habe jede Nacht geklopft und gehorcht. Elf Wochen! Und sie schickt den Springer auf e5. Dieses Monster.", "a": [
		{"t": "Was antwortest du?", "zu": "schach2"}]},
	"schach2": {"t": "Läufer schlägt d3. Sag ihr nur das. Und … unter uns: Dann ist sie in drei Zügen matt. Sie sieht es nicht. Bitte sag es ihr nicht. Ich finde schon einen Weg, noch ein Jahr daraus zu machen.", "do": ["quest:ld_schach:2", "xp:100", "set:idris_schach"], "a": [
		{"t": "Läufer schlägt d3. Mehr nicht.", "zu": ""}, {"t": "Wie heißt sie eigentlich, weißt du das?", "zu": "name"}]},
	"name": {"t": "Nein. Und ich habe nie gefragt. Nach neunzehn Jahren wäre das unhöflich.", "a": [{"t": "Sie heißt Edwina.", "zu": "name2"}, {"t": "Dann bleibt es so.", "zu": ""}]},
	"name2": {"t": "Edwina. … Edwina. Das passt überhaupt nicht zu ihrer Eröffnung. Edwina!", "a": [{"t": "Bis bald, Leuchtturm.", "zu": ""}]},
	"froh": {"t": "Hast du es gesehen? Zweimal kurz, wie früher! Gestern sind einundsechzig Boote eingelaufen. Einundsechzig! Eins zu viel! Der hat sich nur das Licht ansehen wollen!", "a": [
		{"t": "Ich soll etwas ausrichten. Springer auf e5.", "wenn": ["quest:ld_schach:1"], "zu": "schach"},
		{"t": "Kann ich mich hier ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Schönes Licht, Idris.", "zu": ""}]},
	"dunkel": {"t": "Ich steige trotzdem jeden Abend hoch. Ich stehe dann oben und halte eine Kerze. Es ist lächerlich. Aber einer hat gesagt, er hat sie gesehen.", "a": [
		{"t": "Ich soll etwas ausrichten. Springer auf e5.", "wenn": ["quest:ld_schach:1"], "zu": "schach"},
		{"t": "(Eine Weile mit hochsteigen.)", "zu": ""}]}},
"layla": {
	"erst": {"t": "Hände zeigen. Nass? Trocken. Fett? Ein bisschen. Drei Meter Abstand vom Regal, bitte. Mansour. Ich habe einunddreißigtausend Bücher. Als ich anfing, waren es achtzigtausend. Der Unterschied steht da drüben und leuchtet.", "do": ["set:layla_getroffen", "quest:ka_feuer:1"], "a": [
		{"t": "Draußen sind Boote. Mit Leuten.", "zu": "boote"},
		{"t": "Was für Bücher sind das?", "zu": "welche"},
		{"t": "(Hände in die Taschen.)", "zu": ""}]},
	"boote": {"t": "Meinen Sie, ich höre ihn nicht pfeifen? Ich habe die Tür nicht verriegelt, weil mir Bücher lieber sind als Menschen. Ich habe sie verriegelt, weil in jedem davon einer sitzt, der auch heimwill. Und für den zündet keiner was an.", "a": [
		{"t": "Welche dürften brennen, wenn es sein muss?", "zu": "liste"},
		{"t": "Einunddreißigtausend Tote gegen Yusuf. Das ist keine Rechnung.", "probe": ["reden", 58], "zu": "yusuf", "nein": "boote_nein"},
		{"t": "Vielleicht braucht der Turm gar kein Feuer.", "wenn": ["ab:ka_feuer:2"], "zu": "lampe"},
		{"t": "Sie haben recht. Halten Sie die Tür zu.", "zu": "zu"}]},
	"boote_nein": {"t": "Sie haben nicht viel gelesen, oder? Das ist keine Beleidigung. Sie würden sonst nicht »Tote« sagen.", "a": [{"t": "Vermutlich.", "zu": ""}]},
	"yusuf": {"t": "Er hat mir Fisch gebracht, jeden Freitag, und nie gefragt, was hier drin steht. … Ich mache eine Liste. Die Dubletten zuerst. Dann die Steuergesetze. Dann … ich weiß noch nicht, was dann.", "do": ["set:layla_liste", "xp:80"], "a": [{"t": "Der Karren steht draußen.", "zu": ""}]},
	"liste": {"t": "Fragen Sie das mal einen Vater mit einunddreißigtausend Kindern. … Es gibt Dubletten. Es gibt neunhundert Bände Steuerrecht. Wenn es wirklich sein muss, schreibe ich eine Liste. Aber ich schreibe dazu, dass Sie gefragt haben.", "a": [
		{"t": "Schreiben Sie sie.", "zu": "liste2"}, {"t": "Noch nicht.", "zu": ""}]},
	"liste2": {"t": "Sie schreibt lange. Manchmal streicht sie etwas wieder durch. Am Ende steht »Erste Nacht« darüber, und darunter sind vierzig Titel, und neben zweien ein sehr kleines Fragezeichen.", "do": ["set:layla_liste"], "a": [{"t": "Die Liste nehmen.", "zu": ""}]},
	"lampe": {"t": "Die Linse? Die ist doch blind, seit … Nein. Warten Sie. Im Magazin steht das Handbuch! »Drehoptik erster Ordnung, Wartung«! Es war für nächste Woche auf dem Karren! Nehmen Sie es mit. Lesen Sie es! Seite vierzig, da ist ein Bild!", "do": ["set:layla_handbuch", "einmal:layla_lampe:xp:60"], "a": [{"t": "Seite vierzig.", "zu": ""}]},
	"zu": {"t": "Sie sind der Erste, der das sagt. Ich dachte, dann fühlt es sich besser an.", "a": [
		{"t": "Es bleibt dabei. Kein Buch mehr.", "zu": "zu2"}, {"t": "Ich denke noch nach.", "zu": ""}]},
	"zu2": {"t": "Sie schiebt den zweiten Riegel vor. In dieser Nacht ist der Turm dunkel, und in der nächsten auch. Am Morgen fehlen zwei Boote. Layla liest den ganzen Tag, sehr laut, und man hört das Pfeifen trotzdem.", "do": ["set:leuchtturm_aus", "set:leuchtturm_fertig", "quest:ka_feuer:9", "tat:ka_dunkel", "ruf:-9", "xp:80", "zeit:48"], "a": [{"t": "(Gehen.)", "zu": ""}]},
	"welche": {"t": "Alle, die es nicht verdient haben. Die berühmten hat man damals ausgeflogen, nach irgendwo. Geblieben sind die anderen. Kochbücher. Fahrpläne. Ein Roman, in dem niemand vorkommt. Ich finde, man lernt mehr über Leute aus dem, was sie nicht retten.", "a": [
		{"t": "In den Städten, in denen ich war, gibt es auch solche Bücher.", "wenn": ["quest:ka_regal:0"], "zu": "sammeln"},
		{"t": "Ein Roman ohne Leute?", "zu": "roman"}]},
	"roman": {"t": "Dreihundert Seiten Wetter. Er ist wunderbar. Am Ende regnet es.", "a": [{"t": "Nichts verraten.", "zu": ""}]},
	"sammeln": {"t": "Sie reisen? Durch alle Städte? Dann … Ich habe da ein Regal, mit acht freien Plätzen. Ich habe es »Welt« genannt. Bringen Sie mir aus jeder Gegend eins. Kein wichtiges. Eins, das jemand nicht weggeworfen hat.", "do": ["quest:ka_regal:1"], "a": [{"t": "Acht Stück. Ich halte die Augen offen.", "zu": ""}]},
	"wieder": {"t": "Hände? … Gut. Sie lernen.", "a": [
		{"t": "Ich habe Bücher für Ihr Regal.", "wenn": ["quest:ka_regal:1"], "zu": "abgabe"},
		{"t": "Reden wir über die Tür.", "wenn": ["!leuchtturm_fertig", "!layla_liste"], "zu": "boote"},
		{"t": "Was für Bücher sind das hier?", "wenn": ["quest:ka_regal:0"], "zu": "welche"},
		{"t": "Haben Sie alte Wetterdaten? Es geht um einen Eiskern.", "wenn": ["quest:du_kern:1", "hat:eiskern:1"], "zu": "eis"},
		{"t": "Ich fasse nichts an.", "zu": ""}]},
	"asche": {"t": "Vierzig pro Nacht. Ich schreibe jeden Titel ab, bevor er hochgeht. Es wird ein dickes Buch. Das verbrennt mir keiner.", "a": [
		{"t": "Ich habe Bücher für Ihr Regal.", "wenn": ["quest:ka_regal:1"], "zu": "abgabe"},
		{"t": "Was für Bücher sind das hier?", "wenn": ["quest:ka_regal:0"], "zu": "welche"},
		{"t": "Haben Sie alte Wetterdaten? Es geht um einen Eiskern.", "wenn": ["quest:du_kern:1", "hat:eiskern:1"], "zu": "eis"},
		{"t": "(Leise gehen.)", "zu": ""}]},
	"abgabe": {"t": "Zeigen Sie. Nein, legen Sie es hin. Auf das Tuch. So.", "a": [
		{"t": "»Handbuch für Achterbahnen«, Coney Island.", "wenn": ["hat:buch_ny:1"], "zu": "b_ny"},
		{"t": "»Gezeitentafel 2049«, Themse.", "wenn": ["hat:buch_ld:1"], "zu": "b_ld"},
		{"t": "»Tanzschritte für Ungelenke«, Versailles.", "wenn": ["hat:buch_ps:1"], "zu": "b_ps"},
		{"t": "»Zweihundert Katzennamen«, Prinzeninsel.", "wenn": ["hat:buch_is:1"], "zu": "b_is"},
		{"t": "»Grönland für Einsteiger«, vom Eisberg.", "wenn": ["hat:buch_du:1"], "zu": "b_du"},
		{"t": "»Kochen ohne Zwiebeln«, Mumbai.", "wenn": ["hat:buch_mu:1"], "zu": "b_mu"},
		{"t": "»Wörterbuch der Gesten«, Suzhou.", "wenn": ["hat:buch_sh:1"], "zu": "b_sh"},
		{"t": "»Die Bäume der Tijuca«, Rio.", "wenn": ["hat:buch_ri:1"], "zu": "b_ri"},
		{"t": "Sind das nicht schon ziemlich viele?", "wenn": ["viele:bib_:4", "!layla_halb"], "zu": "halb"},
		{"t": "Das waren alle acht.", "wenn": ["viele:bib_:8", "quest:ka_regal:1"], "zu": "voll"},
		{"t": "Mehr habe ich gerade nicht.", "zu": ""}]},
	"b_ny": {"t": "»Kapitel eins: Alle wollen schreien. Geben Sie ihnen einen Grund und einen Bügel.« … Das ist das klügste erste Kapitel, das ich je gelesen habe.", "do": ["nimm:buch_ny:1", "set:bib_ny", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"b_ld": {"t": "Jede Flut, minutengenau, für ein Jahr, das nach acht Monaten aufgehört hat. Ab September hat jemand mit Bleistift weitergerechnet. Bis heute. Es stimmt.", "do": ["nimm:buch_ld:1", "set:bib_ld", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"b_ps": {"t": "Mit Fußabdrücken zum Ausschneiden! Zwei linke fehlen. Da hat jemand geübt.", "do": ["nimm:buch_ps:1", "set:bib_ps", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"b_is": {"t": "Es sind zweihundertvier. Die letzten vier sind durchgestrichen und mit »geben es nicht zu« kommentiert.", "do": ["nimm:buch_is:1", "set:bib_is", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"b_du": {"t": "»Bringen Sie eine Jacke mit.« Seite zwei: »Eine wärmere.« Der Rest sind Fotos von Weiß.", "do": ["nimm:buch_du:1", "set:bib_du", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"b_mu": {"t": "Hundertelf Rezepte, und unter jedem steht: KEINE ZWIEBELN!!! Hier war jemand sehr verliebt oder sehr wütend. Oder jemandes Mutter.", "do": ["nimm:buch_mu:1", "set:bib_mu", "xp:60"], "a": [{"t": "Letzteres.", "zu": "abgabe"}]},
	"b_sh": {"t": "Für Leute, die ihre Hände neu lernen müssen. »Danke« ist eine sehr kleine Bewegung. »Bitte« ist dieselbe, nur andersherum. Das wusste ich nicht.", "do": ["nimm:buch_sh:1", "set:bib_sh", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"b_ri": {"t": "Mit gepressten Blättern. Und jemand hat bei jedem Baum notiert, wann er ihn zuletzt gesehen hat. Bei den meisten steht dasselbe Datum. Bei elf steht: heute.", "do": ["nimm:buch_ri:1", "set:bib_ri", "xp:60"], "a": [{"t": "Noch eins.", "zu": "abgabe"}]},
	"halb": {"t": "Die Hälfte. Wissen Sie was? Setzen Sie sich. Ich lese Ihnen vor, bis Sie wissen, wie man einen Satz anfängt, damit der andere stehen bleibt. Das kann man lernen. Ich habe es aus einem Buch.", "do": ["set:layla_halb", "fert:reden:8", "zeit:4"], "a": [{"t": "(Zuhören.)", "zu": ""}]},
	"voll": {"t": "Voll. … Achterbahnen, Ebbe und Flut, Tanzen, Katzen, Schnee, Kochen, Hände, Bäume. Sehen Sie sich das an. Wenn einer in tausend Jahren nur dieses eine Regal findet, wird er denken, wir seien nett gewesen.", "do": ["quest:ka_regal:9", "tat:ka_welt", "ruf:10", "xp:320", "fert:heilen:6", "fert:mechanik:6", "fert:handeln:6"], "a": [{"t": "Waren wir das?", "zu": "nett"}]},
	"nett": {"t": "Manche. Die haben ihre Bücher behalten.", "a": [{"t": "(Das Regal ansehen.)", "zu": ""}]},
	"eis": {"t": "Ein Stück Grönland. In meiner Bibliothek. Das tropft! … Wetterdaten? Ich habe das Jahrbuch jedes Hafens bis Akaba. Trübung, Ruß, Sicht. Legen Sie es daneben. Ihr dunkler Streifen hört auf. Meiner auch. Im selben Jahr. Vor zwölf Jahren.", "a": [
		{"t": "Station 9 in Berlin schreibt dasselbe. Seit zwölf Jahren: normal.", "zu": "eis2"}]},
	"eis2": {"t": "Drei Zeugen, die sich nie getroffen haben. Dann ist es wahr. Der Himmel ist seit zwölf Jahren sauber, und wir halten ihn zu, weil keiner nachgesehen hat. Hier, ich stempele es Ihnen. Mit einem Stempel glauben es sogar Beamte.", "do": ["quest:du_kern:9", "set:eis_beweis", "xp:220", "nimm:eiskern:1"], "a": [{"t": "Den Stempel kann ich gebrauchen.", "zu": ""}]}},
"ka_karren": {
	"erst": {"t": "Ein Karren mit sechzehn Büchern. Obenauf: »Mein Garten und ich«, »Fahrpläne der Nilfähren« und eins ohne Einband, in dem jemand auf jeder Seite »Guten Morgen« an den Rand geschrieben hat.", "a": [
		{"t": "Den Karren selbst zum Turm schieben.", "zu": "schieben"},
		{"t": "Stehen lassen.", "zu": ""}]},
	"schieben": {"t": "Er ist leichter, als er aussehen müsste. Drinnen hinter der Tür hörst du Layla atmen. Sie macht nicht auf, und sie hält dich nicht auf.", "a": [
		{"t": "Anzünden. Sechzig Boote warten.", "zu": "brennen"}, {"t": "Zurückschieben.", "zu": ""}]},
	"liste": {"t": "Der Karren. In deiner Tasche steckt Laylas Liste: erste Nacht, vierzig Titel, zwei Fragezeichen.", "a": [
		{"t": "Nach der Liste laden und zum Turm bringen.", "zu": "brennen"}, {"t": "Noch nicht.", "zu": ""}]},
	"brennen": {"t": "Idris nimmt jedes Buch einzeln. Er liest den Titel laut vor, dann legt er es hinein. Das Feuer riecht nach Leder und Staub. Gegen Mitternacht sieht man das erste Boot, dann zehn, dann neunundfünfzig. »Mein Garten und ich« brennt am längsten.", "do": ["set:leuchtturm_buch", "set:leuchtturm_fertig", "quest:ka_feuer:9", "tat:ka_asche", "ruf:5", "xp:170"], "a": [{"t": "(Bis zum Morgen bleiben.)", "zu": ""}]},
	"danach": {"t": "Der Karren steht leer in der Mauerecke. Jemand hat einen Topf mit Minze hineingestellt.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ka_linse": {
	"erst": {"t": "Ringe aus Glas, ineinander, so groß wie du. Jemand putzt sie regelmäßig. Du siehst dich darin vierzehnmal, jedes Mal ein bisschen heller.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"bau": {"t": "Die Linse ist heil. Der Sockel dreht sich, wenn man flucht. Was fehlt, ist ein Licht in der Mitte: eine Spule aus Kupfer und jemand, der sie anschließen kann.", "a": [
		{"t": "Die Spule einbauen.", "wenn": ["hat:kupfer:1"], "probe": ["mechanik", 52], "zu": "an", "nein": "nein"},
		{"t": "Die Spule einbauen, genau nach Seite vierzig.", "wenn": ["hat:kupfer:1", "layla_handbuch"], "zu": "an"},
		{"t": "Mir fehlt noch Kupfer.", "zu": ""}]},
	"nein": {"t": "Es blitzt, es stinkt, und Idris ruft vom Turm: »War das schon alles?« In der Bibliothek müsste es ein Handbuch dafür geben.", "a": [{"t": "Noch nicht alles.", "zu": ""}]},
	"an": {"t": "Zu dritt tragt ihr die Linse hinauf, du, Idris und Layla, die plötzlich in der Tür steht und sagt, man fasse Glas nur am Rand an. Dann legst du den Schalter um. Der Strahl geht aufs Meer hinaus wie ein Arm. Zweimal kurz. Und ganz weit draußen, wo gar nichts sein dürfte, antwortet eine Taschenlampe. Zweimal kurz. Auf dem Steg hört jemand auf zu pfeifen.", "do": ["nimm:kupfer:1", "set:leuchtturm_licht", "set:leuchtturm_fertig", "quest:ka_feuer:9", "tat:ka_licht", "ruf:15", "xp:360"], "a": [{"t": "(Yusuf.)", "zu": ""}]},
	"weg": {"t": "Ein runder Abdruck im Sand. Die Linse ist da, wo sie hingehört.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ka_regal": {
	"erst": {"t": "Vier Regale, vom Boden bis über deinen Kopf. Das letzte Brett rechts ist leer. Ein Schild: WELT.", "a": [{"t": "Mit den Augen lesen, nicht mit den Fingern.", "zu": ""}]},
	"voll": {"t": "Acht Bücher auf dem Brett mit dem Schild WELT. Jemand hat sie nach Freundlichkeit sortiert. Ganz links stehen die Katzen.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ka_brett": {
	"erst": {"t": "Ein Funkgerät ohne Röhre und ein Schachbrett. Weiß steht gut. Schwarz steht besser. Neben dem Brett liegt ein Zettel mit elf Strichen, einer pro Woche.", "a": [{"t": "Nichts verrücken.", "zu": ""}]},
	"danach": {"t": "Die elf Striche sind durchgestrichen. Darunter steht in Druckbuchstaben ein Name: EDWINA? Mit Fragezeichen, als könnte man ihn noch zurückgeben.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
