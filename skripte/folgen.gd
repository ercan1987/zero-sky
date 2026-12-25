class_name Folgen extends RefCounted
## Was nach dir passiert: Taten, die sich herumsprechen, Leute, die woanders wieder auftauchen, und Staedte, die mit deiner Entscheidung leben.

## Sobald die Flaggen aus "f" gelten, ist die Tat geschehen. "t" Meldung bei der Ankunft anderswo, "s" was die Leute sagen, "w" Wirkung auf dein Ansehen in fremden Staedten
const TATEN := {
	"ny_streik": {"o": "newyork", "f": ["newyork_bereit"], "t": "In New York haben vierhundert Taucher die Arbeit niedergelegt, und du hast ihnen das Kassenbuch gegeben.", "s": "»In New York wohnen jetzt die Taucher oben. Meine Schwägerin hat ein Fenster! Sie schickt mir Zeichnungen davon.«", "w": 5},
	"ny_kauf": {"o": "newyork", "f": ["newyork_zugang", "!newyork_bereit", "!ny_grundbuch"], "t": "Du hast in New York mit der Obergeschoss AG Geschäfte gemacht.", "s": "»Du bist doch die Strippe, die sich in New York ein Stück Himmel gekauft hat. Und, gibt es Rabatt?«", "w": -3},
	"ld_glocke": {"o": "london", "f": ["london_zugang"], "t": "In London sind dreihundert Leute im Trockenen, und die Glocke hat dafür geläutet.", "s": "»Mein Onkel sitzt in der Londoner Tube. Er schreibt, die Pumpe klingt jetzt wie ein Cello. Er wusste vorher nicht, was ein Cello ist.«", "w": 5},
	"ps_brot": {"o": "paris", "f": ["paris_zugang", "paris_bereit", "!bastien_verraten"], "t": "In Paris backt jemand mit offener Tür, und du bist schuld.", "s": "»Stimmt es, dass es in Paris Brot gibt? Mit Kruste? Kannst du das Wort Kruste noch mal sagen?«", "w": 5},
	"ps_verrat": {"o": "paris", "f": ["bastien_verraten"], "t": "In Paris hast du einen Bäcker ausgeliefert, für einen Aufzug.", "s": "»Du hast den Bäcker verraten. Sechzig Geburtstage. Ich hatte im Mai.«", "w": -12},
	"is_kai": {"o": "istanbul", "f": ["versoehnt"], "t": "In Istanbul fahren zwei Fähren wieder nebeneinander, nach einundvierzig Jahren.", "s": "»Ich habe von dem Brief gehört. Zwei Kais! Einundvierzig Jahre! Ich habe gleich meinen Mann angerufen.«", "w": 6},
	"ka_loch": {"o": "kairo", "f": ["kairo_gesprengt"], "t": "In Kairo hat die Pyramide ein Loch, und jeder weiß, von wem.", "s": "»Viereinhalbtausend Jahre hat die gehalten. Und dann kommst du mit einer Schleife drum.«", "w": -14},
	"ka_antwort": {"o": "kairo", "f": ["kairo_zugang", "!kairo_gesprengt", "!tempel_feind"], "t": "Du hast in Kairo der Sphinx geantwortet, und sie hat dich durchgelassen.", "s": "»Was hat sie dich gefragt? Die Sphinx. Nein, warte, sag nichts. Doch, sag.«", "w": 5},
	"du_gaeste": {"o": "dubai", "f": ["dubai_bereit"], "t": "In Dubai hat das Hotel wieder Gäste. Alle, die draußen saßen.", "s": "»Zweihundert Betten, einfach so! In Dubai! Der Roboter hat ihnen Frühstück gemacht, um vier Uhr nachmittags.«", "w": 6},
	"du_schlaf": {"o": "dubai", "f": ["dubai_zugang", "!dubai_bereit", "dubai_offen"], "t": "In Dubai stehen Leute vor einer verschlossenen Hoteltür, und du warst drin.", "s": "»Du warst drinnen im Hotel, oder? Meine Cousine saß davor.«", "w": -7},
	"mu_dosen": {"o": "mumbai", "f": ["mumbai_bereit"], "t": "In Mumbai hast du drei Dosen ohne Zeichen richtig zugestellt.", "s": "»Drei Dosen ohne Zeichen, zwölf Uhr neunundzwanzig. Bei uns kommt die Post seit elf Tagen nicht.«", "w": 5},
	"mu_schatten": {"o": "mumbai", "f": ["mumbai_zugang", "!mumbai_bereit"], "t": "In Mumbai verkauft Rao neuerdings Schatten. Die Idee war von dir.", "s": "»Rao nimmt jetzt Geld für Schatten. Welcher Unmensch denkt sich so was aus? … Warum guckst du so?«", "w": -8},
	"sh_haende": {"o": "shanghai", "f": ["shanghai_frei"], "t": "In Shanghai gehören neunzigtausend Arme wieder den Leuten, an denen sie dran sind.", "s": "»Shanghai ist schuldenfrei. Mein Bruder hat mir gewunken, über Funk. Man sieht nichts, aber er hat es dazugesagt.«", "w": 8},
	"sh_name": {"o": "shanghai", "f": ["wei_verraten"], "t": "In Shanghai steht dein Name unter einer Aussage.", "s": "»Eine Unterschrift. Mehr war es ja nicht. So fängt es immer an.«", "w": -14},
	"ri_bass": {"o": "rio", "f": ["onca_freund"], "t": "In Rio läuft die Musik wieder, eine Oktave tiefer als vorher.", "s": "»Wenn man nachts ganz still ist, spürt man Rio im Boden. Das warst du, sagen sie.«", "w": 5}}

