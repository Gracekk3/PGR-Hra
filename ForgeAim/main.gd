extends Node3D

const Rank = preload("res://rank.gd")
const RED := Color("#ff4655")
const Preview = preload("res://radar.gd")
const Reticle = preload("res://reticle.gd")
const DEFAULTS := {"sensitivity": 1.0, "fov": 70.0, "volume": 50.0, "size": 2.0, "cross": false,
	"outline": true, "target": -1, "ink": 0, "fullscreen": false, "invert": false,
	"vertical": 1.0, "gap": 2.0, "thickness": 2.0, "center_dot": false, "opacity": 100.0,
	"tone": 1.0, "fps_limit": 0.0, "show_fps": false, "timer": true, "stats": true, "hit_flash": true}
var fps_label: Label
const SWATCHES := [Color.WHITE, Color("#43ffd0"), Color("#ff5269"), Color("#ffee58"), Color("#6dccff"), Color("#f284ff")]
var preview_ball: Panel
var prefs := DEFAULTS.duplicate()
var return_to_pause := false
const ROUTINES := [[0,1,2], [0,2,0], [1,1,2], [3,4,5], [6,7,8], [5,6,8]]
const TITLES := ["Warm-up", "Speed & Accuracy", "Smooth Tracking", "Precision Flicks", "On the Move", "Quick Reactions"]
var routine := -1
var stage := 0
var active_series := false

const MODES := ["Gridshot", "Tracking", "Micro-adjustments",
	"Six Dots", "Vertical", "Wide Shift", "Drift", "Infinity", "Zigzag"]
const RADII := [0.55,0.58,0.18,0.29,0.4,0.47,0.44,0.48,0.52]
const COUNTS := [3,1,3,6,1,1,3,1,1]
const GROUPS := ["Basics", "Flicking", "Motion"]
const DESCRIPTIONS := ["Přeskakuj mezi třemi terči. Po zásahu se terč\nobjeví na novém místě v mřížce.", "Drž levé tlačítko a sleduj kouli. Čím déle\nna ní udržíš zaměřovač, tím víc bodů získáš.", "Zaměř malé vzdálené terče. Krátkým pohybem\nmyši dolaď míření před každým kliknutím.",
	"Klikáním vybírej ze šesti malých terčů. Každý zásah přesune jeden z nich na volnou pozici.",
	"Střídej horní a dolní terč. Po každém zásahu se další objeví v opačné polovině.",
	"Přeskakuj zleva doprava. Výška dalšího terče se po každém zásahu změní.",
	"Klikni na pohybující se koule ve třech drahách. Po zásahu se koule přesune na druhou stranu.",
	"Drž levé tlačítko a sleduj kouli po ležaté osmičce. Uprostřed se obě smyčky kříží.",
	"Drž levé tlačítko na kouli. Reaguj na nečekané změny směru a rychlosti do stran."]
const COLORS := [Color("#53f3c1"), Color("#ef8cf5"), Color("#f6d36e"),
	Color("#81baff"), Color("#ff946b"), Color("#c4a0ff"), Color("#ff7594"), Color("#51e4ff"), Color("#c6ee69")]
const PAPER := Color("#edf4f3")
const MUTED := Color("#a1b3bd")
const PANEL := Color("#16212a")
const BG := Color("#0c1219")
const DURATION := 60.0
const KEY := "forgeaim.history.v1"
const SAVE := "user://history.json"

var screen := "menu"
var mode := 0
var ui: Control
var cam := Camera3D.new()
var arena := Node3D.new()
var targets: Array[MeshInstance3D] = []
var sound := AudioStreamPlayer.new()
var history: Array = []
var save_warning := ""
var remaining := DURATION
var hits := 0
var shots := 0
var track_time := 0.0
var segments: Array[Vector2] = []
var first := Vector2.ZERO # successful units, total units
var last := Vector2.ZERO
var held := false
var direction := Vector2.RIGHT
var tracking_velocity := Vector2.RIGHT * 3.4
var steer := 0.0
var pitch := 0.0
var yaw := 0.0
var status: Label
var clock_label: Label
var reticle: Reticle
var flash := 0.0

func _ready() -> void:
	add_child(arena)
	add_child(cam)
	cam.fov = 70
	add_child(sound)
	make_sound()
	build_room()
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	read_history()
	load_preferences()
	apply_preferences()
	menu()

func material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	return mat

func box(pos: Vector3, dimensions: Vector3, mat: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = mat
	arena.add_child(obj)
	obj.position = pos

func build_room() -> void:
	var wall := material(Color("#37414b"))
	var line := material(Color("#46535e"))
	box(Vector3(0,0,-22),Vector3(32,20,0.2),wall)
	for x in range(-16,17,2):
		box(Vector3(x,0,-21.88),Vector3(0.022,20,0.02),line)
	for y in range(-10,11,2):
		box(Vector3(0,y,-21.88),Vector3(32,0.022,0.02),line)
	for y in [-7, 9]:
		box(Vector3(0,y,-8),Vector3(32,0.2,28),wall)
	for x in [-16,16]:
		box(Vector3(x,0,-8),Vector3(0.2,20,28),wall)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.68
	cam.environment = env
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35,-28,0)
	light.light_energy = 1.1
	arena.add_child(light)

func make_sound() -> void:
	var data := PackedByteArray()
	for i in range(2205):
		var t := float(i)/22050.0
		data.append(int(128 + 80 * exp(-48*t) * sin(TAU*(1220*t - 2900*t*t))) % 256)
	# Godot's 8-bit PCM format uses signed samples.
	for i in range(data.size()):
		data[i] = (int(data[i]) + 128) % 256
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.data = data
	sound.stream = wav
	sound.volume_db = -12

func clear_ui() -> void:
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()

