class_name Akt4 extends RefCounted
## Akt 4: der Teufelsberg. Zwischen der Entscheidung und dem Hebel singt der Chor: acht Kollegen des Horchers, die nie begraben wurden.
## Merker: chor_vorbei (chor_frei, chor_aus, chor_tot, chor_in_dir, chor_umgangen), frequenz, horcher_wahr, horcher_luege, stuhl_horcher/_anselm/_krause/_lore/_ida/_keiner

const NAMEN := {"chor": ["Acht Stimmen", "Hinter dem Turm"], "stuhl": ["Der Stuhl", "Station 9"]}
const SPRECHER := {"chor": ["Der Chor", "Station 9, acht Techniker"], "horcher": ["Der Horcher", "Letzter Techniker von Station 9"], "ida": ["Ida", "Durch die Fäden"], "anselm": ["Anselm", "Steuermann der Kranich"]}
const GEGENSTAENDE := {"fernrohr": {"n": "Fernrohr aus dem Wedding", "art": "quest", "wert": 0, "ico": "folie", "txt": "Messing, ein Kratzer am Okular. Graviert: A. Lindow. Man kann damit den Mars sehen, wenn etwas dazwischen Platz macht."}}
const QUESTS := {
	"chor": ["Wir halten", {
		1: "Der Horcher sagt, seine acht Kollegen liegen hinter dem Turm. Sie liegen dort. Sie sind nur nicht tot. Seit 2059 hängen sie an der Anlage und halten den Schwarm mit ihren Lungen zusammen, und sie sprechen gemeinsam.",
		9: "Hinter dem Turm ist es zum ersten Mal seit achtunddreißig Jahren still."}]}

const NACHKLANG := [
	[["chor_frei"], "Hinter dem Turm am Teufelsberg stehen acht Betten an acht Fenstern. Die meisten Leute darin schlafen. Einer hat gestern nach Marmelade gefragt.", "Hinter dem Turm am Teufelsberg stehen acht Betten an acht Fenstern. Die meisten Leute darin schlafen. Einer hat gestern nach Marmelade gefragt."],
	[["chor_tot"], "Hinter dem Turm am Teufelsberg sind acht Gräber. Diesmal stimmt es.", "Hinter dem Turm am Teufelsberg sind acht Gräber. Diesmal stimmt es."],
	[["chor_aus"], "Du hast einen Regler gedreht, und acht Leute sind eingeschlafen. Ob sie wieder aufwachen, steht in keinem Protokoll. Du hast nachgesehen. Zweimal.", "Du hast einen Regler gedreht, und acht Leute sind eingeschlafen. Ob sie wieder aufwachen, steht in keinem Protokoll. Du hast nachgesehen. Zweimal."],
	[["chor_in_dir"], "Seit jener Nacht summst du manchmal im Schlaf, achtstimmig. Es stört niemanden. Kira hat angefangen, die zweite Stimme mitzusingen.", "Seit jener Nacht summst du manchmal im Schlaf, achtstimmig. Es stört niemanden. Kira hat angefangen, die zweite Stimme mitzusingen."],
	[["horcher_wahr", "!horcher_tot"], "Um neun Uhr abends sagt der Horcher nicht mehr »bitte kommen«. Er sagt: »Ada. Hier ist es heute mild.« Dann wartet er eine Minute. Nicht länger. Er hat jetzt etwas anderes zu tun.", "Um neun Uhr abends sagt der Horcher nicht mehr »bitte kommen«. Er sagt: »Ada. Hier ist es heute mild.« Dann wartet er eine Minute. Nicht länger. Er hat jetzt etwas anderes zu tun."],
	[["fernrohr_addo"], "Auf dem Dach des Kaufhauses steht ein Fernrohr aus Messing. Philomena Addo verlangt nichts dafür. Man muss ihr nur sagen, was man gesehen hat, und sie schreibt es auf.", "Auf dem Dach des Kaufhauses steht ein Fernrohr aus Messing. Philomena Addo verlangt nichts dafür. Man muss ihr nur sagen, was man gesehen hat, und sie schreibt es auf."],
	[["stuhl_anselm"], "Auf dem Stuhl von Station 9 sitzt Anselm und zählt tausend Drohnen am Tag. Er hat sich nie verzählt. Vier Sekunden vor jeder vollen Stunde schließt er kurz die Augen.", ""],
	[["stuhl_krause"], "Auf dem Stuhl von Station 9 sitzt Heinz Krause mit seiner Mütze. »Bitte zurückbleiben«, sagt er jeden Morgen zu tausend Drohnen, und sie bleiben zurück.", ""],
	[["stuhl_ida"], "Auf dem Stuhl von Station 9 sitzt Ida und schickt jeden Morgen tausend Drohnen nach Hause. Sie sagt jeder einzeln Bescheid. Deshalb dauert es bis zum Mittag.", ""],
	[["lampen_da"], "Elf Betten, elf Lampen, jeden Tag eine Minute mehr. Als das echte Licht kommt, liegen in Dr. Voss' Station elf Leute, die nur kurz die Augen zukneifen.", "Elf Betten, elf Lampen, jeden Tag eine Minute mehr. Dr. Voss sagt, irgendwann braucht sie jemand. Sie sagt es jeden Tag eine Minute lauter."]]

