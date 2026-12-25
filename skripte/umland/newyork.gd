extends RefCounted
## Coney Island: neunzig Leute wohnen in einer Achterbahn, sechshundert brauchen ihren Stahl
const FIGUREN := {
	"dot": {"n": "Dot Kowalski", "u": "Bremserin, 71, seit immer", "wer": true, "bild": "dot_0", "por": "dot", "grp": "newyork", "mut": 70, "hp": 40, "ap": 7, "s": [4, 9], "wap": 3, "rw": 1, "fert": 52, "aus": 4, "rs": 1, "flink": 4, "xp": 20, "beute": [["wasser", 1, 1]]},
	"ezra": {"n": "Ezra Finch", "u": "Statiker der Taucher", "wer": true, "bild": "ezra_0", "por": "ezra", "grp": "newyork", "mut": 45, "hp": 42, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 52, "aus": 6, "rs": 1, "flink": 5, "xp": 20, "beute": [["schrott", 2, 1]]},
	"rummel": {"n": "Rummelbewohner", "u": "Wagen vier, Fensterplatz", "bild": "bieter_0", "por": "bieter", "grp": "newyork", "bummelt": true, "mut": 32, "hp": 32, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 5, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 1, .5]]},
	"raeumer": {"n": "Räumer", "u": "Obergeschoss AG, Außendienst", "bild": "eintreiber_0", "por": "eintreiber", "grp": "raeumer", "feind": ["raeumer_feind"], "mut": 60, "hp": 44, "ap": 7, "waffe": "axt", "s": [8, 14], "wap": 4, "rw": 1, "fert": 64, "aus": 6, "rs": 2, "flink": 4, "xp": 75, "ton": "blech", "beute": [["tang", 1, .6], ["schrott", 1, .5]]},
}
const DINGE := {"zum_coney": "Nach Coney Island"}
const VIERTEL := {"newyork_coney": {"n": "Coney Island", "u": "Ein Rummelplatz, der sich weigert unterzugehen", "musik": "newyork", "sonne": Color(1.02, .98, 1.02), "schatten": Color(.80, .76, .90),
	"BESETZUNG": {"p1": "dot", "p2": "ezra", "p4": "rummel", "p5": "rummel", "p6": "rummel", "g3": "rummel", "g1": "raeumer", "g2": "raeumer"},
	"DINGE": {"karussell": "Karussell", "orgel": "Die stumme Orgel", "hebel": "Bremshebel der Achterbahn", "traeger": "Gesägte Stahlträger", "zum_haupt": "Nach Manhattan"}}}
const DIALOGDINGE := {"orgel": "ny_orgel", "hebel": "ny_hebel", "traeger": "ny_traeger"}
const WICHTIG := {"traeger": ["quest:ny_bahn:1", "!coney_turm5"], "orgel": ["hat:walze:1"], "hebel": ["coney_runde"]}
const HINWEISE := {"karussell": "Acht Pferde, jedes mit Namen am Sattel. Unter dem Boden schläft eine Familie. Sie sagen, man gewöhnt sich an das Drehen."}
const FORT := {"newyork_coney/ezra": ["coney_fertig"], "newyork_coney/raeumer": ["raeumer_weg"]}
const SPRUECHE := {
	"rummel": [[["orgel_spielt"], "»Hörst du die Orgel? Meine Tochter dachte, Musik ist, wenn der Generator stottert.«"], [["coney_stahl"], "»Ich habe zwölf Jahre in Wagen vier gewohnt. Jetzt hält er ein Haus fest. Wagen vier! Er war nie pünktlich.«"], "»Bei Flut klettern wir in den Looping. Oben ist es trocken, nur mit dem Kochen ist es schwierig.«", "»Dot kennt jede Schraube beim Vornamen. Die großen siezt sie.«", "»Früher hat man bezahlt, um hier Angst zu haben. Heute ist das inklusive.«"],
	"raeumer": ["»Wir zählen nur. Dass wir danach abbauen, steht auf der Rückseite.«", "»Laut Plan ist das hier unbebaute Fläche.«"],
	"bieter": [[["!dot_getroffen"], "»Auf Coney Island wohnen sie in der Achterbahn. Durch das grüne Tor, immer dem Quietschen nach.«"], [["coney_turm"], "»Turm Fünf gibt es jetzt wirklich! Er liegt quer unter drei Häusern. Ich hatte die Wohnung mit Balkon.«"], [["coney_bahn"], "»Reihe 34 ist umgekippt. Drei Häuser. Der Kurs von Häusern, die stehen, ist gestiegen.«"]]}
