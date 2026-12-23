class_name Flammen extends Node2D
## Brennender Boden im Kampf
var karte: Karte

func _ready() -> void:
	z_index = 3; var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; material = m

func _process(_dt: float) -> void:
	visible = karte.kampf != null and not karte.kampf.feuer.is_empty()
	if visible: queue_redraw()

func _draw() -> void:
	var t := Time.get_ticks_msec() * .001
	for z: Vector2i in karte.kampf.feuer:
		var c := karte.mitte(z); var st := clampf(karte.kampf.feuer[z] / 2.0, .4, 1.0)
		draw_set_transform(c, 0, Vector2(1, .5)); draw_circle(Vector2.ZERO, 46, Color(1, .35, .05, .16 * st)); draw_set_transform(Vector2.ZERO)
		for i in 5:
			var h := fposmod(hash(z) * .001 + i * .37, 1.0); var x := (h - .5) * 62; var y := (fposmod(h * 7.3, 1.0) - .5) * 26
			for k in 5:
				var q := k / 5.0; var w := sin(t * (6 + h * 4) + i * 2 + k * .7) * 5 * q
				draw_circle(c + Vector2(x + w, y - q * (34 + 16 * sin(t * 5 + i + h * 9)) * st), (13 - k * 2.4) * st, Color(1, .32 + q * .45, .06 + q * .15, .24))