func panel(parent: Control, pos: Vector2, dims: Vector2, color: Color) -> ColorRect:
	var node := ColorRect.new()
	node.color = color
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.position = pos
	node.size = dims
	return node

func label(parent: Control, s: String, x: int, y: int, px: int, color := PAPER) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size",px)
	if px >= 24:
		var title_font := FontVariation.new()
		title_font.base_font = ThemeDB.fallback_font
		title_font.variation_embolden = 0.65
		l.add_theme_font_override("font",title_font)
	l.add_theme_color_override("font_color",color)
	parent.add_child(l)
	l.position = Vector2(x,y)
	return l

func button(parent: Control, title: String, x: int, y: int, w: int, action: Callable, accent := false) -> Button:
	var b := Button.new()
	b.text = title
	for state in ["normal","hover","pressed"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(1)
		style.bg_color = RED if accent else Color("#263640")
		if state != "normal":
			style.bg_color = style.bg_color.lightened(0.14)
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_color" if state == "normal" else state+"_font_color", Color.WHITE if accent else PAPER)
	b.add_theme_font_size_override("font_size",17)
	parent.add_child(b)
	b.position = Vector2(x,y)
	b.size = Vector2(w,48)
	b.pressed.connect(action)
	return b

func backdrop() -> void:
	var bg := panel(ui,Vector2.ZERO,Vector2(1100,720),Color.WHITE)
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://backdrop.gdshader")
	bg.material = shader
	panel(ui,Vector2.ZERO,Vector2(1100,74),Color("#0c1722"))

func badge(parent: Control, tier: int, x: int, y: int, width: int) -> void:
	var icon := Rank.new()
	icon.tier = tier
	icon.position = Vector2(x,y)
	icon.size = Vector2.ONE*width
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)

func rank_guide() -> void:
	screen = "ranks"
	shell("RANKS")
	label(ui,MODES[mode],40,96,35)
	label(ui,"Hodnost určuje skóre za jedno kolo. Na kartě úlohy vidíš nejvyšší dosaženou hodnost.",42,157,17)
	var best := -1
	for entry in history:
		if int(entry.mode) == mode:
			best = maxi(best,int(entry.score))
	var current := Rank.level(mode,best)
	for i in range(9):
		var tile := surface(Vector2(42+343*(i%3),208+123*floori(i/3.0)),Vector2(327,110),PANEL)
		var first := i*3
		var active := Rank.group(current) == i
		label(tile,Rank.NAMES[i],12,1,17,Rank.tint(first))
		if first == Rank.RADIANT:
			badge(tile,first,19,25,81)
			label(tile,"%d pts" % Rank.threshold(mode,first),114,45,21,Rank.tint(first))
		else:
			for division in range(3):
				var index := first+division
				var x := 10+division*104
				var ink := Rank.tint(index) if current == index else PAPER
				badge(tile,index,x+21,24,52)
				var caption := label(tile,"%d pts" % Rank.threshold(mode,index),x,80,14,ink)
				caption.size.x = 96
				caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label(tile,str(division+1),x+2,37,14,MUTED)
				if current == index:
					panel(tile,Vector2(x,105),Vector2(96,3),ink)
		if active:
			panel(tile,Vector2.ZERO,Vector2(4,110),RED)
	button(ui,"Back to Lobby",42,617,220,menu,true)
	badge(ui,current,289,611,58)
	label(ui,"Peak Rank   /   "+Rank.title(current),360,629,19,Rank.tint(current))

func shell(section: String) -> void:
	clear_ui()
	backdrop()
	panel(ui,Vector2(42,32),Vector2(6,24),RED)
	label(ui,"FORGEAIM",60,23,26)
	label(ui,section,780,30,16,MUTED)
	panel(ui,Vector2(42,77),Vector2(1016,1),Color("#35434d"))

