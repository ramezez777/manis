extends Node2D
## Локация: фон, предметы и активные места. Координаты - пиксели картины высотой 941.

const Flame := preload("res://flame.gd")
const SIZE := {"hall":1672.0,"market":4200.0,"village":4300.0}
# Верхняя граница пола (x, y); нижняя - вторым числом в FLOOR.
const PATH := {
	"hall":[Vector2(0,822),Vector2(1672,822)],
	"market":[Vector2(0,745),Vector2(380,745),Vector2(410,768),Vector2(1150,768),Vector2(1210,745),Vector2(1560,745),
		Vector2(1690,780),Vector2(2370,785),Vector2(2410,842),Vector2(2710,842),Vector2(2750,745),Vector2(3050,745),Vector2(3100,846),Vector2(4200,846)],
	"village":[Vector2(0,822),Vector2(4300,822)]}
const FLOOR := {"hall":Vector2(915,60),"market":Vector2(850,150),"village":Vector2(874,130)}
const SCALES := {"hall":[822.0,0.8,915.0,0.94],"market":[745.0,0.76,850.0,0.88],"village":[822.0,0.84,874.0,0.9]}
# [id, подпись, область, куда подойти]
const SPOTS := {
	"hall":[
		["lock","Дверь с двенадцатью замками",Rect2(668,150,352,640),Vector2(845,840)],
		["market","Картина с улиткой",Rect2(428,320,182,232),Vector2(500,835)],
		["village","Картина с деревней",Rect2(440,72,166,232),Vector2(560,835)],
		["snow","Зимняя картина",Rect2(74,92,176,214),Vector2(190,835)],
		["forest","Осенняя картина",Rect2(260,92,166,214),Vector2(330,835)],
		["islands","Летающие острова",Rect2(70,330,174,220),Vector2(190,835)],
		["lighthouse","Маяк",Rect2(254,330,160,220),Vector2(330,835)],
		["observatory","Обсерватория",Rect2(1077,92,166,214),Vector2(1150,835)],
		["maze","Лабиринт",Rect2(1256,92,150,214),Vector2(1330,835)],
		["volcano","Вулкан",Rect2(1420,92,152,214),Vector2(1490,835)],
		["crystals","Пещера",Rect2(1077,330,168,220),Vector2(1150,835)],
		["trees","Дома на дереве",Rect2(1248,330,168,220),Vector2(1330,835)],
		["deer","Олень в руинах",Rect2(1428,330,146,220),Vector2(1490,835)]],
	"market":[
		["exit","Вернуться в зал",Rect2(135,505,192,288),Vector2(240,812)],
		["forge","Горн",Rect2(860,470,280,280),Vector2(1195,790)],
		["rabbit","Заяц-кузнец",Rect2(430,440,360,315),Vector2(395,800)],
		["stall","Овощная лавка",Rect2(1290,400,235,300),Vector2(1440,790)],
		["slime","Блестящий след",Rect2(2030,745,280,60),Vector2(2010,835)],
		["queen","Её Медлительность",Rect2(1700,190,700,570),Vector2(1670,815)],
		["cheese","Торговец сыром",Rect2(2625,410,120,280),Vector2(2790,800)],
		["knight","Рыцарь",Rect2(2415,465,300,370),Vector2(2380,843)],
		["bed","Грядка",Rect2(3120,620,640,220),Vector2(3070,848)],
		["imp","Садовник",Rect2(3800,615,287,212),Vector2(3780,848)]],
	"village":[
		["exit","Вернуться в зал",Rect2(230,530,192,288),Vector2(326,845)],
		["leaf","Кленовый лист",Rect2(490,830,85,60),Vector2(480,860)],
		["lamp","Ручной фонарь",Rect2(645,520,108,165),Vector2(690,850)],
		["stone","Каменный Фонарь",Rect2(1190,466,260,350),Vector2(1165,850)],
		["windows","Дом с жёлтыми окнами",Rect2(770,480,400,215),Vector2(960,850)],
		["dark","Тьма за мостом",Rect2(1500,0,2800,941),Vector2(1450,855)],
		["moon","Лунная дорожка",Rect2(2900,668,320,132),Vector2(3058,840)],
		["bell","Колокол",Rect2(3770,530,196,215),Vector2(3745,850)],
		["carp","Небесный Карп",Rect2(3270,60,800,400),Vector2(3400,850)]]}
var place := ""
var state := {}
var props := {}
var dark: Node2D

