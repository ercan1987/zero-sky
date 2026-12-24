extends Node
## Aussehen: umziehen im Menue, speichern, laden, alte Spielstaende ohne Aussehen, Tod
var H
func w(t: float): await get_tree().create_timer(t).timeout
func foto(n): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/s_%s.png" % n)
func _ready():
	H = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate(); add_child(H); await w(.5)
	Spiel.attr = {"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}; Spiel.rufname = "Jette"; Spiel.neu(); Spiel.talente = ["wache"]; Spiel.hp = Spiel.max_hp()
	Spiel.aussehen = Spiegel.KOEPFE["w"][3][1].duplicate(true); H._raeume(); H.reise_an("alex"); await w(1.5); await foto("1")
	H.spiegel(); await w(.5); var s: Spiegel = H.fenster; print("Spiegel offen ", s is Spiegel); s._setze("haarfarbe", 9); s._setze("mantel", 6); await w(.3); await foto("2")
	Spiel.aussehen = s.a.duplicate(true); s.fertig.call(); await w(.8); await foto("3")
	var vor := JSON.stringify(Aussehen.voll(Spiel.aussehen)); Spiel.aussehen = {}; Spiel.laden(); print("Geladen gleich: ", JSON.stringify(Aussehen.voll(Spiel.aussehen)) == vor or [vor, JSON.stringify(Aussehen.voll(Spiel.aussehen))])
	H.karte.strippe.kleide(); H.karte.strippe.spiele(4); await w(1.6); await foto("4tot")
	var d = JSON.parse_string(FileAccess.get_file_as_string(Spiel.PFAD)); d.erase("aussehen"); var f := FileAccess.open(Spiel.PFAD, FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close()
	Spiel.laden(); print("Alter Stand: ", Spiel.aussehen); H.karte.strippe.kleide(); H.karte.strippe.spiele(0); await w(.6); await foto("5alt")
	for g in [Vector2i(960, 540), Vector2i(2000, 900), Vector2i(1024, 768)]:
		get_window().size = g; H.spiegel(); await w(.7); await foto("6_%d" % g.x); H.schliesse(); await w(.2)
	get_tree().quit()