func menu() -> void:
	screen = "menu"
	arena.hide()
	active_series = false
	if routine >= 0:
		mode = ROUTINES[routine][0]
	clear_ui()
	var series := routine >= 0
	var accent: Color = COLORS[mode]
	backdrop()
	for i in range(3):
		var stripe := panel(ui,Vector2(36+i*9,24),Vector2(6,25-i*4),RED)
		stripe.rotation = 0.34
	label(ui,"FORGEAIM",72,16,27)
	nav("Tasks",278,choose.bind(-1),not series)
	nav("Playlists",413,choose.bind(maxi(0,routine)),series)
	nav("Ranks",548,rank_guide,false)
	nav("History",683,show_history,false)
	nav("Settings",931,open_settings.bind(false),false)
	panel(ui,Vector2(0,74),Vector2(1100,1),Color("#263440"))
	var days := {}
	var best: Array[int] = []
	best.resize(MODES.size())
	best.fill(-1)
	var scores := []
	var last_index := -1
	for n in range(history.size()):
		var entry: Dictionary = history[n]
		days[str(entry.date).left(10)] = true
		var m := int(entry.mode)
		best[m] = maxi(best[m],int(entry.score))
		if m == mode:
			scores.append(entry.score)
			last_index = n
	label(ui,"PLAYLISTS" if series else "SELECT TASK",32,92,32)
	var captions := ["Target Switching","Smooth Tracking","Micro Flicks","Small Targets","Vertical Flicks","Wide Flicks","Moving Targets","Figure Eight","Direction Changes"]
	for i in range(ROUTINES.size() if series else MODES.size()):
		var selected := routine == i if series else mode == i
		var action := choose.bind(i) if series else select_mode.bind(i)
		var m: int = ROUTINES[i][0] if series else i
		var color: Color = COLORS[m]
		var row := floori(i/3.0)
		var card := button(ui,"",32+206*(i%3),154+161*row,194,action)
		card.size.y = 148
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.accessibility_name = TITLES[i] if series else MODES[i]
		for state in ["normal","hover","pressed"]:
			var style := card.get_theme_stylebox(state) as StyleBoxFlat
			style.bg_color = Color("#111a24").lerp(color,0.16 if state != "normal" else (0.10 if selected else 0.018))
			style.border_color = color if selected or state != "normal" else Color("#27333f")
			style.set_border_width_all(2 if selected else 1)
			style.set_corner_radius_all(1)
			if selected:
				style.border_color = RED
				style.bg_color = Color("#38232e") if state == "normal" else Color("#53313c")
		var glyph := preload("res://glyph.gd").new()
		glyph.mode = m
		glyph.ink = color
		glyph.size = Vector2(68,54)
		glyph.position = Vector2(10,9)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(glyph)
		if selected:
			panel(card,Vector2(0,0),Vector2(5,148),RED)
		label(card,card.accessibility_name,13,71,16 if card.accessibility_name.length()>15 else 19)
		var detail: String = captions[m]
		if series:
			detail = "3 × 60 s"
		elif best[m] >= 0:
			var tier := Rank.level(m,best[m])
			badge(card,tier,135,9,47)
			detail = "%s  /  %d" % [Rank.title(tier),best[m]]
			color = Rank.tint(tier)
		label(card,detail,14,109,13 if detail.length()>18 else 14,color)
	if series:
		label(ui,"Task Order",33,493,21)
		for j in range(3):
			var item: int = ROUTINES[routine][j]
			label(ui,MODES[item],33+206*j,548,17,COLORS[item])
			label(ui,"60 s",33+206*j,583,15,MUTED)
	if not series:
		var tier := Rank.level(mode,best[mode])
		badge(ui,tier,419,94,49)
		label(ui,"PEAK RANK",478,94,12,MUTED)
		label(ui,Rank.title(tier),477,112,20,Rank.tint(tier))
	var detail_box := surface(Vector2(660,95),Vector2(408,529),Color("#111b25"))
	var arena_view := panel(detail_box,Vector2(10,10),Vector2(388,205),Color.WHITE)
	var shader_mat := ShaderMaterial.new()
	shader_mat.shader = preload("res://lobby.gdshader")
	shader_mat.set_shader_parameter("tint",accent)
	arena_view.material = shader_mat
	var art := Preview.new()
	art.mode = mode
	art.accent = accent
	arena_view.add_child(art)
	art.size = arena_view.size
	label(detail_box,"3 × 60 S   /   PLAYLIST" if series else "60 S   /   "+GROUPS[floori(mode/3.0)].to_upper(),22,221,13,accent)
	var title: String = TITLES[routine] if series else MODES[mode]
	label(detail_box,title,20,245,30 if title.length()>15 else 35)
	var desc := label(detail_box,"",22,301,16,Color("#cfdae2"))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size = Vector2(365,77)
	desc.text = DESCRIPTIONS[mode].replace("\n"," ")
	if series:
		desc.text = "Začínáš scénářem "+MODES[mode]+". Po každém kole můžeš pokračovat nebo si ho zopakovat."
	panel(detail_box,Vector2(22,381),Vector2(364,1),Color("#2b3c48"))
	if last_index >= 0 and not series:
		var result := button(detail_box,"",18,389,369,show_result.bind(last_index))
		result.size.y = 62
		result.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
		result.tooltip_text = "Otevřít poslední výsledek scénáře"
		label(result,"Last Score  →",4,0,14,MUTED)
		label(result,"%d pts" % scores.back(),4,20,24,accent)
		var graph := preload("res://trend.gd").new()
		graph.samples = scores.slice(maxi(0,scores.size()-8))
		graph.first_round = maxi(1,scores.size()-7)
		graph.line_color = accent
		graph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		result.add_child(graph)
		graph.position = Vector2(137,-1)
		graph.size = Vector2(220,64)
	else:
		label(detail_box,"Duration" if series else "Controls",22,392,14,MUTED)
		var control := "Drž levé tlačítko" if is_tracking() else "Klikni na terč"
		label(detail_box,"3 min" if series else control,22,416,19)
	var play := button(detail_box,"START PLAYLIST    →" if series else "PLAY    →",20,458,368,launch,true)
	play.size.y = 53
	play.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel(ui,Vector2(32,645),Vector2(1036,1),Color("#263440"))
	var today := Time.get_unix_time_from_datetime_dict(Time.get_date_dict_from_system())
	label(ui,"Last 7 Days",42,664,15,MUTED)
	for i in range(7):
		var date := Time.get_date_string_from_unix_time(today-(6-i)*86400)
		var bar := panel(ui,Vector2(188+i*25,674),Vector2(19,5),accent if days.has(date) else Color("#40505a"))
		bar.mouse_filter = Control.MOUSE_FILTER_STOP
		bar.tooltip_text = date
	label(ui,"Rounds Played   %d" % history.size(),405,664,15,MUTED)
	label(ui,"Sensitivity   %.2f×      /      FOV   %d°" % [prefs.sensitivity,prefs.fov],805,664,15,MUTED)

func nav(title: String, x: int, action: Callable, active: bool) -> void:
	var tab := button(ui,title,x,13,129,action)
	tab.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	tab.add_theme_color_override("font_color",Color.WHITE if active else MUTED)
	if active:
		panel(ui,Vector2(x+13,70),Vector2(103,4),RED)

func choose(index: int) -> void:
	routine = index
	if routine >= 0:
		mode = ROUTINES[routine][0]
	menu()

func launch() -> void:
	stage = 0
	active_series = routine >= 0
	start(mode)

func next_stage() -> void:
	stage += 1
	start(ROUTINES[routine][stage])

func select_mode(which: int) -> void:
	routine = -1
	mode = which
	menu()

