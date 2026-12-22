extends RefCounted
## Rio: Die letzte Gondel
const STADT := {"nr": 11, "n": "Rio de Janeiro", "u": "Der Zuckerhut, eine Seilbahn, sehr viel Bass", "lage": Vector2(-43.2, -22.9), "musik": "stadt", "sonne": Color(1.0, 1.02, .98), "schatten": Color(.76, .82, .82), "leute": "Rio"}
const KIRA := "Ich tanze nicht. Das ist der Boden, der bewegt mich. Guck woandershin."
const FIGUREN := {
	"luana": {"n": "Luana Ferraz", "u": "Seilbahnmechanikerin", "wer": true, "bild": "luana_0", "por": "luana", "grp": "rio", "mut": 55, "hp": 44, "ap": 8, "s": [5, 10], "wap": 3, "rw": 1, "fert": 58, "aus": 8, "rs": 1, "flink": 6, "xp": 45, "beute": [["schrott", 3, 1], ["tran", 1, 1]]},
	"onca": {"n": "Onça", "u": "Chefin der Pranken", "wer": true, "bild": "onca_4", "por": "onca", "grp": "pranken", "feind": ["pranken_feind"], "mut": 80, "hp": 66, "ap": 9, "waffe": "pistole", "s": [9, 15], "wap": 4, "rw": 8, "fert": 72, "aus": 14, "rs": 2, "flink": 8, "xp": 180, "ton": "leucht", "beute": [["riemen", 1, 1], ["pistole2", 1, 1], ["leucht", 10, 1]]},
	"taenzerin": {"n": "Tänzerin", "u": "Rio", "bild": "taenzerin_0", "por": "taenzerin", "grp": "rio", "bummelt": true, "mut": 32, "hp": 34, "ap": 9, "s": [3, 7], "wap": 3, "rw": 1, "fert": 52, "aus": 12, "rs": 0, "flink": 8, "xp": 15, "beute": [["wasser", 1, .6]]},
	"pranke": {"n": "Pranke", "u": "Onças Leute", "bild": "pranke_5", "por": "pranke", "grp": "pranken", "feind": ["pranken_feind"], "mut": 72, "hp": 50, "ap": 7, "waffe": "axt", "s": [9, 15], "wap": 4, "rw": 1, "fert": 65, "aus": 8, "rs": 2, "flink": 5, "xp": 80, "ton": "blech", "beute": [["tang", 1, .6], ["schrott", 1, .5]]},
}
const BESETZUNG := {"p1": "luana", "p6": "onca", "p2": "taenzerin", "p5": "taenzerin", "g3": "taenzerin", "g1": "taenzerin", "g2": "pranke", "g4": "pranke", "p3": "pranke"}
const DINGE := {"gondel": "Die letzte Gondel", "motor": "Seilbahnmotor", "boxen": "Boxenturm"}
const DIALOGDINGE := {"gondel": "ri_gondel", "motor": "ri_motor", "boxen": "ri_boxen"}
const WICHTIG := {"motor": ["quest:rio:1", "!motor_laeuft"], "boxen": ["boxen_auftrag", "!boxen_heil"], "gondel": ["motor_laeuft", "!rio_zugang"]}
const HINWEISE := {}
const SPRUECHE := {
	"taenzerin": ["»Der Bass ist kaputt! Seit drei Tagen tanzen wir nur mit den Knien!«", "»Oben auf dem Berg soll man über die Wolken schauen können. Fast.«", "»Wenn es nie hell wird, ist die Party auch nie vorbei. Das ist Logik.«"],
	"pranke": ["»Onça mag Leute, die fragen. Und Leute, die tanzen. Du siehst aus wie einer, der fragt.«", "»Pfoten weg vom Koffer.«"]}
const KISTEN := {
	"rio/kiste_a": {"n": "Koffer unter der Palme", "drin": [["tran", 1], ["bolzen", 8]]},
	"rio/kiste_b": {"n": "Koffer hinter der Favela", "drin": [["naegel", 30], ["tang", 2]], "geld": 40},
	"rio/kiste_c": {"n": "Onças Koffer", "schloss": 58, "diebstahl": "pranken", "drin": [["riemen", 1]], "geld": 70}}