func setup(where:String, flags:Dictionary):
	place = where
	state = flags
	if place == "hall":
		sprite("bg","hall",Vector2.ZERO)
	else:
		sprite("bg_a",place + "_a",Vector2.ZERO)
		sprite("bg_b",place + "_b",Vector2(SIZE[place]/2,0))
	match place:
		"hall":
			sprite("lock1","lock1",Vector2(736,200))
			sprite("lock2","lock2",Vector2(823,200))
		"market":
			sprite("exit","exit",Vector2(135,508))
			sprite("shell","shell_nokey",Vector2(2130,400))
			sprite("slime","slime",Vector2(2050,752))
			sprite("rabbit","rabbit",Vector2(430,440))
			sprite("bed_dry","bed_dry",Vector2(3120,650))
			sprite("bed_grown","bed_grown",Vector2(3120,590))
			sprite("imp","imp",Vector2(3800,615))
			var fire := Flame.new()
			fire.position = Vector2(990,706)
			add_child(fire)
		"village":
			sprite("exit","exit",Vector2(230,533))
			sprite("carp","carp",Vector2(3260,0))
			sprite("key","key1",Vector2(3236,418)).scale = Vector2(0.62,0.62)
			sprite("leaf","leaf",Vector2(492,832))
			sprite("lamp","lamp_off",Vector2(650,528))
			sprite("stone_off","stone_off",Vector2(1190,466))
			sprite("stone_lit","stone_lit",Vector2(1190,466))
			sprite("tower","tower",Vector2(3700,378)).scale = Vector2(0.8,0.8)
			sprite("bell_cracked","bell_cracked",Vector2(3780,532)).scale = Vector2(0.8,0.8)
			sprite("bell_ok","bell_ok",Vector2(3780,532)).scale = Vector2(0.8,0.8)
			dark = Node2D.new()
			dark.z_index = 5
			add_child(dark)
			for strip in [[1440.0,1720.0,0.0,0.95],[1720.0,4400.0,0.95,0.98]]:
				var p := Polygon2D.new()
				p.polygon = PackedVector2Array([Vector2(strip[0],0),Vector2(strip[1],0),Vector2(strip[1],941),Vector2(strip[0],941)])
				var a := Color(0.03,0.07,0.13,strip[2])
				var b := Color(0.03,0.07,0.13,strip[3])
				p.vertex_colors = PackedColorArray([a,b,b,a])
				dark.add_child(p)
	refresh()

func sprite(id:String, file:String, at:Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/world/%s.png" % file)
	s.centered = false
	s.position = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)
	props[id] = s
	return s

func has(flag:String) -> bool:
	return state.get(flag,false)

func refresh():
	var show_if := {}
	match place:
		"hall":
			show_if = {"lock1":has("lock1"),"lock2":has("lock2")}
		"market":
			show_if = {"shell":has("fed"),"slime":has("fed") and not has("slime_taken"),"bed_dry":not has("watered"),"bed_grown":has("watered")}
		"village":
			show_if = {"leaf":not has("leaf_taken"),"lamp":not has("lamp_taken"),"stone_off":not has("lit"),"stone_lit":has("lit"),
				"bell_cracked":not has("bell_fixed"),"bell_ok":has("bell_fixed"),"carp":has("rung"),"key":has("rung") and not has("key2_taken")}
			dark.visible = not has("lit")
	for id in show_if:
		props[id].visible = show_if[id]

func active(id:String) -> bool:
	match id:
		"slime": return has("fed") and not has("slime_taken")
		"leaf": return not has("leaf_taken")
		"lamp": return not has("lamp_taken")
		"dark": return not has("lit")
		"moon","bell": return has("lit")
		"carp": return has("rung")
	return true

func spots() -> Array:
	return SPOTS[place].filter(func(s): return active(s[0]))

func spot_at(p:Vector2) -> Array:
	for s in spots():
		if s[2].has_point(p):
			return s
	return []

func spot(id:String) -> Array:
	for s in SPOTS[place]:
		if s[0] == id:
			return s
	return []

func top_at(x:float) -> float:
	var line: Array = PATH[place]
	for i in range(1,line.size()):
		if x <= line[i].x:
			return lerpf(line[i-1].y,line[i].y,inverse_lerp(line[i-1].x,line[i].x,x))
	return line[-1].y

func on_floor(p:Vector2) -> Vector2:
	var right: float = SIZE[place] - FLOOR[place].y
	if place == "village" and not has("lit"):
		right = 1470
	p.x = clampf(p.x,FLOOR[place].y,right)
	p.y = clampf(p.y,top_at(p.x),FLOOR[place].x)
	return p

func depth(y:float) -> float:
	var s: Array = SCALES[place]
	return remap(clampf(y,s[0],s[2]),s[0],s[2],s[1],s[3])