const KISTEN := {
	"newyork_coney/kiste_a": {"n": "Fundkiste der Bahn", "drin": [["buch_ny", 1], ["schrott", 1]], "geld": 25},
	"newyork_coney/kiste_b": {"n": "Koffer der Räumer", "schloss": 52, "drin": [["leucht", 8], ["tran", 1]], "geld": 70},
	"newyork_coney/kiste_c": {"n": "Budenkasse", "drin": [["muenze", 2], ["naegel", 20]]}}
const NEBEN := {
	"ny_bahn": ["Der letzte Looping", {
		1: "Auf Coney Island wohnen neunzig Leute in einer alten Achterbahn. Statiker Ezra braucht ihren Stahl, denn in Manhattan kippt Reihe 34, drei Häuser mit sechshundert Menschen. Dot Kowalski, die Bremserin, gibt keine Schraube her. Beide haben recht. Vielleicht verraten die Träger, die schon gesägt sind, einen dritten Weg.",
		2: "Auf einigen Trägern steht »Turm 5«. Vance hat einen Turm verkauft, den er nie gebaut hat, und der Stahl dafür liegt irgendwo auf dem Grund. Wenn das jemand heben kann, dann Maeve und ihre Taucher.",
		9: "Reihe 34 und Coney Island haben ihre Antwort."}],
	"ny_orgel": ["Musik von nebenan", {
		1: "Der Orgel auf Coney Island fehlt ihre Stiftwalze. Dots Mann hat sie vor dem Einschlag einem Ingenieur in London geliehen, der am großen Sperrwerk in der Themse arbeitete.",
		9: "Auf Coney Island dreht sich das Karussell wieder mit Musik."}]}
const NEBEN_PERSON := {"ny_bahn": "dot"}
const SIEG := {"raeumer": ["set:raeumer_weg", "xp:120", "ruf:4"]}
const TATEN := {
	"ny_turm": {"t": "In New York steht Turm Fünf jetzt auf dem Grund und hält drei Häuser. Du hast ihn gefunden.", "s": "»Der hat denselben Turm dreihundertmal verkauft, und du hast ihn als Einzige gefunden? Unter Wasser?«", "w": 7},
	"ny_abriss": {"t": "Auf Coney Island ist die Achterbahn weg. Dafür steht Reihe 34.", "s": "»Neunzig gegen sechshundert, ja. Ich kann auch rechnen. Aber hast du ihre Gesichter gesehen?«", "w": 1},
	"ny_kippt": {"t": "In New York ist Reihe 34 umgefallen, und du wusstest, dass sie es tut.", "s": "»Drei Häuser. Man hat das Knarren schon tagelang gehört, sagt meine Schwester. Sagte.«", "w": -8}}
const MEINUNG := {
	"ny_turm": {"kira": [2, "Ein ganzer Turm, einfach so auf dem Grund. Und ich finde meinen Handschuh nicht."], "zehn": [2, "NIEMAND MUSSTE UMZIEHEN. DAS IST SELTEN."], "pip": [2, "Etwas verkaufen, das es nicht gibt, ist Kunst. Es finden ist Rufschädigung."]},
	"ny_abriss": {"kira": [0, "Ich hätte es auch so gemacht. Und ich hätte auch schlecht geschlafen."], "zehn": [-1, "SIE HAT DIE LETZTE SCHRAUBE SELBST GELÖST. SIE HAT SICH BEDANKT."], "pip": [-1, "Wagen vier hatte einen Fensterplatz."]},
	"ny_kippt": {"kira": [-3, "Man hat es bis hierher gehört. Du auch. Tu nicht so."], "zehn": [-3, "SECHSHUNDERT. ICH ZÄHLE SEHR SCHNELL. ES HAT TROTZDEM GEDAUERT."], "pip": [-2, "Meine Decke hat auch geknarrt. Zwanzig Jahre. Ich hatte Glück, sonst nichts."]}}
