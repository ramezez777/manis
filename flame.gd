extends Node2D
## Нарисованный огонь в горне.
var clock := 0.0

func _process(delta:float):
	clock += delta
	queue_redraw()

func _draw():
	for layer in [[62.0,112.0,Color("18100c")],[56.0,104.0,Color("d8401f")],[40.0,74.0,Color("f0932b")],[22.0,44.0,Color("ffe08a")]]:
		var pts := PackedVector2Array()
		for i in 25:
			var t := i / 24.0
			var tongue := absf(sin(t * PI * 3.0 + sin(clock * 5.0) * 0.25))
			var h: float = layer[1] * sin(t * PI) * (0.55 + 0.45 * tongue + 0.08 * sin(clock * 11.0 + i))
			pts.append(Vector2((t * 2.0 - 1.0) * layer[0] + sin(clock * 7.0 + t * 9.0) * 4.0 * sin(t * PI),-h))
		draw_colored_polygon(pts,layer[2])