func surface(pos: Vector2, dims: Vector2, color: Color) -> Panel:
	var node := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(2)
	style.set_border_width_all(1)
	style.border_color = color.lightened(0.13)
	node.add_theme_stylebox_override("panel",style)
	ui.add_child(node)
	node.position = pos
	node.size = dims
	return node

func make_reticle(parent: Control, center: Vector2) -> Reticle:
	var item := Reticle.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	item.size = Vector2(32,32)
	item.position = center-item.size/2
	configure_reticle(item)
	return item

func configure_reticle(item: Reticle) -> void:
	item.cross = prefs.cross
	item.radius = prefs.size
	item.ink = SWATCHES[prefs.ink]
	item.outline = prefs.outline
	item.gap = prefs.gap
	item.thickness = prefs.thickness
	item.center_dot = prefs.center_dot
	item.modulate.a = prefs.opacity/100.0
	item.queue_redraw()

const Feedback = preload("res://feedback.gd")
var feedback: Feedback
var settings_tab := 0

func open_settings(paused: bool) -> void:
	return_to_pause = paused
	screen = "settings"
	show_settings_tab(settings_tab)

func show_settings_tab(index: int) -> void:
	settings_tab = index
	shell("")
	var tabs := ["Controls","Crosshair","Display & Audio","Fine Tune","HUD"]
	for i in range(tabs.size()):
		nav(tabs[i],245+i*167,show_settings_tab.bind(i),index == i)
	label(ui,"SETTINGS",43,103,39)
	var controls := surface(Vector2(43,183),Vector2(598,381),Color("#101e2a"))
	var preview := surface(Vector2(660,183),Vector2(397,381),Color("#101e2a"))
	label(controls,["Mouse","Crosshair & Targets","Display & Audio","Crosshair Details","In-Game HUD"][index],25,20,25)
	label(preview,["Motion Preview","Live Preview","Hit Sound","Live Preview","HUD Preview"][index],22,20,25)
	panel(controls,Vector2(26,69),Vector2(546,1),Color("#2a3c4a"))
	var field := panel(preview,Vector2(20,73),Vector2(357,195),Color("#0a141f"))
	if index in [1,3,4]:
		var shader := ShaderMaterial.new()
		shader.shader = preload("res://lobby.gdshader")
		shader.set_shader_parameter("tint",COLORS[mode])
		field.material = shader
		preview_ball = Panel.new()
		field.add_child(preview_ball)
		preview_ball.position = Vector2(231,76)
		preview_ball.size = Vector2(44,44)
		var ball_style := StyleBoxFlat.new()
		ball_style.set_corner_radius_all(22)
		preview_ball.add_theme_stylebox_override("panel",ball_style)
		reticle = make_reticle(field,field.size/2)
		if index == 4:
			if prefs.stats:
				panel(field,Vector2(9,8),Vector2(170,30),BG)
				label(field,"2 400 pts    92.3 %",17,13,14)
			if prefs.timer:
				panel(field,Vector2(288,8),Vector2(59,30),BG)
				label(field,"32 s",300,12,15)
			if prefs.show_fps:
				label(field,"%d FPS" % Engine.get_frames_per_second(),12,160,14)
	else:
		feedback = Feedback.new()
		feedback.audio = index == 2
		field.add_child(feedback)
		feedback.size = field.size
	match index:
		0:
			slider_row(controls,"Sensitivity","sensitivity",0.1,4,0.01,100,"×")
			label(controls,"Číslo můžeš upravit přímo v poli vpravo.",25,151,15,MUTED)
			slider_row(controls,"Y Multiplier","vertical",0.25,2,0.05,194,"×")
			option(controls,"Invert Y","invert",268)
			label(controls,"Obrátí svislý pohyb myši.",25,316,15,MUTED)
		1:
			option(controls,"Shape","cross",86)
			slider_row(controls,"Size","size",1,12,1,145,"px")
			option(controls,"Outline","outline",202)
			palette(controls,"Crosshair","ink",261)
			palette(controls,"Targets","target",319)
		2:
			slider_row(controls,"Field of View","fov",50,105,1,87,"°")
			if not OS.has_feature("web"):
				option(controls,"Fullscreen","fullscreen",145)
			slider_row(controls,"FPS Limit","fps_limit",0,360,30,202,"FPS")
			slider_row(controls,"Hit Volume","volume",0,100,1,259,"%")
			slider_row(controls,"Hit Pitch","tone",0.5,2,0.05,316,"×")
			label(ui,"0 FPS vypne limit hry. Obnovovací frekvence může snímkování dál omezit.",43,568,14,MUTED)
			button(preview,"Test Hit Sound",22,294,353,test_sound)
		3:
			option(controls,"Shape","cross",86)
			slider_row(controls,"Opacity","opacity",15,100,5,144,"%")
			if prefs.cross:
				slider_row(controls,"Center Gap","gap",0,10,1,202,"px")
				slider_row(controls,"Thickness","thickness",1,6,1,260,"px")
				option(controls,"Center Dot","center_dot",318)
			else:
				slider_row(controls,"Dot Size","size",1,12,1,202,"px")
				label(controls,"Pro nastavení ramen a mezery vyber Cross.",24,278,16,MUTED)
		4:
			option(controls,"Score & Accuracy","stats",92)
			option(controls,"Round Timer","timer",157)
			option(controls,"FPS Counter","show_fps",222)
			option(controls,"Hit Flash","hit_flash",287)
	if index != 2:
		var help := label(preview,"",23,286,16,MUTED)
		help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.size = Vector2(350,84)
		match index:
			0: help.text = "Y Multiplier násobí citlivost ve svislém směru. Náhled ukazuje vodorovný pohyb."
			1: help.text = "Barvy si můžeš zvolit zvlášť. Auto použije barvu vybraného scénáře."
			3: help.text = "U kříže můžeš upravit mezeru, tloušťku ramen i tečku uprostřed."
			4: help.text = "Skrytí údajů neovlivní měření výsledků. Hit Flash při zásahu změní barvu zaměřovače."
	panel(ui,Vector2(43,600),Vector2(1014,1),Color("#435563"))
	button(ui,"Reset to Defaults",43,625,210,reset_preferences)
	button(ui,"SAVE & BACK    →",812,625,245,close_settings,true)
	apply_preferences()

