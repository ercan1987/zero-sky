extends RefCounted
## Istanbul: Zwei Schlüssel
const STADT := {"nr": 4, "n": "Istanbul", "u": "Zwischen zwei Ufern, von denen keins mehr da ist", "lage": Vector2(28.97, 41.0), "musik": "istanbul", "sonne": Color(1.0, 1.0, 1.02), "schatten": Color(.74, .80, .88), "leute": "Istanbul"}
const KIRA := "Zwei Fähren, ein Streit, vierzig Jahre. Juno und ich schaffen das in einer Woche."
const FIGUREN := {
	"cemal": {"n": "Cemal Karadağ", "u": "Rote Linie, Kapitän", "wer": true, "bild": "cemal_5", "por": "cemal", "grp": "istanbul", "mut": 80, "hp": 62, "ap": 7, "waffe": "axt", "s": [9, 15], "wap": 4, "rw": 1, "fert": 64, "aus": 4, "rs": 2, "flink": 4, "xp": 70, "ton": "blech", "beute": [["schl_rot", 1, 1], ["axt", 1, 1]]},
	"defne": {"n": "Defne Aksoy", "u": "Blaue Linie, Kapitänin", "wer": true, "bild": "defne_1", "por": "defne", "grp": "istanbul", "mut": 80, "hp": 52, "ap": 9, "waffe": "messer", "s": [7, 12], "wap": 3, "rw": 1, "fert": 72, "aus": 14, "rs": 1, "flink": 8, "xp": 70, "ton": "treffer", "beute": [["schl_blau", 1, 1], ["klinge2", 1, .5]]},
	"teemann": {"n": "Orhan", "u": "Teewirt", "wer": true, "bild": "teemann_0", "por": "teemann", "grp": "istanbul", "mut": 30, "hp": 36, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 3, "xp": 15, "beute": [["brief", 1, 1], ["wasser", 2, 1]]},
	"kaper": {"n": "Kaperer", "u": "Fährt für keinen", "bild": "kaper_4", "por": "kaper", "grp": "kaperer", "feind": ["kaperer_feind", "!kaperer_weg"], "mut": 64, "hp": 44, "ap": 7, "waffe": "pistole", "s": [7, 13], "wap": 4, "rw": 8, "fert": 64, "aus": 8, "rs": 2, "flink": 5, "xp": 75, "ton": "leucht", "beute": [["leucht", 4, .7], ["tang", 1, .4]]},
}
const BESETZUNG := {"p1": "cemal", "p2": "defne", "p6": "teemann", "g2": "kaper", "p4": "kaper", "p5": "kaper"}
const UMZUG := {"cemal": [["versoehnt"], "p2"]}
const DINGE := {"schloss": "Doppelschloss", "faehre_w": "Rote Fähre", "faehre_o": "Blaue Fähre"}
const DIALOGDINGE := {"schloss": "is_schloss"}
const WICHTIG := {"schloss": ["quest:istanbul:1", "hat:schl_rot:1", "hat:schl_blau:1"]}
const HINWEISE := {
	"faehre_w": "Die Rote Linie. Am Bug steht »Defne«, dreimal überstrichen und immer noch zu lesen.",
	"faehre_o": "Die Blaue Linie. Fahrplan: immer dann, wenn die Rote nicht fährt."}
const SPRUECHE := {
	"kaper": ["»Rot, blau, egal. Wir nehmen, was übrig bleibt.«", "»Bezahl die Überfahrt oder schwimm.«"]}
const KISTEN := {
	"istanbul/kiste_a": {"n": "Koffer der Roten Linie", "drin": [["bolzen", 8], ["tran", 1]]},
	"istanbul/kiste_b": {"n": "Koffer der Blauen Linie", "schloss": 55, "drin": [["leucht", 8], ["tang", 2]], "geld": 60},
	"istanbul/kiste_c": {"n": "Koffer am Generator", "drin": [["naegel", 25], ["schrott", 2]]}}
const LADEN := {"teemann": [["tee", 8], ["wasser", 6], ["tang", 5], ["tran", 3], ["naegel", 50], ["bolzen", 16], ["leucht", 10], ["mantel", 1], ["harpune2", 1]]}
const STATION := {"zu": "Das Pult hängt an einem Doppelschloss. Zwei Schlüssel, gleichzeitig gedreht. Einer mit rotem, einer mit blauem Band.", "frei": [["istanbul_zugang"]]}
const QUEST := ["Zwei Schlüssel", {
	1: "Station 4 hat zwei Schlüssel. Den roten trägt Fährkapitän Cemal Karadağ, den blauen Kapitänin Defne Aksoy. Beide geben ihn nicht her, solange der andere noch einen hat. Teewirt Orhan kennt die Geschichte dahinter.",
	2: "Das Doppelschloss ist offen. Am Pult der Station entscheidest du über den Himmel von Istanbul.",
	9: "Station 4 ist entschieden."}]
