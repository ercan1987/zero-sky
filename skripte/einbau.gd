class_name Einbau extends Fenster
## Bei der Aerztin: Implantate einsetzen lassen und wieder herausnehmen lassen
var _v: HBoxContainer

static func neu(h: Node, wer: String) -> Einbau:
	var f := Einbau.new(); f.haupt = h; f.baue("Bei %s" % Daten.FIGUREN[wer].n, Vector2(1360, 680)); f._v = HBoxContainer.new(); f._v.add_theme_constant_override("separation", 24); f.inhalt.add_child(f._v); f._zeige(); return f

func _zeige() -> void:
	leere(_v)
	for i in 2:
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.size_flags_horizontal = SIZE_EXPAND_FILL; _v.add_child(v)
		v.add_child(Stil.text("In deiner Tasche" if i == 0 else "Eingebaut  ·  %d von %d Plätzen" % [Spiel.talente.size(), Implantate.platz()], 26, Stil.SALZ, Stil.fett))
		v.add_child(Stil.text("Einsetzen kostet %d Watt und tut nicht weh. Du hast %d." % [Implantate.KOSTEN, Spiel.geld] if i == 0 else "Herausnehmen kostet %d Watt. Das Implantat behältst du." % Implantate.KOSTEN, 20, Stil.GRAU, null, true))
		var ro := rolle(Vector2(640, 510)); v.add_child(ro.get_parent())
		var l: Array = Spiel.inv.keys().filter(func(d): return Daten.GEGENSTAENDE[d].art == "implantat").map(func(d): return d.substr(2)) if i == 0 else Spiel.talente.duplicate()
		if l.is_empty(): ro.add_child(Stil.text("Nichts dabei. Händler haben manchmal welche, und in Tresoren liegen sie auch." if i == 0 else "Noch nichts.", 22, Stil.GRAU, null, true))
		for t: String in l:
			var k := Stil.knopf("Einsetzen" if i == 0 else "Heraus", func(): (Implantate.setze_ein(t, true) if i == 0 else Implantate.nimm_heraus(t)); haupt.karte.strippe.kleide(); _zeige(), 22)
			k.disabled = Spiel.geld < Implantate.KOSTEN or (i == 0 and not Implantate.geht(t)); if i == 0 and Implantate.voll(): k.tooltip_text = "Kein Platz mehr. Erst eins herausnehmen, oder kräftiger werden."
			ro.add_child(Bogen.zeile_implantat(t, k))