func test_sound() -> void:
	feedback.pulse = 1.0
	sound.play()

func option(parent: Control, title: String, key: String, y: int) -> void:
	label(parent,title,25,y+7,17)
	var choices := ["Dot","Cross"] if key == "cross" else ["Off","On"]
	for i in range(2):
		var active := int(prefs[key]) == i
		var choice := button(parent,choices[i],364+i*106,y,102,toggle_option.bind(key))
		choice.size.y = 39
		if active:
			choice.disabled = true
			var style := StyleBoxFlat.new()
			style.bg_color = Color("#164039")
			style.border_color = Color("#6aedd2")
			style.border_width_bottom = 2
			choice.add_theme_stylebox_override("disabled",style)
			choice.add_theme_color_override("font_disabled_color",Color("#8ef8dc"))

func toggle_option(key: String) -> void:
	prefs[key] = not prefs[key]
	open_settings(return_to_pause)

func palette(parent: Control, title: String, key: String, y: int) -> void:
	label(parent,title,23,y+5,16)
	if key == "target":
		var auto := button(parent,"Auto",239,y,72,set_color.bind(key,-1),prefs[key] == -1)
		auto.size.y = 36
		auto.tooltip_text = "Barva podle zvoleného scénáře."
	for i in range(SWATCHES.size()):
		var swatch := button(parent,"",326+i*42,y,35,set_color.bind(key,i))
		swatch.size.y = 36
		swatch.accessibility_name = title+" "+SWATCHES[i].to_html()
		var style := swatch.get_theme_stylebox("normal") as StyleBoxFlat
		style.bg_color = Color("#0c1722")
		style.border_color = Color.WHITE if prefs[key] == i else Color("#40515b")
		style.set_border_width_all(2 if prefs[key] == i else 1)
		panel(swatch,Vector2(6,6),Vector2(23,24),SWATCHES[i])

func set_color(key: String, index: int) -> void:
	prefs[key] = index
	open_settings(return_to_pause)

func target_color() -> Color:
	return COLORS[mode] if prefs.target == -1 else SWATCHES[prefs.target]

func slider_row(parent: Control, title: String, key: String, low: float, high: float, increment: float, y: int, unit: String) -> void:
	label(parent,title,23,y+6,17)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = increment
	slider.value = prefs[key]
	parent.add_child(slider)
	slider.position = Vector2(165,y+5)
	for state in ["slider","grabber_area","grabber_area_highlight"]:
		var track := StyleBoxFlat.new()
		track.bg_color = Color("#344b59") if state=="slider" else Color("#64e8ca")
		track.content_margin_top = 2
		track.content_margin_bottom = 2
		slider.add_theme_stylebox_override(state,track)
	var thumb := GradientTexture2D.new()
	thumb.width = 9
	thumb.height = 19
	thumb.gradient = Gradient.new()
	thumb.gradient.colors = PackedColorArray([Color.WHITE,Color("#a3f7e6")])
	slider.add_theme_icon_override("grabber",thumb)
	slider.add_theme_icon_override("grabber_highlight",thumb)
	slider.size = Vector2(parent.size.x-325,27)
	var number := SpinBox.new()
	slider.share(number)
	number.suffix = unit
	number.update_on_text_changed = false
	parent.add_child(number)
	number.position = Vector2(parent.size.x-139,y)
	number.size = Vector2(114,38)
	var edit := number.get_line_edit()
	edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	var box_style := StyleBoxFlat.new()
	box_style.bg_color = Color("#09141e")
	box_style.border_color = Color("#405666")
	box_style.set_border_width_all(1)
	edit.add_theme_stylebox_override("normal",box_style)
	edit.add_theme_color_override("font_color",Color("#cffff5"))
	slider.value_changed.connect(func(value: float):
		prefs[key] = value
		apply_preferences()
	)

func reset_preferences() -> void:
	prefs = DEFAULTS.duplicate()
	apply_preferences()
	open_settings(return_to_pause)

func apply_preferences() -> void:
	cam.fov = prefs.fov
	if is_instance_valid(feedback):
		feedback.sensitivity = prefs.sensitivity
		feedback.volume = prefs.volume/100.0
	if not OS.has_feature("web"):
		var full := get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]
		if full != prefs.fullscreen:
			get_window().mode = Window.MODE_FULLSCREEN if prefs.fullscreen else Window.MODE_WINDOWED
	if is_instance_valid(preview_ball):
		var style := preview_ball.get_theme_stylebox("panel") as StyleBoxFlat
		style.bg_color = target_color()
	for t in targets:
		if is_instance_valid(t):
			t.material_override.albedo_color = target_color()
	sound.volume_db = linear_to_db(prefs.volume/100.0*0.5)
	if is_instance_valid(reticle):
		configure_reticle(reticle)
	sound.pitch_scale = prefs.tone
	Engine.max_fps = int(prefs.fps_limit)

