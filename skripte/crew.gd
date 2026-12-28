class_name Crew extends RefCounted
## Die Mannschaft der Kranich: in jeder Stadt jemand (oder etwas), der mit dir vom Himmel gefallen ist.
## Merker je Person: x_da (gefunden), x_mit (kommt nach Haus Stille), x_bleibt (bleibt in der Stadt und setzt sich dort ans Pult), x_geholt (Haus Stille war schneller)
## Dazu: x_weiss (weiss von Anselm), x_belogen (hat gefragt, und du hast gelogen)

const REIHE := ["cass", "sanne", "nuri", "ragna", "elim", "wen", "mika", "ivo"]
const NAMEN := {"cass": "Cass", "sanne": "Sanne", "nuri": "Nuri", "ragna": "Ragna", "elim": "Elim", "wen": "Wen", "mika": "Mika", "ivo": "Ivo"}
## Stadt: [Person, neben welcher Marke, Versatz]
const PLATZ := {"newyork": ["cass", "sterling", Vector2i(6, 6)], "london": ["sanne", "station", Vector2i(-3, 1)], "istanbul": ["nuri", "teemann", Vector2i(3, 4)], "dubai": ["ragna", "urs", Vector2i(5, 3)], "mumbai": ["elim", "gauri", Vector2i(4, 4)], "shanghai": ["wen", "karpfen", Vector2i(3, -3)], "tokio": ["mika", "kreuz2", Vector2i(-4, 3)], "rio": ["ivo", "jag1", Vector2i(-5, 5)]}

const _F := {"wer": true, "grp": "crew", "mut": 70, "hp": 46, "ap": 8, "s": [5, 10], "wap": 3, "rw": 1, "fert": 60, "aus": 8, "rs": 2, "flink": 5, "xp": 40, "beute": [["tran", 1, 1]]}
static func figur(id: String, n: String, u: String, mehr := {}) -> Dictionary: return _F.merged({"n": n, "u": u, "bild": id + "_0", "por": id}, true).merged(mehr, true)