const LADEN := {"luana": [["schrott", 5], ["tang", 6], ["tran", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["haken2", 1], ["harpune2", 1], ["mantel", 1]]}
const STATION := {"zu": "Das Pult läuft, aber es hat keine Verbindung. Die Antenne steht oben auf dem Zuckerhut, und die letzte Gondel hängt unten.", "frei": [["rio_zugang"]]}
const QUEST := ["Die letzte Gondel", {
	1: "Station 11 hat ihr Pult unten und ihre Antenne oben auf dem Zuckerhut. Mechanikerin Luana könnte die Seilbahn reparieren, aber im Motor fehlt der Antriebsriemen. Den hat sich Onça geholt, die Chefin der Pranken, für ihren Boxenturm.",
	2: "Die Antenne sendet wieder. Am Pult der Station entscheidest du über den Himmel von Rio.",
	9: "Station 11 ist entschieden."}]
const SIEG := {"pranken": ["set:pranken_weg", "xp:120"]}
const START := {
	"luana": [[["rio_zugang", "!rio_bereit"], "frei"], [["rio_zugang"], "danach"], [["luana_getroffen"], "wieder"]],
	"onca": [[["onca_freund"], "danach"], [["onca_getroffen"], "wieder"]],
	"ri_motor": [[["motor_laeuft"], "laeuft"]],
	"ri_boxen": [[["boxen_heil"], "laut"]],
	"ri_gondel": [[["rio_zugang"], "oben"], [["motor_laeuft"], "bereit"]]}
const D := {
"luana": {
	"erst": {"t": "Nicht auf das Seil treten, das ist mein Lieblingsseil. Ferraz. Ich repariere die letzte Seilbahn der Welt. Mein Großvater hat Touristen hochgefahren, mein Vater Funker, und ich fahre seit einem Monat gar nichts.", "do": ["set:luana_getroffen", "quest:rio:1"], "a": [
		{"t": "Was fehlt denn?", "zu": "fehlt"},
		{"t": "Ich muss an Station 11.", "zu": "station"},
		{"t": "Viel Glück.", "zu": ""}]},
	"fehlt": {"t": "Der Antriebsriemen. Onça hat ihn ausgebaut, für ihren Boxenturm. Und das Schlimme ist: Der Bass klingt wirklich besser damit. Oder klang. Jetzt ist da auch etwas kaputt.", "a": [{"t": "Ich muss an Station 11.", "zu": "station"}, {"t": "Ich rede mit ihr.", "zu": ""}]},
	"station": {"t": "Dann brauchst du mich, und ich brauche den Riemen. Das Pult steht hier unten, die Antenne oben auf dem Zuckerhut. Oben ist seit dem letzten Sturm der Stecker raus. Ja, wirklich. Nur der Stecker.", "a": [{"t": "Was fehlt der Seilbahn?", "zu": "fehlt"}, {"t": "Ich besorge den Riemen.", "zu": ""}]},
	"wieder": {"t": "Und? Hast du ihn?", "a": [
		{"t": "Hier ist dein Riemen.", "wenn": ["hat:riemen:1", "!motor_laeuft"], "zu": "riemen"},
		{"t": "Hast du etwas zu verkaufen?", "zu": "", "do": ["laden:luana"]},
		{"t": "Kannst du mich verbinden?", "zu": "flick"},
		{"t": "Noch nicht.", "zu": ""}]},
	"riemen": {"t": "Ohne Riss! Sie hat ihn sogar gefettet, diese Banditin. Halt mal … und … hörst du? Das ist er. Das ist genau der Ton. Steig ein, die Gondel wartet. Und nicht schaukeln.", "do": ["nimm:riemen:1", "set:motor_laeuft", "xp:130", "gib:haken2:1"], "a": [{"t": "Ich schaukle nie.", "zu": ""}]},
	"flick": {"t": "Ich habe Seilfett und Klebeband. Klebeband also.", "do": ["heile"], "a": [{"t": "Danke, Luana.", "zu": ""}]},
	"frei": {"t": "Du warst oben! Wie ist es? Sieht man etwas? Sag nicht grau.", "a": [
		{"t": "Vielleicht bald mehr. Bring die Leute in die Häuser am Hang, es könnte stürmen.", "zu": "warnung"},
		{"t": "Hast du etwas zu verkaufen?", "zu": "", "do": ["laden:luana"]}, {"t": "Hellgrau.", "zu": ""}]},
	"warnung": {"t": "Die Häuser kleben am Hang, seit es den Hang gibt. Die halten. Ich lasse Onça es durchsagen, die hat die lauteste Anlage der Südhalbkugel.", "do": ["set:rio_bereit", "xp:80"], "a": [{"t": "Bis bald, Luana.", "zu": ""}]},
	"danach": {"t": "Heute früh haben sich drei Leute angestellt. Mit Kissen. Sie wollen oben auf den Morgen warten.", "a": [
		{"t": "Hast du etwas zu verkaufen?", "zu": "", "do": ["laden:luana"]}, {"t": "Heb mir einen Platz auf.", "zu": ""}]}},
"onca": {
	"erst": {"t": "Du läufst nicht im Takt. Es gibt ja auch keinen, seit drei Tagen. Onça. Mir gehört nichts hier, aber alles hört auf mich. Außer meinem Subwoofer.", "do": ["set:onca_getroffen", "quest:rio:1"], "a": [
		{"t": "Ich brauche den Riemen für die Seilbahn.", "zu": "riemen"},
		{"t": "Was ist mit dem Subwoofer?", "zu": "bass"},
		{"t": "Ich übe noch.", "zu": ""}]},
	"bass": {"t": "Er brummt auf der falschen Note. Drei Tage. Weißt du, was eine Stadt ohne Bass macht? Sie denkt nach. Schrecklich. Mach ihn heil, und wir reden wie Freunde.", "do": ["set:boxen_auftrag"], "a": [{"t": "Ich sehe ihn mir an.", "zu": ""}]},
	"riemen": {"t": "Der treibt meinen Bass an. Warum sollte ich eine Party gegen eine Aussicht tauschen, die keiner sieht?", "a": [
		{"t": "Weil man deine Anlage von oben bis nach Afrika hören würde.", "probe": ["reden", 60], "zu": "afrika", "nein": "nein"},
		{"t": "Hundertfünfzig Watt. (150 Watt)", "wenn": ["geld:150"], "zu": "kauf"},
		{"t": "Was ist mit dem Subwoofer?", "zu": "bass"},
		{"t": "Dann tanzen wir jetzt. (Kampf)", "zu": "", "do": ["kampf:pranken"]},
		{"t": "Ich denke mir etwas aus.", "zu": ""}]},
	"nein": {"t": "In Afrika haben sie bessere. Netter Versuch.", "a": [{"t": "Mist.", "zu": ""}]},
	"afrika": {"t": "Afrika. Auf dem Berg. Mit Rückenwind. Du bist gefährlich, weißt du das? Nimm den Riemen. Beim nächsten Transport fährt meine zweite Anlage mit nach oben.", "do": ["gib:riemen:1", "set:onca_freund", "xp:130"], "a": [{"t": "Abgemacht.", "zu": ""}]},
	"kauf": {"t": "Hundertfünfzig, davon kaufe ich zwei Riemen. Hier. Lauf ein bisschen lockerer, ja?", "do": ["geld:-150", "gib:riemen:1", "set:onca_freund"], "a": [{"t": "Ich versuche es.", "zu": ""}]},
	"wieder": {"t": "Du läufst immer noch, als hättest du ein Lineal verschluckt.", "a": [
		{"t": "Dein Bass läuft wieder. Hörst du?", "wenn": ["boxen_heil"], "zu": "dank"},
		{"t": "Ich brauche den Riemen für die Seilbahn.", "wenn": ["!hat:riemen:1", "!motor_laeuft"], "zu": "riemen"},
		{"t": "Was ist mit dem Subwoofer?", "wenn": ["!boxen_heil"], "zu": "bass"},
		{"t": "Ich übe noch.", "zu": ""}]},
	"dank": {"t": "Hören? Ich spüre es in den Zähnen! Hier, der Riemen, der Bass braucht ihn gar nicht mehr, wie du das verkabelt hast. Und wenn du die Stadt für irgendetwas brauchst, sag es ins Mikrofon. Die hören zu.", "do": ["einmal:onca_riemen:gib:riemen:1", "set:onca_freund", "set:rio_bereit", "xp:180", "gib:pistole2:1"], "a": [{"t": "Dann sag ihnen, es könnte bald stürmen. Und danach hell werden.", "zu": "durchsage"}]},
	"durchsage": {"t": "Hell. Na so was. RIO! ALLE REIN, WENN DER WIND KOMMT, UND WIEDER RAUS, WENN ER WEG IST! BRINGT WAS ZU TRINKEN MIT! So. Erledigt.", "a": [{"t": "Laut und deutlich.", "zu": ""}]},
	"danach": {"t": "Schon besser. Die Schulter noch. Und jetzt vergiss, dass ich zuschaue.", "a": [{"t": "(Weitertanzen.)", "zu": ""}]}},
"ri_boxen": {
	"erst": {"t": "Sechs Lautsprecher, gestapelt wie ein Haus. Der unterste brummt einen halben Ton zu tief und riecht nach Lötzinn.", "a": [
		{"t": "Die Spule neu wickeln und den Verstärker umstecken.", "probe": ["mechanik", 50], "zu": "heil", "nein": "nein"},
		{"t": "Den Verstärker per Buchse neu abstimmen.", "probe": ["hacken", 50], "zu": "heil", "nein": "nein"},
		{"t": "Zwei Platinen hineinstecken und hoffen.", "wenn": ["hat:schrott:2"], "zu": "hoffen"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Jetzt brummt er einen ganzen Ton zu tief. Drei Leute schauen dich sehr traurig an.", "a": [{"t": "Moment noch.", "zu": ""}]},
	"heil": {"t": "Ein Knacken, eine Pause, und dann kommt der Bass zurück, so tief, dass die Pfützen Kreise ziehen. Irgendwo schreit eine ganze Straße vor Freude.", "do": ["set:boxen_heil", "xp:130"], "a": [{"t": "Mitwippen.", "zu": ""}]},
	"hoffen": {"t": "Es sollte brennen. Stattdessen klingt es fantastisch. Frag nicht, warum, frag nie, warum.", "do": ["nimm:schrott:2", "set:boxen_heil", "xp:90"], "a": [{"t": "Mitwippen.", "zu": ""}]},
	"laut": {"t": "Der Bass sitzt. Dein Zwerchfell auch, jetzt.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ri_motor": {
	"erst": {"t": "Der Motor der Seilbahn, größer als deine Koje in Berlin. Auf der Schwungscheibe ist eine blanke Spur, wo der Riemen liegen müsste.", "do": ["quest:rio:1"], "a": [
		{"t": "Den Riemen auflegen.", "wenn": ["hat:riemen:1"], "zu": "auf"},
		{"t": "Aus einem Schleppseil einen Riemen spleißen.", "probe": ["mechanik", 66], "zu": "spleiss", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Das Seil hält eine halbe Umdrehung. Es war eine schöne halbe Umdrehung.", "a": [{"t": "Seufzen.", "zu": ""}]},
	"auf": {"t": "Der Riemen rutscht in seine Spur, als wäre er nie weg gewesen. Der Motor läuft an.", "do": ["nimm:riemen:1", "set:motor_laeuft", "xp:120"], "a": [{"t": "Zur Gondel.", "zu": ""}]},
	"spleiss": {"t": "Kabel ziehen, spleißen, spannen. Wenn du etwas kannst, dann das. Der Motor läuft an, und Luana, zwanzig Meter weiter, lässt eine Zange fallen.", "do": ["set:motor_laeuft", "xp:200"], "a": [{"t": "Zur Gondel.", "zu": ""}]},
	"laeuft": {"t": "Er läuft rund.", "a": [{"t": "Gut.", "zu": ""}]}},
"ri_gondel": {
	"erst": {"t": "Eine rote Kugel mit Fenstern rundum. Sie hängt still. Ohne Motor fährt sie nirgendwohin.", "do": ["quest:rio:1"], "a": [{"t": "Weitergehen.", "zu": ""}]},
	"bereit": {"t": "Die Gondel ruckt am Seil, als wollte sie los.", "a": [{"t": "Einsteigen und hochfahren.", "zu": "fahrt"}, {"t": "Noch nicht.", "zu": ""}]},
	"fahrt": {"t": "Die Stadt wird klein, dann der Lärm, dann das Meer. Oben steht die Antenne, daneben baumelt ein Stecker. Du steckst ihn ein. Über dir, ganz nah, ziehen die Wolken, und einen Moment lang glaubst du, dahinter sei es heller.", "do": ["set:rio_zugang", "quest:rio:2", "xp:160"], "a": [{"t": "Wieder hinunterfahren.", "zu": ""}]},
	"oben": {"t": "Die Gondel schwingt leicht. Auf der Scheibe hat jemand mit dem Finger eine Sonne gemalt.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Rio übertönt der Bass den Sturm, um Haaresbreite. Danach fährt die Gondel im Minutentakt, und oben sitzen sie in Decken, Schulter an Schulter, und klatschen, als die Sonne kommt. Sie klatschen im Takt.",
	"offen": "In Rio läuft die Musik, als der Sturm kommt, und niemand hört ihn. Dann läuft sie nicht mehr.",
	"zu": "In Rio wird es nicht hell, also ist die Party nicht vorbei. Das ist Logik."}