const FRAGEN := {
"horcher": {"an": {"wieder": [
		{"t": "Deine acht Kollegen liegen nicht unter der Erde.", "wenn": ["weiss_acht", "!horcher_acht"], "zu": "acht"},
		{"t": "Sie hat dich gehört. Jede Nacht, zwölf Jahre lang. Sie heißt Ada Lindow.", "wenn": ["weiss_stille", "!horcher_wahr", "!horcher_luege"], "zu": "ada"},
		{"t": "Warum brauchst du überhaupt jemanden auf diesem Stuhl?", "wenn": ["!horcher_stuhl"], "zu": "stuhl"}]},
	"neu": {
	"acht": {"t": "Nein. … Ich habe acht Steine beschriftet. Sehr sorgfältig. Beim achten hat mich Doktor Bähr aus dem Fenster angesehen. 2059 wurde es heller, und der Schwarm fing an zu taumeln, und sie haben gesagt: Horst, wir atmen das jetzt ein, alle acht, du nicht, einer muss die Knöpfe drücken. Seitdem halten sie. Und ich bin der, der die Knöpfe drückt.", "do": ["set:horcher_acht", "quest:chor:1", "xp:120"], "a": [
		{"t": "Was passiert, wenn jemand den Hebel umlegt?", "zu": "acht2"}, {"t": "Hast du ihnen je gesagt, dass sie loslassen dürfen?", "zu": "acht2"}]},
	"acht2": {"t": "Sie lassen niemanden an den Hebel. Sie halten. Das ist das Einzige, was sie noch wissen. Ich habe es einmal versucht, vor zwölf Jahren. Ich lag drei Tage im Flur. Danach habe ich angefangen, zum Mars zu funken. Mit irgendwem muss man ja reden.", "a": [{"t": "Dann rede ich mit ihnen.", "zu": "wieder"}]},
	"ada": {"t": "Ada. … Lindow. Aus der Seestraße. Dritter Stock, mit dem Balkon. (Er setzt sich. Der Aufzug, aus dem seine Stimme kommt, fährt irgendwo leer nach unten.) Ich habe ihr Fernrohr genommen, als das Schiff weg war. Ich wollte sehen, ob sie ankommt. Und dann hat sie all die Jahre … was hat sie gesagt? Hat sie etwas gesagt?", "a": [
		{"t": "Dass sie sich nicht getraut hat, zu antworten. Und dass sie deinen Namen gewusst hat.", "zu": "wahr"},
		{"t": "Dass sie jeden Abend zurückgefunkt hat. Der Schirm war zu dicht.", "zu": "luege"}]},
	"wahr": {"t": "Sie wusste ihn. … Weißt du, ich habe mir viertausend Gründe ausgedacht. Kaputte Antennen, Sonnenstürme. Dass sie da saß und Angst hatte, war nicht dabei. Das ist der erste, den ich verstehe. Nimm das Fernrohr. Es gehört auf einen Balkon. Und wenn du die Acht hörst, sag ihnen, ich komme mit.", "do": ["set:horcher_wahr", "gib:fernrohr:1", "xp:300"], "a": [{"t": "(Das Fernrohr nehmen.)", "zu": "wieder"}]},
	"luege": {"t": "Zurückgefunkt. Jeden Abend. (Er nickt sehr lange.) Das ist schön. Das ist so schön, dass ich es nicht nachmessen werde. Nimm das Fernrohr. Wer so gut lügt, sollte weit sehen können.", "do": ["set:horcher_luege", "gib:fernrohr:1", "xp:140"], "a": [{"t": "(Das Fernrohr nehmen.)", "zu": "wieder"}]},
	"stuhl": {"t": "Weil der Schwarm auf Lungen hört. Wer Fäden hat, sendet mit. An den Hebel muss jemand, der nicht mitsendet, oder jemand, der alle hört und trotzdem ruhig bleibt. Den Ersten gibt es kaum noch. Den Zweiten habe ich noch nie getroffen. Haus Stille behilft sich mit Leuten wie dir.", "do": ["set:horcher_stuhl", "set:weiss_elf", "xp:60"], "a": [{"t": "Und wenn man ihn langsam öffnet, muss jemand sitzen bleiben.", "zu": "stuhl2"}]},
	"stuhl2": {"t": "Hundert Tage in Berlin. Jahre, wenn alle elf mitmachen. Jeden Tag derselbe Stuhl. Es ist kein schlechter Stuhl. Man sieht den Grunewald, oder jedenfalls sieht man, wo er war.", "a": [{"t": "Ich merke es mir.", "zu": "wieder"}]}}},
"addo": {"an": {"wieder": [{"t": "Ich habe etwas, das dir jemand vom Balkon gestohlen hat.", "wenn": ["hat:fernrohr:1"], "zu": "fernrohr"}]},
	"neu": {"fernrohr": {"t": "Der Kratzer. Den habe ich gemacht, da war ich elf. … Wer? Nein, sag es nicht. Wer ein Fernrohr achtundvierzig Jahre lang putzt, dem will ich nicht mehr böse sein. Ich stelle es aufs Dach. Und jeder, der hindurchsieht, muss mir erzählen, was er sieht.", "do": ["nimm:fernrohr:1", "set:fernrohr_addo", "xp:160", "gib:tran:2"], "a": [{"t": "Noch sieht man nichts.", "zu": ""}]}}},
"vesna": {"an": {
	"freund": [{"t": "Ich muss zum Teufelsberg. Durch das Störfeld.", "wenn": ["weiss_teufelsberg", "!war_teufelsberg", "!weg_vesna"], "zu": "gürtel"}]},
	"neu": {"gürtel": {"t": "Das Feld frisst Motoren und Anzüge. Es frisst keine Ruder. Vier meiner Leute haben nichts Elektrisches am Leib außer schlechtem Geschmack. Setz dich in die Mitte, zieh das Ding aus, das da summt, und halt die Klappe, bis Land kommt.", "do": ["set:weg_vesna", "xp:80"], "a": [{"t": "Aye.", "zu": ""}]}}},
"edda": {"an": {"danach": [{"t": "Hört Ida auch, wie der Störgürtel am Teufelsberg geht?", "wenn": ["ida_frei", "weiss_teufelsberg", "!war_teufelsberg", "!weg_ida"], "zu": "takt"}]},
	"neu": {"takt": {"t": "Sie sagt, er atmet. Vierzig Sekunden ein, elf Sekunden aus. Beim Ausatmen kann man hindurch. Sie hat es dir aufgemalt, mit Buntstift. Die Sonne in der Ecke hat nichts zu bedeuten, sie malt die jetzt überall hin.", "do": ["set:weg_ida", "xp:80"], "a": [{"t": "(Das Blatt einstecken.)", "zu": ""}]}}},
"f_ubahn": {"an": {"erst": [{"t": "Dem Tunnel nach Westen folgen, unter dem Störgürtel hindurch.", "wenn": ["guertel_gesehen", "!weg_tunnel", "!war_teufelsberg"], "probe": ["schleichen", 40], "zu": "tunnel", "nein": "tunnel_nein"}]},
	"neu": {"tunnel": {"t": "Sechs Stationen im Dunkeln, die Hälfte unter Wasser. An jeder steht noch ein Name an der Wand, und an jeder steigt niemand ein. Über dir geht das Störfeld vorbei wie ein sehr langer Zug. Dann ein Schacht, eine Leiter, Kiefernnadeln. Jetzt kennst du einen Weg, den keiner bewacht.", "do": ["set:weg_tunnel", "xp:140"], "a": [{"t": "(Zurück zum Boot. Von hier aus geht es weiter.)", "zu": ""}]},
	"tunnel_nein": {"t": "Nach der zweiten Station hörst du Schritte, die deine sind, nur ein wenig zu spät. Du drehst um. Schnell.", "a": [{"t": "(Zurück ans Licht.)", "zu": ""}]}}},
"pult": {"an": {"erst": [{"t": "(Warten, bis der Horcher um neun mit dem Mars spricht. Dann an den Hebel.)", "wenn": ["wissen_himmel", "!horcher_tot", "!chor_vorbei"], "probe": ["schleichen", 44], "zu": "neun", "nein": "neun_nein"}]},
	"neu": {
	"neun": {"t": "»Hier Station 9. Hier lebt noch jemand. Bitte kommen.« Er sagt es mit dem Rücken zu dir, sehr höflich, ins Leere. Hinter dem Turm sind acht Leute für eine Minute leise, weil sie ihm zuhören. Das ist die Minute. Der Hebel liegt vor dir.", "do": ["zeit:4", "set:chor_vorbei", "set:chor_umgangen", "xp:260"], "a": [
		{"t": "Den Schirm abschalten. Alles auf einmal.", "zu": "", "do": ["ende:auf"]},
		{"t": "Tausend Drohnen am Tag. Juno zählt mit.", "wenn": ["juno_heim"], "probe": ["hacken", 45], "zu": "", "nein": "neun_nein", "do": ["ende:langsam"]},
		{"t": "Die Spule einsetzen. Der Himmel bleibt zu.", "wenn": ["hat:spule:1"], "probe": ["mechanik", 45], "zu": "", "nein": "neun_nein", "do": ["ende:zu"]},
		{"t": "(Die Hand wieder wegnehmen.)", "zu": ""}]},
	"neun_nein": {"t": "Ein Knarren. Er hört auf zu sprechen, ohne sich umzudrehen. »Ich habe siebzehntausend Tage lang auf jedes Geräusch gehorcht«, sagt er. »Du hast eins gemacht.« Er klingt nicht böse. Eher, als hätte er sich gefreut.", "a": [{"t": "(Zurücktreten.)", "zu": ""}]}}}}