const NACHKLANG := [
	[["coney_turm"], "Unter Reihe 34 liegt ein Turm, den es nie gab, und trägt drei Häuser. Vance führt gelegentlich Interessenten an die Kante und zeigt nach unten."],
	[["coney_stahl", "newyork_bereit"], "Dot Kowalski wohnt jetzt im neunzehnten Stock, in einem Haus aus Achterbahn. Bei Wind geht es ein bisschen auf und ab. Sie sagt, das gehört so."],
	[["coney_stahl"], "Neunzig Leute aus Coney Island schlafen in Manhattan auf den Gängen. Dot hat den Bremshebel mitgenommen. Er liegt neben ihrem Kissen."],
	[["coney_bahn"], "Auf Coney Island fährt sonntags ein Wagen durch den Looping. Von ganz oben sieht man die Lücke, wo Reihe 34 stand. Dot bremst dort nicht."]]
const START := {
	"dot": [[["coney_stahl"], "leer"], [["coney_turm"], "froh"], [["coney_bahn"], "still"], [["dot_getroffen"], "wieder"]],
	"ezra": [[["ezra_getroffen"], "wieder"]],
	"ny_traeger": [[["coney_turm5"], "danach"]],
	"ny_orgel": [[["orgel_spielt"], "danach"]],
	"ny_hebel": [[["coney_stahl"], "weg"], [["coney_runde"], "bereit"]]}
## Neue Antworten fuer Leute, die schon da waren
const FRAGEN := {
	"maeve": {"an": {
		"wieder": [{"t": "Vance hat Stahl für einen Turm auf dem Grund liegen. Turm Fünf.", "wenn": ["coney_turm5", "!coney_fertig"], "zu": "turm5"}],
		"frei": [{"t": "Vance hat Stahl für einen Turm auf dem Grund liegen. Turm Fünf.", "wenn": ["coney_turm5", "!coney_fertig"], "zu": "turm5"}],
		"erst": [{"t": "Vance hat Stahl für einen Turm auf dem Grund liegen. Turm Fünf.", "wenn": ["coney_turm5", "!coney_fertig"], "zu": "turm5"}]},
		"neu": {
			"turm5": {"t": "Turm Fünf? Den hat er meiner Mutter verkauft! Sie hat elf Jahre auf den Einzug gewartet! … Moment. Zweihundert Tonnen, sagst du. Beim alten Fährhafen gibt es eine Stelle, da hängen immer die Leinen fest. Ich dachte, das sei ein Wrack.", "a": [
				{"t": "Reihe 34 kippt. Könnt ihr ihn heben?", "zu": "turm5b"}]},
			"turm5b": {"t": "Heben? Wir tragen ihn rüber, unter Wasser, Stück für Stück, das ist leichter. Ezra soll Striche auf die Pfeiler malen, wo er was haben will. Und wenn Vance fragt: Der Bau hat begonnen. Er wollte doch immer, dass der Bau beginnt.", "do": ["set:coney_turm", "set:coney_fertig", "set:coney_runde", "quest:ny_bahn:9", "tat:ny_turm", "ruf:12", "xp:320", "ton:glocke"], "a": [{"t": "Ich sage es Dot.", "zu": ""}]}}},
	"sterling": {"an": {
		"wieder": [{"t": "Was ist eigentlich mit Turm Fünf?", "wenn": ["coney_turm5"], "zu": "turm5"}],
		"danach": [{"t": "Was ist eigentlich mit Turm Fünf?", "wenn": ["coney_turm5"], "zu": "turm5"}]},
		"neu": {"turm5": {"t": "Ein Juwel. Fünfzig Etagen, Concierge, eigener Himmel. Die Fertigstellung verzögert sich leicht, seit … Ach, Sie waren auf Coney Island. Sagen wir so: Er steht bereits. Nur eben noch nicht aufrecht.", "a": [{"t": "Wo genau steht er nicht?", "zu": "turm5b"}]},
			"turm5b": {"t": "Am alten Fährhafen. Fragen Sie nicht, warum ich Ihnen das sage. Ich habe letzte Nacht geträumt, dass die Käufer alle gleichzeitig einziehen.", "do": ["einmal:sterling_turm:xp:40"], "a": [{"t": "Träumen Sie weiter.", "zu": ""}]}}}}
