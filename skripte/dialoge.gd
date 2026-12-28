extends Node
## Dialoge als Daten.
## Knoten: "t" Text, "do" Wirkungen beim Betreten, "a" Antworten.
## Antwort: "t" Text, "zu" Zielknoten ("" = Ende), "wenn" Bedingungen, "probe" [Fertigkeit/Attribut, Wert], "do" Wirkungen.
## Bedingungen: "flagge", "!flagge", "hat:ding:zahl", "geld:zahl", "quest:id:stufe" (genau)
## Wirkungen: "set:x", "gib:ding:zahl", "nimm:ding:zahl", "geld:+n", "xp:n", "quest:id:stufe", "laden:x", "heile",
##            "kampf:gruppe", "beitritt", "austritt", "ende:x", "weg:marke", "ruhe", "fert:id:n", "ton:x"

func start_knoten(id: String) -> String:
	var S := Spiel
	if (Reise.D.has(id) or Spree.D.has(id)) and not Daten.START.has(id): return "erst"
	if id in S.team and id != "kira": return "mit"
	if id == "station" and not S.station_frei(Daten.heimat(S.ort)): return "gewalt"
	if id == "station": return "erst" if S.f(Daten.heimat(S.ort) + "_bereit") else "warnung"
	if id == "kira" and S.kapitel == 2: return "welt" if S.f("begleiter") else "welt_wartet"
	var heim := Daten.heimat(S.ort)
	if S.kapitel == 2 and Folgen.D.has(id) and Daten.GAST.get(S.ort, {}).values().any(func(g): return g[0] == id) and S.quest(heim) >= 0 and not _zuhause(id): return "fremd2" if S.f("fremd_" + id.trim_suffix("_gast").replace("bootsfrau", "bote")) else "fremd"
	if Folgen.NACH.has(id) and _zuhause(id) and S.quest(heim) == 9 and not S.f("nach_" + id): return "nach2" if S.f(heim + "_zu") else ("nach0" if S.f(heim + "_bereit") else "nach1")
	for r in Daten.START.get(id, []):
		if S.pruefe(r[0]): return r[1]
	match id:
		"hatice", "bolle", "zange", "linh", "krause", "horcher": return "wieder" if S.f(id + "_getroffen") else "erst"
		"kira":
			if S.f("begleiter"): return "unterwegs"
			if S.f("juno_frei"): return "dank"
			return "wieder" if S.f("kira_getroffen") else "erst"
		"stulle":
			if S.f("dieb_geloest"): return "danach"
			return "wieder" if S.f("stulle_getroffen") else "erst"
		"milo":
			if S.f("blume"): return "danach"
			if S.quest("stromdieb") == 2: return "spur"
			return "erst"
		"edda":
			if S.quest("kuppel") == 9: return "danach" if S.f("edda_belohnt") else "fertig"
			return "wieder" if S.f("edda_getroffen") else "erst"
		"vesna":
			if S.f("vesna_freund"): return "freund"
			if S.f("juno_frei"): return "danach"
			return "wieder" if S.f("vesna_getroffen") else "erst"
		"juno":
			if S.ort == "oberbaum": return "kaefig"
			return "heim" if S.f("juno_code") else "heim_erst"
	return "erst"

## Gespraeche mit denen, die mitreisen, und die Einladungen dazu
func _begleiter() -> void:
	for i in ["zehn", "pip"]:
		var z: bool = i == "zehn"
		D[i]["mit"] = {"t": "ICH BIN HINTER IHNEN. ICH SCHAUE MICH UM. BEIDES GLEICHZEITIG." if z else "Der Hofstaat ist vollzählig. Wohin des Wegs?", "a": [
			{"t": "Was hältst du von {stadt}?", "zu": "mit_lage"}, {"t": "Wie geht es dir?", "zu": "mit_nah"},
			{"t": "Du kannst nach Hause gehen, wenn du willst.", "zu": "mit_heim"}, {"t": "Nichts. Weiter.", "zu": ""}]}
		D[i]["mit_lage"] = {"t": "@lage", "a": [{"t": "Weiter.", "zu": "mit"}]}
		D[i]["mit_nah"] = {"t": "@nah", "a": [{"t": "Gut zu wissen.", "zu": "mit"}]}
		D[i]["mit_heim"] = {"t": "NACH HAUSE. DAS KLINGT, ALS HÄTTE ICH EINS. SIE FINDEN MICH IN TOKIO, AM WASSER." if z else "Zurück nach London, zu meinen Fischen. Falls Sie es sich anders überlegen: Klopfen kostet nichts. Neuerdings.", "a": [
			{"t": "Bis bald.", "zu": "", "do": ["austritt:" + i]}, {"t": "Nein, bleib.", "zu": "mit"}]}
	var frage := {"t": "Willst du mehr sehen als dieses Wasser? Im Kormoran ist Platz.", "zu": "komm"}
	for k in ["danach", "grab"]: D.zehn[k] = D.zehn[k].duplicate(true); D.zehn[k].a.insert(0, frage.merged({"wenn": ["zehn_frei"]}))
	D.zehn["komm"] = {"t": "MEHR. ALS. DIESES. (Er sieht den Anleger entlang, bis dorthin, wo er aufhört.) MUSS ICH DORT AUF ETWAS WARTEN?", "a": [{"t": "Auf gar nichts.", "zu": "komm2"}, {"t": "Bleib ruhig noch.", "zu": ""}]}
	D.zehn["komm2"] = {"t": "DANN KOMME ICH. BITTE GEHEN SIE VOR. ICH MÖCHTE EINMAL HINTER JEMANDEM HERGEHEN, DER ZURÜCKSCHAUT.", "do": ["beitritt:zehn"], "a": [{"t": "(Zurückschauen.)", "zu": ""}]}
	D.pip["danach"] = D.pip["danach"].duplicate(true); D.pip["danach"].a.insert(0, {"t": "Majestät, im Kormoran wäre noch ein Thron frei.", "zu": "komm"})
	D.pip["komm"] = {"t": "Ein Thron! … Es ist ein Klappsitz, oder? Sagen Sie nichts. Ein König ohne Reich ist ein Tourist, und ich wollte immer Tourist werden. Ich hole meinen Hut. Ach, ich habe ihn auf.", "do": ["beitritt:pip"], "a": [{"t": "Willkommen an Bord.", "zu": ""}]}
	for k in ["welt", "welt_wartet"]: D.kira[k] = D.kira[k].duplicate(true); D.kira[k].a.insert(1, {"t": "Wie geht es dir?", "zu": "nah"})
	D.kira["nah"] = {"t": "@nah", "a": [{"t": "Gut zu wissen.", "zu": ""}]}

## Gehoert die Person in die Stadt, in der du gerade bist?
func _zuhause(id: String) -> bool:
	return Daten.stadt(Spiel.ort).get("FIGUREN", {}).has(id)

func _init() -> void:
	for o in Daten.STAEDTE:
		for i in Daten.STAEDTE[o].D: D[i] = Daten.STAEDTE[o].D[i].duplicate()
	for i in Alexander.D: D[i] = Alexander.D[i]
	for i in Nacht.D: D[i] = Nacht.D[i]
	for i in Reise.D: D[i] = Reise.D[i]
	for i in Spree.D: D[i] = Spree.D[i]
	for m in [Akt2.D, Akt3.D, Akt4.D, Crew.D]: for i in m: D[i] = m[i].duplicate()
	for i in Haus.D: D.get_or_add(i, {}); D[i] = D[i].merged(Haus.D[i])
	for i in Haus.STUEHLE: D[i].merge(Haus.STUEHLE[i])
	var dazu: Array = [Eigenart.DAZU, Alexander.FRAGEN, Nacht.FRAGEN, Akt2.FRAGEN, Akt3.FRAGEN, Akt4.FRAGEN, Crew.FRAGEN, Genau.FRAGEN]
	for o in Daten.STAEDTE: dazu.append(Daten.STAEDTE[o].get("FRAGEN", {}))
	for q: Dictionary in dazu: for i in q: # Antworten fuer besondere Figuren und aus dem Umland, vor der letzten ("Gehen") eingesetzt
		var z: Dictionary = q[i]; D[i] = D[i].duplicate(true); D[i].merge(z.neu)
		for k in z.an:
			if not D[i].has(k): push_error("Knoten fehlt: %s/%s" % [i, k]); continue
			for a in z.an[k]: D[i][k].a.insert(maxi(0, D[i][k].a.size() - 1), a)
	for i in Folgen.D: D.get_or_add(i, {}).merge(Folgen.D[i])
	_begleiter()
	for i in Folgen.NACH: # nach dem Hebel redet jeder zuerst darueber
		for k in 3: D[i]["nach%d" % k] = {"t": Folgen.NACH[i][k], "do": ["set:nach_" + i, "xp:30"], "a": [{"t": ["Dann war es das wert.", "Es tut mir leid.", "Vielleicht ein andermal."][k], "zu": "@"}]}