func close_settings() -> void:
	var config := ConfigFile.new()
	for key in DEFAULTS:
		config.set_value("player",key,prefs[key])
	var ok := false
	if OS.has_feature("web"):
		ok = JavaScriptBridge.eval("try { localStorage.setItem('forgeaim.preferences', %s); true } catch(e) { false }" % JSON.stringify(config.encode_to_text()),true) == true
	else:
		ok = config.save("user://preferences.cfg") == OK
	if return_to_pause:
		pause_run()
	else:
		menu()
	if not ok:
		label(ui,"Předvolby se podařilo použít pouze pro toto spuštění.",42,692,15,MUTED)

func load_preferences() -> void:
	var config := ConfigFile.new()
	if OS.has_feature("web"):
		var raw = JavaScriptBridge.eval("try { localStorage.getItem('forgeaim.preferences') } catch(e) { null }",true)
		if not raw is String or config.parse(raw) != OK:
			return
	elif config.load("user://preferences.cfg") != OK:
		return
	for key in DEFAULTS:
		var value = config.get_value("player",key,DEFAULTS[key])
		if typeof(value) == typeof(DEFAULTS[key]):
			prefs[key] = value
	prefs.sensitivity = clampf(prefs.sensitivity,0.1,4)
	prefs.fov = clampf(prefs.fov,50,105)
	prefs.size = clampf(prefs.size,1,12)
	prefs.ink = clampi(prefs.ink,0,SWATCHES.size()-1)
	prefs.target = clampi(prefs.target,-1,SWATCHES.size()-1)
	prefs.volume = clampf(prefs.volume,0,100)
	prefs.vertical = clampf(prefs.vertical,0.25,2)
	prefs.gap = clampf(prefs.gap,0,10)
	prefs.thickness = clampf(prefs.thickness,1,6)
	prefs.opacity = clampf(prefs.opacity,15,100)
	prefs.tone = clampf(prefs.tone,0.5,2)
	prefs.fps_limit = clampf(prefs.fps_limit,0,360)

func start(which: int) -> void:
	mode = which
	for t in targets:
		arena.remove_child(t)
		t.queue_free()
	targets.clear()
	segments.resize(6)
	segments.fill(Vector2.ZERO)
	remaining = DURATION
	hits = 0
	shots = 0
	track_time = 0
	first = Vector2.ZERO
	last = Vector2.ZERO
	steer = 0
	tracking_velocity = Vector2.RIGHT * 3.4
	flash = 0
	yaw = 0
	pitch = 0
	cam.rotation = Vector3.ZERO
	for i in range(COUNTS[mode]):
		var t := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = RADII[mode]
		sphere.height = sphere.radius*2
		t.mesh = sphere
		t.material_override = material(target_color())
		arena.add_child(t)
		t.position = spawn_position(t)
		targets.append(t)
	arena.show()
	resume()

func spawn_position(t: MeshInstance3D) -> Vector3:
	if mode == 4:
		var side := -1.0 if t.position.y > 0 else 1.0
		return Vector3(randf_range(-0.9,0.9),side*randf_range(1.7,3.8),-13)
	if mode == 5:
		var side := -1.0 if t.position.x > 0 else 1.0
		var height := randf_range(0.55,2.4) * (-1 if t.position.y > 0 else 1)
		return Vector3(side*randf_range(3.4,5.9),height,-13)
	if mode == 6:
		var lane := targets.find(t)
		if lane < 0:
			lane = targets.size()
		var side := -1.0 if t.position.x > 0 else 1.0
		t.set_meta("speed",-side*randf_range(2.2,4.7))
		return Vector3(side*randf_range(2.4,5.4),(lane-1)*2.1,-13)
	if mode in [7,8]:
		return Vector3(0,0,-13)
	var options: Array[Vector3] = []
	for x in range(-2,3):
		for y in range(-1,2):
			var p := Vector3(x*1.95,y*1.65,-13 if mode != 2 else -20)
			if mode == 2:
				p.x = x * 0.62
				p.y = y * 0.58
			var free := p != t.position
			for other in targets:
				if other.position == p:
					free = false
			if free:
				options.append(p)
	return options.pick_random()

func resume() -> void:
	screen = "run"
	held = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	clear_ui()
	panel(ui,Vector2(24,22),Vector2(472 if prefs.stats else 225,51),BG)
	label(ui,MODES[mode],40,31,20,COLORS[mode])
	if active_series:
		label(ui,"%s   /   %d of 3" % [TITLES[routine],stage+1],510,33,17)
	status = label(ui,"",253,32,19)
	status.visible = prefs.stats
	if prefs.timer:
		panel(ui,Vector2(975,22),Vector2(101,51),BG)
	fps_label = label(ui,"",27,666,16)
	fps_label.visible = prefs.show_fps
	clock_label = label(ui,"",994,29,25)
	clock_label.visible = prefs.timer
	reticle = make_reticle(ui,Vector2(550,360))
	update_hud()

func pause_run() -> void:
	screen = "paused"
	held = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	clear_ui()
	panel(ui,Vector2.ZERO,Vector2(1100,720),Color(0.02,0.04,0.06,0.88))
	label(ui,"Training Paused",382,230,43)
	button(ui,"Resume",400,340,300,resume,true)
	button(ui,"Settings",400,406,300,open_settings.bind(true))
	button(ui,"Discard Round",400,472,300,menu)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and screen == "run":
		pause_run()

func _input(e: InputEvent) -> void:
	if screen == "settings" and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_settings()
		return
	if screen != "run":
		return
	if e.is_action_pressed("ui_cancel"):
		pause_run()
	elif e is InputEventMouseMotion:
		var gain := 0.002 * float(prefs.sensitivity)
		yaw = clampf(yaw-e.screen_relative.x*gain,-0.88,0.88)
		pitch = clampf(pitch-e.screen_relative.y*gain*float(prefs.vertical)*(-1 if prefs.invert else 1),-0.58,0.58)
		cam.rotation = Vector3(pitch,yaw,0)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		held = e.pressed
		if held and not is_tracking():
			var target := aimed_target()
			shots += 1
			var hit := float(target != null)
			segments[clampi(floori((DURATION-remaining)/10),0,5)] += Vector2(hit,1)
			if remaining > DURATION/2:
				first += Vector2(hit,1)
			if remaining <= 10:
				last += Vector2(hit,1)
			if target:
				hits += 1
				target.position = spawn_position(target)
				sound.play()
				flash = 0.09
			update_hud()

