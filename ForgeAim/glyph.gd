extends Control

var mode := 0
var ink := Color.WHITE

func _draw() -> void:
	var c := size/2
	var path := PackedVector2Array()
	var dots := []
	match mode:
		0:
			dots = [Vector2(-20,10),Vector2(0,-12),Vector2(20,10)]
		1,7:
			for i in range(65):
				var t := TAU*i/64
				var x := 27*sin(t) if mode == 7 else (t-PI)*9
				path.append(c+Vector2(x,11*sin(t*2 if mode == 7 else t)))
			dots = [path[40]-c]
		2:
			draw_arc(c,13,0,TAU,48,ink,2,true)
			for i in range(4):
				var d := Vector2.RIGHT.rotated(i*PI/2)
				draw_line(c+d*8,c+d*20,ink,2,true)
			dots = [Vector2.ZERO]
		3:
			for i in range(6):
				dots.append(Vector2((i%3-1)*17,-8 if i<3 else 8))
		4,5:
			var axis := Vector2(0,16) if mode == 4 else Vector2(24,0)
			draw_dashed_line(c-axis,c+axis,ink,2,4)
			dots = [-axis,axis]
		6:
			for i in range(3):
				var p := Vector2(15-i*12,i*12-12)
				draw_line(c+p-Vector2(18,0),c+p,ink,2,true)
				dots.append(p)
		8:
			for i in range(5):
				path.append(c+Vector2(i*13-26,10 if i%2 else -10))
			dots = [path[-1]-c]
	if path.size()>1:
		draw_polyline(path,ink,2,true)
	for dot in dots:
		draw_circle(c+dot,8,Color(ink,0.12),true,-1,true)
		draw_circle(c+dot,4.2,ink,true,-1,true)
