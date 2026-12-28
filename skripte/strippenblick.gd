class_name Strippenblick extends SubViewportContainer
## Die Spielfigur zum Ansehen: ziehen dreht, Mausrad zoomt. Auch fuer das Portraet (nahe, still).
var m := Strippe3D.new()
var v := SubViewport.new()
var cam := Camera3D.new()
var drehbar := true
var _nah := 0.0          # 0 ganze Figur, 1 Gesicht
var _nah_ziel := 0.0
var _dreh := -.12
var _zeit := 0.0
var _takt := 0.0
var _feld := -1.0
var still := false
var mindestbreite := .42   # so viele Meter muessen in der Nahaufnahme nebeneinander passen

func _init() -> void:
	stretch = true; var p := CanvasItemMaterial.new(); p.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA; material = p
	v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.positional_shadow_atlas_size = 0; add_child(v)
	cam.cull_mask = 1; cam.fov = 20; v.add_child(cam); v.add_child(m)

func _ready() -> void:
	mouse_default_cursor_shape = CURSOR_DRAG if drehbar else CURSOR_ARROW
	if m.D == null: m.zeige(Spiel.aussehen, Spiel.talente)
	m.setze("haar_min", .8)
	if not still: m.boden_zeigen()
	_nah = _nah_ziel; m.drehe(_dreh); m.setze_bild(0); _richte()

func nah(x: float, sofort := false) -> void:
	_nah_ziel = clampf(x, 0, 1)
	if sofort: _nah = _nah_ziel; _richte()

func _richte() -> void:
	var g := lerpf(.945, 1.055, float(m.aus.get("groesse", .5))); var kopf := (1.60 if m.aus.get("g", "m") == "m" else 1.52) * g; var t := smoothstep(0.0, 1.0, _nah)
	var ziel := Vector3(0, lerpf(.90 * g, kopf + .015, t), lerpf(0, .06, t)); var seiten := size.x / maxf(size.y, 1.0); var hoch := lerpf(2.28 * g, .50, t); hoch = maxf(hoch, lerpf(1.25, mindestbreite, t) / maxf(seiten, .1))
	var d := hoch / (2 * tan(deg_to_rad(cam.fov / 2))); var h := lerpf(.16, .05, t); cam.look_at_from_position(ziel + Vector3(0, sin(h), cos(h)) * d, ziel)
	var feld := lerpf(2.7, .95, t)
	if absf(feld - _feld) > .02: _feld = feld; m.schattenfeld(Vector3(0, lerpf(.92, kopf, t), 0), feld)

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	if absf(_nah - _nah_ziel) > .001: _nah = lerpf(_nah, _nah_ziel, 1 - exp(-dt * 7)); _richte()
	if still: return
	_zeit += dt; _takt += dt
	if _takt < .033: return
	_takt = 0; var t := _zeit * 4.0; var a := int(t) % 6; m.setze_bild(a, (a + 1) % 6, fmod(t, 1.0))

func _gui_input(e: InputEvent) -> void:
	if not drehbar: return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: _dreh += e.relative.x * .011; m.drehe(_dreh); accept_event()
	elif e is InputEventScreenDrag: _dreh += e.relative.x * .011; m.drehe(_dreh); accept_event()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: nah(_nah_ziel + (.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -.2)); accept_event()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and is_inside_tree() and m.D: _richte()

## Fertiges Bild fuer Charakterbogen und Gespraeche, gleiche Machart wie die Portraets der anderen
static func portraet(gr: float, a := {}, impl: Variant = null) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(gr, gr); c.clip_contents = true; c.mouse_filter = MOUSE_FILTER_IGNORE
	var h := TextureRect.new(); h.texture = load("res://strippe3d/hinten.png"); h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; h.set_anchors_and_offsets_preset(PRESET_FULL_RECT); h.mouse_filter = MOUSE_FILTER_IGNORE; c.add_child(h)
	var b := Strippenblick.new(); b.still = true; b.drehbar = false; b.mouse_filter = MOUSE_FILTER_IGNORE; if a.is_empty(): b.m.trage(Spiel.tracht)
	b.m.zeige(Spiel.aussehen if a.is_empty() else a, Spiel.talente if impl == null else impl); b._dreh = -.30; b.nah(.94); b.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.add_child(b); return c
