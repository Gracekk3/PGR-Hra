extends Control

var samples: Array = []
var line_color := Color.WHITE
var percentage := false
var first_round := 1

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var top := 11.0
	var bottom := size.y-24.0
	var left := 47.0
	var right := size.x-14.0
	var maximum := 100.0 if percentage else 1.0
	for v in samples:
		if v != null:
			maximum = maxf(maximum,float(v))
	for n in range(3):
		var ratio := n/2.0
		var y := lerpf(bottom,top,ratio)
		draw_line(Vector2(left,y),Vector2(right,y),Color("#32434c"),1)
		draw_string(font,Vector2(0,y+4),str(snappedf(maximum*ratio,0.1)),HORIZONTAL_ALIGNMENT_RIGHT,left-7,12,Color("#a1b3bd"))
	var previous := Vector2.ZERO
	var connected := false
	for i in range(samples.size()):
		var x := lerpf(left,right, float(i)/maxi(samples.size()-1,1))
		if i == 0 or i == samples.size()-1:
			draw_string(font,Vector2(x-16,size.y-3),(("%d s" % ((i+1)*10)) if first_round == 0 else "#%d" % (first_round+i)),HORIZONTAL_ALIGNMENT_CENTER,32,12,Color("#a1b3bd"))
		if samples[i] == null:
			connected = false
			continue
		var point := Vector2(x,lerpf(bottom,top,float(samples[i])/maximum))
		if connected:
			draw_colored_polygon(PackedVector2Array([previous,point,Vector2(point.x,bottom+1),Vector2(previous.x,bottom+1)]),Color(line_color,0.10))
			draw_line(previous,point,line_color,2,true)
		draw_circle(point,3.8,line_color,true,-1,true)
		previous = point
		connected = true
