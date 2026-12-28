class_name Rauch extends Node2D
## Rauch aus der Dose: liegt ein paar Runden und nimmt Schuetzen die Sicht
var karte: Karte

func _ready() -> void: z_index = 6

func _process(_dt: float) -> void:
	visible = karte.kampf != null and not karte.kampf.rauch.is_empty()
	if visible: queue_redraw()

func _draw() -> void:
	var t := Time.get_ticks_msec() * .001
	for z: Vector2i in karte.kampf.rauch:
		var c := karte.mitte(z); var st := clampf(karte.kampf.rauch[z] / 2.0, .45, 1.0)
		for i in 5:
			var h := fposmod(hash(z) * .0013 + i * .41, 1.0); var x := (h - .5) * 100 + sin(t * .5 + h * 9) * 12; var y := (fposmod(h * 5.7, 1.0) - .5) * 40 - 12 - i * 15 + sin(t * .7 + h * 5) * 5; var r := 40.0 + 16 * h
			for k in 4: draw_circle(c + Vector2(x, y), r * (1 - k * .2), Color(.60 + h * .08, .62 + h * .08, .65 + h * .07, .062 * st))