## Taten, die es fuer jede Stadt gibt
const JEDE := {
	"offen_b": ["%s hat den Himmel losgelassen, und alle saßen im Trockenen, als die ersten Drohnen fielen.", "»%s hat losgelassen. Sie waren vorbereitet, sagt man. Von dir. Bereitest du uns auch vor?«", 3],
	"offen_n": ["In %s fallen Drohnen auf die Stege. Niemand hatte die Leute gewarnt.", "»In %s sind Drohnen durch die Dächer gekommen. Man hätte Bescheid sagen können. Man hätte ja nur Bescheid sagen müssen.«", -7],
	"zu": ["%s hält den Schirm. Die einen nennen dich vernünftig, die anderen feige.", "»%s bleibt also dunkel. Na ja. Dunkel kenne ich. Dunkel ist nicht das Schlimmste.«", 0],
	"blut": ["In %s gab es Tote, und dein Name fiel dabei.", "»Bleib bitte da stehen. Ich habe von %s gehört.«", -15]}

## Erstes Gespraech nach der Entscheidung: {person: [frei und gewarnt, frei ohne Warnung, halten]}
const NACH := {
	"maeve": ["Drei Drohnen sind auf Vances Penthouse gefallen. Nur auf seins. Ich glaube an nichts, aber ich habe kurz nach oben genickt.", "Eine ist durchs Dach von Steg vier. Da haben elf Leute geschlafen. Du hättest es mir sagen können. Ich stand die ganze Zeit hier.", "Es bleibt also grau. Unten ist es mir egal, da ist es immer dunkel. Aber oben haben ein paar angefangen, Fenster zu bauen."],
	"imogen": ["Die Glocke hat von allein geschlagen, als die erste Drohne fiel. Elf Uhr acht. Ich habe die Uhr danach gestellt. Es kam mir höflich vor.", "Ich habe geläutet, als ich sie fallen sah. Läuten, wenn man es schon sieht, nennt man übrigens nicht warnen. Das nennt man zuschauen.", "Es bleibt, wie es ist. Dafür bin ich ja da, dass etwas bleibt, wie es ist. Und trotzdem habe ich heute das Zifferblatt von außen geputzt."],
	"odile": ["Um fünf Uhr früh war im Osten ein Strich. So breit wie ein Glühfaden. Dann war er weg. Ich habe ihn trotzdem ins Register eingetragen: ein Strich, für alle.", "Die Garde zählt noch. Ich habe neunzehn Nummern gestrichen. Wissen Sie, was das für ein Geräusch ist, ein Stift, wenn sonst niemand spricht?", "Dann verwalte ich also weiter. Einhundertzwölf Glühfäden. Heute Nacht sind zwei durchgebrannt. Ich habe es noch niemandem gesagt. Nur Ihnen."],
	"cemal": ["Ein Stück vom Himmel ist genau zwischen unsere Schiffe gefallen. Früher hätten wir uns gestritten, wem es gehört. Jetzt ist es ein Tisch.", "Die Kaimauer ist weg. Beide Kaie. Jetzt gibt es keinen falschen mehr. Ich finde das nicht komisch, aber ich habe trotzdem gelacht, und dann nicht mehr.", "Grau. Gut, dann fahre ich eben nach der Uhr und nicht nach dem Licht. Habe ich ja immer gemacht."],
	"samira": ["Eine der Drohnen steckt senkrecht im Sand. In viertausend Jahren gräbt das jemand aus und nennt es einen Tempel. Ich habe ihm einen Zettel danebengelegt.", "Die Uferbauern hatten Zelte. Sie fragen mich als Archäologin, ob man daraus lernt. Man lernt daraus, dass Zelte brennen.", "Sie halten es geschlossen. Es ist schade und haltbar. Das sagt man über die meisten Dinge, die ich ausgrabe."],
	"noura": ["Wir haben im Pool gesessen, als es losging, zweihundert Leute mit Sonnenschirmen. Es hat Blech geregnet. Der Roboter hat jedem ein Getränk mit Deckel gebracht.", "Du hattest den Schlüssel zu dem Haus mit den dicken Wänden. Und du hast ihn stecken lassen. Wir haben an die Tür geklopft, die halbe Nacht.", "Gut, dann bleibt es kühl. Ich hatte mich an den Gedanken gewöhnt, dass mir einmal zu warm ist."],
	"anaya": ["Heute Morgen lagen Drohnenteile auf dem Verteilertisch. Wir haben Deckel daraus gemacht. Zwei pro Drohne. Sie schließen besser als die alten.", "Vierzig Dosen sind zurückgekommen. Zugestellt, aber keiner da, der sie aufmacht. Das ist kein Fehler in der Zustellung. Das steht in keiner Liste.", "Rao hat gefeiert. Sehr hell, sehr laut. Meine Leute sind einfach losgegangen, wie immer. Dosen brauchen kein Wetter."],
	"wei": ["In der Pause haben wir alle hochgeschaut, gleichzeitig. Neunzigtausend. Da war nur ein helleres Grau. Aber es war unser helleres Grau.", "Schicht zwei stand draußen. Die haben kein Signal bekommen. Ich habe heute viele Arme repariert. Es fehlten meistens die Leute dazu.", "Es bleibt also bei der Lampe. Ich habe sie heute angesehen und gedacht: Immerhin, die gehört uns jetzt auch bald."],
	"haruto": ["Die Automaten haben die ganze Nacht »Achtung, Blech von oben« gesagt. In vier Sprachen und mit Musik. Niemandem ist etwas passiert. Ein Automat hat eine Beule und ist sehr stolz darauf.", "Ich habe seit gestern dreißig Knie auf dem Tisch. Diesmal weiche. Dafür bin ich nicht gebaut. Warum hat denen niemand etwas gesagt?", "Es bleibt Nacht. Die Roboter fragen, ob sie etwas falsch gemacht haben. Ich sage Nein. Sie glauben mir nicht ganz."],
	"luana": ["Von oben hat man sie fallen sehen, die ganze Bucht entlang, wie Funken von der Trennscheibe. Und dahinter, für drei Atemzüge, ein Stern. Einer! Ich habe ihm einen Namen gegeben. Er heißt wie mein Großvater.", "Die Musik war zu laut. Sie haben es nicht gehört. Onça hat seitdem nichts mehr aufgelegt. Es ist so still, dass man das Seil singen hört.", "Dann fahre ich eben Leute hoch, damit sie das Grau von näher sehen. Drei wollten heute. Einer hat Danke gesagt."]}

