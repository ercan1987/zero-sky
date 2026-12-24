class_name Ding extends Node2D
## Benutzbares Ding auf der Karte: kennt seinen sichtbaren Umriss, leuchtet und meldet, ob die Maus darauf liegt.
var id := ""
var rahmen := Rect2()      # Lage auf der Karte
var kern := Vector2i.ZERO  # Feld, auf dem das Ding steht
var kiste := false
var haus := 0              # steht in diesem Haus, 0 = draussen
var versteckt := false     # draussen, aber hinter einem Haus: erst aus der Naehe zu sehen
var verborgen := false
var _tex: Texture2D
var _bild: Image
var _aus := Rect2()
var _mat := ShaderMaterial.new()
var _st := 0.0
var _fu := 0.0
var soll := 0.0
var soll_fu := 0.0

func setup(i: String, d: Dictionary, tex: Texture2D, bild: Image) -> void:
	id = i; _tex = tex; _bild = bild
	rahmen = Rect2(d.r[0], d.r[1], d.r[2], d.r[3]); _aus = Rect2(d.a[0], d.a[1], d.r[2], d.r[3]); kern = Vector2i(int(d.k[0]), int(d.k[1])); haus = int(d.get("h", 0)); versteckt = d.has("v")
	_mat.shader = load("res://shader/ding.gdshader"); material = _mat

## Oberkante des sichtbaren Umrisses, dort sitzt das Schild
func oben() -> Vector2:
	return Vector2(rahmen.get_center().x, rahmen.position.y + Ding.RAND - 6)

const RAND := 24

func getroffen(p: Vector2) -> bool:
	if not rahmen.has_point(p): return false
	for v: Vector2 in [Vector2.ZERO, Vector2(9, 0), Vector2(-9, 0), Vector2(0, 9), Vector2(0, -9)]:
		var q := Vector2i((p + v - rahmen.position + _aus.position).floor())
		if _aus.has_point(q) and _bild.get_pixelv(q).r > .5: return true
	return false

func farbe(c: Color) -> void:
	_mat.set_shader_parameter("farbe", c)

func _process(dt: float) -> void:
	if is_equal_approx(_st, soll) and is_equal_approx(_fu, soll_fu): return
	_st = move_toward(_st, soll, dt * 5); _fu = move_toward(_fu, soll_fu, dt * 1.5)
	_mat.set_shader_parameter("staerke", _st); _mat.set_shader_parameter("fuellung", _fu); visible = _st > .01
	queue_redraw()

func _draw() -> void:
	draw_texture_rect_region(_tex, rahmen, _aus)
