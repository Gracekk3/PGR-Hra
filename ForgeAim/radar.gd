extends Control

var mode := 0
var accent := Color.WHITE
var phase := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true

func _process(delta: float) -> void:
	phase = fmod(phase + delta * 0.38, TAU)
	queue_redraw()

func orb(pos: Vector2, radius: float) -> void:
	for i in range(6,0,-1):
		draw_circle(pos, radius + i*2.7, Color(accent, 0.016), true, -1, true)
	draw_circle(pos,radius,accent.darkened(0.55),true,-1,true)
	for i in range(15,0,-1):
		var k := float(i)/15
		draw_circle(pos + Vector2(-0.25,-0.30)*radius*(1-k), radius*k*0.94, accent.lightened(0.6).lerp(accent.darkened(0.35),k*k), true,-1,true)

func _draw() -> void:
	var c := size * Vector2(0.51,0.51)
	var wave := sin(phase)
	if mode == 3:
		for i in range(6):
			orb(c+Vector2((i%3-1)*76, -39 if i<3 else 39),14)
	elif mode in [4,5]:
		var axis := Vector2(0,66) if mode == 4 else Vector2(100,0)
		draw_line(c-axis,c+axis,accent,2,true)
		orb(c+axis*wave,23)
	elif mode == 6:
		for i in range(3):
			orb(c+Vector2(105*sin(phase*2+i*2),52*(i-1)),15)
	elif mode == 7:
		var path := PackedVector2Array()
		for i in range(97):
			var angle := TAU*i/96
			path.append(c+Vector2(116*sin(angle),48*sin(2*angle)))
		draw_polyline(path,accent,3,true)
		orb(c+Vector2(116*wave,48*sin(2*phase)),19)
	elif mode == 8:
		draw_line(c-Vector2(115,0),c+Vector2(115,0),accent,3,true)
		orb(c+Vector2(110*asin(sin(phase*4))/1.571,0),21)
	elif mode == 0:
		orb(c + Vector2(-100,35+wave*4),18)
		orb(c + Vector2(18,-23-wave*5),36)
		orb(c + Vector2(112,12+wave*5),13)
	elif mode == 1:
		var path := PackedVector2Array()
		for i in range(-130,131,3):
			path.append(c + Vector2(i,sin(i*0.024+phase)*38))
		draw_polyline(path,Color(accent,0.72),2,true)
		var x := wave*105
		orb(c + Vector2(x,sin(x*0.024+phase)*38),24)
	else:
		draw_arc(c,46,0,TAU,90,Color(accent,0.65),1.5,true)
		for i in range(4):
			var dir := Vector2.RIGHT.rotated(i*PI/2)
			draw_line(c+dir*27,c+dir*61,accent,1.5,true)
		orb(c+Vector2(wave*5,0),8)