func aimed_target() -> MeshInstance3D:
	var forward := -cam.global_transform.basis.z
	for t in targets:
		var offset := t.global_position-cam.global_position
		var along := offset.dot(forward)
		if along > 0 and offset.distance_squared_to(forward*along) <= pow((t.mesh as SphereMesh).radius,2):
			return t
	return null

func _process(delta: float) -> void:
	if screen != "run":
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		pause_run()
		return
	var dt := minf(delta,remaining)
	if mode == 6:
		for target in targets:
			var speed := float(target.get_meta("speed"))
			target.position.x += speed*dt
			if absf(target.position.x) >= 5.6:
				target.position.x = clampf(target.position.x,-5.6,5.6)
				target.set_meta("speed",-speed)
	if is_tracking():
		move_tracking_target(dt)
		var on_target := held and aimed_target() != null
		var units := Vector2(float(on_target),1)
		var elapsed := DURATION-remaining
		for i in range(6):
			var overlap := maxf(0,minf(elapsed+dt,(i+1)*10)-maxf(elapsed,i*10))
			segments[i] += units*overlap
		first += units*clampf(remaining-DURATION/2,0,dt)
		last += units*clampf(10-(remaining-dt),0,dt)
		if on_target:
			if int(track_time+dt) > int(track_time):
				sound.play()
			track_time += dt
			flash = 0.09
	remaining = maxf(0,remaining-dt)
	flash -= dt
	update_hud()
	if remaining <= 0:
		finish()

func is_tracking() -> bool:
	return mode in [1,7,8]

func move_tracking_target(dt: float) -> void:
	if mode == 1:
		steer -= dt
		if steer <= 0:
			direction = Vector2.RIGHT.rotated(randf()*TAU)
			steer = randf_range(0.45,1.3)
		var t := targets[0]
		tracking_velocity = tracking_velocity.lerp(direction*3.4,1.0-exp(-8.0*dt))
		t.position += Vector3(tracking_velocity.x,tracking_velocity.y,0)*dt
		if absf(t.position.x) >= 5 and signf(direction.x) == signf(t.position.x):
			direction.x *= -1
		if absf(t.position.y) >= 3 and signf(direction.y) == signf(t.position.y):
			direction.y *= -1
	elif mode == 7:
		var angle := (DURATION-remaining+dt)*1.12
		targets[0].position = Vector3(4.6*sin(angle),2.1*sin(2*angle),-13)
	else:
		var target := targets[0]
		steer -= dt
		if steer <= 0 or absf(target.position.x) >= 5.4:
			var side := -signf(tracking_velocity.x)
			if absf(target.position.x) >= 5.4:
				side = -signf(target.position.x)
			tracking_velocity.x = side*randf_range(4.0,7.5)
			steer = randf_range(0.28,1.05)
		target.position.x = clampf(target.position.x+tracking_velocity.x*dt,-5.4,5.4)

func score() -> int:
	return roundi(track_time*100) if is_tracking() else hits*100

func accuracy() -> float:
	if is_tracking():
		return 100*track_time/maxf(0.001,DURATION-remaining)
	return 100.0*hits/maxi(1,shots)

func update_hud() -> void:
	status.text = "%d pts    %.1f %%" % [score(),accuracy()]
	clock_label.text = "%02d s" % ceili(remaining)
	clock_label.modulate = Color("#ffc378") if remaining <= 10 else Color.WHITE
	if prefs.show_fps:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	var ink: Color = SWATCHES[prefs.ink]
	if flash > 0 and prefs.hit_flash:
		ink = COLORS[mode] if ink != COLORS[mode] else Color.WHITE
	if reticle.ink != ink:
		reticle.ink = ink
		reticle.queue_redraw()

func fraction(v: Vector2) -> String:
	return "%.1f %%" % (100*v.x/v.y) if v.y > 0 else "—"

func finish() -> void:
	screen = "result"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var record := {"mode":mode,"score":score(),"acc":accuracy(),"first":fraction(first),"last":fraction(last),"date":Time.get_datetime_string_from_system(false,true),"hits":hits,"shots":shots,"seconds":track_time}
	var points: Array = []
	var percentages: Array = []
	for v in segments:
		points.append(roundi(v.x*100))
		percentages.append(100*v.x/v.y if v.y > 0 else null)
	record["points"] = points
	record["percentages"] = percentages
	history.append(record)
	write_history()
	show_result(history.size()-1)

