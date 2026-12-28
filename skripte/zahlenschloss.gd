class_name Zahlenschloss extends Fenster
## Ein Safe mit drei Ziffern. Die Zahl steht irgendwo in der Naehe, man muss nur hinsehen.
var karte: Karte
var m: Dictionary
var ziel := ""
var z := [0, 0, 0]
var _l: Array = []
var _t: Label
var falsch := 0

static func neu(h: Node, k: Karte, moebel: Dictionary) -> Zahlenschloss:
	var f := Zahlenschloss.new(); f.haupt = h; f.karte = k; f.m = moebel; f.ziel = Beute.zahl(k, moebel.nr); f.baue("Safe", Vector2(560, 0))
	f._t = Stil.text("Drei Ringe, drei Ziffern. Wer so etwas einbaut, schreibt sich die Zahl irgendwo auf.", 22, Stil.SALZ, Stil.schrift, true); f.inhalt.add_child(f._t)
	var hb := HBoxContainer.new(); hb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_theme_constant_override("separation", 22); f.inhalt.add_child(hb)
	for i in 3:
		var v := VBoxContainer.new(); hb.add_child(v); var auf := Stil.knopf("▲", f.dreh.bind(i, 1), 24); var ab := Stil.knopf("▼", f.dreh.bind(i, -1), 24)
		var l := Stil.text("0", 74, Stil.SENF, Stil.schwer); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.custom_minimum_size.x = 96; f._l.append(l); for c in [auf, l, ab]: v.add_child(c)
	for n: String in Spiel.notizen: if n.begins_with("zahl_%s_" % k.ort) and str(m_nr(n)) == str(moebel.nr): f.inhalt.add_child(Stil.text("Notiert: " + Spiel.notizen[n], 20, Stil.WASSER, Stil.schrift, true))
	f.inhalt.add_child(Stil.knopf("Am Griff ziehen", f.zieh, 26)); return f

static func m_nr(n: String) -> String: return n.get_slice("_", n.get_slice_count("_") - 1)

func dreh(i: int, d: int) -> void:
	z[i] = posmod(z[i] + d, 10); _l[i].text = str(z[i]); Ton.fx("klick", -10)

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode >= KEY_0 and e.keycode <= KEY_9: z = [z[1], z[2], e.keycode - KEY_0]; for i in 3: _l[i].text = str(z[i])
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ENTER: zieh()

func zieh() -> void:
	if "%d%d%d" % z == ziel:
		Ton.fx("schloss_auf"); Spiel.gib_xp(60); var a := Beute.akte(karte, m, true); a["safe_auf"] = true; haupt.schliesse(); Blick.oeffne_versteck(karte, m); return
	falsch += 1; Ton.fx("schloss_zu"); _t.text = ["Es klackt. Es klackt sehr höflich nein.", "Nein.", "Der Griff bewegt sich kein Stück. Vielleicht steht die Zahl irgendwo hier im Haus."][mini(falsch - 1, 2)]
