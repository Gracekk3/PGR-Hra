extends Control

var sensitivity := 1.0
var volume := 0.5
var audio := false
var phase := 0.0
var pulse := 0.0

func _process(delta: float) -> void:
	phase = fmod(phase+delta*1.6,TAU)
	pulse = maxf(0,pulse-delta*1.8)
	queue_redraw()

func _draw() -> void:
	var center := size/2
	var red := Color("#ff5665")
	var mint := Color("#6aedd2")
	for i in range(13):
		var x := center.x+(i-6)*25
		draw_line(Vector2(x,18),Vector2(x,size.y-18),Color("#203342"))
	if audio:
		for i in range(51):
			var x := center.x+(i-25)*6
			var envelope := exp(-absf(i-25)*0.083)
			var amplitude := 2+volume*envelope*(34+26*pulse)*(1+0.48*sin(i*7.1+phase))
			draw_line(Vector2(x,center.y-amplitude),Vector2(x,center.y+amplitude),mint if i>25 else red,3,true)
		return
	for i in range(2):
		var origin := Vector2(center.x,72+i*78)
		var distance := 36.0 if i==0 else 36.0*sensitivity
		var color := Color("#a6bac7") if i==0 else mint
		draw_line(origin-Vector2(150,0),origin+Vector2(150,0),Color("#405766"))
		var pos := origin+Vector2(sin(phase)*distance,0)
		draw_line(origin,pos,color,3,true)
		draw_circle(pos,10,Color(color,0.2),true,-1,true)
		draw_circle(pos,5,color,true,-1,true)
		draw_string(ThemeDB.fallback_font,origin+Vector2(-150,-19),"Mouse" if i==0 else "Crosshair",HORIZONTAL_ALIGNMENT_LEFT,200,14,color)
