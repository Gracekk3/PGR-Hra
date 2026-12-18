extends Control

const NAMES := ["Iron","Bronze","Silver","Gold","Platinum","Diamond","Ascendant","Immortal","Radiant"]
const PALETTE := ["#a0a5ae","#e8a579","#d5e5f0","#ffce61","#66e0dc","#c297ff","#54f7aa","#ff536f","#fff0ae"]
const LIMITS := [
	[0,2000,4000,6000,8000,10000,12000,15000,18000],
	[0,900,1500,2100,2700,3300,3900,4500,5100],
	[0,1000,2000,3000,4000,5000,6000,7500,9000],
	[0,1600,3200,4800,6400,8000,9600,12000,14400],
	[0,1200,2400,3600,4800,6000,7200,9000,10800],
	[0,1000,2000,3000,4000,5000,6000,7500,9000],
	[0,1200,2400,3600,4800,6000,7200,9000,10800],
	[0,1200,1800,2400,3000,3600,4200,4800,5400],
	[0,600,1200,1800,2400,3000,3600,4200,4800]
]
var tier := -1

const RADIANT := 24

static func group(index: int) -> int:
	return floori(index/3.0)

static func threshold(task: int, index: int) -> int:
	var base := group(index)
	var low: int = LIMITS[task][base]
	if index == RADIANT:
		return low
	var high: int = LIMITS[task][base+1]
	# Click tasks award points in multiples of 100.
	return low + 100*roundi((high-low)*(index%3)/300.0)

static func level(task: int, points: int) -> int:
	for i in range(RADIANT,-1,-1):
		if points >= threshold(task,i):
			return i
	return -1

static func title(index: int) -> String:
	if index < 0:
		return "Unranked"
	if index == RADIANT:
		return "Radiant"
	return "%s %d" % [NAMES[group(index)],index%3+1]

static func tint(index: int) -> Color:
	return Color("#889ba9") if index < 0 else Color(PALETTE[group(index)])

# The supplied sheet lists division 3 at the top and division 1 at the bottom.
const CENTERS := [192,338,484,630,776,921,1069,1217]
const ROWS := [640,515,379]
const HEIGHTS := [86,86,108]
static var sheet: ImageTexture
static var mask: ShaderMaterial

func _ready() -> void:
	if sheet == null:
		var source := Image.new()
		var data := FileAccess.get_file_as_bytes("res://ranks.dat")
		if source.load_png_from_buffer(data) != OK:
			push_error("Cannot read rank sheet")
			return
		sheet = ImageTexture.create_from_image(source)
		mask = ShaderMaterial.new()
		mask.shader = preload("res://badge.gdshader")
	material = mask
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _draw() -> void:
	if sheet == null:
		return
	var region := Rect2(758,796,84,84)
	if tier == RADIANT:
		region = Rect2(1335,327,102,151)
	elif tier >= 0:
		var row := tier%3
		var center := Vector2(CENTERS[group(tier)],ROWS[row])
		var extent := Vector2(HEIGHTS[row],HEIGHTS[row])
		region = Rect2(center-extent/2,extent)
	var dims := region.size * (size.x/region.size.y)
	draw_texture_rect_region(sheet,Rect2((size-dims)/2,dims),region)
