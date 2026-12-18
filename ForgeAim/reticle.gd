extends Control

var gap := 2.0
var thickness := 2.0
var center_dot := false
var outline := true
var cross := false
var radius := 2.0
var ink := Color.WHITE

func _draw() -> void:
	var c := size * 0.5
	if cross:
		for i in range(4):
			var d := Vector2.RIGHT.rotated(i*PI/2)
			if outline:
				draw_line(c+d*gap,c+d*(gap+radius+1),Color("#172029"),thickness+2)
			draw_line(c+d*gap,c+d*(gap+radius+1),ink,thickness)
		if center_dot:
			draw_circle(c,1.5,ink,true,-1,true)
	else:
		if outline:
			draw_circle(c,radius+1,Color("#172029"),true,-1,true)
		draw_circle(c,radius,ink,true,-1,true)