const D := {
"chor": {
	"erst": {"wer": "chor", "bild": "chorist", "t": "WIR HALTEN. WIR HALTEN. WIR HALTEN.", "do": ["quest:chor:1", "set:weiss_acht"], "a": [{"t": "(Sich umsehen.)", "zu": "lage"}]},
	"lage": {"wer": "erz", "bild": "-", "t": "Hinter dem Turm gehen Türen auf. Acht Leute kommen heraus, in Schutzanzügen von 2049, Kabel im Nacken, die Augen offen und woanders. Sie stellen sich zwischen dich und den Hebel. Sie heben nicht einmal die Hände. Sie singen nur, und dein Zahnfleisch beginnt zu bluten.", "a": [
		{"t": "(Mitsingen. Einen Ton tiefer.)", "wenn": ["min:rauschen:40"], "zu": "sing"},
		{"t": "(Den Dämpfer ganz aufdrehen und mitsingen.)", "wenn": ["hat:daempfer:1", "max:rauschen:39"], "zu": "sing"},
		{"t": "Horcher! Sag es ihnen. Jetzt.", "wenn": ["horcher_wahr", "!horcher_tot"], "zu": "horst"},
		{"t": "(Draußen kratzt etwas sehr Großes am Turm.)", "wenn": ["gm_freund"], "zu": "oma"},
		{"t": "(Jemand legt dir von innen eine Hand auf die Schulter. Ida.)", "wenn": ["ida_frei", "angesteckt"], "zu": "ida"},
		{"t": "(Die Verstärker im Schaltschrank herunterregeln.)", "probe": ["hacken", 48], "zu": "regler", "nein": "regler_nein"},
		{"t": "(Die Hauptleitung umlegen.)", "probe": ["mechanik", 48], "zu": "regler", "nein": "regler_nein"},
		{"t": "(Sich den Weg freikämpfen.)", "zu": "warnung"},
		{"t": "(Den Kopfhörer aufsetzen und es aushalten.)", "zu": "aushalten"}]},
	"warnung": {"wer": "erz", "bild": "-", "t": "Es sind acht alte Leute, die nicht wissen, dass sie dir im Weg stehen. Sie halten einander: Nur wer gerade allein singt, ist verwundbar.", "a": [{"t": "(Trotzdem.)", "zu": "", "do": ["kampf:chor"]}, {"t": "(Die Waffe sinken lassen.)", "zu": "lage"}]},
	"regler_nein": {"wer": "erz", "bild": "-", "t": "Der Schrank ist von 1963, umgebaut 2049, geflickt bis heute. Nichts darin ist beschriftet, außer einem Schalter, auf dem steht: Nicht.", "a": [{"t": "(Es lassen.)", "zu": "lage"}]},
	"sing": {"wer": "erz", "bild": "-", "t": "Einen Ton tiefer, einen langsamer. Zuerst merkt es keiner. Dann dreht einer den Kopf. Du hörst sie jetzt einzeln: Doktor Bähr, der Angst um seinen Kanarienvogel hat. Zwei Schwestern aus Spandau. Einer, der nur wissen will, ob schon Freitag ist.", "do": ["rausch:10"], "a": [{"t": "Ihr habt gehalten. Es ist gut gegangen. Ihr dürft jetzt loslassen.", "zu": "los"}]},
	"horst": {"wer": "horcher", "bild": "horcher", "t": "Bähr. Marlies. Ute. Ihr alle. Hier ist Horst. … Ich hätte es euch vor zwölf Jahren sagen müssen, und ich habe lieber dem Mars geschrieben. Es hat geklappt. Wir sind fertig. Es ist Feierabend.", "a": [{"t": "(Warten.)", "zu": "los"}]},
	"los": {"wer": "erz", "bild": "-", "t": "Einer nach dem anderen hören sie auf. Es ist, als würde in einem Haus, in dem man immer gewohnt hat, zum ersten Mal der Kühlschrank ausgehen. Einer sagt mit rostiger Stimme: »Ist das hier noch Berlin?« Und in der Stille liegt ein einzelner Ton, ruhig und tief, der die Fäden nicht festhält, sondern löst.", "do": ["set:chor_frei", "set:frequenz", "set:chor_vorbei", "quest:chor:9", "xp:400"], "a": [{"t": "(Sich den Ton merken.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"oma": {"wer": "erz", "bild": "-", "t": "Ein Bein kommt durch das Fenster, dann ein zweites. Großmutter hat dich gesucht. Sie sieht die Kabel, sie sieht dich, und dann tut sie, was jede Großmutter täte: Sie zieht den Stecker. Die Acht setzen sich hin, alle zugleich, sehr verwundert. Sie deckt sie mit einem Sonnensegel zu.", "do": ["set:chor_frei", "set:chor_vorbei", "quest:chor:9", "xp:360"], "a": [{"t": "Danke, Oma.", "zu": "", "do": ["akt:4:weiter"]}]},
	"ida": {"wer": "ida", "bild": "ida", "t": "Ich bin nicht da, ich sitze auf dem Beet. Aber ich höre sie durch dich. Darf ich? … Hallo. Ihr singt das falsch. Ihr singt »Wir halten«. Am Ende muss es höher gehen, dann ist es eine Frage. Wir halten? Na? Wollt ihr das noch?", "a": [{"t": "(Zuhören, wie sie überlegen.)", "zu": "los"}]},
	"regler": {"wer": "erz", "bild": "-", "t": "Du drehst sie leiser wie ein Radio, das man im Nebenzimmer vergessen hat. Bei drei setzen sie sich hin. Bei eins schließen sie die Augen. Bei null weißt du nicht, ob sie schlafen, und du stehst da mit der Hand am Regler und traust dich nicht, nachzusehen.", "do": ["set:chor_aus", "set:chor_vorbei", "quest:chor:9", "xp:280"], "a": [{"t": "(Zum Hebel gehen.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"aushalten": {"wer": "erz", "bild": "-", "t": "Du setzt ihn auf, und es sind nicht mehr acht vor dir. Es sind acht in dir. Achtunddreißig Jahre lang nur dieser eine Satz. Du hältst es aus, erst eine Minute, dann eine Stunde. Irgendwann singst du mit, und da merken sie, dass sie nicht mehr müssen: Es singt ja schon jemand.", "do": ["schaden:20", "rausch:35", "zeit:5", "set:chor_in_dir", "set:frequenz", "set:chor_vorbei", "quest:chor:9", "xp:300"], "a": [{"t": "(Den Kopfhörer abnehmen. Es hört nicht auf.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"flur": {"wer": "erz", "bild": "-", "t": "Als du aufwachst, liegst du im Flur, und acht Leute stehen um dich herum und singen leise. Es ist jetzt kein Satz mehr. Es ist eher eine Decke. Du verstehst, dass sie dich nicht weghaben wollten. Sie dachten, du bist der Neunte.", "do": ["zeit:9", "rausch:25", "set:chor_in_dir", "set:frequenz", "set:chor_vorbei", "quest:chor:9", "xp:240"], "a": [{"t": "(Aufstehen und zum Hebel gehen. Sie machen Platz.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"knie": {"wer": "erz", "bild": "-", "t": "Der Letzte singt noch, ganz allein, und es klingt auf einmal wie ein Mensch. Dann stellt sich jemand vor ihn. Es ist der Horcher, die Schockstange quer vor der Brust, und er zittert.", "a": [
		{"t": "Es ist vorbei, Horst. Setz dich zu ihm.", "wenn": ["horcher_wahr"], "zu": "knie_gut"},
		{"t": "Geh zur Seite.", "zu": "knie_seite"}]},
	"knie_allein": {"wer": "erz", "bild": "-", "t": "Der Letzte singt noch, ganz allein, und es klingt auf einmal wie ein Mensch. Dann hört er von selbst auf und sieht auf seine Hände.", "do": ["set:chor_tot", "set:chor_vorbei", "quest:chor:9", "xp:240"], "a": [{"t": "(Über die Kabel zum Hebel steigen.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"knie_gut": {"wer": "horcher", "bild": "horcher", "t": "Sieben. … Sieben und einer. Das hätte ich ihnen ersparen können, mit einem einzigen Satz. Geh an deinen Hebel. Ich bleibe hier bei Ute.", "do": ["set:chor_tot", "set:chor_vorbei", "quest:chor:9", "xp:240"], "a": [{"t": "(Zum Hebel gehen.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"knie_seite": {"wer": "horcher", "bild": "horcher", "t": "Nein. Ich bin achtundvierzig Jahre lang zur Seite gegangen. Ich kann das sehr gut. Ich mache es nicht mehr.", "a": [{"t": "(Ihn mit Gewalt wegschieben.)", "zu": "knie_stoss"}, {"t": "(Warten, bis er die Stange von selbst sinken lässt.)", "zu": "knie_warten"}]},
	"knie_stoss": {"wer": "erz", "bild": "-", "t": "Er wiegt nichts in diesem Anzug. Er fällt gegen die Wand, und der Aufzug, aus dem seine Stimme kommt, bleibt zwischen zwei Stockwerken stehen. Niemand hält dich mehr auf. Es ist sonst auch keiner mehr da.", "do": ["set:horcher_tot", "set:chor_tot", "set:chor_vorbei", "quest:chor:9", "xp:160"], "a": [{"t": "(Zum Hebel gehen.)", "zu": "", "do": ["akt:4:weiter"]}]},
	"knie_warten": {"wer": "horcher", "bild": "horcher", "t": "(Es dauert. Er sieht auf die Stange, auf dich, auf die sieben am Boden.) … Du wartest. Das hat auch noch keiner gemacht. Gut. Dann drück deinen Hebel. Aber sag mir vorher, dass es gut wird. Du musst es nicht glauben. Du musst es nur sagen.", "do": ["set:chor_tot", "set:chor_vorbei", "quest:chor:9", "xp:240"], "a": [{"t": "Es wird gut, Horst.", "zu": "", "do": ["akt:4:weiter"]}, {"t": "Ich weiß es nicht.", "zu": "", "do": ["akt:4:weiter"]}]}},
"stuhl": {
	"erst": {"wer": "erz", "bild": "-", "t": "Tausend Drohnen am Tag. Hundert Tage. Und an jedem davon muss jemand auf diesem Stuhl sitzen, die Hand am Hebel, und nicht einschlafen. Der Stuhl ist aus Cord. Wer setzt sich?", "a": [
		{"t": "Horcher, noch hundert Tage. Dann darfst du nach Hause.", "wenn": ["!horcher_tot"], "zu": "horcher"},
		{"t": "Anselm.", "wenn": ["anselm_mit"], "zu": "anselm"},
		{"t": "Heinz Krause. Der ist nie eingeschlafen.", "wenn": ["!krause_tot", "!lore_frei", "!zorn:alex"], "zu": "krause"},
		{"t": "Ida. Sie hört jede einzelne.", "wenn": ["ida_frei"], "zu": "ida"},
		{"t": "Niemand. Der Hebel bekommt einen Zeitschalter.", "probe": ["mechanik", 50], "zu": "uhr", "nein": "uhr_nein"},
		{"t": "Es muss ohne jemanden gehen.", "zu": "keiner"}]},
	"horcher": {"wer": "horcher", "bild": "horcher", "t": "Hundert Tage. Nach siebzehntausend. Das ist ja praktisch schon Feierabend. … Bringst du mir ab und zu eine Zeitung? Es muss keine neue sein.", "do": ["set:stuhl_horcher"], "a": [{"t": "Jeden Sonntag.", "zu": "", "do": ["akt:4:ende"]}]},
	"anselm": {"wer": "anselm", "bild": "anselm", "t": "Ein Stuhl, ein Hebel, und niemand kommt zu Schaden, wenn ich nur aufpasse. (Er setzt sich, sehr gerade.) Du weißt nicht, was du mir da schenkst. Oder doch. Ich glaube, doch.", "do": ["set:stuhl_anselm"], "a": [{"t": "(Ihm die Decke um die Schultern legen.)", "zu": "", "do": ["akt:4:ende"]}]},
	"krause": {"wer": "krause", "bild": "krause", "t": "Hundert Tage sitzen, uff'n Knopp drücken, uff de Uhr kieken. Na hör ma. Dit is ja Busfahr'n. Gibt's ooch 'ne Mütze dazu? Nee, lass. Ick hab ja meine.", "do": ["set:stuhl_krause"], "a": [{"t": "Gute Fahrt, Herr Krause.", "zu": "", "do": ["akt:4:ende"]}]},
	"ida": {"wer": "ida", "bild": "ida", "t": "Ich? Auf einem Stuhl? (Sie probiert ihn aus, steht auf, setzt sich wieder.) Von dem hier kann man aufstehen. Gut. Dann bleibe ich. Aber abends komme ich nach Hause, zum Gießen.", "do": ["set:stuhl_ida"], "a": [{"t": "Das ist die Bedingung.", "zu": "", "do": ["akt:4:ende"]}]},
	"uhr": {"wer": "erz", "bild": "-", "t": "Eine Bahnhofsuhr, ein Fahrradschlauch, ein Gewicht aus Blei. Jeden Morgen um sieben fällt es, und tausend Drohnen gehen schlafen. Du siehst ihm dreimal zu. Dann glaubst du es.", "do": ["set:stuhl_uhr", "xp:120"], "a": [{"t": "(Den leeren Stuhl gerade rücken.)", "zu": "", "do": ["akt:4:ende"]}]},
	"uhr_nein": {"wer": "erz", "bild": "-", "t": "Beim dritten Versuch fällt das Gewicht auf deinen Fuß und neunhundert Drohnen fallen in den Grunewald. Es braucht jemanden mit Händen.", "a": [{"t": "(Überlegen.)", "zu": "erst"}]},
	"keiner": {"wer": "erz", "bild": "-", "t": "Dann tut es eben jeder, der gerade vorbeikommt. Am Alex hängt ab morgen ein Plan, hundert Zeilen, hundert Namen. Am ersten Abend sind elf eingetragen. Am zweiten sechzig. Am dritten streiten sich zwei um den Dienstag.", "do": ["set:stuhl_alle"], "a": [{"t": "(Dich für den Mittwoch eintragen.)", "zu": "", "do": ["akt:4:ende"]}]}}}

# --- Ablauf --------------------------------------------------------------------------------
static func chor_noetig(art: String) -> bool: return art != "spaet" and Spiel.kapitel == 1 and Spiel.ort == "teufelsberg" and not Spiel.f("chor_vorbei")

static func beginne(h: Node, art: String) -> void:
	for a in ["auf", "langsam", "zu"]: Spiel.flaggen.erase("will_" + a)
	Spiel.flaggen["will_" + art] = true; Ton.fx("glocke", -2)
	for i in 8: Bosse.stelle(h.karte, "chorist", h.karte.strippe.zelle + Vector2i(roundi(5.5 * cos(i * PI / 4)), roundi(5.5 * sin(i * PI / 4))))
	h.rede("chor", null)

static func will() -> String:
	for a in ["auf", "langsam", "zu"]: if Spiel.f("will_" + a): return a
	return "auf"

static func tu(h: Node, was: String) -> void:
	match was:
		"weiter": Bosse.raeume(h.karte, "chor"); zieh(h, will())
		"ende": h.schluss("langsam")

## Der Hebel: Wer langsam oeffnet, muss vorher sagen, wer sitzen bleibt
static func zieh(h: Node, art: String) -> void:
	if art == "langsam" and not Spiel.flaggen.keys().any(func(x): return (x as String).begins_with("stuhl_") and Spiel.f(x)): await h.get_tree().create_timer(.6).timeout; h.rede("stuhl", null); return
	h.schluss(art)

static func nach_kampf(h: Node, sieg: bool) -> void:
	if not sieg: await Akt2._woanders(h, "chor", "flur"); return
	await Akt2._knoten(h, "chor", "knie" if not Spiel.f("horcher_tot") else "knie_allein")