const SCHLUSS := {"t": "Bis bald.", "zu": ""}
const D := {
"cass": {
	"erst": {"t": "Nicht anfassen! Ich bin gerade um vier Punkte gestiegen. … Moment. Du? DU? Ich umarme dich gleich, ich muss nur vorher den Aufsichtsrat fragen. Ich gehöre nämlich nicht mir. Ich gehöre tausend Leuten zu je einem Tausendstel.", "do": ["set:cass_da", "quest:crew:3", "xp:120"], "a": [{"t": "Was hast du gemacht, Cass?", "zu": "was"}]},
	"was": {"t": "Die Kapsel ist auf dem Dach der Börse gelandet. Gutes Stück, sehr gefragt. Sie haben gefragt, was ich kann, ich habe gesagt: alles reparieren. Da haben sie mich an die Tafel geschrieben. Ich fand es erst schmeichelhaft. Dann habe ich den linken Arm bewegt, und jemand hat gerufen, das sei Betriebsvermögen.", "a": [
		{"t": "Wie kauft man einen Menschen zurück?", "zu": "kauf"}, {"t": "Du könntest einfach gehen.", "zu": "gehen"}]},
	"gehen": {"t": "Habe ich versucht. Der Kurs ist eingebrochen, und unten im Haus haben elf Leute ihre Wohnung verloren, weil sie mich als Altersvorsorge hatten. Ich bin eine Altersvorsorge! Ich weiß nicht einmal, wo mein Schraubenzieher ist.", "a": [{"t": "Wie kauft man dich also zurück?", "zu": "kauf"}]},
	"kauf": {"t": "Entweder du kaufst die Mehrheit, zweihundert Watt. Oder die Tafel fällt aus. Oder jemand macht mich wertlos. Das wäre mir am liebsten. Ich war noch nie wertlos, das stelle ich mir erholsam vor.", "a": [
		{"t": "Hier sind zweihundert Watt.", "wenn": ["geld:200"], "zu": "frei", "do": ["geld:-200"]},
		{"t": "(Laut, so dass es alle hören:) Mit der Schulter? Seit wann hast du das mit der Schulter?", "probe": ["reden", 52], "zu": "wertlos", "nein": "kauf_nein"},
		{"t": "(Die Kurstafel kurzschließen.)", "probe": ["mechanik", 52], "zu": "wertlos", "nein": "kauf_nein"},
		{"t": "Die Station ist entschieden. Hier handelt niemand mehr.", "wenn": ["quest:newyork:9"], "zu": "wertlos"},
		{"t": "Ich komme mit Geld wieder.", "zu": ""}]},
	"kauf_nein": {"t": "Plus sechs. Danke. Jetzt bin ich noch teurer.", "a": [{"t": "Dann anders.", "zu": "kauf"}]},
	"wertlos": {"t": "(Die Tafel rattert: 212. 80. 9. 0.) Null! Ich bin null wert! (Sie reißt sich die Preisschilder ab und wirft sie wie Konfetti.) Weißt du, wie leicht das ist? Du solltest das auch mal probieren. So. Wo sind die anderen?", "a": [{"t": "Setz dich erst einmal hin.", "zu": "frei"}]},
	"frei": {"t": "Also. Was brauchst du? Ich repariere alles, und ab heute umsonst.", "do": ["set:cass_frei", "xp:160"], "a": [
		{"t": "Anselm hat uns verkauft. Und er hat uns gerettet.", "wenn": ["weiss_verkauf", "!cass_weiss"], "zu": "wahr"},
		{"t": "Ich weiß, wer hinter alldem steckt. Haus Stille. Ich brauche dich dort.", "zu": "mit"},
		{"t": "Hier muss jemand ans Pult, wenn der Himmel langsam aufgehen soll.", "zu": "bleibt"}, {"t": "Ruh dich aus.", "zu": ""}]},
	"wahr": {"t": "Verkauft. Aha. Und zu welchem Kurs? … Nein, warte, sag nichts. Ich habe eine Woche auf einer Tafel gestanden. Ich weiß jetzt, wie man das macht: Man sagt nie Mensch dazu. Man sagt Position. (Sie sieht ihre Hände an.) Vier Sekunden zu früh. Das ist verdammt schlechte Arbeit. Dafür mag ich ihn.", "do": ["set:cass_weiss", "xp:80"], "a": [{"t": "(Nicken.)", "zu": "frei"}]},
	"mit": {"t": "Haus Stille. Klingt nach einem Ort, an dem lange nichts repariert wurde. Ich bringe Lärm mit. Sag nur, wann.", "do": ["set:cass_mit", "los:cass_bleibt"], "a": [SCHLUSS]},
	"bleibt": {"t": "Auf einem Stuhl? Ich? Jahrelang? … Mit Werkzeug? Und niemand darf mich bewerten? Abgemacht. Ich baue als Erstes einen besseren Stuhl.", "do": ["set:cass_bleibt", "los:cass_mit"], "a": [SCHLUSS]},
	"danach": {"t": "Kurs heute: unverkäuflich. Was gibt es?", "a": [{"t": "Anselm hat uns verkauft. Und er hat uns gerettet.", "wenn": ["weiss_verkauf", "!cass_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!cass_mit"], "zu": "mit"}, {"t": "Setz dich hier ans Pult.", "wenn": ["!cass_bleibt"], "zu": "bleibt"}, {"t": "Nichts. Ich wollte dich nur sehen.", "zu": ""}]}},
"sanne": {
	"erst": {"t": "Du lebst. Gut. Eins. (Sie macht einen Strich auf ihren Handschuh. Es ist der erste.) Setz dich nicht. Es gibt hier nur einen Stuhl, und auf dem sitze ich. Freiwillig, falls du das fragen wolltest.", "do": ["set:sanne_da", "quest:crew:3", "xp:120"], "a": [{"t": "Kommandantin. Was machst du auf dem Stuhl?", "zu": "was"}]},
	"was": {"t": "Meine Arbeit. Ich hatte elf Leute in drei Schiffen und habe elf Leute verloren. Dann kam eine Stimme aus diesem Pult, sehr höflich, und hat gesagt: Wenn einer von Ihnen freiwillig sitzt, hören wir auf, die anderen zu suchen. Das war das erste vernünftige Angebot seit dem Absturz.", "a": [
		{"t": "Sie haben nicht aufgehört.", "zu": "luege"}, {"t": "Und das hast du geglaubt?", "zu": "luege"}]},
	"luege": {"t": "… Nein. Natürlich nicht. Ich wollte es glauben, weil man dabei sitzen kann. (Sie sieht auf den Strich.) Ich habe im Funk gesagt: Es macht uns Platz. Erinnerst du dich? Das war das Letzte, was die Jüngsten von mir gehört haben. Und es war falsch.", "a": [
		{"t": "Steh auf, Sanne. Das ist ein Befehl von unten.", "probe": ["reden", 52], "zu": "steht", "nein": "sitzt"},
		{"t": "(Ihr die Liste hinlegen.)", "wenn": ["hat:liste:1"], "zu": "liste"},
		{"t": "Wir haben auf dich gewartet. Nicht auf ein Ergebnis.", "wenn": ["min:stimme:6"], "zu": "steht"},
		{"t": "(Den Stuhl abschrauben.)", "probe": ["mechanik", 50], "zu": "stuhl", "nein": "sitzt"},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"sitzt": {"t": "Netter Versuch. Ich habe dir beigebracht, wie man so etwas sagt. Komm wieder, wenn du etwas mitbringst, das ich noch nicht weiß.", "a": [{"t": "(Gehen.)", "zu": ""}, {"t": "Hör mir trotzdem zu.", "zu": "luege"}]},
	"stuhl": {"t": "Was tust … lass das. Lass das! (Die letzte Schraube fällt, und sie sitzt auf dem Boden und lacht, zum ersten Mal, seit du sie kennst.) Meuterei. Endlich. Ich dachte schon, ich hätte euch schlecht ausgebildet.", "a": [{"t": "(Ihr die Hand hinhalten.)", "zu": "steht"}]},
	"liste": {"t": "Anselms Handschrift. Er macht das kleine a immer wie eine Zwei. … Bei mir steht: davor, dass sie auf mich hört. (Sie faltet das Blatt sehr klein.) Dann war es nie mein Fehler. Weißt du, wie wütend mich das macht? Ich hatte mich so gut daran gewöhnt.", "do": ["set:sanne_weiss", "xp:120"], "a": [{"t": "(Ihr die Hand hinhalten.)", "zu": "steht"}]},
	"steht": {"t": "(Sie steht auf. Es dauert.) So. Lagebericht. Kurz, bitte, und in der richtigen Reihenfolge.", "do": ["set:sanne_frei", "xp:160"], "a": [
		{"t": "Wir holen alle zurück. Und dann gehen wir nach Haus Stille.", "zu": "mit"}, {"t": "Jemand muss hier sitzen. Aber aus freien Stücken, mit Ablösung und Tee.", "zu": "bleibt"}, {"t": "Ruh dich erst aus.", "zu": ""}]},
	"mit": {"t": "In Ordnung. Aber diesmal führst du. Ich habe es ausprobiert, es wird überschätzt. Ich gehe hinter dir und zähle.", "do": ["set:sanne_mit", "los:sanne_bleibt"], "a": [SCHLUSS]},
	"bleibt": {"t": "Aus freien Stücken. Das ist etwas völlig anderes als freiwillig, hast du das gewusst? … Mit Tee. Gut. Acht Stunden, dann will ich abgelöst werden. Und ich will ein Kissen.", "do": ["set:sanne_bleibt", "los:sanne_mit"], "a": [SCHLUSS]},
	"danach": {"t": "Bericht?", "a": [{"t": "Anselm hat die Liste geschrieben.", "wenn": ["weiss_verkauf", "!sanne_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!sanne_mit"], "zu": "mit"}, {"t": "Halte hier das Pult. Mit Ablösung.", "wenn": ["!sanne_bleibt"], "zu": "bleibt"}, {"t": "Alles ruhig.", "zu": ""}]},
	"wahr": {"t": "Ich weiß, wie er klingt, wenn er lügt. Er wird dann hilfsbereit. In den letzten drei Wochen vor dem Start hat er mir jeden Morgen Kaffee gebracht. … Danke, dass du es mir sagst. Die meisten hätten gewartet, bis ich es selbst herausfinde, und es dann Taktgefühl genannt.", "do": ["set:sanne_weiss", "xp:80"], "a": [{"t": "(Nicken.)", "zu": "danach"}]}},
"nuri": {
	"erst": {"t": "Kanal drei, hier Nuri, ich höre … OH. Warte. Nicht bewegen. Lass mich kurz schreien. (Sie schreit. Drei Möwen fallen vom Dach.) So. Willst du Tee? Du musst Tee wollen. Hier fragt man das dreimal, und dreimal sagt man nein, und dann gibt es Tee.", "do": ["set:nuri_da", "quest:crew:3", "xp:120"], "a": [{"t": "Nein. Nein. Nein.", "zu": "tee"}]},
	"tee": {"t": "Du lernst schnell. Ich hänge hier jeden Abend an Eces Funkgerät und rede mit Leuten, die nicht schlafen können. Fischer. Witwen. Ein Mann, der nur Zahlen sagt. Zu Hause habe ich zwölf Jahre Rauschen abgehört und Berichte geschrieben: Heute wieder nichts. Hier antwortet immer jemand.", "a": [
		{"t": "Es war kein Rauschen, Nuri. Jemand hat gesendet, jede Nacht. Sie haben es dir verschwiegen.", "wenn": ["weiss_stille"], "zu": "stille"},
		{"t": "Du willst nicht zurück.", "zu": "zurueck"}, {"t": "Haus Stille sucht uns.", "zu": "suche"}]},
	"stille": {"t": "… Kanal neun? Einundzwanzig Uhr? Ich habe es gehört. Dreimal. Ada hat gesagt, das ist das Netzteil. Und ich habe geschrieben: Netzteil. Ich habe einen Menschen als Netzteil abgeheftet. (Sie dreht das Teeglas, einmal ganz herum.) Lebt er noch?", "a": [
		{"t": "Ja. Er heißt Horst.", "wenn": ["!horcher_tot"], "zu": "horst"}, {"t": "Nein.", "wenn": ["horcher_tot"], "zu": "tot"}]},
	"horst": {"t": "Horst. Gut. Dann weiß ich, wen ich heute Abend anrufe. Und er soll bloß nicht glauben, dass er schnell wieder auflegen darf.", "do": ["set:nuri_horst", "set:nuri_frei", "xp:160"], "a": [{"t": "Wir brauchen dich noch für etwas anderes.", "zu": "suche"}]},
	"tot": {"t": "Dann bin ich zu spät. Dann war das der eine Anruf, für den man einen Beruf hat. … Trink deinen Tee. Bitte.", "do": ["set:nuri_frei"], "a": [{"t": "(Trinken.)", "zu": "suche"}]},
	"zurueck": {"t": "Nein. Ist das schlimm? Ich huste, ich habe Sand in den Schuhen, und gestern hat mich eine Katze gebissen. Ich war noch nie so sehr irgendwo. Sag es Tove. Sag ihr, Regen ist nicht nur laut. Er riecht.", "do": ["set:nuri_frei", "xp:60"], "a": [{"t": "Haus Stille sucht uns, Nuri.", "zu": "suche"}]},
	"suche": {"t": "Ich weiß. Ich höre sie. Sie sprechen immer in ganzen Sätzen, daran erkennt man sie. Was brauchst du? Ich kann mitkommen und ihnen die Leitung verstopfen. Oder ich bleibe hier und sorge dafür, dass die Stadt am Pult nicht allein ist.", "a": [
		{"t": "Komm mit.", "zu": "mit"}, {"t": "Bleib. Du bist ja schon zu Hause.", "zu": "bleibt"}, {"t": "Ich sage dir Bescheid.", "zu": ""}]},
	"mit": {"t": "Einmal noch fliegen. Aber dann bringst du mich zurück, ja? Ich habe um neun eine Verabredung.", "do": ["set:nuri_mit", "set:nuri_frei", "los:nuri_bleibt"], "a": [SCHLUSS]},
	"bleibt": {"t": "Das hat mir noch nie jemand erlaubt. (Sie umarmt dich so lange, dass der Tee kalt wird.) Ich setze mich an euer Pult. Und wer nachts nicht schlafen kann, soll anrufen.", "do": ["set:nuri_bleibt", "set:nuri_frei", "los:nuri_mit"], "a": [SCHLUSS]},
	"danach": {"t": "Kanal drei, immer offen. Tee?", "a": [{"t": "Anselm hat uns verkauft.", "wenn": ["weiss_verkauf", "!nuri_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!nuri_mit"], "zu": "mit"}, {"t": "Bleib hier und setz dich ans Pult.", "wenn": ["!nuri_bleibt"], "zu": "bleibt"}, {"t": "Nein. Nein. Nein.", "zu": ""}]},
	"wahr": {"t": "Anselm? Unser Anselm? Der mir das Pfeifen auf zwei Fingern beigebracht hat? … Ich will ihn anrufen. Ich weiß noch nicht, was ich sage. Vielleicht pfeife ich einfach, bis er sich schämt.", "do": ["set:nuri_weiss", "xp:80"], "a": [{"t": "(Nicken.)", "zu": "danach"}]}},
"ragna": {
	"erst": {"t": "Stehen bleiben. … Ach, du. Ich hätte dir fast einen Pickel in die Schulter gehauen. Zieh das nicht als Beleidigung auf, ich haue hier jedem einen Pickel in die Schulter. Willkommen auf der einzigen kalten Piste der Wüste. Hier riecht es wenigstens nach nichts.", "do": ["set:ragna_da", "quest:crew:3", "xp:120"], "a": [{"t": "Du hast Putzdienst, Ragna. Seit drei Wochen.", "zu": "putz"}, {"t": "Was machst du hier?", "zu": "was"}]},
	"putz": {"t": "(Sie lacht, bricht ab, wischt sich mit dem Handschuh über das Gesicht.) Verdammt. Der Putzplan. Ich habe gedacht, ich habe an alles gedacht, was wehtun könnte.", "a": [{"t": "Was machst du hier?", "zu": "was"}]},
	"was": {"t": "Auf jemanden warten. Vier Sekunden, bevor der Alarm kam, sind die Kapseln schon draußen gewesen. Vier Sekunden VORHER. Das macht keine Automatik, das macht eine Hand. Ich war für die Sicherheit zuständig. Ich will wissen, wessen Hand das war, und dann will ich diese Hand.", "a": [
		{"t": "Es war Anselm. Er hat uns verkauft, und dann hat er uns gerettet.", "wenn": ["weiss_vier"], "zu": "wahr"},
		{"t": "Ich weiß es nicht.", "wenn": ["weiss_vier"], "zu": "luege"}, {"t": "Ich weiß es nicht.", "wenn": ["!weiss_vier"], "zu": "nichts"}]},
	"luege": {"t": "Du hast gerade nach links oben gesehen. … Schon gut. Vielleicht war da Schnee.", "do": ["set:ragna_belogen"], "a": [{"t": "Haus Stille hat uns bestellt. Dort sitzt, wen du suchst.", "zu": "frage"}]},
	"nichts": {"t": "Dann finden wir es heraus. Ich habe Zeit. Hier taut nichts.", "a": [{"t": "Haus Stille hat uns bestellt. Dort sitzt, wen du suchst.", "zu": "frage"}]},
	"wahr": {"t": "Anselm. (Sie hackt den Pickel ins Eis, einmal, zweimal, bis er stecken bleibt.) Verkauft. Und dann gezogen. Er hat mich verkauft, und ich lebe, weil er es nicht ausgehalten hat. Wie hasst man so jemanden? Mit welcher Hälfte? Wo ist er?", "do": ["set:ragna_weiss", "xp:100"], "a": [
		{"t": "Am Alex, in Berlin. Er repariert Funkgeräte.", "wenn": ["anselm_mit"], "zu": "wo"},
		{"t": "Er ist statt mir gegangen. Haus Stille hat ihn.", "wenn": ["anselm_gegangen"], "zu": "weg"},
		{"t": "Er sitzt noch in der Glocke. Unter der Spree.", "wenn": ["anselm_dort"], "zu": "wo"},
		{"t": "Er ist tot.", "wenn": ["anselm_tot"], "zu": "weg"}, {"t": "Das sage ich dir, wenn du ruhiger bist.", "zu": "ruhig"}]},
	"wo": {"t": "Gut. Dann weiß ich, wo ich hinfahre, wenn das hier vorbei ist. Ich sage nicht, wozu. Ich weiß es nämlich nicht, und das macht mir mehr Angst als alles andere.", "a": [{"t": "Vorher brauche ich dich.", "zu": "frage"}]},
	"weg": {"t": "… Dann kann ich ihn nicht einmal anschreien. Typisch. Er war immer als Erster fertig. (Sie zieht den Pickel aus dem Eis und dreht ihn lange in der Hand.) Was brauchst du?", "a": [{"t": "Dich.", "zu": "frage"}]},
	"ruhig": {"t": "Das ist fair. Ich bin nicht ruhig. Ich bin nur kalt, das verwechselt man leicht.", "a": [{"t": "Ich brauche dich.", "zu": "frage"}]},
	"frage": {"t": "Haus Stille. Ist das ein Ort, an dem man Türen eintreten kann? Oder brauchst du hier jemanden am Pult, an dem keiner vorbeikommt? Ich kann beides. Reden kann ich nicht.", "do": ["set:ragna_frei"], "a": [{"t": "Türen eintreten.", "zu": "mit"}, {"t": "Hier. Am Pult.", "zu": "bleibt"}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"mit": {"t": "Na endlich. Ich packe. Also, ich habe schon gepackt. Seit drei Wochen.", "do": ["set:ragna_mit", "set:ragna_frei", "los:ragna_bleibt", "xp:120"], "a": [SCHLUSS]},
	"bleibt": {"t": "Ein Stuhl, eine Tür, ein Pickel. Ich brauche noch eine zweite Tür, mit einer kann ich nicht einschlafen. Aber gut. An mir kommt keiner vorbei.", "do": ["set:ragna_bleibt", "set:ragna_frei", "los:ragna_mit", "xp:120"], "a": [SCHLUSS]},
	"danach": {"t": "Hier taut nichts. Was ist?", "a": [{"t": "Die Hand am Hebel war Anselms.", "wenn": ["weiss_vier", "!ragna_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!ragna_mit"], "zu": "mit"}, {"t": "Halte hier das Pult.", "wenn": ["!ragna_bleibt"], "zu": "bleibt"}, {"t": "Nichts. Putzdienst ist verschoben.", "zu": ""}]}},
"elim": {
	"erst": {"t": "Der Nächste, bitte. Husten Sie einmal. … Nein. Nein, nicht husten. Setz dich. Lass dich ansehen. Du bist es wirklich. Ich darf jetzt nicht weinen, ich habe vierzig Leute in der Reihe, und die denken dann, es ist etwas Ernstes.", "do": ["set:elim_da", "quest:crew:3", "xp:120"], "a": [{"t": "Du trägst keine Maske, Elim.", "zu": "maske"}, {"t": "Vierzig Leute?", "zu": "maske"}]},
	"maske": {"t": "Am ersten Tag hatte ich eine. Dann hatte ein Mädchen keine. Danach hat es sich nicht mehr gelohnt, darüber nachzudenken. Weißt du, was ich zu Hause behandelt habe? Heuschnupfen, theoretisch. Hier bin ich seit drei Wochen Arzt. Vorher war ich einer, der es gelernt hat.", "a": [
		{"t": "Kommst du mit mir?", "zu": "frage"}, {"t": "Kann man es heilen?", "zu": "heilen"}]},
	"heilen": {"t": "Die Fäden halten sich an Dunkelheit fest. Licht löst sie, langsames Licht. Zu schnell, und die Lunge macht zu. Ich hatte einen Patienten, der hat das Dach aufgemacht, weil er einmal die Sonne sehen wollte. Er hat gelächelt. Ich habe die Uhrzeit aufgeschrieben.", "do": ["set:weiss_licht", "xp:80"], "a": [
		{"t": "In Berlin gewöhnt eine Ärztin elf Leute an Pflanzenlampen. Eine Minute am Tag.", "wenn": ["lampen_da"], "zu": "lampen"}, {"t": "Kommst du mit mir?", "zu": "frage"}]},
	"lampen": {"t": "Eine Minute. Dann zwei. … (Er schreibt es sich auf die Hand, weil kein Papier da ist.) Das ist es. Das ist das ganze Medikament. Wie heißt sie? Ich will ihr schreiben. Ich will ihr einen sehr langen Brief schreiben, hauptsächlich über Lungen.", "do": ["set:elim_lampen", "xp:140"], "a": [{"t": "Kommst du mit mir?", "zu": "frage"}]},
	"frage": {"t": "Vierzig in der Reihe, und morgen wieder vierzig. Wenn ich gehe, muss jemand hier sitzen, der wenigstens weiß, wo es wehtut. Gib mir sechs Flaschen Klarsaft, damit die Schwestern über die Woche kommen. Oder lass mich hier.", "do": ["set:elim_frei"], "a": [
		{"t": "Hier sind sechs Flaschen.", "wenn": ["hat:tran:6"], "zu": "mit", "do": ["nimm:tran:6"]}, {"t": "Mit den Lampen schaffen es die Schwestern allein.", "wenn": ["elim_lampen"], "zu": "mit"}, {"t": "Bleib. Und wenn du Pause hast, setz dich ans Pult.", "zu": "bleibt"}, {"t": "Ich besorge welche.", "zu": ""}]},
	"mit": {"t": "Dann nehme ich meine Tasche. Haus Stille. Dort liegen auch Kranke, nehme ich an? Es liegen immer irgendwo Kranke. Man erkennt es daran, dass alle so leise reden.", "do": ["set:elim_mit", "set:elim_frei", "los:elim_bleibt", "xp:120"], "a": [SCHLUSS]},
	"bleibt": {"t": "Pause. (Er lacht.) Weißt du was? Ich stelle den Stuhl einfach neben die Reihe. Dann regiere ich den Himmel und höre Lungen ab. Meine Mutter wäre unerträglich stolz.", "do": ["set:elim_bleibt", "set:elim_frei", "los:elim_mit", "xp:120"], "a": [SCHLUSS]},
	"danach": {"t": "Husten Sie einmal. Aus Gewohnheit. Was gibt es?", "a": [{"t": "Anselm hat uns verkauft, Elim.", "wenn": ["weiss_verkauf", "!elim_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!elim_mit"], "zu": "frage"}, {"t": "Kann man es heilen?", "wenn": ["!weiss_licht"], "zu": "heilen"}, {"t": "Nichts. Der Nächste, bitte.", "zu": ""}]},
	"wahr": {"t": "Er war im letzten Monat jede Woche bei mir. Schlaflos, hat er gesagt. Ich habe ihm Baldrian gegeben. (Lange Pause.) Ich habe einen Mann, der zweitausendvierhundert Leute gegen elf abwog, mit Baldrian nach Hause geschickt. Lass mich bitte kurz den Nächsten aufrufen.", "do": ["set:elim_weiss", "xp:80"], "a": [{"t": "(Warten.)", "zu": "danach"}]}},
"wen": {
	"erst": {"t": "Psst. Nicht auf den Karpfen treten, er ist gerade erst wieder zutraulich. … Ich habe dich am Schritt erkannt. Du trittst immer zuerst mit der Ferse auf, seit du laufen kannst. In Tiefhall habe ich dir dreimal gesagt, dass man so Setzlinge zertritt.", "do": ["set:wen_da", "quest:crew:3", "xp:120"], "a": [{"t": "Tante Wen. Du hast einen Garten.", "zu": "garten"}]},
	"garten": {"t": "Ich habe elf Kästen mit Sand und einen Teich mit einem Fisch. Es ist kein Garten. Es ist ein Versprechen. Hier wächst nichts, was von allein weiterwachsen will. Tote Erde, wie bei uns. Achtunddreißig Jahre habe ich in Tiefhall tote Erde gestreichelt, und jetzt sitze ich auf der Erde und streichle tote Erde.", "a": [
		{"t": "(Den Erdkasten öffnen.) Schwarz. Zwei Würmer. Der dicke heißt Norbert.", "wenn": ["hat:erde:1"], "zu": "erde"},
		{"t": "In Berlin gibt es lebende Erde.", "wenn": ["!hat:erde:1"], "zu": "berlin"}, {"t": "Komm mit, Wen.", "zu": "frage"}]},
	"berlin": {"t": "Und du kommst ohne? (Sie sieht dich an wie früher, wenn du die Gießkanne vergessen hattest.) Na. Es gibt sie. Das ist für heute genug. Man kann von einer Handvoll sehr lange träumen.", "a": [{"t": "Komm mit, Wen.", "zu": "frage"}]},
	"erde": {"t": "(Sie riecht daran. Sie macht die Augen zu. Es dauert so lange, dass der Karpfen neugierig wird.) … Regen. Es riecht nach dem, was die Alten Regen genannt haben. Weißt du, was man mit einer Handvoll macht? Man verschenkt sie nicht, und man behält sie nicht. Man teilt sie, füttert sie und wartet. Gib mir die Hälfte. In einem Jahr hast du einen Wagen voll.", "a": [
		{"t": "Nimm die Hälfte.", "zu": "geteilt"}, {"t": "Die ist für Tiefhall. Ganz.", "zu": "nein"}]},
	"geteilt": {"t": "Norbert bleibt bei dir, der andere bei mir. Er braucht noch einen Namen. … Tove, sagst du? Gut. Dann heißt er Tove. (Sie gräbt ihn ein, mit zwei Fingern, so vorsichtig, wie man jemanden zudeckt.) Jetzt habe ich einen Garten.", "do": ["set:wen_erde", "set:wen_frei", "xp:240"], "a": [{"t": "Komm mit, Wen. Oder bleib.", "zu": "frage"}]},
	"nein": {"t": "Auch richtig. Wer hungert, darf nicht teilen müssen. Aber sag ihnen, sie sollen sie füttern, nicht zählen. Wir haben sie totgezählt.", "do": ["set:wen_frei", "xp:80"], "a": [{"t": "Komm mit, Wen. Oder bleib.", "zu": "frage"}]},
	"frage": {"t": "Ich bin dreiundsechzig und habe Rücken. In Haus Stille nützt man euch nur, wenn man laut ist, und ich bin leise. Aber ich kann sehr gut neben jemandem sitzen, der sich fürchtet. Oder an einem Pult. Beides ist Gärtnerei.", "do": ["set:wen_frei"], "a": [{"t": "Dann komm mit und sitz neben mir.", "zu": "mit"}, {"t": "Bleib bei deinem Garten und beim Pult.", "zu": "bleibt"}, {"t": "Ich überlege noch.", "zu": ""}]},
	"mit": {"t": "Gut. Ich nehme eine Kanne Tee mit und einen Setzling. Man geht nicht mit leeren Händen in ein fremdes Haus. Auch nicht, wenn man es umwerfen will.", "do": ["set:wen_mit", "set:wen_frei", "los:wen_bleibt", "xp:120"], "a": [SCHLUSS]},
	"bleibt": {"t": "Dann gieße ich den Himmel. Tausend Tropfen am Tag, nicht mehr. Wer zu viel gießt, liebt sich selbst.", "do": ["set:wen_bleibt", "set:wen_frei", "los:wen_mit", "xp:120"], "a": [SCHLUSS]},
	"danach": {"t": "Ferse. Immer die Ferse. Was gibt es, Kind?", "a": [{"t": "Anselm hat uns verkauft.", "wenn": ["weiss_verkauf", "!wen_weiss"], "zu": "wahr"}, {"t": "(Den Erdkasten öffnen.) Schwarz. Zwei Würmer.", "wenn": ["hat:erde:1", "!wen_erde"], "zu": "erde"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!wen_mit"], "zu": "mit"}, {"t": "Bleib hier und halte das Pult.", "wenn": ["!wen_bleibt"], "zu": "bleibt"}, {"t": "Ich wollte nur sitzen.", "zu": ""}]},
	"wahr": {"t": "Ich weiß. Ich war dabei, im Rat. Ich habe dagegen gestimmt, und dann habe ich meinen Namen auf die Liste gesetzt, damit wenigstens eine von euch weiß, worauf sie sich einlässt. Und dann habe ich drei Jahre lang neben dir gegessen und nichts gesagt. Jetzt darfst du aufstehen und gehen, wenn du willst.", "do": ["set:wen_weiss", "set:wen_wusste", "xp:160"], "a": [{"t": "(Sitzen bleiben.)", "zu": "sitzen"}, {"t": "(Aufstehen und gehen.)", "zu": ""}]},
	"sitzen": {"t": "… Danke. Der Karpfen auch.", "do": ["xp:60"], "a": [{"t": "(Noch eine Weile bleiben.)", "zu": ""}]}},
"mika": {
	"erst": {"t": "Nein. Du bist nicht echt. Ich habe dich schon viermal gesehen, einmal warst du ein Getränkeautomat. Sag etwas, das nur du sagen würdest.", "do": ["set:mika_da", "quest:crew:3", "xp:120"], "a": [{"t": "Du hast beim Absturz gesungen.", "zu": "lied"}, {"t": "Du schuldest mir noch einen Pudding.", "zu": "lied"}, {"t": "BITTE GELD EINWERFEN.", "zu": "automat"}]},
	"automat": {"t": "(Er starrt dich an. Dann lacht er, und dann lacht er zu lange, und dann ist es kein Lachen mehr.) Okay. Okay, okay, okay. Du bist es.", "a": [{"t": "(Ihn festhalten.)", "zu": "lied"}]},
	"lied": {"t": "Drei Wochen! Ich habe jeden Abend auf Kanal neun gewartet, und da war Anselm und hat gesagt: Komm zum Licht. Und ich wollte hin, ich war schon am Hafen. Aber er hat meinen Namen falsch betont. Er sagt immer MiKA, wenn alles gut ist. Er hat MIka gesagt. Also bin ich weggerannt. War das richtig?", "a": [
		{"t": "Das war so richtig wie noch nie etwas.", "zu": "richtig"},
		{"t": "Er hat es absichtlich falsch betont.", "wenn": ["anselm_getroffen"], "zu": "absicht"}]},
	"absicht": {"t": "Absichtlich. Damit ich … (Er setzt sich mitten auf die Kreuzung. Zweihundert Leute gehen um ihn herum.) Er hat mich gewarnt. In einem einzigen Buchstaben. Und ich habe drei Wochen lang schlecht von ihm geträumt.", "do": ["set:mika_warnung", "xp:120"], "a": [
		{"t": "Es ist komplizierter. Er hat uns auch verkauft.", "wenn": ["weiss_verkauf"], "zu": "wahr"}, {"t": "Komm. Steh auf.", "zu": "richtig"}, {"t": "(Dich dazusetzen.)", "zu": "richtig"}]},
	"wahr": {"t": "Und? Beides? Er hat uns verkauft und mich gewarnt? … Dürfen Erwachsene das? Einfach beides sein? Ich dachte, irgendwann hört das auf.", "do": ["set:mika_weiss", "xp:80"], "a": [{"t": "Nein. Das hört nicht auf.", "zu": "richtig"}]},
	"richtig": {"t": "Gut. Dann hör zu, ich habe nämlich etwas gelernt. Ich bin hier unter den ersten zwanzig im Haltungsspiel. Man muss eine Stunde lang so tun, als wäre man ein Roboter, und nicht blinzeln. Wenn du mich schlägst, mache ich alles, was du sagst. Wenn nicht, musst du mir ein Mal sagen, dass du Angst hattest.", "do": ["set:mika_frei"], "a": [
		{"t": "(Nicht blinzeln.)", "probe": ["flink", 7], "zu": "sieg", "nein": "angst"}, {"t": "(Nicht blinzeln. Die Augen sind ohnehin nicht deine eigenen.)", "wenn": ["min:auge:8"], "zu": "sieg"}, {"t": "Ich hatte Angst, Mika. Die ganze Zeit.", "zu": "angst"}]},
	"sieg": {"t": "Eine Stunde und vier Minuten! Du bist gruselig. Gut. Alles, was du sagst. Aber sag etwas Gutes.", "do": ["xp:140"], "a": [{"t": "Komm mit nach Haus Stille.", "zu": "mit"}, {"t": "Bleib hier. Die Stadt braucht jemanden, der nicht blinzelt.", "zu": "bleibt"}]},
	"angst": {"t": "Ich auch. (Er sagt es ganz schnell, als würde es dann nicht zählen.) Okay. Jetzt haben wir beide verloren, das ist unentschieden. Wohin?", "do": ["xp:140"], "a": [{"t": "Nach Haus Stille.", "zu": "mit"}, {"t": "Du bleibst hier. Die Stadt braucht jemanden, der nicht blinzelt.", "zu": "bleibt"}]},
	"mit": {"t": "Ist es da dunkel? … Egal. Ich nehme meine Jacke mit, die leuchtet.", "do": ["set:mika_mit", "set:mika_frei", "los:mika_bleibt"], "a": [SCHLUSS]},
	"bleibt": {"t": "Am Pult? Das wichtigste Spiel der Welt, und ich darf allein spielen? Tausend am Tag, kein Fehler? Ich schreibe meinen Namen ganz oben hin. Aber du kommst mich besuchen. Das ist eine Regel.", "do": ["set:mika_bleibt", "set:mika_frei", "los:mika_mit"], "a": [SCHLUSS]},
	"danach": {"t": "Ich bin jetzt Platz sechzehn. Siebzehn hat geheult. Was ist?", "a": [{"t": "Anselm hat uns verkauft, Mika.", "wenn": ["weiss_verkauf", "!mika_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!mika_mit"], "zu": "mit"}, {"t": "Bleib hier am Pult.", "wenn": ["!mika_bleibt"], "zu": "bleibt"}, {"t": "Nichts. Gut gemacht.", "zu": ""}]}},
"ivo": {
	"erst": {"t": "Du hast deine Socken noch immer nicht aufgehoben. (Er sitzt zwischen den Wurzeln, voller Blätter, und seine Haut glitzert.) Ich höre dich seit New York. Du denkst laut. Komm, setz dich. Es ist nicht ansteckend. Doch, ist es. Setz dich trotzdem.", "do": ["set:ivo_da", "quest:crew:3", "xp:120"], "a": [{"t": "Ivo. Du bist ja ganz silbern.", "zu": "silber"}, {"t": "(Dich setzen.)", "zu": "silber"}]},
	"silber": {"t": "Schön, oder? Es hat gekratzt, dann hat es gesungen. Ich höre Rio, ich höre den Wald, ich höre eine Frau in Haus Stille, die seit sechsundvierzig Jahren nicht schläft und auch nicht wach ist. Zu Hause hatte ich zwei Meter Koje und dich nebenan. Jetzt habe ich alle nebenan.", "do": ["set:weiss_tochter", "xp:80"], "a": [
		{"t": "Ich höre sie auch.", "wenn": ["angesteckt"], "zu": "auch"}, {"t": "Elim könnte dir helfen.", "wenn": ["elim_da"], "zu": "elim"}, {"t": "Du stirbst daran, Ivo.", "zu": "stirbt"}]},
	"auch": {"t": "Ich weiß. Du hast es ja mit den Zähnen festgehalten, das hat man bis hierher gehört. (Er legt dir die Hand auf den Rücken, und auf einmal wird es ruhig, wie wenn viele Leute gleichzeitig ausatmen.) So. Man muss nicht zuhören. Man muss nur nicht weghören.", "do": ["rausch:10", "set:ivo_ruhe", "quest:rauschen:9", "xp:160"], "a": [{"t": "Du stirbst trotzdem daran.", "zu": "stirbt"}]},
	"stirbt": {"t": "Ja. Irgendwann. Die Frage ist nur, ob als einer oder als alle. … Schau nicht so. Du hast immer geglaubt, ich mache Witze, wenn ich so etwas sage. Meistens hast du recht gehabt.", "a": [{"t": "Elim könnte dir helfen.", "wenn": ["elim_da"], "zu": "elim"}, {"t": "Ich lasse dich nicht hier.", "zu": "frage"}]},
	"elim": {"t": "Ich weiß, was er kann. Licht, jeden Tag ein bisschen. Dann fallen die Fäden ab, und ich bin wieder Ivo aus der Koje nebenan, der nachts nicht schlafen kann, weil es so still ist. Willst du das? Dann mache ich es. Für dich. Aber sag nicht, es wäre für mich.", "a": [
		{"t": "Ich will, dass du lebst.", "zu": "heil"}, {"t": "Dann bleib, wie du bist.", "zu": "bleibso"}]},
	"heil": {"t": "In Ordnung. (Er steht auf, und ein paar Blätter bleiben an der Rinde hängen.) Ich fliege nach Mumbai und lasse mich beleuchten. Wenn es dann zu still wird, klopfe ich an die Wand. Und du klopfst zurück. Egal, wo du bist.", "do": ["set:ivo_heil", "set:ivo_frei", "xp:160"], "a": [{"t": "(An den Baum klopfen. Zweimal.)", "zu": ""}]},
	"bleibso": {"t": "(Er sieht dich an, und für einen Moment ist es nur er.) Danke. Das hat mich noch niemand gelassen. … Also. Du willst nach Haus Stille. Ich kann nicht kämpfen. Aber ich kann der Frau, die nicht schläft, etwas ausrichten. Und an ein Pult kann ich mich auch setzen. Ich bin ja ohnehin schon überall.", "do": ["set:ivo_frei"], "a": [{"t": "Komm mit.", "zu": "mit"}, {"t": "Setz dich hier ans Pult.", "zu": "bleibt"}, {"t": "Ich sage dir Bescheid.", "zu": ""}]},
	"frage": {"t": "Du lässt mich nicht hier. Du sagst das, als wäre hier etwas, wovor man jemanden retten muss. Es ist ein Wald. … Gut. Was brauchst du?", "do": ["set:ivo_frei"], "a": [{"t": "Komm mit nach Haus Stille.", "zu": "mit"}, {"t": "Jemand muss hier ans Pult.", "zu": "bleibt"}, {"t": "Nur dich.", "zu": ""}]},
	"mit": {"t": "Dann los. Nimm meine Socken mit. Das war ein Witz. Ich habe seit drei Wochen keine Socken.", "do": ["set:ivo_mit", "set:ivo_frei", "los:ivo_bleibt", "xp:120"], "a": [SCHLUSS]},
	"bleibt": {"t": "Der Schwarm und ich, wir kennen uns ja. Ich sage ihnen jeden Morgen, wer nach Hause darf. Sie freuen sich, weißt du. Sie waren so lange im Dienst.", "do": ["set:ivo_bleibt", "set:ivo_frei", "los:ivo_mit", "xp:120"], "a": [SCHLUSS]},
	"danach": {"t": "Zweimal klopfen. Ich hab's gehört.", "a": [{"t": "Anselm hat uns verkauft.", "wenn": ["weiss_verkauf", "!ivo_weiss"], "zu": "wahr"}, {"t": "Komm mit nach Haus Stille.", "wenn": ["!ivo_mit", "!ivo_heil"], "zu": "mit"}, {"t": "Setz dich hier ans Pult.", "wenn": ["!ivo_bleibt", "!ivo_heil"], "zu": "bleibt"}, {"t": "(Zurückklopfen.)", "zu": ""}]},
	"wahr": {"t": "Ich weiß. Er denkt es ja jede Nacht. Man hört es um den halben Planeten. Vier Sekunden, immer wieder dieselben vier Sekunden. Ich habe ihm einmal Gute Nacht gesagt. Ich glaube, er hat es für einen Traum gehalten.", "do": ["set:ivo_weiss", "xp:80"], "a": [{"t": "(Nicken.)", "zu": "danach"}]}}}

static func start(id: String) -> Array: return [[[id + "_frei"], "danach"], [[id + "_da"], "erst"]]

## Jaro in Kairo und die leere Kapsel in Paris erzaehlen andere
const FRAGEN := {
"samira": {"an": {"frei": [{"t": "Ihr habt etwas ausgegraben, das nicht alt ist.", "wenn": ["!jaro_da"], "zu": "jaro"}], "erst": [{"t": "Ihr habt etwas ausgegraben, das nicht alt ist.", "wenn": ["!jaro_da"], "zu": "jaro"}], "wieder": [{"t": "Ihr habt etwas ausgegraben, das nicht alt ist.", "wenn": ["!jaro_da"], "zu": "jaro"}]},
	"neu": {
	"jaro": {"t": "Ein Ei aus Stahl, vier Meter unter dem Sand, drei Wochen alt. Innen war Licht. Wir haben geklopft, und es hat zurückgeklopft. Wir haben elf Stunden gegraben, mit den Händen, die ganze Reisegruppe. Als wir es offen hatten … Setzen Sie sich. Kannten Sie ihn?", "do": ["quest:crew:3"], "a": [{"t": "Jaro. Er hieß Jaro. Er hatte Angst vor engen Räumen.", "zu": "jaro2"}]},
	"jaro2": {"t": "Er hat an die Innenseite geschrieben. Zuerst Rechnungen, wie lange die Luft reicht. Dann keine Rechnungen mehr. Der letzte Satz ist für jemanden namens Cass. »Du hattest recht mit dem Riegel.« Und darunter, ganz klein: »War gar nicht so eng. Ich habe an früher gedacht.« Möchten Sie, dass wir ihn in den Sand legen, oder nehmen Sie ihn mit?", "do": ["set:jaro_da", "xp:120"], "a": [
		{"t": "Hier. Unter freiem Himmel. Ohne Deckel.", "zu": "jaro_sand"}, {"t": "Ich nehme seinen Ring mit nach Hause.", "zu": "jaro_ring"}]},
	"jaro_sand": {"t": "Ohne Deckel. Ja. (Am Abend stehen vierundzwanzig Touristen, zwei Grabräuber und eine Archäologin um eine flache Mulde im Sand. Abu Zaid erzählt die Geschichte eines Mannes, der von so weit her kam, dass es dafür kein Wort gibt. Niemand hustet.)", "do": ["set:jaro_sand", "xp:200"], "a": [{"t": "Mach's gut, Jaro.", "zu": ""}]},
	"jaro_ring": {"t": "Er ging nicht vom Finger. Wir mussten Öl nehmen. Verzeihen Sie, so etwas sagt man nicht. Ich habe mein Leben lang Tote ausgegraben, und dieser hier war der erste, der mir einen Zettel hingelegt hat.", "do": ["set:jaro_ring", "xp:160"], "a": [{"t": "Danke, dass ihr gegraben habt.", "zu": ""}]}}},
"cass": {"an": {"danach": [{"t": "Cass. Jaro ist tot. Er hat dir geschrieben: Du hattest recht mit dem Riegel.", "wenn": ["jaro_da", "!cass_jaro"], "zu": "jaro"}]},
	"neu": {"jaro": {"t": "… Ich habe ihm gesagt, der Riegel klemmt, wenn Sand hineinkommt. Er hat gesagt: Cass, wir fliegen nach Berlin, da gibt es keinen Sand. (Sie setzt sich hin und fängt an, eine Schraube festzudrehen, die längst fest ist.) Geh ruhig. Ich drehe hier nur noch kurz.", "do": ["set:cass_jaro", "xp:80"], "a": [{"t": "(Dich danebensetzen, bis sie fertig ist.)", "zu": ""}]}}},
"lucien": {"an": {"danach": [{"t": "Haben Sie ein Handbuch gefunden, das nicht von hier ist?", "wenn": ["!paris_kapsel"], "zu": "kapsel"}], "wieder": [{"t": "Haben Sie ein Handbuch gefunden, das nicht von hier ist?", "wenn": ["!paris_kapsel"], "zu": "kapsel"}], "erst": [{"t": "Haben Sie ein Handbuch gefunden, das nicht von hier ist?", "wenn": ["!paris_kapsel"], "zu": "kapsel"}]},
	"neu": {
	"kapsel": {"t": "Sie meinen das aus der leeren Kapsel? Sie liegt auf dem Marsfeld, die Kinder benutzen sie als Beichtstuhl. Niemand war darin. Nur dieses Buch, sehr ordentlich geführt. Ich verkaufe sonst alles, Monsieur, Madame, aber hier habe ich nach zwanzig Seiten aufgehört zu lesen. Man liest keine fremden Kündigungen.", "do": ["set:paris_kapsel", "quest:crew:3", "xp:100"], "a": [{"t": "(Es aufschlagen.)", "zu": "buch"}]},
	"buch": {"t": "»14. März 2088. Unterschrieben. 2. April: Erde bestellt, Lieferung nach Übergabe. 9. Mai 2096: Die Elf stehen fest. Mika ist einundzwanzig.« Dann neun Seiten nichts. Dann, mit einem anderen Stift: »Falls das jemand findet: Es war nicht der Rat. Der Rat hat gefragt. Ich habe geantwortet. A. R.«", "do": ["set:weiss_verkauf", "xp:160"], "a": [{"t": "(Das Buch schließen.)", "zu": ""}]}}}}

## [Bedingungen, Satz]: laufen im Abspann der Welt
const ENDE := [
	[["jaro_sand"], "In Gizeh, ein Stück abseits, liegt eine flache Mulde im Sand. Die Reisegruppe von 14 Uhr macht dort jetzt immer eine Pause. Ohne Deckel, sagt Farouk. Das war ihm wichtig.", "kairo"],
	[["jaro_ring"], "Jaros Ring hängt an einem Nagel über seiner Koje in Tiefhall. Die Koje bleibt leer. Die Tür bleibt offen. Darum hatte er immer gebeten.", "kairo"],
	[["wen_erde"], "Im Garten hinter dem Teehaus wird aus einer Handvoll ein Beet, aus dem Beet ein Acker. Der Wurm heißt Tove und hat inzwischen vierhundert Enkel.", "shanghai"],
	[["cass_bleibt"], "Der Stuhl von Station 1 hat Armlehnen, Rollen, eine Leselampe und einen Becherhalter. Cass weigert sich, ihn zu verkaufen.", "newyork"],
	[["mika_bleibt"], "Auf dem Pult von Station 10 steht eine Bestenliste. Platz eins: Mika. Platz zwei bis zwanzig: auch Mika. Nummer zehn wischt jeden Morgen darüber und lässt sie stehen.", "tokio"],
	[["nuri_bleibt"], "Um neun Uhr abends ist Kanal drei besetzt. Wer nicht schlafen kann, ruft Nuri an. Manchmal pfeift jemand auf zwei Fingern, und dann lacht sie, und dann nicht mehr.", "istanbul"],
	[["ivo_heil"], "In Mumbai liegt Ivo an einem Fenster, jeden Tag eine Minute länger. Wenn es ihm zu still wird, klopft er zweimal an die Wand. Irgendwer klopft immer zurück.", "mumbai"],
	[["ivo_bleibt"], "Im Wald über Rio sitzt einer, der allen Gute Nacht sagt, einzeln, dem ganzen Planeten. Manche behaupten, sie hätten es gehört.", "rio"],
	[["ragna_weiss", "anselm_mit"], "Ragna steht eines Morgens am Alex vor einem Container ohne Fenster. Sie hat einen Pickel dabei. Sie schlägt ein Loch in die Wand, ungefähr so groß wie ein Fenster. Dann geht sie wieder.", "dubai"],
	[["ragna_belogen", "weiss_vier"], "Ragna hat es doch herausgefunden. Sie hat dir einen Brief geschickt. Es steht nur ein Wort darin, und es ist dein Name.", "dubai"]]

## Was Juno beim Anflug durchgibt
const FUNK := {"newyork": "Kapsel eins liegt auf dem Dach der Börse. Und auf der Kurstafel steht ein Name, den du kennst: CASS.", "london": "Kapsel zwei. Sie hat sich nicht von der Stelle gerührt, sie ist direkt am Pult. Es ist Sanne.", "paris": "Kapsel drei, auf dem Marsfeld. Kein Herzschlag darin. Auch kein toter, falls du verstehst. Sie ist leer. Frag bei den Büchern am Quai, die hören alles.", "istanbul": "Kapsel vier. Die sendet nicht, die redet! Den ganzen Tag, auf Kanal drei. Nuri, beim Tee am Wasser.", "kairo": "Kapsel fünf. Sie liegt sehr tief. Ich höre nichts, Strippe. Eine Archäologin namens Samira gräbt dort gerade.", "dubai": "Kapsel sechs, und jetzt halt dich fest: Sie liegt in einer Skihalle. Ragna.", "mumbai": "Kapsel sieben. Um sie herum sind ungefähr vierzig Leute, und alle husten. Elim, am Stufenbrunnen.", "shanghai": "Kapsel acht, neben einem Teich. Jemand hat Tomaten hineingepflanzt. Wen.", "tokio": "Kapsel zehn. Sie ist offen und voller Leuchtaufkleber. Mika muss an der großen Kreuzung sein.", "rio": "Kapsel elf, oben unter den Bäumen, am Zahnrad des Jaguars. Ivo. Er klingt … nicht wie einer allein."}

static func figuren() -> Dictionary:
	return {"cass": figur("cass", "Cass", "Mechanikerin, 31. Kurs: steigend", {"s": [8, 14], "ton": "blech"}), "sanne": figur("sanne", "Sanne", "Kommandantin, 50. Sitzt", {"hp": 52, "fert": 68}), "nuri": figur("nuri", "Nuri", "Funkerin, 25. Kanal drei"), "ragna": figur("ragna", "Ragna", "Sicherheit, 40. Pickel in der Hand", {"hp": 70, "s": [11, 18], "fert": 74, "rs": 4, "mut": 95}),
		"elim": figur("elim", "Elim", "Bordarzt, 58. Ohne Maske", {"mut": 30}), "wen": figur("wen", "Wen", "Gärtnerin, 63", {"mut": 30, "hp": 34}), "mika": figur("mika", "Mika", "Navigator, 22. Blinzelt nicht", {"flink": 8, "aus": 16}), "ivo": figur("ivo", "Ivo", "Kojennachbar, 28. Silbern", {"mut": 20, "hp": 40})}

static func hinweis(h: Node, o: String) -> void:
	var da: bool = {"kairo": Spiel.f("jaro_da"), "paris": Spiel.f("paris_kapsel")}.get(o, true)
	if PLATZ.has(o): da = Spiel.f(PLATZ[o][0] + "_da") or Spiel.f(PLATZ[o][0] + "_geholt") or Spiel.f(PLATZ[o][0] + "_tot")
	if da or not FUNK.has(o): return
	h.hud.melde(("Juno, über Funk: »%s«" if not Spiel.f("juno_tot") else "Der Empfänger rechnet: %s") % FUNK[o], Stil.WASSER)

# --- Wer wo steht ---------------------------------------------------------------------------
static func in_stadt(o: String) -> String:
	if not PLATZ.has(o): return ""
	var i: String = PLATZ[o][0]; return "" if Spiel.f(i + "_geholt") or Spiel.f(i + "_heil") or Spiel.f(i + "_tot") else i

## Noch nicht gefunden und noch nicht geholt
static func verschollen() -> Array: return REIHE.filter(func(i): return not Spiel.f(i + "_da") and not Spiel.f(i + "_geholt"))
static func dabei() -> Array: return REIHE.filter(func(i): return Spiel.f(i + "_mit") and not Spiel.f(i + "_tot") and not Spiel.f(i + "_gegangen"))
static func stadt_von(i: String) -> String:
	for o in PLATZ: if PLATZ[o][0] == i: return o
	return ""

## Nach jeder entschiedenen Station: Haus Stille sucht mit. Wie schnell, haengt davon ab, was du der Intendantin gesagt hast
static func haus_sucht() -> void:
	var n: int = Spiel.entschieden(); var ab := 2 if Spiel.f("angebot_ja") else (8 if Spiel.f("angebot_luege") or Spiel.f("anselm_falsch") else 5)
	if n < ab or (n - ab) % (1 if Spiel.f("angebot_ja") else 2) != 0: return
	var l := verschollen().filter(func(i): return stadt_von(i) != Daten.heimat(Spiel.ort)); if l.is_empty(): return
	var wer: String = l[-1]; Spiel.flaggen[wer + "_geholt"] = true; Spiel.setze_quest("crew", 3)
	Spiel.meldung.emit("Kanal 9, eine höfliche Stimme: »%s ist eingetroffen. Es geht ihr gut. Wir danken für Ihre Geduld.«" % NAMEN[wer] if wer in ["cass", "sanne", "nuri", "ragna", "wen"] else "Kanal 9, eine höfliche Stimme: »%s ist eingetroffen. Es geht ihm gut. Wir danken für Ihre Geduld.«" % NAMEN[wer], Stil.KORALLE)

## Von allen zehn weiss man, was aus ihnen geworden ist
static func pruefe_gezaehlt() -> void:
	if Spiel.quest("crew") == 9 or Spiel.kapitel != 2: return
	if Spiel.f("jaro_da") and Spiel.f("paris_kapsel") and REIHE.all(func(i): return Spiel.f(i + "_da") or Spiel.f(i + "_tot")): Spiel.setze_quest("crew", 9); Spiel.gib_xp(400)