const SIEG := {"kaperer": ["set:kaperer_weg", "xp:120"]}
const START := {
	"cemal": [[["versoehnt"], "danach"], [["cemal_getroffen"], "wieder"]],
	"defne": [[["versoehnt"], "danach"], [["defne_getroffen"], "wieder"]],
	"teemann": [[["istanbul_zugang", "!istanbul_bereit"], "frei"], [["teemann_getroffen"], "wieder"]],
	"is_schloss": [[["istanbul_zugang"], "offen"]]}
const D := {
"cemal": {
	"erst": {"t": "Wenn du die Blaue nehmen willst, bitte, Rettungswesten sind unter dem Sitz, und beten kannst du selbst. Karadağ. Ich fahre die Rote. Pünktlich seit einundvierzig Jahren.", "do": ["set:cemal_getroffen", "quest:istanbul:1"], "a": [
		{"t": "Ich brauche deinen Schlüssel für Station 4.", "zu": "schluessel"},
		{"t": "Was hast du gegen die Blaue?", "zu": "blau"},
		{"t": "Gute Fahrt.", "zu": ""}]},
	"blau": {"t": "Nichts. Gar nichts. Sie legt schräg an, sie hupt zu lang, und sie hat angefangen. Mehr sage ich dazu nicht, frag Orhan, der redet gern.", "a": [{"t": "Ich brauche deinen Schlüssel.", "zu": "schluessel"}, {"t": "Mache ich.", "zu": ""}]},
	"schluessel": {"t": "Den bekommst du, wenn Defne ihren ins Wasser geworfen hat. Vorher müsste ich ja mit ihr zusammen aufschließen. Gleichzeitig! Auf drei! Wir konnten uns nie einigen, ob auf drei oder nach drei.", "a": [
		{"t": "Eine Partie Tavla. Gewinne ich, gibst du ihn mir.", "probe": ["kopf", 7], "zu": "tavla", "nein": "verloren"},
		{"t": "Hundertzwanzig Watt. (120 Watt)", "wenn": ["geld:120"], "zu": "kauf"},
		{"t": "Lies das hier. Den Brief hat sie nie abgeschickt.", "wenn": ["hat:brief:1"], "zu": "brief"},
		{"t": "Ich versuche es woanders.", "zu": ""}]},
	"tavla": {"t": "Fünf-sechs. Schon wieder! Du würfelst wie … Egal. Hier, nimm den Schlüssel, bevor ich anfange, von früher zu erzählen.", "do": ["gib:schl_rot:1", "xp:90"], "a": [{"t": "Gutes Spiel.", "zu": ""}]},
	"verloren": {"t": "Gammon! Das bedeutet, du hast doppelt verloren. Komm wieder, wenn du rechnen kannst.", "a": [{"t": "Na warte.", "zu": ""}]},
	"kauf": {"t": "Der Motor braucht einen neuen Kolben. Sonst würde ich das nie tun. Sag ihr das. Nein, sag ihr nichts.", "do": ["geld:-120", "gib:schl_rot:1"], "a": [{"t": "Kein Wort.", "zu": ""}]},
	"brief": {"t": "Das ist ihre Schrift. Die schrägen Ts. Sie schreibt … Sie schreibt, sie hätte damals am Kai gewartet. Bis zum Morgen. Aber ich stand am anderen Kai. Ich stand die ganze Nacht am anderen Kai!", "do": ["nimm:brief:1", "set:cemal_weiss", "xp:120"], "a": [
		{"t": "Vielleicht solltest du ihr das sagen.", "zu": "gang"}]},
	"gang": {"t": "Einundvierzig Jahre. Ich habe ein Schiff nach ihr benannt, um sie zu ärgern. Hier, nimm den Schlüssel, meine Hände zittern. Ich gehe jetzt da rüber. Wie sehe ich aus? Nein, sag nichts.", "do": ["gib:schl_rot:1", "set:versoehnt"], "a": [{"t": "Pünktlich siehst du aus.", "zu": ""}]},
	"wieder": {"t": "Fährt die Blaue schon wieder zu früh ab? Sag es mir nicht.", "a": [
		{"t": "Ich brauche deinen Schlüssel.", "wenn": ["!hat:schl_rot:1", "!istanbul_zugang"], "zu": "schluessel"},
		{"t": "Ich sage nichts.", "zu": ""}]},
	"danach": {"t": "Sie legt immer noch schräg an. Aber weißt du, von hier aus sieht es fast elegant aus.", "a": [{"t": "Alles Gute euch beiden.", "zu": ""}]}},
"defne": {
	"erst": {"t": "Anleger drei ist gesperrt, da hat jemand mit einem roten Schiff das Geländer mitgenommen. Aksoy, Blaue Linie. Wir kommen an, wenn wir ankommen, dafür trocken.", "do": ["set:defne_getroffen", "quest:istanbul:1"], "a": [
		{"t": "Ich brauche deinen Schlüssel für Station 4.", "zu": "schluessel"},
		{"t": "Wer sind die Leute mit den roten Tüchern?", "zu": "kaperer"},
		{"t": "Bis später.", "zu": ""}]},
	"kaperer": {"t": "Kaperer. Sie warten, bis die Rote und die Blaue sich gegenseitig rammen, und sammeln den Rest ein. Allein werde ich sie nicht los, und mit Cemal zusammen, das würde ja bedeuten: mit Cemal zusammen.", "a": [
		{"t": "Ich kümmere mich um sie. (Kampf)", "zu": "", "do": ["set:kaper_auftrag", "kampf:kaperer"]},
		{"t": "Ich brauche deinen Schlüssel.", "zu": "schluessel"}, {"t": "Verstehe.", "zu": ""}]},
	"schluessel": {"t": "Sicher. Sobald Cemal zugibt, dass er am falschen Kai stand. Also nie. Das Schloss bleibt zu, und ich schlafe hervorragend.", "a": [
		{"t": "Die Kaperer sind weg. Dafür hätte ich gern den Schlüssel.", "wenn": ["kaperer_weg"], "zu": "dank"},
		{"t": "Cemal weiß von deinem Brief. Er ist auf dem Weg hierher.", "wenn": ["versoehnt"], "zu": "liebe"},
		{"t": "(Den Schlüssel unbemerkt vom Gürtel lösen.)", "probe": ["schleichen", 55], "zu": "geklaut", "nein": "erwischt"},
		{"t": "Hundertzwanzig Watt. (120 Watt)", "wenn": ["geld:120"], "zu": "kauf"},
		{"t": "Schlaf gut.", "zu": ""}]},
	"dank": {"t": "Alle? Ich habe von hier aus nur die Lichter gesehen und gedacht, es gibt ein Fest. Ein Wort ist ein Wort. Der blaue Schlüssel. Verlier ihn nicht, und gib ihn vor allem nicht ihm.", "do": ["gib:schl_blau:1", "xp:80"], "a": [{"t": "Danke, Kapitänin.", "zu": ""}]},
	"geklaut": {"t": "Hörst du mir überhaupt zu? Du siehst so konzentriert aus.", "do": ["gib:schl_blau:1", "xp:80"], "a": [{"t": "Jedes Wort. Bis bald.", "zu": ""}]},
	"erwischt": {"t": "Das ist mein Gürtel. Und das ist mein Messer. Möchtest du raten, welches von beiden schneller ist?", "a": [{"t": "Nein, danke.", "zu": ""}]},
	"kauf": {"t": "Hundertzwanzig, damit kaufe ich ein neues Geländer. Und eine sehr laute Hupe.", "do": ["geld:-120", "gib:schl_blau:1"], "a": [{"t": "Viel Spaß damit.", "zu": ""}]},
	"liebe": {"t": "Mein Brief? Orhan, dieser alte … Er kommt hierher? Jetzt? Am richtigen Steg? Hier, nimm den Schlüssel, nimm ihn, und stell dich bitte irgendwohin, wo du nicht zuhörst.", "do": ["gib:schl_blau:1", "set:istanbul_bereit", "xp:160", "gib:mantel:1"], "a": [{"t": "Ich bin schon weg.", "zu": ""}]},
	"wieder": {"t": "Du schon wieder. Hat er etwas gesagt? Nicht, dass es mich interessiert.", "a": [
		{"t": "Ich brauche deinen Schlüssel.", "wenn": ["!hat:schl_blau:1", "!istanbul_zugang"], "zu": "schluessel"},
		{"t": "Wer sind die Leute mit den roten Tüchern?", "wenn": ["!kaperer_weg"], "zu": "kaperer"},
		{"t": "Kein Wort.", "zu": ""}]},
	"danach": {"t": "Er redet seit einer Stunde über Fahrpläne. Es ist furchtbar. Bitte unterbrich uns nicht.", "a": [
		{"t": "Ich bräuchte nur noch deinen Schlüssel.", "wenn": ["!hat:schl_blau:1", "!istanbul_zugang"], "zu": "liebe"},
		{"t": "Ich bin gar nicht hier.", "zu": ""}]}},
"teemann": {
	"erst": {"t": "Setz dich, der Tee ist heiß, das Wasser ist gefiltert, die Zuckerstücke sind gezählt. Orhan. Wer in dieser Stadt etwas wissen will, trinkt hier, und wer etwas vergessen will, auch.", "do": ["set:teemann_getroffen"], "a": [
		{"t": "Was ist zwischen der Roten und der Blauen Linie?", "zu": "story"},
		{"t": "Was hast du außer Tee?", "zu": "", "do": ["laden:teemann"]},
		{"t": "Später gern.", "zu": ""}]},
	"story": {"t": "Sie waren verlobt. Am Abend des Einschlags wollten sie zusammen weg, vom Kai. Jeder stand an einem, jeder hat gewartet, und beide denken seitdem, der andere sei nicht gekommen. Ein Kai mehr in dieser Stadt, und wir hätten zwei Fährlinien weniger.", "do": ["quest:istanbul:1"], "a": [
		{"t": "Hat ihnen das nie jemand gesagt?", "zu": "brief"}]},
	"brief": {"t": "Ich bin Teewirt, kein Selbstmörder. Aber Defne hat damals einen Brief geschrieben und ihn mir gegeben, damit ich ihn wegwerfe. Ich werfe nichts weg. Nimm ihn. Er müsste ihn lesen, nicht sie.", "do": ["einmal:brief_bekommen:gib:brief:1"], "a": [{"t": "Ich bringe ihn Cemal.", "zu": ""}]},
	"wieder": {"t": "Noch ein Glas?", "a": [
		{"t": "Was ist zwischen der Roten und der Blauen Linie?", "wenn": ["!brief_bekommen"], "zu": "story"},
		{"t": "Was hast du außer Tee?", "zu": "", "do": ["laden:teemann"]},
		{"t": "Kann ich mich hier hinlegen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Nein, danke.", "zu": ""}]},
	"ruhe": {"t": "Die Kissen da hinten. Wer schnarcht, zahlt doppelt.", "do": ["heile"], "a": [{"t": "Danke, Orhan.", "zu": ""}]},
	"frei": {"t": "Das Schloss ist offen, erzählt man sich. Man erzählt sich alles sehr schnell hier.", "a": [
		{"t": "Dann erzähl das weiter: Es könnte Sturm geben. Alle sollen unter die Kuppel.", "zu": "warnung"},
		{"t": "Was hast du außer Tee?", "zu": "", "do": ["laden:teemann"]}, {"t": "Offenbar.", "zu": ""}]},
	"warnung": {"t": "Unter die Kuppel, gut. Sie hat schon Schlimmeres gehalten als Wetter. Gib mir zwei Kannen Tee, dann weiß es das ganze Goldene Horn.", "do": ["set:istanbul_bereit", "xp:80"], "a": [{"t": "Danke, Orhan.", "zu": ""}]}},
"is_schloss": {
	"erst": {"t": "Zwei Schlüssellöcher, anderthalb Meter auseinander. Links ein rotes Band, rechts ein blaues. Allein kommt man nicht an beide heran. Fast nicht.", "do": ["quest:istanbul:1"], "a": [
		{"t": "Beide Schlüssel einstecken und mit einem Kabel verbinden. Auf drei.", "wenn": ["hat:schl_rot:1", "hat:schl_blau:1"], "zu": "auf"},
		{"t": "Das Schloss überbrücken.", "probe": ["mechanik", 70], "zu": "bruecke", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Das Schloss wurde von jemandem gebaut, der Menschen wie dich kannte.", "a": [{"t": "Frechheit.", "zu": ""}]},
	"auf": {"t": "Eins, zwei, drei. Du drehst auf drei. Es klackt zweimal, ganz kurz hintereinander, und dann noch einmal, zusammen.", "do": ["nimm:schl_rot:1", "nimm:schl_blau:1", "set:istanbul_zugang", "quest:istanbul:2", "xp:200"], "a": [{"t": "Also auf drei.", "zu": ""}]},
	"bruecke": {"t": "Drei Stunden, neun Drähte, ein deutscher Fluch. Dann glaubt das Schloss, es sei zu zweit.", "do": ["set:istanbul_zugang", "quest:istanbul:2", "xp:260"], "a": [{"t": "Armes Schloss.", "zu": ""}]},
	"offen": {"t": "Das Doppelschloss steht offen.", "a": [{"t": "Gut.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Istanbul sitzt die halbe Stadt unter der Kuppel, während es draußen heult. Danach fährt nur noch eine Linie, violett gestrichen, und ihr Fahrplan ist ein ständiger Streit zwischen zwei sehr glücklichen Leuten.",
	"offen": "In Istanbul reißt der Sturm die Fähren von den Pollern. Auf den Trümmern sitzen später Rote und Blaue nebeneinander und wissen nicht mehr, worum es ging.",
	"zu": "In Istanbul fährt die Rote pünktlich und die Blaue trocken, unter demselben grauen Himmel."}
