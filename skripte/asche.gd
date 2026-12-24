class_name Asche extends Node2D
## Aschefall ueber der ganzen Karte, treibt mit dem Wind.
func _ready() -> void:
	z_index = 30
	for i in 2:
		var p := CPUParticles2D.new()
		p.amount = 150 if i == 0 else 60; p.lifetime = 9; p.preprocess = 9; p.position = Vector2(1500, 850)
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; p.emission_rect_extents = Vector2(1900, 1200)
		p.direction = Vector2(.5, 1); p.spread = 25; p.gravity = Vector2(4, 8); p.initial_velocity_min = 18 + 22 * i; p.initial_velocity_max = 48 + 30 * i
		p.scale_amount_min = 1.6 + i * 1.6; p.scale_amount_max = 3.2 + i * 2.6; p.color = Color(.72, .77, .82, .42 if i == 0 else .22)
		var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]); g.offsets = PackedFloat32Array([0, .4, 1]); p.color_ramp = g
		add_child(p)

## In der grossen Stadt zieht der Aschefall mit der Kamera mit
func _process(_dt: float) -> void:
	var k := get_parent() as Karte
	if k and k.stadt: for p in get_children(): (p as Node2D).position = k.kamera.position + Vector2(-100, -150)