## Leute, die woanders wieder auftauchen: {karte: {marke: [id, bedingungen]}} und dafuer daheim fehlen
const GAST := {
	"dubai": {"weg7": ["sterling", ["newyork_bereit", "ab:newyork:9"]]},
	"istanbul": {"weg7": ["bastien", ["bastien_verraten", "ab:paris:9"]]},
	"tokio": {"g4": ["wei", ["wei_verraten", "ab:shanghai:9"]]},
	"newyork": {"kai3": ["yunus", ["yunus_getroffen", "ab:kairo:9"]]},
	"london": {"weg7": ["bootsfrau_gast", ["mumbai_bereit", "ab:mumbai:9"]]},
	"paris": {"weg7": ["onca", ["onca_freund", "ab:rio:9"]]},
	"shanghai": {"weg7": ["kenta", ["tk_kenta_frei", "ab:tokio:9"]]},
	"kairo": {"weg7": ["noura", ["dubai_offen", "!dubai_bereit"]]}}
const FORT := {"newyork/sterling": ["newyork_bereit", "ab:newyork:9"], "paris/bastien": ["bastien_verraten", "ab:paris:9"], "shanghai/wei": ["wei_verraten", "ab:shanghai:9"], "kairo/yunus": ["yunus_getroffen", "ab:kairo:9"], "rio/onca": ["onca_freund", "ab:rio:9"], "tokio/kenta": ["ab:tokio:9"], "dubai/noura": ["dubai_offen", "!dubai_bereit"]}
const FIGUREN := {"bootsfrau_gast": {"n": "Botin mit Mütze", "u": "Weit weg von Mumbai", "bild": "bootsfrau_0", "por": "bootsfrau", "wer": true, "grp": "gast", "mut": 20, "hp": 30, "ap": 7, "s": [3, 6], "wap": 3, "rw": 1, "fert": 45, "aus": 8, "rs": 0, "flink": 6, "xp": 10, "beute": [["tee", 1, 1]]}}