func show_result(index: int) -> void:
	screen = "result"
	var record: Dictionary = history[index]
	mode = int(record.mode)
	var rounds: Array = []
	for i in range(index+1):
		if int(history[i].mode) == mode:
			rounds.append(history[i])
	var scores: Array = []
	var accuracies: Array = []
	var best := 0
	for r in rounds:
		best = maxi(best,int(r.score))
	for r in rounds.slice(maxi(0,rounds.size()-8)):
		scores.append(r.score)
		accuracies.append(r.acc)
	shell("TRAINING INSIGHTS")
	var tier := Rank.level(mode,int(record.score))
	badge(ui,tier,382,92,80)
	label(ui,Rank.title(tier),470,99,24,Rank.tint(tier))
	var goal := "MAX RANK"
	if tier < Rank.RADIANT:
		goal = "%d pts → %s" % [Rank.threshold(mode,tier+1)-int(record.score),Rank.title(tier+1)]
	label(ui,goal,470,140,14,MUTED)
	label(ui,MODES[mode],28,92,37)
	label(ui,"%s   /   Round #%d" % [record.date,rounds.size()],31,150,16,MUTED)
	var side := surface(Vector2(26,200),Vector2(242,364),PANEL)
	label(side,"Round Summary",16,16,23)
	var names := ["Score","Accuracy","Personal Best","First 30 s","Last 10 s"]
	var values := ["%d pts" % record.score,"%.1f %%" % record.acc,"%d pts" % best,record.first,record.last]
	for i in range(5):
		label(side,names[i],17,69+i*56,15,MUTED)
		label(side,values[i],17,89+i*56,19,COLORS[mode])
	var offset := maxi(1,rounds.size()-7)
	chart(Vector2(282,200),"Points per 10 s",record.get("points",[]),false,0)
	chart(Vector2(685,200),"Accuracy per 10 s (%)",record.get("percentages",[]),true,0)
	chart(Vector2(282,389),"Score by Round",scores,false,offset)
	chart(Vector2(685,389),"Accuracy by Round (%)",accuracies,true,offset)
	if is_tracking() and record.has("seconds"):
		label(ui,"Time on Target   %.1f / 60 s" % record.seconds,29,575,17,MUTED)
	elif record.has_all(["hits","shots"]):
		label(ui,"%d hits / %d clicks" % [record.hits,record.shots],29,575,17,MUTED)
	label(ui,save_warning,335,575,15)
	button(ui,"Replay Task",27,626,250,start.bind(mode),true)
	button(ui,"Lobby",296,626,150,menu)
	button(ui,"History",466,626,150,show_history)
	if active_series:
		label(ui,"%s   /   %d of 3" % [TITLES[routine],stage+1],710,111,19,COLORS[mode])
		if stage < 2:
			button(ui,"Next   →   "+MODES[ROUTINES[routine][stage+1]],721,626,349,next_stage,true)
		else:
			label(ui,"Playlist Complete",735,638,21,COLORS[mode])
	if rounds.size() > 1:
		var prior: Dictionary = rounds[-2]
		label(ui,"vs. Previous Round   %+d pts    %+.1f pp" % [int(record.score)-int(prior.score),float(record.acc)-float(prior.acc)],692,151,15,MUTED)

func chart(pos: Vector2, title: String, data: Array, percent: bool, first_round: int) -> void:
	var card := surface(pos,Vector2(388,175),PANEL)
	label(card,title,16,10,18)
	if data.is_empty() or data.all(func(v): return v == null):
		var msg := "Pro toto kolo chybí časový záznam." if data.is_empty() else "V tomto kole neproběhl výstřel."
		label(card,msg,17,85,15,MUTED)
		return
	var graph := preload("res://trend.gd").new()
	graph.samples = data
	graph.percentage = percent
	graph.first_round = first_round
	graph.line_color = COLORS[mode]
	card.add_child(graph)
	graph.position = Vector2(8,52)
	graph.size = Vector2(363,107)

func show_history() -> void:
	screen = "history"
	active_series = false
	shell("HISTORY")
	label(ui,"Training History",42,103,43)
	label(ui,"Date & Time",50,199,17,MUTED)
	label(ui,"Task",335,199,17,MUTED)
	label(ui,"Score",575,199,17,MUTED)
	label(ui,"Accuracy",680,199,17,MUTED)
	label(ui,"First 30 s   /   Last 10 s",830,199,17,MUTED)
	var scroll := ScrollContainer.new()
	ui.add_child(scroll)
	scroll.position = Vector2(42,241)
	scroll.size = Vector2(1016,348)
	var rows := VBoxContainer.new()
	scroll.add_child(rows)
	for n in range(history.size()-1,-1,-1):
		var r: Dictionary = history[n]
		var row := panel(rows,Vector2.ZERO,Vector2(990,46),PANEL)
		row.custom_minimum_size = Vector2(990,46)
		var detail := button(row,r.date + "   →",0,0,275,show_result.bind(n))
		detail.tooltip_text = "Otevřít výsledek a grafy"
		label(row,MODES[int(r.mode)],293,10,16)
		label(row,str(int(r.score)),533,10,16)
		label(row,"%.1f %%" % r.acc,638,10,16)
		label(row,"%s   /   %s" % [r.first,r.last],788,10,16)
	if history.is_empty():
		label(ui,"Po dokončení prvního kola tu uvidíš svůj výsledek.",50,263,20)
	button(ui,"Select a Task",42,617,210,menu)

func read_history() -> void:
	var raw := ""
	if OS.has_feature("web"):
		var data = JavaScriptBridge.eval("try { localStorage.getItem('forgeaim.history.v1') } catch(e) { null }",true)
		if data is String:
			raw = data
	elif FileAccess.file_exists(SAVE):
		raw = FileAccess.get_file_as_string(SAVE)
	if raw.is_empty():
		return
	var parsed = JSON.parse_string(raw)
	if parsed is Array:
		for row in parsed:
			if row is Dictionary and row.has_all(["mode","score","acc","date","first","last"]) and int(row.mode) in range(MODES.size()):
				history.append(row)

func write_history() -> void:
	var raw := JSON.stringify(history)
	var ok := false
	if OS.has_feature("web"):
		ok = JavaScriptBridge.eval("try { localStorage.setItem('%s', %s); true } catch(e) { false }" % [KEY,JSON.stringify(raw)],true) == true
	else:
		var file := FileAccess.open(SAVE,FileAccess.WRITE)
		if file:
			file.store_string(raw)
			file.flush()
			ok = file.get_error() == OK
	save_warning = "" if ok else "Uložení selhalo. Výsledek je dostupný v této relaci."
