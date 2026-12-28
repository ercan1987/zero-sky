extends Node
## Sammelt alle vertonten Texte aus Berlin nach stimmen/texte.json und meldet, was noch keine Aufnahme hat.
## Aufruf: godot --headless --path . res://test/stimmen.tscn
const LEUTE := ["bolle", "hatice", "zange", "linh", "kira", "stulle", "milo", "krause", "frau", "mann", "gaertner", "edda", "regler", "wache", "vesna", "juno", "horcher", "pult",
	"rosa", "lumen", "quast", "addo", "jupp", "nour", "kalle", "wanda", "puppe_chef", "spaeher1", "a_kapsel", "a_uhr", "a_server", "a_neptun", "a_anzeige", "a_archiv", "a_altar", "a_plakat", "n_boot", "nacht", "abholer", "glocke",
	"tor", "nest", "meuterei", "unter", "wurzeln", "rauschen", "ada_brief", "f_glocke", "oben2", "heimkehr", "angebot", "anselm", "chor", "stuhl"]
const FLAGGEN := ["hatice_tot", "zange_tot", "linh_tot", "edda_tot", "bolle_tot", "horcher_tot", "evakuiert", "dach_dicht", "vesna_freund", "haie_tot", "blume", "milo_verraten"]
var liste := []
var _schon := {}

func _dazu(wer: String, text: String) -> void:
	var s: String = Ton.stimm_name(wer, text)
	if not _schon.has(s): _schon[s] = true; liste.append({"wer": wer, "text": text, "datei": s})

func _ready() -> void:
	for id: String in LEUTE:
		for k: String in Dialoge.D[id]:
			if (id == "kira" and k.begins_with("welt")) or Dialoge.D[id][k].t.begins_with("@"): continue
			_dazu(Dialoge.D[id][k].get("wer", id), Dialoge.D[id][k].t)
	for e in Alexander.NACHKLANG + Nacht.NACHKLANG + Akt2.NACHKLANG + Akt3.NACHKLANG + Akt4.NACHKLANG: for i in [1, 2]: if e[i] != "": _dazu("erz", e[i])
	for b in Dialoge.vorspann_berlin(): _dazu("erz", b[2])
	for art in ["auf", "spaet", "langsam", "zu"]:
		for kuppel in [0, 9]:
			Spiel.quests["kuppel"] = kuppel
			for m in 1 << FLAGGEN.size():
				for i in FLAGGEN.size(): Spiel.flaggen[FLAGGEN[i]] = bool(m >> i & 1)
				for b in Dialoge.schluss(art): _dazu("erz", b[2])
	for f in FLAGGEN: Spiel.flaggen.erase(f)
	for n in range(1, 9):
		Spiel.wut["alex"] = {"tote": n}
		for art in ["auf", "zu"]: for b in Dialoge.schluss(art): _dazu("erz", b[2])
	Spiel.wut.erase("alex"); _dazu("erz", Schlussbilder.KAPITELENDE)
	for o in [true, false]:
		Spiel.flaggen["berlin_offen"] = o
		for b in Dialoge.vorspann_welt(): _dazu("erz", b[2])
	var f := FileAccess.open("res://stimmen/texte.json", FileAccess.WRITE); f.store_string(JSON.stringify(liste, "\t", false)); f.close()
	var fehlt := liste.filter(func(x): return not FileAccess.file_exists("res://stimmen/berlin/%s.ogg" % x.datei))
	for x in fehlt: print("FEHLT ", x.wer, ": ", x.text.left(60))
	for d in DirAccess.get_files_at("res://stimmen/berlin"):
		if d.ends_with(".ogg") and not _schon.has(d.get_basename()): print("UEBRIG ", d)
	var z := 0; for x in liste: z += x.text.length()
	print("STIMMEN ", liste.size(), " Texte, ", z, " Zeichen, ", fehlt.size(), " ohne Aufnahme"); get_tree().quit()