const D := {
"dot": {
	"erst": {"t": "Arme rein, Beine rein, und wer brüllt, brüllt nach vorn. Ach so, du willst gar nicht fahren. Kowalski, Dot. Ich bremse. Einundfünfzig Jahre, elf Millionen Leute, keiner ist rausgefallen. Einer wollte.", "do": ["set:dot_getroffen"], "a": [
		{"t": "Hier wohnen Leute in den Wagen?", "zu": "leute"},
		{"t": "Was macht der Mann mit der Kreide da drüben?", "zu": "kreide"},
		{"t": "Ich sehe mich um.", "zu": ""}]},
	"leute": {"t": "Neunzig. Als das Wasser kam, sind alle hochgeklettert, wohin auch sonst, es war das Höchste weit und breit. Und dann ging es nicht mehr weg. Also habe ich Decken verteilt und die Fahrzeiten geändert: Abfahrt nie.", "a": [
		{"t": "Was macht der Mann mit der Kreide?", "zu": "kreide"}, {"t": "Schöner Fahrplan.", "zu": ""}]},
	"kreide": {"t": "Der malt Zahlen auf meine Bahn. Höflicher Junge. Er sagt, in Manhattan kippen drei Häuser, und er braucht hundertvierzig Tonnen Stahl, und weißt du, wo es noch hundertvierzig Tonnen Stahl gibt? Du stehst drunter.", "do": ["quest:ny_bahn:1"], "a": [
		{"t": "Und was sagst du ihm?", "zu": "antwort"},
		{"t": "Ich rede mit ihm.", "zu": ""}]},
	"antwort": {"t": "Ich sage: Hol dir eine Karte und stell dich an. Aber ich schlafe schlecht. Sechshundert Leute, Kind. Ich kann bis sechshundert zählen, ich habe es jeden Samstag getan.", "a": [
		{"t": "Sechshundert gegen neunzig, Dot. Du weißt, was du tun würdest, wenn es deine Fahrgäste wären.", "probe": ["reden", 56], "zu": "gibt", "nein": "gibt_nein"},
		{"t": "Niemand hat das Recht, euch das Zuhause wegzusägen.", "zu": "bleibt"},
		{"t": "Vielleicht gibt es noch anderen Stahl.", "zu": "anderer"}]},
	"gibt_nein": {"t": "Du rechnest wie die da drüben mit den Klemmbrettern. Nur dass du dabei freundlich guckst.", "a": [{"t": "Ich suche weiter.", "zu": ""}]},
	"anderer": {"t": "Wo denn? Alles, was glänzt, gehört der AG. Aber schau dir mal die Träger an, die schon am Boden liegen. Zwei davon sind nicht von mir. Ich kenne meine Schrauben.", "a": [{"t": "Mache ich.", "zu": ""}]},
	"gibt": {"t": "Das ist gemein. … Das ist richtig, und es ist gemein. Es sind meine Fahrgäste. Alle, die irgendwo oben sitzen und hoffen, dass jemand bremst. Sag dem Jungen, er kriegt seine Bahn. Aber die erste Schraube löse ich. Und die letzte.", "a": [
		{"t": "Bist du sicher?", "zu": "gibt2"}, {"t": "Warte noch. Ich suche weiter.", "zu": ""}]},
	"gibt2": {"t": "Nein. Los, geh, bevor ich es mir überlege. Und nimm den Hut ab, wenn der Looping kommt.", "do": ["set:coney_stahl", "set:coney_fertig", "quest:ny_bahn:9", "tat:ny_abriss", "ruf:4", "xp:200", "ton:blech"], "a": [{"t": "(Den Hut abnehmen, den man nicht hat.)", "zu": ""}]},
	"bleibt": {"t": "Das hat mir seit achtundvierzig Jahren keiner gesagt. Meinst du das ernst? Dann geh und sag es ihm. Ich habe schon dreimal damit angefangen und dann über das Wetter geredet.", "do": ["set:dot_bleibt"], "a": [{"t": "Ich sage es ihm.", "zu": ""}, {"t": "Ich denke noch nach.", "zu": ""}]},
	"wieder": {"t": "Na? Steigst du ein, oder stehst du nur in der Schlange?", "a": [
		{"t": "Was macht der Mann mit der Kreide?", "wenn": ["quest:ny_bahn:0"], "zu": "kreide"},
		{"t": "Reden wir noch einmal über die Bahn.", "wenn": ["ab:ny_bahn:1", "!coney_fertig"], "zu": "antwort"},
		{"t": "Warum spielt die Orgel nicht?", "wenn": ["quest:ny_orgel:0"], "zu": "orgel"},
		{"t": "Die Leute mit den Äxten, gehören die zu dir?", "wenn": ["!raeumer_weg"], "zu": "raeumer"},
		{"t": "Kann ich mich irgendwo ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Ich stehe nur.", "zu": ""}]},
	"ruhe": {"t": "Wagen zwei ist frei, der hat noch die gute Polsterung. Bügel runter, sonst rollst du bei Flut in den Dienstag.", "do": ["ruhe"], "a": [{"t": "Danke, Dot.", "zu": ""}]},
	"orgel": {"t": "Der fehlt die Walze. Mein Stan hat sie einem Engländer geliehen, zwei Wochen vor dem Einschlag. Der baute an diesem Riesending in der Themse und wollte wissen, wie man Tore im Takt schließt. »Kriegst du Montag wieder«, hat er gesagt.", "do": ["quest:ny_orgel:1"], "a": [{"t": "Welchen Montag?", "zu": "orgel2"}]},
	"orgel2": {"t": "Eben. Falls du mal nach London kommst: so lang, Messing, viele kleine Stifte. Und sag ihm, es ist Montag.", "a": [{"t": "Ich halte die Augen offen.", "zu": ""}]},
	"raeumer": {"t": "Außendienst. Die warten, dass der Junge fertig ist, und dann nehmen sie den Rest. Buden, Pferde, Leute. Ich hätte sie gern weg, aber die haben Äxte, und ich habe Zuckerwatte.", "a": [
		{"t": "Ich rede mit ihnen. Laut. (Kampf)", "zu": "", "do": ["kampf:raeumer"]},
		{"t": "Was zahlt euch Vance pro Tag? Ich zahle zwei, und ihr geht. (90 Watt)", "wenn": ["geld:90"], "probe": ["handeln", 42], "zu": "raeumer_weg", "nein": "raeumer_nein"},
		{"t": "Später.", "zu": ""}]},
	"raeumer_nein": {"t": "Sie sagen, sie zahlen selbst. Sie sind im Minus, seit sie dort arbeiten. Das muss man auch erst mal schaffen.", "a": [{"t": "Unglaublich.", "zu": ""}]},
	"raeumer_weg": {"t": "Die sind weg! Einer hat sogar eine Karte gekauft. Er kommt am Sonntag wieder, mit seiner Mutter.", "do": ["geld:-90", "set:raeumer_weg", "ruf:4", "xp:110"], "a": [{"t": "Sie soll vorn sitzen.", "zu": ""}]},
	"froh": {"t": "Der Junge hat seine Striche weggewischt! Eigenhändig, mit dem Ärmel! Und er hat gefragt, ob er mal fahren darf. Willst du auch? Der Hebel steht da vorn. Eine Runde, aufs Haus.", "a": [
		{"t": "Warum spielt die Orgel nicht?", "wenn": ["quest:ny_orgel:0"], "zu": "orgel"},
		{"t": "Kann ich mich irgendwo ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Ich traue mich noch nicht.", "zu": ""}]},
	"still": {"t": "Es hat geknarrt, die ganze Nacht, bis hier raus. Und dann nicht mehr. Du hast gesagt, niemand hat das Recht. Das stimmt auch. Es hilft nur nicht.", "a": [
		{"t": "Warum spielt die Orgel nicht?", "wenn": ["quest:ny_orgel:0"], "zu": "orgel"},
		{"t": "Kann ich mich irgendwo ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Nein, es hilft nicht.", "zu": ""}]},
	"leer": {"t": "Die letzte Schraube war ganz leicht. Als hätte sie drauf gewartet. Reihe 34 steht, sagt der Junge. Er hat mir ein Stockwerk angeboten. Ich habe gefragt, ob es dort runtergeht. Er sagt, man kann das Fenster aufmachen.", "a": [
		{"t": "Warum spielt die Orgel nicht?", "wenn": ["quest:ny_orgel:0"], "zu": "orgel"},
		{"t": "Nimm es, Dot.", "zu": ""}]}},
"ezra": {
	"erst": {"t": "Nicht anlehnen, der Träger ist nur gemalt. Also: Er ist da, aber in meinem Plan ist er schon weg. Finch, Statik. Ich arbeite für die Taucher. Ich sage ihnen, was als Nächstes umfällt, und bisher hatte ich leider immer recht.", "do": ["set:ezra_getroffen", "quest:ny_bahn:1"], "a": [
		{"t": "Was fällt als Nächstes?", "zu": "reihe"},
		{"t": "Hier wohnen neunzig Leute.", "zu": "neunzig"},
		{"t": "Ich lehne nicht.", "zu": ""}]},
	"reihe": {"t": "Reihe 34. Drei Häuser, die sich gegenseitig halten, wie Betrunkene. Elf Grad Neigung. Bei vierzehn ist Schluss. Es kommen jeden Tag ein paar Zehntel dazu. Ich habe die Rechnung sechsmal gemacht, ich mag das Ergebnis nicht.", "a": [
		{"t": "Hier wohnen neunzig Leute.", "zu": "neunzig"}, {"t": "Und wenn man die Häuser räumt?", "zu": "raeumen"}]},
	"raeumen": {"t": "Wohin? Es gibt in Manhattan kein leeres Zimmer, das nicht dreimal verkauft ist. Sechshundert Leute auf den Stegen, im Winter, und Winter ist immer.", "a": [{"t": "Es muss noch anderen Stahl geben.", "zu": "anderer"}]},
	"neunzig": {"t": "Zweiundneunzig. Ich habe sie gezählt, ich habe ihre Namen aufgeschrieben, damit es schwerer wird. Es ist schwer geworden. Haben Sie eine bessere Idee? Das ist keine Floskel. Ich hätte sehr gern eine bessere Idee.", "a": [
		{"t": "Es muss noch anderen Stahl geben.", "zu": "anderer"},
		{"t": "Lassen Sie die Bahn stehen. Die Leute hier haben Nein gesagt.", "wenn": ["dot_bleibt"], "zu": "nein"},
		{"t": "Noch nicht.", "zu": ""}]},
	"anderer": {"t": "Vance hat welchen bestellt, vor Jahren, das weiß ich aus den Frachtlisten. Zweihundert Tonnen. Er sagt, er habe ihn verbaut. Ich habe jedes Haus der Stadt vermessen, und ich sage Ihnen, er hat nie irgendetwas verbaut.", "a": [
		{"t": "Ich sehe mir die Träger dort an.", "zu": ""}]},
	"nein": {"t": "Haben sie das. Gut. Dann … dann fahre ich zurück und klopfe an sechshundert Türen. Ich habe nicht genug Tage dafür, aber ich fange unten an. Unten ist es immer zuerst.", "a": [
		{"t": "Tun Sie das.", "zu": "nein2"}, {"t": "Warten Sie. Ich suche weiter.", "zu": ""}]},
	"nein2": {"t": "Er packt die Kreide ein, sehr ordentlich, nach Farben. In der dritten Nacht hört man es bis hierher. Zwei Häuser waren leer. Er hat zwei von dreien geschafft.", "do": ["set:coney_bahn", "set:coney_fertig", "set:coney_runde", "quest:ny_bahn:9", "tat:ny_kippt", "ruf:-10", "xp:80", "zeit:30"], "a": [{"t": "(Nichts sagen.)", "zu": ""}]},
	"wieder": {"t": "Elf Komma vier Grad. Ich frage nur der Form halber: Ist Ihnen etwas eingefallen?", "a": [
		{"t": "Auf Ihren Trägern steht »Turm 5«.", "wenn": ["coney_turm5"], "zu": "turm5"},
		{"t": "Lassen Sie die Bahn stehen. Die Leute hier haben Nein gesagt.", "wenn": ["dot_bleibt"], "zu": "nein"},
		{"t": "Was war noch gleich mit Reihe 34?", "zu": "reihe"},
		{"t": "Noch nicht.", "zu": ""}]},
	"turm5": {"t": "Turm fünf? Es gibt keinen Turm … Oh. Oh! Zwei Stück davon haben sie mir mitgeliefert, als Muster! Der Rest liegt noch da, wo er abgeladen wurde! Reden Sie mit Maeve. Sofort. Ich male inzwischen die Striche weg. Mit Freude. Mit beiden Händen.", "a": [{"t": "Bin unterwegs.", "zu": ""}]}},
"ny_traeger": {
	"erst": {"t": "Neun Stahlträger, rot gestrichen, mit Kreidezahlen. Sieben haben Nieten, so groß wie Pfannkuchen. Zwei sind glatt und viel zu neu.", "a": [
		{"t": "Unter der Farbe nach einem Stempel suchen.", "probe": ["mechanik", 44], "zu": "stempel", "nein": "nein"},
		{"t": "Einen anheben und nachsehen.", "probe": ["kraft", 7], "zu": "stempel", "nein": "nein"},
		{"t": "Etwas Farbe wegbrennen. (1 Thermopatrone)", "wenn": ["hat:leucht:1"], "zu": "brennen"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Rost, Farbe, noch mehr Farbe. Irgendwo darunter fühlst du Buchstaben, aber deine Finger können nicht lesen.", "a": [{"t": "Anders versuchen.", "zu": "erst"}, {"t": "Lassen.", "zu": ""}]},
	"brennen": {"t": "Die Farbe wirft Blasen und riecht nach 1974. Darunter wird ein Stempel sichtbar.", "do": ["nimm:leucht:1"], "a": [{"t": "Lesen.", "zu": "stempel"}]},
	"stempel": {"t": "OBERGESCHOSS AG. LOS 1 BIS 200. TURM 5. Darunter, mit Filzstift: »Ablage Fährhafen, bis auf Weiteres.« Es gibt keinen Turm fünf. Es gab nie einen. Aber jemand hat den Stahl dafür bezahlt.", "do": ["set:coney_turm5", "quest:ny_bahn:2", "xp:90"], "a": [{"t": "Das wird Maeve gefallen.", "zu": ""}]},
	"danach": {"t": "TURM 5. Je länger man hinsieht, desto komischer wird es.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ny_orgel": {
	"erst": {"t": "Neun Pfeifen, ein Blasebalg, eine Kurbel. In der Mitte ist eine Aussparung, lang wie ein Unterarm. Auf einem Schild: BITTE NICHT MITSINGEN.", "a": [
		{"t": "Die Messingwalze einsetzen.", "wenn": ["hat:walze:1"], "zu": "spielt"},
		{"t": "Kurbeln.", "zu": "luft"},
		{"t": "Weitergehen.", "zu": ""}]},
	"luft": {"t": "Alle neun Pfeifen atmen gleichzeitig aus. Es klingt, als wäre jemand sehr enttäuscht von dir.", "do": ["einmal:orgel_luft:quest:ny_orgel:1"], "a": [{"t": "Entschuldigung.", "zu": ""}]},
	"spielt": {"t": "Die Walze rastet ein. Du kurbelst, und erst kommt Staub, dann eine tote Motte, dann ein Walzer. Schief, zu schnell, mit einer Lücke an der Stelle, wo ein Stift fehlt. Unter dem Karussell geht eine Klappe auf, und fünf Kinderköpfe schauen heraus. Dann drehen sich die Pferde.", "do": ["nimm:walze:1", "set:orgel_spielt", "quest:ny_orgel:9", "xp:220", "ruf:8", "gib:muenze:2"], "a": [
		{"t": "(Weiterkurbeln, bis der Arm wehtut.)", "zu": ""}]},
	"danach": {"t": "Vom Walzer fehlt ein Ton. Inzwischen singen ihn alle mit, an der richtigen Stelle. Das Schild hat jemand umgedreht.", "a": [{"t": "Den Ton mitsingen.", "zu": ""}]}},
"ny_hebel": {
	"erst": {"t": "Zwei Hebel, blank von einundfünfzig Jahren Händen. Auf dem linken steht LOS, auf dem rechten DOT.", "a": [{"t": "Finger weg.", "zu": ""}]},
	"weg": {"t": "Die Hebel stehen noch. Dahinter ist nichts mehr, woran sie hängen könnten.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"bereit": {"t": "Dot nickt zum vordersten Wagen. »Bügel zu. Und nicht die Arme hoch. Ach, was rede ich, Arme hoch.«", "a": [
		{"t": "Eine Runde fahren.", "zu": "fahrt"}, {"t": "Mir ist jetzt schon schlecht.", "zu": ""}]},
	"fahrt": {"t": "Erst das Klacken. Klack, klack, klack, dreißig Meter hoch. Oben ist einen Atemzug lang alles still, und du siehst die ganze Stadt, jeden Turm, jede Lampe, jedes Boot. Dann ist der Boden weg. Im Looping hängt der Himmel unten, und zum ersten Mal in deinem Leben schaust du auf ihn hinunter.", "do": ["einmal:coney_fahrt:xp:120", "nah:kira:1", "nah:pip:1", "nah:zehn:1"], "a": [{"t": "Noch mal!", "zu": "bereit"}, {"t": "Mit weichen Knien aussteigen.", "zu": ""}]}}}
