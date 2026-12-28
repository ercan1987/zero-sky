class_name Strippenbild extends SubViewport
## Rechnet die Spielfigur fuer die Karte: gleiche Kamera, gleicher Massstab und Fusspunkt wie die vorgerechneten Figuren (78 Punkte je Meter, 340 x 320).
const FEIN := 2
const FELD := Rect2(-170, -225, 340, 320)
var m := Strippe3D.new()
var _merk := []

func _init() -> void:
	size = Vector2i(340, 320) * FEIN; transparent_bg = true; own_world_3d = true; msaa_3d = Viewport.MSAA_4X; render_target_update_mode = SubViewport.UPDATE_DISABLED; positional_shadow_atlas_size = 0
	add_child(m); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 320.0 / 78.0; c.cull_mask = 1; c.near = .5; c.far = 20
	var e := deg_to_rad(30); var blick := Vector3(0, sin(e), cos(e)); var auf := Vector3(0, cos(e), -sin(e)); var mitte := auf * (65.0 / 78.0); c.position = mitte + blick * 9.0; c.basis = Basis(Vector3.RIGHT, auf, blick); add_child(c)

func _ready() -> void:
	kleide(); m.boden_zeigen(); m.setze("haar_min", 1.1)
	m.schattenfeld(Vector3(0, .85, 0), 3.0)

func kleide() -> void:
	m.trage(Spiel.tracht); m.zeige(Spiel.aussehen, Spiel.talente); _merk = []; _hole()

static var blind := false      # nur fuer lange Testlaeufe ohne Grafikkarte
func _hole() -> void:
	if not blind: render_target_update_mode = SubViewport.UPDATE_ONCE

func waffe(spr: int) -> void:
	m.setze_waffe(Strippe3D.WAFFEN.get(spr, "haken"), Spiel.waffe); _merk = []

func stelle(anim: int, bild: int, richtung: int) -> void:
	var n := [anim, bild, richtung]
	if n == _merk: return
	_merk = n; m.drehe(deg_to_rad(45.0 * (1 - richtung))); m.setze_bild(Strippe3D.ERSTES[anim] + mini(bild, Strippe3D.BILDER[anim] - 1)); _hole()
