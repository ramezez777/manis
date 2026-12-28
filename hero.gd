extends Node2D
## Героиня-марионетка. Точка (0,0) находится у подошв. Размеры - в пикселях исходного рисунка.

signal arrived

const ORIGIN := Vector2(372,900)
const STRIDE := 330.0
# Общий холст деталей нарядов, нарисованных tools/outfits.py.
const CANVAS := Vector2(250,380)
## Наряд под каждую картину. Ключ - имя мира; незнакомому миру достаётся "home".
## Деталь: [файл в art/hero, место на рисунке]. gait - ширина шага, head_above - голова поверх одежды.
const OUTFITS := {
	"home":{"gait":1.0,"head_above":true,"head":["head_hat",Vector2(277,408)],"body":["body",Vector2(284,527)],
		"thigh":["thigh",Vector2(356,703)],"shin":["shin",Vector2(348,767)]},
	"market":{"gait":0.8,"head_above":false,"head":["market_head",CANVAS],"body":["market_body",CANVAS],
		"thigh":["market_thigh",CANVAS],"shin":["market_shin",CANVAS],"arm":["market_arm",CANVAS]},
	"village":{"gait":0.55,"head_above":false,"head":["head_bow",Vector2(313,432)],"body":["village_body",CANVAS],
		"thigh":["village_thigh",CANVAS],"shin":["village_shin",CANVAS],"arm":["village_arm",CANVAS]}}
var target := Vector2.ZERO
var moving := false
var speed := 1.0
var depth := func(_y): return 0.5
var floor_clamp := func(p): return p
var talking := false
var phase := 0.0
var clock := 0.0
var step_mix := 0.0
var facing := 1.0
var base_scale := 0.5
var root := Node2D.new()
var torso := Node2D.new()
var head := Node2D.new()
var arm := Node2D.new()
var parts := {}
var outfit := ""
var gait := 1.0
var legs: Array[Node2D] = []
var knees: Array[Node2D] = []
var reach := 0.0

func piece(slot:String, pivot:Vector2, parent:Node2D):
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(sprite)
	if not parts.has(slot):
		parts[slot] = []
	parts[slot].append([sprite,pivot])

func _init():
	add_child(root)
	for i in 2:
		var hip := Vector2(360 if i == 0 else 380, 714)
		var leg := Node2D.new()
		leg.position = hip - ORIGIN
		var knee := Node2D.new()
		knee.position = Vector2(-5,67)
		# Рисунок ноги один, у дальней он темнее.
		var pivot := Vector2(376,714)
		piece("shin",pivot + knee.position,knee)
		leg.add_child(knee)
		piece("thigh",pivot,leg)
		if i == 0:
			leg.modulate = Color(0.72,0.72,0.8)
		root.add_child(leg)
		legs.append(leg)
		knees.append(knee)
	var waist := Vector2(362,714)
	torso.position = waist - ORIGIN
	root.add_child(torso)
	var neck := Vector2(368,540)
	head.position = neck - waist
	torso.add_child(head)
	piece("head",neck,head)
	piece("body",waist,torso)
	var shoulder := Vector2(354,574)
	arm.position = shoulder - waist
	torso.add_child(arm)
	piece("arm",shoulder,arm)
	wear("home")

func wear(place:String):
	outfit = place if OUTFITS.has(place) else "home"
	var look: Dictionary = OUTFITS[outfit]
	gait = look["gait"]
	for slot in parts:
		for p in parts[slot]:
			p[0].visible = look.has(slot)
			if look.has(slot):
				p[0].texture = load("res://art/hero/%s.png" % look[slot][0])
				p[0].position = look[slot][1] - p[1]
	# Уши шапки лежат поверх пальто, шея - под воротником.
	torso.move_child(head,1 if look["head_above"] else 0)

## Переодевание со вспышкой: краски картины перекрашивают одежду.
func transform_to(place:String):
	var t := create_tween()
	t.tween_property(self,"modulate",Color(4,3.4,2.2),0.28)
	t.tween_callback(wear.bind(place))
	t.tween_property(self,"modulate",Color.WHITE,0.45)
	return t.finished

func go(to:Vector2):
	target = to
	moving = true
	if absf(to.x - position.x) > 4:
		facing = signf(to.x - position.x)

func stop():
	moving = false

func face(x:float):
	if absf(x - position.x) > 4:
		facing = signf(x - position.x)

func use_hands():
	var t := create_tween()
	t.tween_property(self,"reach",1.0,0.16)
	t.tween_property(self,"reach",0.0,0.3)

func _process(delta:float):
	clock += delta
	base_scale = depth.call(position.y)
	if moving:
		var step := STRIDE * base_scale * 1.25 * speed * delta
		var left := position.distance_to(target)
		if left <= step:
			position = target
			moving = false
			arrived.emit()
		else:
			position = floor_clamp.call(position.move_toward(target,step))
		phase += minf(step,left) / (STRIDE * gait * base_scale) * TAU
	step_mix = move_toward(step_mix,1.0 if moving else 0.0,delta * 7)
	pose()

func pose():
	scale = Vector2(base_scale,base_scale)
	root.scale.x = facing
	var lowest := -1000.0
	for i in 2:
		var p := phase + PI * i
		var stand := 0.1 if i == 0 else -0.06
		legs[i].rotation = lerpf(stand,-0.46 * gait * sin(p),step_mix)
		knees[i].rotation = lerpf(0.0,(0.12 + 0.75 * maxf(0,cos(p))) * gait,step_mix)
		for sole in [Vector2(-22,117),Vector2(36,117)]:
			var at: Vector2 = legs[i].position + (knees[i].position + sole.rotated(knees[i].rotation)).rotated(legs[i].rotation)
			lowest = maxf(lowest,at.y)
	root.position.y = -lowest
	var breath := sin(clock * 2.1)
	arm.rotation = 0.3 * gait * sin(phase + PI) * -step_mix - 0.7 * reach
	torso.rotation = 0.035 * step_mix + 0.16 * reach
	torso.scale.y = 1.0 + 0.006 * breath * (1.0 - step_mix)
	head.rotation = 0.012 * breath + 0.02 * sin(phase * 2) * step_mix
	if talking:
		head.rotation += 0.03 * sin(clock * 9)