var D := {
"station": {
	"gewalt": {"t": "Das Pult ist gesperrt, und in {stadt} hilft dir keiner mehr dabei. Du weißt, warum. Es bleibt die Klappe an der Seite. Dahinter liegt Starkstrom, und davor liegt ein Paar Handschuhe, in dem noch jemand war.", "a": [
		{"t": "Die Klappe aufhebeln und so lange Kabel ziehen, bis der Hebel nachgibt. (ein ganzer Tag, −30 Lebenspunkte)", "zu": "gewalt2"},
		{"t": "Es muss einen anderen Weg geben.", "zu": ""}]},
	"gewalt2": {"t": "Zweimal kommst du auf dem Boden wieder zu dir. Beim dritten Mal steht das Pult offen, und deine Finger riechen verbrannt. Draußen haben sie das Licht flackern sehen. Niemand ist gekommen, um nachzusehen.", "do": ["schaden:30", "zeit:24", "aufbrechen"], "a": [{"t": "Aufstehen.", "zu": "warnung"}]},
	"erst": {"t": "Station {nr}. Unter Glas ein Hebel mit zwei Stellungen: FREI und HALTEN. Neuntausend Drohnen hängen über {stadt} und warten auf ein Wort von dir.", "a": [
		{"t": "Den Himmel über {stadt} freigeben.", "zu": "sicher_auf"},
		{"t": "Den Schirm halten.", "zu": "sicher_zu"},
		{"t": "Noch nicht.", "zu": ""}]},
	"warnung": {"t": "Station {nr}. Ein Hebel, FREI oder HALTEN. Durch das Fenster des Pults siehst du die Stege von {stadt}. Die Leute stehen draußen herum. Niemand hat ihnen gesagt, dass ein Sturm kommen könnte.", "a": [
		{"t": "Den Himmel über {stadt} trotzdem freigeben.", "zu": "sicher_auf"},
		{"t": "Den Schirm halten.", "zu": "sicher_zu"},
		{"t": "Erst jemanden finden, der sie warnt.", "zu": ""}]},
	"sicher_auf": {"t": "Sobald die letzte Station entschieden ist, fällt hier der Schwarm. Danach gibt es kein Zurück.", "a": [
		{"t": "FREI.", "zu": "auf"}, {"t": "Warte.", "zu": "erst"}]},
	"sicher_zu": {"t": "Dann bleibt es über {stadt} grau und kühl und sicher. Danach gibt es kein Zurück.", "a": [
		{"t": "HALTEN.", "zu": "zu"}, {"t": "Warte.", "zu": "erst"}]},
	"auf": {"t": "Der Hebel rastet ein. Weit oben gehen Lichter aus, ein ganzer Streifen. Es bleibt grau: Die Nachbarstationen schieben ihre Drohnen in die Lücke. Noch.", "do": ["station:offen"], "a": [{"t": "Weiter.", "zu": ""}]},
	"zu": {"t": "Der Hebel rastet ein. Irgendwo startet eine neue Drohne, dann noch eine. Über dir wird das Grau ein wenig dichter.", "do": ["station:zu"], "a": [{"t": "Weiter.", "zu": ""}]}},

"bolle": {
	"erst": {"t": "Halt, wer da? … Ach, dit Ding vom Turm. Kann ja loofen! 'tschuldige, is nich bös jemeint. Drei Nächte ham wir dich da oben baumeln sehn, da jewöhnt man sich an eenen. Sag ma, haste den ooch im Auge? Den Zähler?", "do": ["set:bolle_getroffen"], "a": [
		{"t": "Du siehst ihn also auch?", "zu": "zaehler"},
		{"t": "Wie war das, als ich gefallen bin?", "zu": "turm"},
		{"t": "Hast du eine Waffe für mich übrig?", "zu": "waffe"},
		{"t": "Ich muss weiter.", "zu": ""}]},
	"turm": {"t": "Laut. Erst hat's jeblitzt, denn kam dit Zelt runter, rot und weiß wie früher uffm Rummel. Und unten dran hingst du. Die Kinder ham jedacht, der Zirkus kommt. Und keene Minute später jing der Zähler los. Ick sach nur, wat ick jesehn hab.", "do": ["einmal:bolle_turm:xp:20"], "a": [
		{"t": "Ihr glaubt, das war ich?", "zu": "turm2"}, {"t": "Hast du eine Waffe für mich übrig?", "wenn": ["!bolle_waffe"], "zu": "waffe"}, {"t": "Danke, dass du es sagst.", "zu": ""}]},
	"turm2": {"t": "Ick gloob jar nüscht, ick bin die Wache. Aber wennde rauskriegst, wat bei null is, denn fragt nachher ooch keener mehr, wer anjefangen hat.", "a": [{"t": "Guter Rat.", "zu": ""}]},
	"zaehler": {"t": "Unten links im Visier. Kleene weiße Zahlen, die immer weniger werden. Ick hab's Visier abjenommen, da war'n se im andern Oge. Dit is nich normal, oder?", "a": [
		{"t": "Hast du eine Waffe für mich übrig?", "zu": "waffe"},
		{"t": "Nein, das ist nicht normal.", "zu": ""}]},
	"waffe": {"t": "Nimm die Schockstange. Damit triffste übern Feld hinweg, da kommen die Krabben jar nich erst ran. Und wennde schießt, achte uff'n Wind. Der dreht hier jede Runde.", "do": ["einmal:bolle_waffe:gib:haken:1"], "a": [{"t": "Danke, Bolle.", "zu": ""}]},
	"wieder": {"t": "Allet ruhig. Also so ruhig, wie's uff 'nem Ponton mit Nudelbar eben is.", "a": [
		{"t": "Hast du eine Waffe für mich übrig?", "wenn": ["!bolle_waffe"], "zu": "waffe"},
		{"t": "Wie war das, als ich gefallen bin?", "wenn": ["!bolle_turm"], "zu": "turm"},
		{"t": "Was erwartet mich da draußen?", "zu": "rat"},
		{"t": "Halt die Stellung.", "zu": ""}]},
	"rat": {"t": "Am Brandenburger Tor Schrottkrabben. An der Oberbaumbrücke Vesnas Spreehaie, die lassen manchmal mit sich reden. Und am Teufelsberg loofen Drohnen uff drei Beenen rum. Mit denen redet keener. Höchstens per Kabel.", "do": ["set:weiss_quadriga", "set:weiss_oberbaum", "set:weiss_teufelsberg"], "a": [{"t": "Gut zu wissen.", "zu": ""}]}},

"hatice": {
	"erst": {"t": "Du stehst. Gut. Drei Nächte hingst du da oben an einer Strippe, und der halbe Alex hat gewettet, ob sie hält. Hatice Brandt. Ich habe dich abgeschnitten. Jetzt sag mir eins: In der Nacht, in der du vom Himmel gefallen bist, ging in jedem Auge hier ein Zähler an. Ist das deiner?", "do": ["set:hatice_getroffen", "quest:zaehler:1"], "a": [
		{"t": "Nein. Ich sehe ihn auch.", "zu": "nein_"},
		{"t": "Wo bin ich hier?", "zu": "wo"},
		{"t": "Ich war nicht allein. Wo ist meine Crew?", "zu": "crew"}]},
	"nein_": {"t": "Dachte ich mir. Wer so guckt wie du, weiß noch weniger als wir. Dann finden wir es zusammen heraus. Zweihundert Leute, und die Kinder zählen schon mit. Wer schickt uns das, und was passiert bei null?", "a": [
		{"t": "Kann niemand das Signal lesen?", "zu": "code"},
		{"t": "Woher kommt es überhaupt?", "zu": "berg"},
		{"t": "Was springt für mich dabei heraus?", "zu": "lohn"},
		{"t": "Ich finde es heraus.", "zu": "los"}]},
	"wo": {"t": "Berlin. Was davon übrig ist. Das Meer stand sechzig Meter hoch, jetzt geht es zurück, und was auftaucht, wird bewohnt. Wir leben von Kabeln, Algen und schlechter Laune. Und wo kommst du her, so frisch gewaschen?", "a": [
		{"t": "Vom Mars.", "zu": "mars"}, {"t": "Von weit oben.", "zu": "mars"}]},
	"mars": {"t": "Vom Mars. … Vor einer Woche hätte ich gelacht. Da oben hat also die ganze Zeit jemand gewohnt. Achtundvierzig Jahre. Und keiner hat angerufen.", "do": ["set:hatice_mars", "xp:25"], "a": [
		{"t": "Man hat uns gesagt, hier lebt niemand mehr.", "zu": "nein_"}, {"t": "Ich war nicht allein. Wo ist meine Crew?", "wenn": ["quest:crew:0"], "zu": "crew"}]},
	"crew": {"t": "In der Nacht sind mehrere gefallen, das haben alle gesehen. Aber nur du bist hier gelandet. Die anderen sind weitergeflogen, nach allen Seiten, bis man sie nicht mehr sah. Wenn jemand weiß, wohin, dann Juno. Die horcht nachts nach oben.", "do": ["quest:crew:1"], "a": [
		{"t": "Dann brauche ich Juno. Und was ist mit dem Zähler?", "zu": "nein_"}, {"t": "Wo bin ich hier überhaupt?", "wenn": ["!hatice_mars"], "zu": "wo"}]},
	"code": {"t": "Juno Nowak könnte es. Unsere Codeleserin. Vor einer Woche haben Vesnas Spreehaie sie draußen vom Kabel gepflückt und zur Oberbaumbrücke verschleppt. Ihre Schwester Kira läuft seitdem Rillen in den Steg.", "do": ["quest:juno:1"], "a": [
		{"t": "Woher kommt es überhaupt?", "zu": "berg"},
		{"t": "Ich hole Juno zurück.", "zu": "los"}]},
	"berg": {"t": "Aus Westen. Vom Teufelsberg, wenn du mich fragst. Früher haben sie da die halbe Welt abgehört. Heute geht niemand hin, weil die Drohnen auf alles schießen, was keine Kennung sendet. Der alte Krause behauptet, er weiß noch eine. Der behauptet viel.", "do": ["set:weiss_teufelsberg"], "a": [
		{"t": "Kann niemand das Signal lesen?", "zu": "code", "wenn": ["quest:juno:0"]},
		{"t": "Ich finde es heraus.", "zu": "los"}]},
	"lohn": {"t": "Sechzig Watt sofort. Und wenn du mit Antworten zurückkommst, eine Koje in der Kugel, mit Fenster. Man sieht zwar nichts, aber man sieht es von oben.", "do": ["einmal:lohn:geld:60"], "a": [
		{"t": "Kann niemand das Signal lesen?", "zu": "code"},
		{"t": "Abgemacht.", "zu": "los"}]},
	"los": {"t": "Das Boot am Südsteg gehört dir. Morgen. Heute Nacht legt hier keiner ab. Und wunder dich nicht: Die Leute nennen dich die Strippe, weil du an einer hingst. So was wird man in Berlin nicht wieder los. Ich habe den Einschlag erlebt, da war ich sechs. Damals hat auch jemand gezählt.", "do": ["set:akt1", "quest:nacht:1"], "a": [{"t": "Bis morgen.", "zu": ""}]},
	"wieder": {"t": "Und? Was passiert bei null?", "a": [
		{"t": "Der Himmel geht auf. Du musst die Leute in die Kugel holen.", "wenn": ["wissen_himmel", "!evakuiert"], "zu": "himmel"},
		{"t": "Juno ist frei.", "wenn": ["juno_frei", "!juno_gemeldet"], "zu": "juno"},
		{"t": "Kann niemand das Signal lesen?", "wenn": ["quest:juno:0"], "zu": "code"},
		{"t": "Ich war nicht allein. Wo ist meine Crew?", "wenn": ["quest:crew:0"], "zu": "crew"},
		{"t": "Kann ich hier schlafen? (heilt vollständig, 10 Stunden)", "zu": "ruhe"},
		{"t": "Ich arbeite daran.", "zu": ""}]},
	"ruhe": {"t": "Nimm meine Koje. Ich schlafe seit dem Zähler ohnehin nicht.", "do": ["ruhe"], "a": [{"t": "Danke, Hatice.", "zu": ""}]},
	"juno": {"t": "Ich habe sie schon fluchen hören, über drei Kanäle gleichzeitig. Gut gemacht. Hier, achtzig Watt, und keine Widerrede.", "do": ["set:juno_gemeldet", "geld:80", "xp:80"], "a": [
		{"t": "Der Himmel geht auf. Du musst die Leute in die Kugel holen.", "wenn": ["wissen_himmel", "!evakuiert"], "zu": "himmel"},
		{"t": "Gern geschehen.", "zu": ""}]},
	"himmel": {"t": "Auf. Der Himmel. Die meisten hier haben nie eine Sonne gesehen, die denken, das ist ein Lampenhersteller. Wenn ich zweihundert Menschen in eine rostige Kugel sperre und es bleibt grau, war ich die längste Zeit Wartin. Gib mir einen Grund.", "do": ["quest:warnung:1"], "a": [
		{"t": "Hier, das Protokoll von Station 9. Lies die letzten zwölf Jahre.", "wenn": ["hat:protokoll:1"], "zu": "ueberzeugt"},
		{"t": "Juno hat das Signal selbst gelesen. Frag sie.", "wenn": ["juno_heim", "juno_code"], "zu": "ueberzeugt"},
		{"t": "Milo hat eine Sonnenblume. Sie dreht sich zum Himmel.", "wenn": ["blume"], "zu": "blume"},
		{"t": "Lieber hundertmal umsonst umgezogen als einmal verbrannt.", "probe": ["reden", 50], "zu": "ueberzeugt", "nein": "zweifel"},
		{"t": "Ich komme wieder, wenn ich Beweise habe.", "zu": ""}]},
	"zweifel": {"t": "Schöner Satz. Ich brauche aber etwas, das ich den Leuten auf den Tisch legen kann.", "a": [{"t": "Dann bringe ich dir etwas.", "zu": ""}]},
	"blume": {"t": "Eine Sonnenblume. Meine Mutter hatte welche auf dem Balkon, in Marzahn, elfter Stock. Die haben sich immer dahin gedreht, wo die Sonne war. Auch wenn Wolken davor hingen. Verdammt.", "a": [{"t": "Blumen lügen nicht.", "zu": "ueberzeugt"}]},
	"ueberzeugt": {"t": "Gut. Ich gebe Alarm. Bis übermorgen ist jeder in der Kugel, vom Säugling bis zu Opa Krause. Sorg du dafür, dass Zange uns ein Dach aus Spiegeln baut. Sonst sitzen wir in einem Backofen.", "do": ["set:evakuiert", "quest:warnung:9", "xp:150", "ton:glocke"], "a": [{"t": "Ich kümmere mich darum.", "zu": ""}]}},

"zange": {
	"erst": {"t": "Nicht anfassen, das steht unter Strom. Das da auch. Das da ist mein Mittagessen. Zange, angenehm. Ich nehme Dinge auseinander und verkaufe, was übrig bleibt. … Dein Anzug. Hängst du an dem?", "do": ["set:zange_getroffen"], "a": [
		{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:zange"]},
		{"t": "Könntest du den Alex überdachen?", "zu": "dach"},
		{"t": "Ein andermal.", "zu": ""}]},
	"wieder": {"t": "Na, Strippe? Kaufen, verkaufen oder träumen?", "a": [
		{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:zange"]},
		{"t": "Könntest du den Alex überdachen?", "wenn": ["quest:dach:0"], "zu": "dach"},
		{"t": "Hier sind drei Rollen Spiegelfolie.", "wenn": ["quest:dach:1", "hat:folie:3"], "zu": "dicht"},
		{"t": "Zwei Rollen. Wenn wir sie doppelt spannen, reicht das.", "wenn": ["quest:dach:1", "hat:folie:2", "!hat:folie:3"], "probe": ["mechanik", 50], "zu": "dicht2", "nein": "zuwenig"},
		{"t": "Hast du etwas über Startrampen für Drohnen?", "wenn": ["wissen_himmel"], "zu": "rampe"},
		{"t": "Bis später.", "zu": ""}]},
	"dach": {"t": "Überdachen? Gegen was denn, gegen Grau? Na ja, möglich wäre es. Mit Spiegelfolie, drei Rollen, wie sie früher auf Satelliten kam. Am Brandenburger Tor liegt ein Fährwrack, das hatte welche geladen. Vesnas Bande hat eine als Zeltplane.", "do": ["quest:dach:1"], "a": [
		{"t": "Ich bringe dir die Folie.", "zu": "warum"},
		{"t": "Nur so eine Frage.", "zu": ""}]},
	"warum": {"t": "Du meinst das ernst. Hör mal, ich habe an diesem Turm nie etwas Tragendes abgeschraubt. Meine Frau hat mich dafür ausgelacht. Bring mir die Folie, dann lache ich zurück.", "a": [{"t": "Abgemacht.", "zu": ""}]},
	"dicht": {"t": "Drei Rollen! Schau mal, ich kann mich sehen. Ich sehe furchtbar aus. Gib mir zwei Leute und eine Nacht, dann glänzt der Alex wie eine Discokugel.", "do": ["nimm:folie:3", "set:dach_dicht", "quest:dach:9", "xp:160", "geld:60", "gib:tran:1"], "a": [{"t": "Du bist ein guter Mann, Zange.", "zu": ""}]},
	"dicht2": {"t": "Doppelt gespannt, mit Luft dazwischen? Das spart ja eine ganze Rolle. Wer hat dir das beigebracht? Gut, machen wir es so.", "do": ["nimm:folie:2", "set:dach_dicht", "quest:dach:9", "xp:190", "geld:60"], "a": [{"t": "Zu Hause flicken wir alles doppelt.", "zu": ""}]},
	"zuwenig": {"t": "Nett gemeint, aber so, wie du den Spanner hältst, brauche ich danach vier Rollen. Bring mir eine dritte.", "a": [{"t": "Schon gut.", "zu": ""}]},
	"rampe": {"t": "Magnetkatapulte, feine Sache. Wenn die sterben, dann immer an der Spule. Ich habe noch eine liegen, neunzig Watt, weil Kupfer nicht auf Bäumen wächst. Bäume übrigens auch nicht mehr.", "a": [
		{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:zange"]}, {"t": "Ich überlege es mir.", "zu": ""}]}},

"linh": {
	"erst": {"t": "Setz dich, Ärmel hoch. Welcher Arm ist echt? … Beide. Und alle Zähne. So etwas kenne ich nur aus dem Lehrbuch. Voss, Implantatärztin. Ich behandle Aschelunge, lose Buchsen und schlechte Entscheidungen, das Letzte nur gegen Aufpreis.", "do": ["set:linh_getroffen"], "a": [
		{"t": "Was ist Aschelunge?", "zu": "rauschen"},
		{"t": "Flick mich zusammen. (15 Watt)", "wenn": ["geld:15"], "zu": "geflickt"},
		{"t": "Was hast du auf Lager?", "zu": "", "do": ["laden:linh"]},
		{"t": "Setz mir ein Implantat ein. Oder nimm eins heraus.", "zu": "", "do": ["einbau:linh"]},
		{"t": "Was macht Sonnenlicht mit Menschen?", "zu": "licht"},
		{"t": "Auf Wiedersehen.", "zu": ""}]},
	"wieder": {"t": "Wer blutet, und in welcher Farbe?", "a": [
		{"t": "Ich. (15 Watt)", "wenn": ["geld:15"], "zu": "geflickt"},
		{"t": "Was hast du auf Lager?", "zu": "", "do": ["laden:linh"]},
		{"t": "Setz mir ein Implantat ein. Oder nimm eins heraus.", "zu": "", "do": ["einbau:linh"]},
		{"t": "Was macht Sonnenlicht mit Menschen?", "wenn": ["!licht"], "zu": "licht"},
		{"t": "Was ist Aschelunge?", "wenn": ["!rauschen_bekannt"], "zu": "rauschen"},
		{"t": "Kannst du mir etwas beibringen?", "wenn": ["!gelernt"], "zu": "lehre"},
		{"t": "Niemand. Bis dann.", "zu": ""}]},
	"rauschen": {"t": "Das, was hier jeder hat. Mit dem Regen kommen Fäden herunter, silbern, feiner als ein Haar. Man atmet sie ein, sie wachsen, man hustet, und mit Glück wird man fünfzig. Nachts, neben einem Kabel, hörst du sie summen. Die Leute sagen dazu: das Rauschen.", "do": ["set:rauschen_bekannt", "xp:25"], "a": [
		{"t": "Woher kommen die Fäden?", "zu": "faeden"}, {"t": "Und ich?", "zu": "rein"}]},
	"faeden": {"t": "Von oben. Mehr weiß keiner. Ich habe sie unter dem Mikroskop gehabt. Asche wächst nicht, das hier schon. Irgendwer hat sich dabei etwas gedacht. Ich wüsste gern, wer.", "a": [{"t": "Und ich? Habe ich es auch?", "zu": "rein"}]},
	"rein": {"t": "(Sie hält dir ein Glas vor den Mund und wartet.) Nichts. Kein einziger Faden. Deine Lunge ist das sauberste Zimmer der Stadt. Kragen zu, wenn es regnet, nur Gefiltertes trinken, nicht beißen lassen. Und erzähl keinem, was du wert bist.", "do": ["einmal:linh_rein:gib:wasser:2"], "a": [{"t": "Danke, Doktor.", "zu": "wieder"}]},
	"geflickt": {"t": "Halt still. So. Die Naht leuchtet noch zwei Tage nach, das ist normal. Hübsch ist es auch.", "do": ["geld:-15", "heile"], "a": [{"t": "Danke, Doktor.", "zu": ""}]},
	"licht": {"t": "In kleinen Dosen macht es glücklich. In großen macht es Blasen. Unsere Haut hat achtundvierzig Jahre Pause gehabt, die müsste das neu lernen. Und jedes zweite Auge in dieser Stadt ist auf Dämmerung kalibriert. Ein klarer Mittag, und die Hälfte der Leute steht blind auf dem Steg.", "do": ["set:licht", "xp:25"], "a": [{"t": "Also langsam. Oder unter einem Dach.", "zu": ""}]},
	"lehre": {"t": "Zeig mir deine Hände. Ruhig genug. Komm, ich zeige dir, wie man einen Nanoverband setzt, der nicht beim ersten Husten abfällt.", "do": ["set:gelernt", "fert:heilen:12", "gib:tang:2"], "a": [{"t": "Das merke ich mir.", "zu": ""}]}},

"kira": {
	"welt": {"t": "Ich bin hinter dir. Der Kormoran ist vertäut. Was gibt es?", "a": [
		{"t": "Was hältst du von {stadt}?", "zu": "welt_lage"},
		{"t": "Bleib beim Boot.", "zu": "welt_bleib"}, {"t": "Nichts. Weiter.", "zu": ""}]},
	"welt_lage": {"t": "@kira", "a": [{"t": "Weiter.", "zu": ""}]},
	"welt_bleib": {"t": "Einer muss ja aufpassen, dass niemand die Propeller klaut. Ruf, wenn es kracht.", "do": ["austritt"], "a": [{"t": "Bis gleich.", "zu": ""}]},
	"welt_wartet": {"t": "Propeller: noch da. Ich: gelangweilt. Und bei dir?", "a": [
		{"t": "Komm mit.", "zu": "welt_mit"}, {"t": "Was hältst du von {stadt}?", "zu": "welt_lage"}, {"t": "Alles gut.", "zu": ""}]},
	"welt_mit": {"t": "Du redest, ich ziele. Wie immer.", "do": ["beitritt"], "a": [{"t": "Los geht's.", "zu": ""}]},
	"erst": {"t": "Wenn du übers Wetter reden willst: grau. Sonst noch was? Meine Schwester sitzt an der Oberbaumbrücke in einem Käfig, und Hatice sagt, ich soll warten. Ich bin schlecht im Warten.", "do": ["set:kira_getroffen", "quest:juno:1"], "a": [
		{"t": "Dann komm mit. Wir holen sie zurück.", "zu": "mit"},
		{"t": "Was wollen die von Juno?", "zu": "warum"},
		{"t": "Hatice hat recht. Warte hier.", "zu": "sauer"}]},
	"warum": {"t": "Codes soll sie knacken. Vesna glaubt, unter der Stadt liegen noch Tresore mit Strom drin. Die Frau hat Hunger und eine glühende Axt, das ist keine gute Mischung.", "a": [
		{"t": "Komm mit. Wir holen sie zurück.", "zu": "mit"}, {"t": "Ich überlege mir etwas.", "zu": ""}]},
	"sauer": {"t": "Das hat mein Vater auch immer gesagt. Er wartet jetzt am Brandenburger Tor, unter einem Kabelrest.", "do": ["set:weiss_quadriga"], "a": [{"t": "Tut mir leid.", "zu": ""}]},
	"mit": {"t": "Endlich jemand, der Sätze zu Ende denkt. Die Harpune ist geladen. Du redest, ich ziele.", "do": ["beitritt", "xp:30"], "a": [{"t": "Los geht's.", "zu": ""}]},
	"wieder": {"t": "Und? Reden wir noch oder fahren wir?", "a": [
		{"t": "Wir fahren. Komm mit.", "zu": "mit"}, {"t": "Noch nicht.", "zu": ""}]},
	"unterwegs": {"t": "Ich bin hinter dir. Was gibt es?", "a": [
		{"t": "Was hältst du von der Lage?", "zu": "lage"},
		{"t": "Warte am Alex auf mich.", "zu": "warte"}, {"t": "Nichts. Weiter.", "zu": ""}]},
	"lage": {"t": "Zu viel Wasser, zu wenig Licht. Aber besser hier draußen als auf dem Steg stehen und Zahlen angucken.", "a": [{"t": "Weiter.", "zu": ""}]},
	"warte": {"t": "Du weißt, was ich vom Warten halte. Na gut. Ich bin am Steg.", "do": ["austritt"], "a": [{"t": "Bis dann.", "zu": ""}]},
	"dank": {"t": "Juno schnarcht wieder zwei Container weiter, auf allen Kanälen. Das ist das schönste Störgeräusch der Stadt. Ich schulde dir etwas.", "a": [
		{"t": "Dann komm mit zum Teufelsberg.", "zu": "mit"}, {"t": "Schon gut.", "zu": ""}]}},

"stulle": {
	"erst": {"t": "Finger weg vom Regler! Entschuldige. Ich halte hier eine ganze Stadt am Leuchten, vierhundert Kilowattstunden am Tag. Und jede Nacht fehlen zehn. Jemand saugt uns das Licht ab.", "do": ["set:stulle_getroffen"], "a": [
		{"t": "Ich sehe mich mal um.", "zu": "auftrag"},
		{"t": "Nicht mein Problem.", "zu": ""}]},
	"auftrag": {"t": "Wirklich? Schau dir die Klemmen vorn am Generator an, meine Augen sind dafür zu billig. Fünfzig Watt, wenn du mir einen Namen bringst.", "do": ["quest:stromdieb:1"], "a": [{"t": "Ich finde ihn.", "zu": ""}]},
	"wieder": {"t": "Hast du den Dieb?", "a": [
		{"t": "Ich sehe mich mal um.", "wenn": ["quest:stromdieb:0"], "zu": "auftrag"},
		{"t": "Es war Milo. Er hält damit eine Sonnenblume am Leben.", "wenn": ["quest:stromdieb:3"], "zu": "verrat"},
		{"t": "Dein Generator kriecht nachts, wenn das Kupfer abkühlt. Ich habe die Klemme nachgezogen.", "wenn": ["quest:stromdieb:3"], "probe": ["reden", 40], "zu": "luege", "nein": "luege_nein"},
		{"t": "Ich zahle den Strom. Frag nicht weiter. (30 Watt)", "wenn": ["quest:stromdieb:3", "geld:30"], "zu": "gezahlt"},
		{"t": "Noch nicht.", "zu": ""}]},
	"verrat": {"t": "Milo? Für eine Blume? Der Junge schrubbt jetzt einen Monat lang Kontakte, das macht den Kopf klar. Und die Lampe kommt weg. Hier, dein Geld.", "do": ["geld:50", "xp:60", "quest:stromdieb:9", "set:dieb_geloest", "set:milo_verraten"], "a": [{"t": "Sei nicht zu hart zu ihm.", "zu": ""}]},
	"luege": {"t": "Die Klemme! Und ich beschuldige den halben Alex. Peinlich. Hier sind deine fünfzig, und bitte erzähl das nicht Hatice.", "do": ["geld:50", "xp:110", "quest:stromdieb:9", "set:dieb_geloest"], "a": [{"t": "Kein Wort.", "zu": ""}]},
	"luege_nein": {"t": "Die Klemme habe ich gestern selbst geprüft. Du deckst jemanden. Sag mir den Namen, oder bezahl den Strom.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
	"gezahlt": {"t": "Du deckst jemanden. Na gut. Dreißig Watt sind dreißig Watt, und wer so etwas tut, hat wohl einen Grund.", "do": ["geld:-30", "xp:120", "quest:stromdieb:9", "set:dieb_geloest"], "a": [{"t": "Hat er.", "zu": ""}]},
	"danach": {"t": "Vierhundert Kilowattstunden, und keine zu wenig. Hier, geht aufs Haus.", "do": ["einmal:stulle_schluck:gib:wasser:1"], "a": [{"t": "Zum Wohl.", "zu": ""}]}},

"milo": {
	"erst": {"t": "Bist du die Strippe? Die echte, vom Turm? Gibt es da, wo du herkommst, Hunde?", "a": [
		{"t": "Nein. Aber wir haben Bohnen.", "zu": "hunde"}, {"t": "Ich muss weiter.", "zu": ""}]},
	"hunde": {"t": "Bohnen sind keine Hunde. … Hast du schon mal was gesehen, das von allein wächst? Ohne dass einer daran dreht?", "a": [
		{"t": "Schimmel.", "zu": "bild"}, {"t": "Bei uns wächst schon lange nichts mehr von allein.", "zu": "bild"}]},
	"bild": {"t": "Das zählt nicht. Ich kenne was, das ist gelb. Aber das ist geheim.", "a": [{"t": "Dann behalte es für dich.", "zu": ""}]},
	"spur": {"t": "Was guckst du so? Ich war gar nicht am Generator. Das waren andere Hände. Größere.", "a": [
		{"t": "Das Kabel hängt auf Kniehöhe, Milo. Wofür brauchst du den Strom?", "zu": "blume"},
		{"t": "Ich verrate nichts. Marsehrenwort.", "probe": ["stimme", 5], "zu": "blume2", "nein": "blume"}]},
	"blume": {"t": "Nicht sagen! Sie heißt Frieda. Sie ist eine Sonnenblume, aus einem Samen von der Kuppel. Ich hab ihr eine Lampe gebaut. Aber seit ein paar Tagen guckt sie die Lampe gar nicht mehr an. Sie guckt nach oben. Da ist doch nichts!", "do": ["set:weiss_kuppel", "set:blume", "quest:stromdieb:3", "xp:60"], "a": [{"t": "Vielleicht ist da doch etwas, Milo.", "zu": ""}]},
	"blume2": {"t": "Ehrlich? Sie heißt Frieda, sie ist eine Sonnenblume. Ich hab ihr eine Lampe gebaut, aber seit ein paar Tagen guckt sie lieber in den Himmel. Hier, das hab ich beim Buddeln nach Erde gefunden. Für dich, weil du dichthältst.", "do": ["set:blume", "quest:stromdieb:3", "xp:90", "geld:20"], "a": [{"t": "Marsehrenwort, Milo.", "zu": ""}]},
	"danach": {"t": "Frieda ist heute so groß wie mein Arm! Der echte!", "a": [
		{"t": "Hier, Filterwasser für sie. (1 Flasche)", "wenn": ["hat:wasser:1", "!gegossen"], "zu": "danke"}, {"t": "Pass gut auf sie auf.", "zu": ""}]},
	"danke": {"t": "Das gute! Du bist jetzt ihr Zweitliebster.", "do": ["nimm:wasser:1", "set:gegossen", "xp:30"], "a": [{"t": "Eine Ehre.", "zu": ""}]}},

"krause": {
	"erst": {"t": "Vorn einsteigen, bitte. Kleener Scherz. Krause, letzter Busfahrer Berlins, Linie Hundert, bis zur Endstation. Die kam dann schneller als jedacht. Wenn du 'ne Jeschichte willst, kostet dit 'nen Klarsaft. Der Gelenke wegen.", "do": ["set:krause_getroffen"], "a": [
		{"t": "Hier, ein Klarsaft.", "wenn": ["hat:tran:1"], "zu": "losung", "do": ["nimm:tran:1"]},
		{"t": "Sie lassen doch keinen Fahrgast ohne Ansage aussteigen.", "probe": ["reden", 40], "zu": "losung", "nein": "nichts"},
		{"t": "Wie war das damals, beim Einschlag?", "zu": "damals"},
		{"t": "Gute Fahrt, Opa Krause.", "zu": ""}]},
	"wieder": {"t": "Ah, die Strippe. Fahrscheine hab ick keene mehr, aber Zeit.", "a": [
		{"t": "Hier, ein Klarsaft.", "wenn": ["hat:tran:1", "!losung"], "zu": "losung", "do": ["nimm:tran:1"]},
		{"t": "Sie lassen doch keinen Fahrgast ohne Ansage aussteigen.", "wenn": ["!losung"], "probe": ["reden", 40], "zu": "losung", "nein": "nichts"},
		{"t": "Wie war das damals, beim Einschlag?", "zu": "damals"},
		{"t": "Bis bald, Opa Krause.", "zu": ""}]},
	"nichts": {"t": "Hübsch versucht. Klarsaft.", "a": [{"t": "Ich besorge welchen.", "zu": ""}]},
	"damals": {"t": "Et wurde hell. Mitten in der Nacht, unten am Horizont. Dann drei Tage nüscht. Dann kam dit Wasser die Straße runter, janz langsam, als hätt et 'nen Fahrplan. Und oben jing dit Licht aus. Aber ick sag dir wat: Nach zehn Jahren war's wieder heller. Und dann, zack, wieder zu. Dit war nich die Natur.", "do": ["einmal:damals:xp:25"], "a": [{"t": "Das merke ich mir.", "zu": ""}]},
	"losung": {"t": "Na jut. Ick hab die Techniker immer hochjefahren zum Teufelsberg, Sonderfahrt, nachts. Am Tor musste ick wat sagen, damit die Drohnen Ruhe jeben: »Nächster Halt Morgenrot«. Hat immer jeklappt.", "do": ["set:losung", "xp:70"], "a": [{"t": "Nächster Halt Morgenrot. Danke, Opa Krause.", "zu": ""}]}},

"frau": {"erst": {"t": "Ich habe mir die Uhr aus dem Auge löschen lassen. Jetzt höre ich sie.", "a": [{"t": "Schönen Tag noch.", "zu": ""}]}},
"mann": {"erst": {"t": "Unter uns liegt eine ganze U-Bahn-Station. Manchmal gehen da unten noch die Lichter an.", "a": [{"t": "Dann bleib lieber oben.", "zu": ""}]}},
"gaertner": {"erst": {"t": "Nicht auf die Radieschen treten. Das sind die Hälfte aller Radieschen der Welt.", "a": [{"t": "Und die andere Hälfte?", "zu": "zwei"}]},
	"zwei": {"t": "Liegt daneben.", "a": [{"t": "Verstehe.", "zu": ""}]}},

"edda": {
	"erst": {"t": "Schuhe abklopfen, bitte. Willkommen in der Kuppel. Früher haben sie hier über das Volk geredet, heute ernähren wir es. Edda Falk. Du kommst wegen der Drohnen, hoffe ich.", "do": ["set:edda_getroffen"], "a": [
		{"t": "Welche Drohnen?", "zu": "drohnen"},
		{"t": "Was wächst hier alles?", "zu": "garten"},
		{"t": "Was hast du zu verkaufen?", "zu": "", "do": ["laden:edda"]},
		{"t": "Ich sehe mich nur um.", "zu": ""}]},
	"wieder": {"t": "Die Tomaten sind nervös. Ich auch.", "a": [
		{"t": "Was ist mit den Drohnen?", "zu": "drohnen", "wenn": ["quest:kuppel:0"]},
		{"t": "Was wächst hier alles?", "zu": "garten"},
		{"t": "Ich brauche eine Handvoll lebende Erde.", "wenn": ["quest:erde:1"], "zu": "erde_nein"},
		{"t": "Was hast du zu verkaufen?", "zu": "", "do": ["laden:edda"]},
		{"t": "Bis später.", "zu": ""}]},
	"erde_nein": {"t": "Erde verschenke ich nicht, solange mir drei Drohnen den Dünger wegschießen. Das hier ist alles, was wir haben. Hilf mir mit der Plattform, dann reden wir über eine Handvoll.", "do": ["quest:kuppel:1"], "a": [{"t": "Das ist fair.", "zu": ""}]},
	"erde": {"t": "Die schwarze? Die habe ich zwanzig Jahre gefüttert wie ein Haustier. Wofür? … Für Kinder, die noch nie welche gerochen haben. (Sie sagt eine Weile nichts. Dann gräbt sie mit beiden Händen.) Da. Zwei Würmer sind auch drin. Der dicke heißt Norbert.", "do": ["gib:erde:1", "quest:erde:9", "xp:120"], "a": [{"t": "Ich passe auf Norbert auf.", "zu": ""}]},
	"drohnen": {"t": "Drei Stück, vom Teufelsberg. Seit der Zähler läuft, hocken sie auf unserer Landeplattform und schießen auf jeden, der näher kommt. Ohne Plattform kein Dünger, ohne Dünger keine Kuppel. Mach sie kaputt. Oder schalte sie ab, sie hängen an unserem Laderegler, vorn bei den Solarpaneelen.", "do": ["quest:kuppel:1"], "a": [
		{"t": "Ich kümmere mich darum.", "zu": ""},
		{"t": "Was wächst hier alles?", "zu": "garten"}]},
	"garten": {"t": "Alles, was unter violetten Lampen nicht eingeht. Und jetzt kommt das Seltsame: Vor zwölf Jahren ist uns eine Lampenreihe ausgefallen, und die Pflanzen darunter sind trotzdem gewachsen. Langsam, blass, aber sie wachsen. Da oben kommt mehr durch, als durchkommen dürfte.", "do": ["einmal:garten:xp:30"], "a": [
		{"t": "Was ist mit den Drohnen?", "zu": "drohnen", "wenn": ["quest:kuppel:0"]},
		{"t": "Behalte das im Auge.", "zu": ""}]},
	"fertig": {"t": "Es ist so still, dass ich die Bohnen klettern höre. Danke. Hier, eine Rolle Spiegelfolie, damit haben wir früher Licht gespart. Und sechzig Watt. Und wenn du Hunger hast, nimm dir ein Radieschen. Eins.", "do": ["set:edda_belohnt", "gib:folie:1", "geld:60", "xp:120"], "a": [{"t": "Eins. Verstanden.", "zu": ""}]},
	"danach": {"t": "Falls da oben je das Licht angeht: Wir haben die Samen. Alle, die noch übrig sind.", "a": [
		{"t": "Ich brauche eine Handvoll lebende Erde.", "wenn": ["quest:erde:1"], "zu": "erde"},
		{"t": "Was hast du zu verkaufen?", "zu": "", "do": ["laden:edda"]}, {"t": "Gut zu wissen, Edda.", "zu": ""}]}},

"regler": {
	"erst": {"t": "Der Laderegler der Kuppel. Drei Verbraucher hängen dran, die hier nichts verloren haben.", "a": [
		{"t": "Die Drohnen über das Kabel abschalten.", "wenn": ["quest:kuppel:1"], "probe": ["hacken", 40], "zu": "aus", "nein": "nein"},
		{"t": "Finger weg.", "zu": ""}]},
	"aus": {"t": "Du schickst ihnen ein Update, das keines ist. Drei Ringe flackern, dann sind sie dunkel.", "do": ["set:kuppel_aus", "quest:kuppel:9", "xp:130", "ton:boje"], "a": [{"t": "Gute Nacht.", "zu": ""}]},
	"nein": {"t": "Zugriff verweigert. Eine der Drohnen dreht den Kopf in deine Richtung.", "a": [{"t": "Schnell zurücktreten.", "zu": ""}]}},

"wache": {
	"erst": {"t": "Stehen bleiben, du Glühbirne. Dich sieht man ja bis Spandau. Die Brücke gehört Vesna. Wer rüber will, zahlt vierzig Watt oder hat einen verdammt guten Grund.", "do": ["set:wache_gesprochen"], "a": [
		{"t": "Hier sind vierzig Watt.", "wenn": ["geld:40"], "zu": "rein", "do": ["geld:-40"]},
		{"t": "Ich weiß, was der Zähler bedeutet. Willst du Vesna erklären, warum sie es zuletzt erfährt?", "probe": ["reden", 40], "zu": "rein2", "nein": "nein"},
		{"t": "Dein Visier meldet einen Softwarefehler. Halt still.", "probe": ["hacken", 45], "zu": "rein3", "nein": "nein"},
		{"t": "Mein Grund steht unter Strom. (Kampf)", "zu": "", "do": ["kampf:haie"]},
		{"t": "Ich gehe wieder.", "zu": ""}]},
	"rein": {"t": "Geht doch. Vesna sitzt unten auf dem Ponton am Feuer. Fass nichts an, sonst fassen wir dich an.", "do": ["set:bruecke_frei"], "a": [{"t": "Verstanden.", "zu": ""}]},
	"rein2": {"t": "Der Zähler? Du weißt, was der... Rein mit dir. Und sag ihr, ich habe dich sofort durchgelassen.", "do": ["set:bruecke_frei", "xp:50"], "a": [{"t": "Sofort. Klar.", "zu": ""}]},
	"rein3": {"t": "Oh. Ich sehe Katzen. Überall kleine Katzen. Geh durch, geh durch, ich muss die zählen.", "do": ["set:bruecke_frei", "xp:60"], "a": [{"t": "Nicht streicheln.", "zu": ""}]},
	"nein": {"t": "Guter Versuch. Vierzig Watt.", "a": [
		{"t": "Na gut, hier.", "wenn": ["geld:40"], "zu": "rein", "do": ["geld:-40"]}, {"t": "Ich komme wieder.", "zu": ""}]}},

"vesna": {
	"erst": {"t": "Sieh an, die Strippe. Fällt vom Himmel, und kaum steht sie, will sie etwas. Rührend. Du hast genau so lange Zeit, wie meine Nudeln kochen.", "do": ["set:vesna_getroffen"], "a": [
		{"t": "Ich will die Codeleserin.", "zu": "juno"},
		{"t": "Warum überfällst du den Alex?", "zu": "warum"},
		{"t": "Deine Nudeln sind fertig. (Kampf)", "zu": "", "do": ["kampf:haie"]}]},
	"wieder": {"t": "Die Nudeln sind kalt. Also?", "a": [
		{"t": "Reden wir über die Codeleserin.", "zu": "juno"}, {"t": "Es reicht. (Kampf)", "zu": "", "do": ["kampf:haie"]}, {"t": "Nichts.", "zu": ""}]},
	"warum": {"t": "Weil der Alex einen Generator hat und wir Batterien lutschen. Ich habe vierzehn Leute mit Implantaten und Strom für neun. Weißt du, was passiert, wenn ein Kunstherz leer läuft? Rechne selbst.", "a": [
		{"t": "Reden wir über die Codeleserin.", "zu": "juno"}]},
	"juno": {"t": "Die kleine Nowak? Sie knackt Codes für mich, bis sie einen Tresor findet. Hundertzwanzig Watt, und sie gehört dir. Oder du nimmst es mit mir auf, nur wir zwei. Meine Leute halten sich raus, da bin ich altmodisch.", "a": [
		{"t": "Hundertzwanzig Watt. Hier.", "wenn": ["geld:120"], "zu": "frei", "do": ["geld:-120"]},
		{"t": "Bei null geht der Himmel auf, und Sturm kommt. Deine Brücke steht mitten im Wind.", "wenn": ["wissen_himmel"], "probe": ["reden", 45], "zu": "buendnis", "nein": "glaubt_nicht"},
		{"t": "Lass sie gehen, und ich sorge dafür, dass ihr ein Kabel vom Alex bekommt. Strom für alle vierzehn.", "probe": ["reden", 60], "zu": "handel", "nein": "glaubt_nicht"},
		{"t": "Nur wir zwei. (Duell)", "zu": "", "do": ["kampf:duell"]},
		{"t": "Ich überlege es mir.", "zu": ""}]},
	"glaubt_nicht": {"t": "Hübsche Worte. Kann man die laden?", "a": [
		{"t": "Reden wir weiter.", "zu": "juno"}, {"t": "Ich gehe.", "zu": ""}]},
	"frei": {"t": "Gezählt und gestimmt. Käfig auf! Nimm sie mit, sie summt ohnehin die ganze Nacht.", "do": ["set:juno_frei", "quest:juno:9", "xp:120"], "a": [{"t": "Bis dann, Vesna.", "zu": ""}]},
	"handel": {"t": "Strom für alle vierzehn. Das hat noch keiner angeboten, die meisten bieten mir eine Zelle an, und zwar keine geladene. Nimm die Kleine mit. Aber wenn du lügst, finde ich dich. Das ist nicht schwer. Du leuchtest.", "do": ["set:juno_frei", "set:vesna_freund", "quest:juno:9", "xp:200"], "a": [{"t": "Du hast mein Wort.", "zu": ""}]},
	"buendnis": {"t": "Mitten im Wind. Daran hast du gedacht, und ich habe einen Zaun gebaut. Gut. Nimm die Codeleserin. Wenn es so weit ist, bringe ich meine Leute in eure Kugel, und wehe, da steht einer mit Schockstange am Steg.", "do": ["set:juno_frei", "set:vesna_freund", "quest:juno:9", "xp:220"], "a": [{"t": "Da steht nur Bolle. Der ist harmlos.", "zu": ""}]},
	"danach": {"t": "Du hast, was du wolltest. Geh, bevor ich es bereue.", "a": [{"t": "Schon weg.", "zu": ""}]},
	"freund": {"t": "Mein Wort steht. Nimm dir die Folie, wenn du sie brauchst. Und Nudeln.", "a": [{"t": "Danke, Vesna.", "zu": ""}]}},

"juno": {
	"kaefig": {"t": "Psst. Schickt dich Hatice? Das Schloss ist Schrott, aber laut. Oder du redest mit Vesna, sie ist nicht ganz so schlimm, wie sie tut.", "a": [
		{"t": "Du bist frei. Der Käfig ist offen.", "wenn": ["juno_frei"], "zu": "code"},
		{"t": "Ich hacke das Schloss. Leise.", "wenn": ["!juno_frei"], "probe": ["hacken", 45], "zu": "geknackt", "nein": "laut"},
		{"t": "Was bedeutet der Zähler?", "wenn": ["!juno_code", "!juno_frei"], "zu": "code_teil"},
		{"t": "Halte durch.", "wenn": ["!juno_frei"], "zu": ""}]},
	"laut": {"t": "Falscher Port. Und jetzt piept es. Lass es, bevor die Wache herschaut.", "a": [{"t": "Mir fällt etwas ein.", "zu": ""}]},
	"geknackt": {"t": "Ha! Drei Tage habe ich mit einer Gabel daran gearbeitet. Ich klettere hinten übers Geländer, Vesna zählt erst abends durch.", "do": ["set:juno_frei", "quest:juno:9", "xp:190"], "a": [{"t": "Was bedeutet der Zähler?", "zu": "code"}]},
	"code_teil": {"t": "Hol mich hier raus, dann übersetze ich es dir. Das ist kein Geiz, das ist Motivation.", "a": [{"t": "Verstanden.", "zu": ""}]},
	"code": {"t": "Ich habe jede Nacht mitgeschrieben. Unter den Zahlen liegt ein zweites Signal, ganz alt, ganz sauber. Es heißt: SCHIRM ENDE. Und es kommt vom Teufelsberg. Hier, den Chip habe ich Vesnas Leuten geklaut, da steht eine Neun drauf. Und die Drohnen hören auf »Nächster Halt Morgenrot«. Frag mich nicht, warum.", "do": ["set:juno_code", "set:losung", "set:juno_heim", "gib:chip:1", "quest:zaehler:2", "weg:juno", "xp:60"], "a": [{"t": "Geh nach Hause. Ich fahre zum Teufelsberg.", "zu": ""}]},
	"heim_erst": {"t": "Bin wieder da. Der Alex riecht noch genauso.", "a": [{"t": "Was bedeutet der Zähler?", "zu": "code"}]},
	"crew": {"t": "Elf Stimmen auf einmal, das war ein Durcheinander wie in der Nudelbar. Dann hat jede Kapsel eine andere Richtung genommen. Ich habe zehn Kurven auf Papier. Gib mir Zeit und einen Bleistift, dann mache ich daraus zehn Orte. Deine war übrigens die, die geflucht hat.", "do": ["quest:crew:1", "set:juno_crew", "xp:40"], "a": [{"t": "Nimm dir alle Bleistifte, die du brauchst.", "zu": ""}]},
	"heim": {"t": "Ich halte die Leitung frei. Wenn du oben jemanden brauchst, der den Schwarm Stück für Stück herunterzählt: Ich sitze am Netz.", "a": [{"t": "Hast du die anderen gehört, in der Nacht, als wir gefallen sind?", "wenn": ["!juno_crew"], "zu": "crew"}, {"t": "Gut zu wissen, Juno.", "zu": ""}]}},

"horcher": {
	"erst": {"t": "Kennung erkannt. Besuch. Nach siebzehntausend Tagen Besuch. Verzeih die Stimme, sie ist aus einem Aufzug. Ich bin der Horcher. Die anderen acht liegen hinter dem Turm.", "do": ["set:horcher_getroffen"], "a": [
		{"t": "Ich komme vom Mars.", "zu": "mars"},
		{"t": "Warum zählst du in unseren Augen?", "zu": "warum"},
		{"t": "Was ist der Schirm?", "zu": "schirm"}]},
	"mars": {"t": "Vom Mars. … Zwölf Jahre lang habe ich jede Nacht zu euch hinaufgefunkt, bis der Schirm zu dicht war. Hier lebt noch jemand, bitte kommen. Es kam nie etwas zurück. Ich habe mir gesagt, die Antenne steht schief. Stand sie schief?", "do": ["set:horcher_mars", "xp:40"], "a": [
		{"t": "Ja. Sie stand schief.", "zu": "schief"}, {"t": "Uns hat man gesagt, es sei still gewesen.", "zu": "still"}]},
	"schief": {"t": "Danke. Das war sehr freundlich gelogen. Ich habe sie viertausendmal nachgemessen.", "a": [{"t": "Warum zählst du in unseren Augen?", "zu": "warum"}, {"t": "Ist der Zähler unsere Schuld?", "zu": "schuld"}]},
	"still": {"t": "Still. … Viertausend Nächte. Dann hat dort oben jemand sehr gute Ohren und einen sehr schlechten Schlaf. Nun ja. Du bist ja jetzt da.", "do": ["set:mars_verdacht"], "a": [{"t": "Warum zählst du in unseren Augen?", "zu": "warum"}, {"t": "Ist der Zähler unsere Schuld?", "zu": "schuld"}]},
	"schuld": {"t": "Er stand auf acht Jahren. Dann seid ihr hindurchgefallen, genau an der dünnsten Stelle, und er stand auf sieben Tagen. Schuld ist ein großes Wort. Ihr habt geklingelt, und die Tür ist aus den Angeln gefallen.", "do": ["set:wissen_schuld", "xp:40"], "a": [{"t": "Was ist der Schirm?", "zu": "schirm"}, {"t": "Wo sind die anderen Kapseln?", "wenn": ["!kapseln_gehoert"], "zu": "kapseln"}]},
	"kapseln": {"t": "Eure Steuerung hat das Einzige angepeilt, was hier unten noch sendet, und das bin ich. Eine kam zu mir, das bist du. Die anderen sind weitergeflogen. Auf meinem Pult gab es immer zehn Lampen, die nur leuchten. Seit jener Nacht blinken sie. Ich weiß nicht, was das heißt. Ich glaube, du schon.", "do": ["set:kapseln_gehoert", "quest:crew:1", "xp:40"], "a": [{"t": "Sie leben.", "zu": "wieder"}]},
	"wieder": {"t": "Der Schwarm hält noch. Hast du dich entschieden, Strippe?", "a": [
		{"t": "Reden wir über den Himmel. Alle sind gewarnt.", "wenn": ["evakuiert"], "zu": "wahl"},
		{"t": "Reden wir über den Himmel. Es ist niemand mehr da, den man warnen könnte.", "wenn": ["hatice_tot", "!evakuiert"], "zu": "wahl"},
		{"t": "Reden wir über den Himmel. Am Alex hört mir niemand mehr zu. Dafür habe ich gesorgt.", "wenn": ["zorn:alex", "!hatice_tot", "!evakuiert"], "zu": "wahl"},
		{"t": "Schalte den Schirm ab. Jetzt.", "wenn": ["!evakuiert", "!hatice_tot", "!zorn:alex"], "zu": "erst_warnen"},
		{"t": "Kannst du mir das Protokoll geben?", "wenn": ["!hat:protokoll:1"], "zu": "buch"},
		{"t": "Ich komme vom Mars.", "wenn": ["!horcher_mars"], "zu": "mars"},
		{"t": "Ist der Zähler unsere Schuld?", "wenn": ["horcher_mars", "!wissen_schuld"], "zu": "schuld"},
		{"t": "Wo sind die anderen Kapseln?", "wenn": ["!kapseln_gehoert"], "zu": "kapseln"},
		{"t": "Noch nicht.", "zu": ""}]},
	"warum": {"t": "Damit ihr es wisst. Ich hatte nur diesen einen Kanal. Ein Zähler ist nicht sehr höflich, aber jeder versteht ihn.", "a": [{"t": "Was ist der Schirm?", "zu": "schirm"}]},
	"schirm": {"t": "Der Meteorit hat die Ozonschicht zerrissen. Als die Asche nach zehn Jahren sank, hätte die Sonne alles verbrannt, was noch lebte. Also haben wir die Asche oben gehalten. Hunderttausend Drohnen, ein Schirm um die Welt. Bis das Ozon wieder da ist. Es ist wieder da. Seit zwölf Jahren. Und in ein paar Stunden fällt mir der Schwarm einfach herunter.", "do": ["set:wissen_himmel", "quest:zaehler:3", "quest:warnung:1", "xp:150"], "a": [
		{"t": "Du hast uns zwölf Jahre im Dunkeln gelassen?", "zu": "menschen"},
		{"t": "Reden wir über den Himmel.", "wenn": ["evakuiert"], "zu": "wahl"},
		{"t": "Dann schalte ihn ab. Jetzt.", "wenn": ["!evakuiert"], "zu": "erst_warnen"}]},
	"erst_warnen": {"t": "Nein. Zweihundert Leute stehen am Alex draußen und wissen von nichts. Ich habe einmal auf einen Knopf gedrückt, ohne vorher zu fragen. Geh zu eurer Wartin. Wenn alle unter einem Dach sind, reden wir weiter.", "do": ["quest:warnung:1", "einmal:buch:gib:protokoll:1"], "a": [
		{"t": "Ich warne sie und komme zurück.", "zu": ""}, {"t": "Du hast uns zwölf Jahre im Dunkeln gelassen?", "zu": "menschen"}]},
	"menschen": {"t": "Ja. Ich hatte Angst, dass ich mich verrechnet habe. Acht Leute haben mir vertraut, und ich konnte niemanden mehr fragen. Hier, das Protokoll. Zeig es denen, die dir nicht glauben. Und komm zurück, bevor der Zähler auf null steht.", "do": ["einmal:buch:gib:protokoll:1"], "a": [
		{"t": "Reden wir gleich über den Himmel.", "wenn": ["evakuiert"], "zu": "wahl"}, {"t": "Ich warne sie und komme zurück.", "zu": ""}]},
	"buch": {"t": "Nimm es. Ich kenne es auswendig. Es ist kein gutes Buch.", "do": ["einmal:buch:gib:protokoll:1"], "a": [{"t": "Danke.", "zu": ""}, {"t": "Reden wir über den Himmel.", "wenn": ["evakuiert"], "zu": "wahl"}]},
	"wahl": {"t": "Es gibt nur wenige Wege, und jeder kostet etwas. Sag mir, was du willst. Danach gibt es kein Zurück.", "a": [
		{"t": "Schalte den Schirm ab. Sie sollen die Sonne sehen.", "zu": "sicher_auf"},
		{"t": "Wir öffnen ihn langsam. Juno zählt am Netz mit, ich steuere den Schwarm.", "wenn": ["juno_heim"], "probe": ["hacken", 45], "zu": "sicher_langsam", "nein": "langsam_nein"},
		{"t": "Wir halten ihn oben. Hier ist eine Startspule.", "wenn": ["hat:spule:1"], "probe": ["mechanik", 45], "zu": "sicher_zu", "nein": "spule_nein"},
		{"t": "Du entscheidest hier gar nichts mehr. (Kampf)", "zu": "", "do": ["kampf:horcher"]},
		{"t": "Ich brauche noch Zeit.", "zu": ""}]},
	"langsam_nein": {"t": "Hunderttausend Drohnen verzeihen keinen Tippfehler. Lern erst mehr über das Hacken.", "a": [{"t": "Dann anders.", "zu": "wahl"}]},
	"spule_nein": {"t": "Die Spule ist gut. Deine Verkabelung würde uns beide grillen. Lern erst mehr über Technik.", "a": [{"t": "Dann anders.", "zu": "wahl"}]},
	"sicher_auf": {"t": "Alle auf einmal. Morgen früh ist der Himmel offen, und davor kommt der Sturm. Bist du sicher?", "a": [{"t": "Ja. Schalte ihn ab.", "zu": "", "do": ["ende:auf"]}, {"t": "Warte.", "zu": "wahl"}]},
	"sicher_langsam": {"t": "Tausend Drohnen am Tag. Hundert Tage Dämmerung, dann Morgen. Daran hat in achtundvierzig Jahren keiner gedacht. Ich auch nicht. Bist du sicher?", "a": [{"t": "Ja. Tausend am Tag.", "zu": "", "do": ["ende:langsam"]}, {"t": "Warte.", "zu": "wahl"}]},
	"sicher_zu": {"t": "Dann bleibt alles, wie es ist. Grau und sicher und kalt. Bist du sicher?", "a": [{"t": "Ja. Der Himmel bleibt zu.", "zu": "", "do": ["nimm:spule:1", "ende:zu"]}, {"t": "Warte.", "zu": "wahl"}]}},

"pult": {
	"erst": {"t": "Das Steuerpult des Schirms. Drei Monitore, einer zeigt den Himmel von oben. Er ist weiß.", "a": [
		{"t": "Die Wachdrohnen abschalten.", "wenn": ["!losung", "!drohnen_aus"], "probe": ["hacken", 45], "zu": "aus", "nein": "nein"},
		{"t": "Den Schirm sofort abschalten.", "wenn": ["horcher_tot"], "zu": "", "do": ["ende:auf"]},
		{"t": "Langsam öffnen, mit Juno am Netz.", "wenn": ["horcher_tot", "juno_heim"], "probe": ["hacken", 50], "zu": "langsam", "nein": "nein"},
		{"t": "Die Spule einsetzen und den Schirm oben halten.", "wenn": ["horcher_tot", "hat:spule:1"], "probe": ["mechanik", 50], "zu": "zu", "nein": "nein"},
		{"t": "Finger weg.", "zu": ""}]},
	"aus": {"t": "Ein Klacken, dann gehen draußen drei Ringe aus.", "do": ["set:drohnen_aus", "xp:120"], "a": [{"t": "Gute Nacht.", "zu": ""}]},
	"nein": {"t": "Das Pult brummt dich an. Du verstehst zu wenig davon.", "a": [{"t": "Zurücktreten.", "zu": ""}]},
	"langsam": {"t": "Junos Stimme knackt aus dem Lautsprecher: »Bereit, wenn du es bist.«", "a": [{"t": "Tausend am Tag.", "zu": "", "do": ["ende:langsam"]}, {"t": "Noch nicht.", "zu": ""}]},
	"zu": {"t": "Die Spule rastet ein. Irgendwo über dir startet summend die nächste Drohne.", "a": [{"t": "Den Schirm oben halten.", "zu": "", "do": ["nimm:spule:1", "ende:zu"]}, {"t": "Noch nicht.", "zu": ""}]}},
}

## Schlussbilder: [Ort, Sonne 0..1, Text]
func schluss(art: String) -> Array:
	var S := Spiel
	var r: Array = []
	var hell := art != "zu"
	var hatice: bool = S.f("hatice_tot"); var zange: bool = S.f("zange_tot"); var linh: bool = S.f("linh_tot"); var edda: bool = S.f("edda_tot"); var bolle: bool = S.f("bolle_tot")
	match art:
		"auf": r.append(["teufelsberg", .75, "Der Schwarm fällt. Hunderttausend Lichter, eine ganze Nacht lang, wie Regen aus Sternen. Dann kommt der Sturm. Und dann, um zehn nach sieben, etwas, das niemand mehr kannte: ein Schatten."])
		"spaet": r.append(["teufelsberg", .8, "Der Zähler steht auf null. Du bist noch unterwegs, als die ersten Drohnen ins Wasser schlagen. Der Himmel hat nicht auf dich gewartet."])
		"langsam": r.append(["teufelsberg", .4, ("Tausend Drohnen am Tag. Juno zählt am Netz mit, der Horcher gibt frei, und abends sagt jemand »Gute Nacht« zu ihm. Er braucht eine Weile, bis er antwortet." if not S.f("horcher_tot") else "Tausend Drohnen am Tag. Juno zählt am Netz mit, und du sitzt allein am Pult, neben einem leeren Anzug.")])
		"zu": r.append(["teufelsberg", 0.0, "Die Startrampe läuft wieder. Jede Nacht steigen neue Drohnen auf, und die Asche bleibt, wo sie ist. In den Augen der Stadt erlischt der Zähler. Die meisten feiern."])
	if hell and art != "langsam":
		if S.f("evakuiert") and S.f("dach_dicht"):
			r.append(["alex", .95, "Der Alex übersteht den Sturm in der Kugel. Als %s die Tür aufmacht, hängt darüber ein Dach aus Spiegeln, und tausend kleine Sonnen laufen über das Wasser. %s" % ["jemand" if hatice else "Hatice", "Zange hätte das gern gesehen." if zange else "Zange lacht, bis er weint."]])
		elif S.f("evakuiert"):
			r.append(["alex", .9, "In der Kugel wird es heiß wie in einem Ofen. Sie tränken Decken, Zelte, Hemden und hängen alles nach draußen. Am Abend kommen sie heraus, rot im Gesicht und vollzählig."])
		elif S.f("dach_dicht"):
			r.append(["alex", .9, "Das Spiegeldach hält das Licht ab, aber nicht den Sturm. Niemand war gewarnt. Die Pontons, die übrig sind, reichen für die, die übrig sind."])
		else:
			r.append(["alex", 1.0, "Niemand hatte den Alex gewarnt. Erst kommt der Sturm, dann das Licht. Wer es überlebt, erzählt später von beidem nur mit geschlossenen Augen."])
	elif art == "langsam":
		r.append(["alex", .5, "Hundert Tage lang wird es jeden Morgen ein wenig heller. " + ("Kinder verkaufen Schatten. " if linh else "Dr. Voss verteilt Brillen, Kinder verkaufen Schatten. ") + ("Unter Zanges Spiegeldach eröffnet die erste Sonnenbar der Stadt." if S.f("dach_dicht") else ("Jemand spannt Decken über die Stege." if zange else "Zange spannt Decken über die Stege und nennt es Architektur."))])
	else:
		r.append(["alex", 0.0, "Am Alex summt der Generator, die Nudelbar dampft, das Neon brennt. Es ist warm genug, wenn man zusammenrückt. Niemand fragt mehr, was darüber ist."])
	if S.f("vesna_freund"):
		r.append(["oberbaum", .7 if hell else 0.0, "Vesna hält Wort. Vierzehn Spreehaie stehen am Steg, und %s, ohne zu fragen. " % ("man lässt sie herein" if bolle else "Bolle lässt sie herein") + ("Seitdem hat der Alex die beste Bootsmannschaft der Spree." if hell else "Seitdem reicht der Strom für alle, wenn auch nur knapp.")])
	elif S.f("haie_tot"):
		r.append(["oberbaum", .7 if hell else 0.0, "An der Oberbaumbrücke brennt keine Tonne mehr. Das Neon flackert noch ein paar Nächte, dann geht es aus."])
	else:
		r.append(["oberbaum", .8 if hell else 0.0, "Die Oberbaumbrücke steht mitten im Wind. Von den Spreehaien findet man später nur ein Schild, das im Wasser leuchtet." if art in ["auf", "spaet"] else "Vesna und ihre Leute ziehen weiter. Manchmal fehlt nachts eine Batterie, und niemand fragt nach."])
	if S.quest("kuppel") == 9:
		r.append(["kuppel", .85 if hell else 0.0, ("Jemand schaltet in der Kuppel die violetten Lampen aus. Edda fehlt, und niemand weiß mehr, welcher Samen wohin gehört." if edda else "Edda schaltet die violetten Lampen aus, eine nach der anderen. Die Tomaten merken es nicht einmal.") if hell else ("In der Kuppel brennt weiter violettes Licht. Die Beete werden kleiner, seit Edda fehlt." if edda else "In der Kuppel brennt weiter violettes Licht. Edda sortiert die Samen und schreibt auf jede Tüte: später.")])
	if S.f("blume"):
		var h := "Milo stellt Frieda auf den höchsten Container. Sie braucht keine Lampe mehr. Am Nachmittag wirft sie einen Schatten, und Milo malt ihn mit Kreide nach." if hell else "Frieda schaut weiter nach oben, jeden Tag. Milo schaut manchmal mit."
		if S.f("milo_verraten"): h = "Milo redet lange nicht mit dir. " + ("Dann steht eines Morgens eine Sonnenblume vor deiner Koje, in einer alten Konservendose." if hell else "Seine Lampe steht jetzt bei Stulle, im Regal.")
		r.append(["alex", .9 if hell else 0.0, h])
	for e in Alexander.NACHKLANG + Nacht.NACHKLANG + Akt2.NACHKLANG + Akt3.NACHKLANG + Akt4.NACHKLANG:
		var satz: String = e[1] if hell else e[2]
		if S.pruefe(e[0]) and satz != "" and not Nachlass.nennt_tote(satz): r.append(["alex", .9 if hell else 0.0, satz])
	if S.morde() > 0:
		r.append(["alex", .6 if hell else 0.0, "Wenn dein Boot am Steg auftaucht, werden die Gespräche leise und die Türen zu. Es gab %s, und jeder kennt die Namen." % ("einen Toten durch deine Hand" if S.morde() == 1 else "%d Tote durch deine Hand" % S.morde())])
	r.append(["quadriga", 1.0 if hell else 0.0, "Man nennt dich weiterhin die Strippe. " + ("Nachts suchst du zwischen den Sternen einen rötlichen Punkt, und zum ersten Mal, seit du hier bist, findest du ihn. Und am Horizont sind andere Städte zu sehen, zum ersten Mal seit achtundvierzig Jahren." if hell else "Wenn nachts eine Drohne aufsteigt, schaust du ihr nach. Du weißt, was dahinter liegt: ein leeres Schiff, das auf elf Leute wartet, und noch viel weiter hinten ein rötlicher Punkt.")])
	return r


func vorspann_berlin() -> Array:
	return [
		["tiefhall", 0.0, "Du bist unter Stein geboren. Tiefhall liegt in einer Lavaröhre auf dem Mars, zweitausendvierhundert Menschen, jedes Glas Wasser ist gezählt. An die Decke hat vor langer Zeit jemand Wolken gemalt. Die Alten sagen, sie seien gut getroffen."],
		["tiefhall", 0.0, "2049 schlug ein Meteorit auf der Erde ein. Elf Tage lang kamen noch Funksprüche, dann keiner mehr. »Die Erde schläft«, lernt man hier in der Schule. Achtundvierzig Jahre lang hat niemand versucht, sie zu wecken."],
		["tiefhall", 0.0, "Aber die Gärten sterben. Die Erde in den Kisten der Gründer ist so oft gesiebt, gewaschen und gezählt worden, dass nichts mehr darin lebt. Was Tiefhall fehlt, ist Dreck. Echter, lebendiger Dreck."],
		["schwarm", 0.0, "Also fliegen elf Leute los, um eine Handvoll davon zu holen. Drei Schiffe: Kranich, Schwalbe, Storch. Vögel, die in Tiefhall nie jemand gesehen hat. Deine Nichte Tove wollte wissen, ob Regen laut ist. Du hast versprochen, es ihr zu sagen."],
		["schwarm", 0.0, "Kurz über den Wolken gehen Lichter an. Tausende, in Reih und Glied. »Asche hat keine Lichter«, sagt jemand im Funk. Dann zerbricht der Kranich, dann die Schwalbe, und elf Kapseln fallen in elf Richtungen."],
		["alex", 0.0, "Drei Nächte hängst du an einem einzigen Seil über dem Alexanderplatz. Unter dir liegt Berlin: Dächer, Kabel, ein Rest Meer. Und seit der Nacht, in der du gefallen bist, läuft in jedem Auge, das ein Implantat hat, derselbe Zähler rückwärts."],
		["alex", 0.0, "Am vierten Morgen schneidet dich jemand ab. Du liegst im Schlamm, und es regnet dir ins Gesicht. Ja, Tove. Er ist laut."]]

## Vorspann zu Kapitel 2, je nach Ausgang in Berlin
func vorspann_welt() -> Array:
	var offen: bool = Spiel.f("berlin_offen")
	return [
		["teufelsberg", 0.0, "Drei Tage nach dem Morgen ist der Himmel über Berlin wieder zu. Der Teufelsberg war Station 9. Es gibt elf davon, und die zehn anderen haben ihre Drohnen einfach in die Lücke geschoben." if offen else "Der Teufelsberg war Station 9. Auf dem Pult leuchten zehn weitere Lampen, die niemand beachtet hat. Neben jeder steht der Name einer Stadt. Und jede Nacht flackert eine davon."],
		["alex", 0.0, "Zange kennt jemanden, der jemanden kennt, der ein Flugboot hat. Es heißt Kormoran, ist älter als der Einschlag und fliegt zwei Meter über den Wellen, wenn man es nicht beleidigt."],
		["quadriga", 0.0, "New York, London, Paris, Istanbul, Kairo, Dubai, Mumbai, Shanghai, Tokio, Rio. In jeder dieser Städte steht ein Pult. Und irgendwo da draußen sind zehn Kapseln heruntergekommen, mit zehn Leuten, die du beim Vornamen nennst. Ob es hell wird auf der Welt, entscheidet sich nicht an einem Ort. Es entscheidet sich an allen."]]

func schluss_welt() -> Array:
	var S := Spiel; var n: int = S.offene() if Haus.wirksam() else 0; var r: Array = []; var hell := .9 if n >= 8 else (.45 if n >= 4 else 0.0)
	r.append_array(Haus.anfang(S.offene(), hell))
	if not Haus.wirksam(): pass
	elif n >= 8 or S.f("haus_langsam"): pass
	elif n >= 4: r.append(["teufelsberg", .4, "%d von elf Stationen lassen los, die anderen halten fest. Der Himmel reißt auf wie ein altes Segel: hier ein Loch, dort ein Fetzen, und jeden Tag woanders." % n])
	else: r.append(["teufelsberg", 0.0, "Nur %s von elf Stationen lässt los. Die übrigen schließen die Lücken, ehe jemand nach oben sehen kann. Der Himmel bleibt, wie er ist." % ("eine" if n == 1 else ("keine" if n == 0 else str(n))) if n != 2 and n != 3 else "Nur %d von elf Stationen lassen los. Die übrigen schließen die Lücken, ehe jemand nach oben sehen kann. Der Himmel bleibt, wie er ist." % n])
	for o: String in Daten.REIHE:
		var c: Dictionary = Daten.STAEDTE[o].SCHLUSS; var auf: bool = S.f(o + "_offen") and n >= 4
		r.append([o, hell if auf else 0.0, Haus.LANGSAM[o] if auf and S.f("haus_langsam") else c[("bereit" if S.f(o + "_bereit") else "offen") if auf else "zu"]])
		var mehr: Array = []
		for l in ["EPILOG", "NACHKLANG"]: for e in Daten.STAEDTE[o].get(l, []):
			if S.pruefe(e[0]) and not Nachlass.nennt_tote(e[1]): mehr.append(e[1]); break
		for e in Crew.ENDE: if e[2] == o and S.pruefe(e[0]): mehr.append(e[1])
		if not mehr.is_empty(): r.append([o, hell * .8 if auf else 0.0, " ".join(mehr)])
	r.append_array(Haus.crew(hell))
	if S.morde() > 0 or Daten.REIHE.any(func(o): return Daten.STAEDTE[o].FIGUREN.keys().any(func(i): return S.f(i + "_tot"))):
		r.append(["quadriga", hell * .6, "An manchen Stegen legt der Kormoran nicht mehr an. Dort kennt man deinen Namen, aber man sagt ihn leise."])
	var bett: Array = []
	if S.f("zehn_vertraut") or "zehn" in S.team: bett.append("Nummer zehn steigt als Letzter aus dem Kormoran. »HIER WAR ICH NOCH NIE«, sagt er, und es klingt wie das Schönste, was man über einen Ort sagen kann.")
	if S.f("pip_zoll"): bett.append("In der Londoner Tube bekommen dreihundert Leute einen Umschlag. Darin sind zwanzig Jahre Zoll und ein Zettel: Morgen. Pip.")
	elif S.f("pip_vertraut") or "pip" in S.team: bett.append("Pip Marlow lässt sich von jedem, der ihn sehen will, die Hand schütteln. Kostenlos. Es ist die längste Schlange, die er je hatte.")
	if S.f("reise_funk"): bett.append("Und irgendwo im Süden fragt eine Stimme auf Kanal 16 nicht mehr, ob jemand da ist. Sie sagt nur noch: Guten Abend.")
	if not bett.is_empty(): r.append(["oberbaum", hell * .7, " ".join(bett)])
	var kira: bool = not S.f("kira_tot") and not S.f("kira_feind")
	if not S.f("flug_du") and not S.f("haus_leitung"): r.append(["alex", hell, ("Der Kormoran setzt in Berlin auf, mit dem letzten Tropfen. Am Steg stehen alle, die laufen können. " if S.f("berlin_offen") or n >= 4 else "Der Kormoran setzt in Berlin auf, im Nebel, mit dem letzten Tropfen. ") + ("Kira springt als Erste an Land und behauptet, es sei langweilig gewesen. " if kira else "") + ("Zwischen den Städten hängen jetzt Leitungen, und wer an einem Ende spricht, den hört man am anderen lachen. Nachts sieht man wieder Sterne. Einer davon ist rötlich." if n >= 4 else "Zwischen den Städten hängen jetzt Leitungen. Es ist dunkel, aber niemand sitzt mehr allein darin. Auch du nicht.")])
	r.append_array(Haus.schluss(hell))
	return r