## Gespraeche der Gaeste. Startknoten "fremd", danach "fremd2"
const D := {
	"sterling": {
		"fremd": {"t": "Dünen! Unverbaute Dünen mit Blick auf mehr Dünen! … Oh. Sie. Bitte sagen Sie niemandem hier etwas von einem Kassenbuch. Ich fange neu an. Ich verkaufe jetzt Strand. Davon gibt es wirklich genug, das macht mich ganz nervös.", "do": ["set:fremd_sterling"], "a": [
			{"t": "Wem gehört der Strand denn?", "zu": "fremd_strand"},
			{"t": "Ich bekomme noch Geld zurück. Für den Himmel.", "wenn": ["!newyork_streikgeld"], "probe": ["handeln", 48], "zu": "fremd_geld", "nein": "fremd_nein"},
			{"t": "Viel Erfolg, Vance.", "zu": ""}]},
		"fremd_strand": {"t": "Das ist es ja! Niemandem! Ich habe die ganze Nacht nach dem Haken gesucht.", "a": [{"t": "Vielleicht lassen Sie ihn einfach liegen.", "zu": "fremd_liegen"}, {"t": "Der Haken sind Sie.", "zu": ""}]},
		"fremd_liegen": {"t": "Einfach liegen lassen. Einen Strand. … Und dann? Setzt man sich darauf? Umsonst? Sie sind ein beunruhigender Mensch.", "do": ["einmal:sterling_ruhe:xp:80"], "a": [{"t": "Probieren Sie es.", "zu": ""}]},
		"fremd_geld": {"t": "Zurück! Das Wort steht nicht einmal in meinem Prospekt. … Hundertzwanzig, und Sie haben mich nie gesehen. In New York haben mich auch alle nie gesehen, das hat ganz gut geklappt.", "do": ["set:newyork_streikgeld", "geld:120", "xp:60"], "a": [{"t": "Wen?", "zu": ""}]},
		"fremd_nein": {"t": "Der Himmel ist vom Umtausch ausgeschlossen. Hygieneartikel.", "a": [{"t": "Natürlich.", "zu": ""}]},
		"fremd2": {"t": "Ich habe heute eine Stunde im Sand gesessen, ohne etwas zu verkaufen. Ich glaube, ich werde krank.", "a": [{"t": "Das geht vorbei. Oder auch nicht.", "zu": ""}]}},
	"bastien": {
		"fremd": {"t": "Sie. … Ich habe mir überlegt, was ich sage, wenn Sie einmal vor mir stehen. Es war ein langer Satz. Ich bin durch ein Fenster geklettert, ich habe drei Tage unter einer Plane gelegen, und jetzt backe ich Sesamringe für Leute, die sich um Fähren streiten.", "do": ["set:fremd_bastien"], "a": [
			{"t": "Es tut mir leid. Es war falsch.", "zu": "fremd_leid"},
			{"t": "Ich brauchte den Aufzug.", "zu": "fremd_aufzug"},
			{"t": "(Nichts sagen und gehen.)", "zu": ""}]},
		"fremd_aufzug": {"t": "Ja. Und sechzig Leute brauchten einen Geburtstag. Jeder braucht etwas. Man merkt sich hinterher nur, wer es bekommen hat.", "a": [{"t": "Es tut mir leid.", "zu": "fremd_leid"}, {"t": "(Gehen.)", "zu": ""}]},
		"fremd_leid": {"t": "Das ist kürzer als mein Satz. … Der Ofen hier zieht schlecht, ich bräuchte zwei gute Platinen für die Zündung. Wenn Sie wirklich etwas tun wollen und nicht nur etwas sagen.", "a": [
			{"t": "Hier sind zwei.", "wenn": ["hat:schrott:2"], "zu": "fremd_gut", "do": ["nimm:schrott:2"]},
			{"t": "Ich bringe welche.", "zu": ""}]},
		"fremd_gut": {"t": "Der Zug! Hören Sie das? Jetzt singt er. Hier, ein Ring. Es ist nicht vergeben. Es ist nur warm. Manchmal ist das die Reihenfolge.", "do": ["set:bastien_warm", "gib:brot:3", "xp:160", "ruf:5"], "a": [{"t": "(Essen, ohne etwas zu sagen.)", "zu": ""}]},
		"fremd2": {"t": "Sesam, wieder zu dunkel. Der Ofen und ich lernen uns noch kennen.", "a": [
			{"t": "Zwei Platinen für die Zündung.", "wenn": ["hat:schrott:2", "!bastien_warm"], "zu": "fremd_gut", "do": ["nimm:schrott:2"]}, {"t": "Es riecht gut.", "zu": ""}]}},
	"wei": {
		"fremd": {"t": "Nach der Schicht, haben sie gesagt. Also bin ich in der Schicht gegangen. Mit beiden Armen, die mir nicht gehören, auf einem Kohleboot. Ich habe deine Unterschrift gesehen. Du machst das W sehr schön.", "do": ["set:fremd_wei"], "a": [
			{"t": "Ich habe dich verkauft, Wei. Ich weiß.", "zu": "fremd_weiss"},
			{"t": "Du bist entkommen. Das ist doch gut.", "zu": "fremd_gut"}, {"t": "(Gehen.)", "zu": ""}]},
		"fremd_gut": {"t": "Ich bin entkommen. Schicht vier nicht. Sie haben jetzt eine Stunde mehr am Tag, meinetwegen. Also deinetwegen.", "a": [{"t": "Kann ich etwas tun?", "zu": "fremd_weiss"}, {"t": "(Gehen.)", "zu": ""}]},
		"fremd_weiss": {"t": "Hundert Watt nimmt der Mann vom Kohleboot, damit er meinen Bruder holt. Der malt mit den Füßen, der findet überall Arbeit. Es macht nichts ungeschehen. Es macht nur etwas Neues.", "a": [
			{"t": "Hier sind hundert.", "wenn": ["geld:100"], "zu": "fremd_bruder", "do": ["geld:-100"]}, {"t": "Ich komme wieder.", "zu": ""}]},
		"fremd_bruder": {"t": "Gut. Wenn er dich malt, sieht man dein Gesicht nicht. Das ist nett gemeint. Bei den anderen sieht man es.", "do": ["set:wei_bruder", "xp:180", "ruf:5"], "a": [{"t": "Danke, Wei.", "zu": ""}]},
		"fremd2": {"t": "Haruto lässt mich Knie löten. Er fragt nie, wem etwas gehört. Er fragt nur, wem es wehtut.", "a": [
			{"t": "Hundert Watt, für deinen Bruder.", "wenn": ["geld:100", "!wei_bruder"], "zu": "fremd_bruder", "do": ["geld:-100"]}, {"t": "Mach's gut, Wei.", "zu": ""}]}},
	"yunus": {
		"fremd": {"t": "Mein Freund! Diese Stadt! Alles oben, nichts unten, und kein einziges Loch in der Mitte! Man muss hier Treppen steigen! Ich habe schon drei Wände angeboten bekommen.", "do": ["set:fremd_yunus"], "a": [
			{"t": "Verkaufst du noch etwas anderes als Löcher?", "zu": "", "do": ["laden:yunus_fern"]},
			{"t": "Lass die Fackel stehen, ja?", "zu": "fremd_fackel"}, {"t": "Pass auf deine Finger auf.", "zu": ""}]},
		"fremd_fackel": {"t": "Die Fackel ist hohl! Weißt du, was das heißt? Da ist schon ein Loch drin! Wo bliebe da mein Stolz?", "a": [{"t": "Beruhigend.", "zu": ""}]},
		"fremd2": {"t": "Zwei Löcher heute, eins davon absichtlich.", "a": [{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:yunus_fern"]}, {"t": "Weiter so. Oder nicht.", "zu": ""}]}},
	"bootsfrau_gast": {
		"fremd": {"t": "Sind Sie die Strippe? Moment. (Sie riecht an dir, hebt dich ein kleines Stück an und nickt.) Stimmt. Eine Dose von Anaya Deshpande, Mumbai. Es ist zwölf Uhr neunundzwanzig. Hier oben ist es allerdings neun Uhr früh, das ist nicht mein Fehler.", "do": ["set:fremd_bote", "gib:brot:2", "gib:tran:2", "xp:80"], "a": [{"t": "Sie sind siebentausend Kilometer gefahren, um mir Mittagessen zu bringen?", "zu": "fremd_ja"}]},
		"fremd_ja": {"t": "Zugestellt ist zugestellt. Machen Sie den Deckel auf, dann kann ich zurück.", "a": [{"t": "(Den Deckel aufmachen.)", "zu": ""}]},
		"fremd2": {"t": "Die Engländer stellen sich für alles an. Ich habe versehentlich eine Schlange gegründet.", "a": [{"t": "Guten Heimweg.", "zu": ""}]}},
	"onca": {
		"fremd": {"t": "Paris hat einen Takt, aber er heißt Schlangestehen. Ich habe eine Box auf den Turm gestellt, nur eine kleine, so groß wie eine Garage. Die Präfektin sagt, für Bass gibt es keine Marke. Also ist er frei. Logik!", "do": ["set:fremd_onca", "ruf:4"], "a": [
			{"t": "Und, tanzen sie?", "zu": "fremd_tanz"}, {"t": "Du bist weit weg von zu Hause.", "zu": "fremd_weit"}]},
		"fremd_tanz": {"t": "Sie wippen. Mit einem Fuß. Und schauen, ob es jemand sieht. In drei Tagen habe ich sie.", "a": [{"t": "Ich glaube dir.", "zu": ""}]},
		"fremd_weit": {"t": "Zu Hause ist da, wo der Boden zittert. Den Rest kann man mitnehmen. Hier, nimm auch was mit.", "do": ["einmal:onca_paris:gib:leucht:8"], "a": [{"t": "Danke, Onça.", "zu": ""}]},
		"fremd2": {"t": "Zwei Füße! Einer von der Garde! Ich habe geweint!", "a": [{"t": "Rio fehlt dir trotzdem.", "zu": ""}]}},
	"kenta": {
		"fremd": {"t": "Oh! Du! Haruto hat mich geschickt, mit einer Kiste! Zweihundert Arme, alle repariert, alle in die richtige Richtung geschraubt! Sie kosten nichts! Ich habe das schon elf Leuten gesagt, und jeder hat gefragt, wo der Haken ist. Es gibt keinen! Doch, bei drei Armen, aber der gehört da hin!", "do": ["set:fremd_kenta", "ruf:6", "xp:80"], "a": [
			{"t": "Du bist weit gekommen, Kenta.", "zu": "fremd_weit"}]},
		"fremd_weit": {"t": "Neunzehn Stunden mit dem Boot! Mir war die ganze Zeit schlecht! Es war großartig! Hier, den habe ich für dich gemacht. Er macht nichts Besonderes. Er sieht nur gut aus.", "do": ["gib:schrott:3", "gib:muenze:1"], "a": [{"t": "Er ist perfekt.", "zu": ""}]},
		"fremd2": {"t": "Noch vierundachtzig Arme! Eine Frau hat ihren alten danebengelegt und ihm auf Wiedersehen gesagt.", "a": [{"t": "Und der Arm?", "zu": "fremd_arm"}, {"t": "Weitermachen!", "zu": ""}]},
		"fremd_arm": {"t": "Hat gewunken. Ich sage ja, die sind nett.", "a": [{"t": "Bis bald, Kenta.", "zu": ""}]}},
	"noura": {
		"fremd": {"t": "Wir sind hundertsechzig. Wir waren zweihundert. Als der Himmel bei uns aufging, standen wir vor dem Hotel, und die Tür war zu. Samira hat uns hier Zelte gegeben, zwischen den Schnüren. Man darf nirgends hintreten, aber man darf bleiben.", "do": ["set:fremd_noura"], "a": [
			{"t": "Ich hätte die Tür öffnen müssen.", "zu": "fremd_tuer"}, {"t": "Was braucht ihr?", "zu": "fremd_braucht"}, {"t": "(Weitergehen.)", "zu": ""}]},
		"fremd_tuer": {"t": "Ja.", "a": [{"t": "Was braucht ihr jetzt?", "zu": "fremd_braucht"}]},
		"fremd_braucht": {"t": "Wasser. Verbände. Und dass jemand die Namen aufschreibt, bevor wir sie durcheinanderbringen.", "a": [
			{"t": "Vier Flaschen Filterwasser.", "wenn": ["hat:wasser:4"], "zu": "fremd_dank", "do": ["nimm:wasser:4"]},
			{"t": "Drei Nanoverbände.", "wenn": ["hat:tang:3"], "zu": "fremd_dank", "do": ["nimm:tang:3"]},
			{"t": "Sag mir die Namen. Ich schreibe sie auf. Alle vierzig.", "zu": "fremd_namen"},
			{"t": "Ich sehe, was ich tun kann.", "zu": ""}]},
		"fremd_dank": {"t": "Das hilft. Es hilft heute. Morgen ist morgen.", "do": ["set:noura_hilfe", "xp:120", "ruf:6"], "a": [{"t": "(Sich dazusetzen.)", "zu": ""}]},
		"fremd_namen": {"t": "Es dauert bis zum Abend. Bei einem Namen musst du nachfragen, wie man ihn schreibt, und sie lacht zum ersten Mal, weil es keiner je gewusst hat. Die Sphinx hört zu. Später sagt sie die Namen noch einmal auf, in der richtigen Reihenfolge.", "do": ["set:noura_hilfe", "xp:200", "ruf:8"], "a": [{"t": "Ich behalte die Liste.", "zu": ""}]},
		"fremd2": {"t": "Hundertsechzig. Heute Nacht ist keiner dazugekommen und keiner gegangen. Das ist ein guter Tag.", "a": [{"t": "Was braucht ihr?", "wenn": ["!noura_hilfe"], "zu": "fremd_braucht"}, {"t": "Bis bald, Noura.", "zu": ""}]}}}
const LADEN := {"yunus_fern": [["leucht", 20], ["bolzen", 16], ["naegel", 60], ["pistole2", 1], ["beil2", 1]]}
