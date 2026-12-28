extends Control
## Движок: ходьба, камера, сумка, диалоги, просмотр картин, сохранение.

const World := preload("res://world.gd")
const Hero := preload("res://hero.gd")
const Story := preload("res://story.gd")
const K := 720.0 / 941.0
const VIEW := Vector2(1280,720)
const GOLD := Color("ffcf77")
const INK := Color("102431")
const START := {"hall":Vector2(845,870),"market":Vector2(330,830),"village":Vector2(400,855)}

# Первый язык основной: на нём написаны тексты в коде. Остальные лежат в i18n/<код>.po.
const LANGUAGES := [["en","English"],["ru","Русский"]]

var save_path := "user://frames2.cfg"
var settings_path := "user://settings.cfg"
var place := "house"
var flags := {}
var items: Array = []
var selected := ""
var busy := false
var story := Story.new()
var world: Node2D
var hero: Node2D
var pending := []
var lines: Array = []
var line := ""
var look_id := ""
var language_button: Button
var after := Callable()
var cam := 0.0
var last_exit := "hall"
var hint_time := 0.0

var stage := Control.new()
var view := Node2D.new()
var cover := TextureRect.new()
var marks := Control.new()
var fade := ColorRect.new()
var caption := PanelContainer.new()
var who := Label.new()
var words := Label.new()
var tip := Label.new()
var bag := HBoxContainer.new()
var bar := Control.new()
var note := Label.new()
var closeup := Control.new()
var live: SubViewport
var live_world: Node2D

func _ready():
	story.game = self
	load_language()
	stage.size = VIEW
	stage.clip_contents = true
	stage.gui_input.connect(on_stage_input)
	add_child(stage)
	view.scale = Vector2(K,K)
	stage.add_child(view)
	marks.size = VIEW
	marks.mouse_filter = MOUSE_FILTER_IGNORE
	marks.draw.connect(draw_marks)
	stage.add_child(marks)
	build_title()
	build_hud()
	closeup.size = VIEW
	closeup.visible = false
	add_child(closeup)
	build_caption()
	language_button = button("",next_language,self,Vector2(1146,14),Vector2(120,42))
	language_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	language_button.add_theme_font_size_override("font_size",17)
	show_language()
	fade.color = Color(INK.darkened(0.5),0)
	fade.size = Vector2(1280,820)
	fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(fade)
	# Живая деревня внутри рамы в зале и панорамы при просмотре картин.
	live = SubViewport.new()
	live.size = Vector2i(1180,264)
	live.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(live)
	load_game()
	if place != "house":
		enter(place)

# ---------- оформление

func box(fill:Color, border:=GOLD, radius:=14, width:=2) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = border
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	b.content_margin_left = 18
	b.content_margin_right = 18
	b.content_margin_top = 8
	b.content_margin_bottom = 10
	return b

func button(title:String, action:Callable, parent:Control, at:Vector2, area:Vector2) -> Button:
	var b := Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",box(INK,GOLD,22))
	b.add_theme_stylebox_override("hover",box(Color("884020"),GOLD,22))
	b.add_theme_stylebox_override("pressed",box(Color("5c2a14"),GOLD,22))
	b.position = at
	b.size = area
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func text(l:Label, font:int, color:Color, parent:Control) -> Label:
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func build_title():
	cover.texture = load("res://art/house.png")
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.size = VIEW
	cover.mouse_filter = MOUSE_FILTER_IGNORE
	stage.add_child(cover)

func build_hud():
	bar.position = Vector2(0,720)
	bar.size = Vector2(1280,100)
	add_child(bar)
	bag.position = Vector2(24,10)
	bag.add_theme_constant_override("separation",10)
	bar.add_child(bag)
	text(note,20,Color.WHITE,bar)
	note.position = Vector2(30,34)
	button("Hint",show_hints,bar,Vector2(960,27),Vector2(150,46)).name = "Hint"
	button("Restart",ask_reset,bar,Vector2(1122,27),Vector2(134,46)).name = "Reset"
	button("Enter",start,bar,Vector2(1100,27),Vector2(156,46)).name = "Start"
	refresh_bag()

func build_caption():
	caption.add_theme_stylebox_override("panel",box(Color(INK,0.94),GOLD,12))
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	caption.visible = false
	add_child(caption)
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	caption.add_child(column)
	text(who,17,GOLD,column)
	text(words,23,Color.WHITE,column)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size = Vector2(820,0)
	words.size = Vector2(820,0)
	text(tip,18,Color.WHITE,self)
	tip.add_theme_color_override("font_outline_color",INK)
	tip.add_theme_constant_override("outline_size",10)

func refresh_bag():
	for c in bag.get_children():
		bag.remove_child(c)
		c.queue_free()
	var inside := place != "house"
	bar.get_node("Start").visible = not inside
	bar.get_node("Hint").visible = inside
	bar.get_node("Reset").visible = inside
	note.visible = not inside or items.is_empty()
	note.text = "There's a light in the attic. But nobody has lived here for forty years…" if not inside else "Your bag is empty. Click the floor to walk, or an object to examine it."
	for id in items:
		var b := Button.new()
		b.custom_minimum_size = Vector2(80,80)
		b.focus_mode = Control.FOCUS_NONE
		b.icon = load("res://art/world/%s.png" % Story.ICONS.get(id,id))
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		if id == "key2":
			b.add_theme_color_override("icon_normal_color",Color("9fdcff"))
			b.add_theme_color_override("icon_hover_color",Color("9fdcff"))
		var on: bool = id == selected
		for s in ["normal","hover","pressed"]:
			var look_ := box(Color("884020") if on or s == "hover" else INK.lightened(0.08),GOLD if on else Color(GOLD,0.4),12,3 if on else 2)
			for m in ["left","right","top","bottom"]:
				look_.set("content_margin_" + m,7)
			b.add_theme_stylebox_override(s,look_)
		b.pressed.connect(pick.bind(id))
		b.mouse_entered.connect(func(): tip.text = tr(Story.ITEMS[id][0]))
		b.mouse_exited.connect(func(): tip.text = "")
		bag.add_child(b)

# ---------- переходы

func start():
	travel("hall")

func travel(where:String):
	if busy:
		return
	busy = true
	closeup.visible = false
	hush()
	var t := create_tween()
	t.tween_property(fade,"color:a",1.0,0.3)
	await t.finished
	last_exit = place
	# В картину девочка входит в своём пальто, и краски переодевают её на глазах.
	enter(where,where != "hall")
	t = create_tween()
	t.tween_property(fade,"color:a",0.0,0.35)
	await t.finished
	if where != "hall":
		await hero.transform_to(where)
	busy = false
	story.arrival(where)
	save_game()

func enter(where:String, changing:=false):
	place = where
	cover.visible = false
	closeup.visible = false
	selected = ""
	pending = []
	tip.text = ""
	if world:
		view.remove_child(world)
		world.queue_free()
	world = World.new()
	world.setup(where,flags)
	view.add_child(world)
	hero = Hero.new()
	hero.depth = world.depth
	hero.floor_clamp = world.on_floor
	hero.wear("home" if changing else where)
	hero.position = START[where]
	if where == "hall" and last_exit in ["market","village"]:
		hero.position = world.spot(last_exit)[3]
	hero.arrived.connect(on_arrived)
	world.add_child(hero)
	if world.dark:
		# Тьма закрывает героиню, но не интерфейс.
		world.move_child(world.dark,-1)
	if where == "hall":
		watch("village")
		var small := AtlasTexture.new()
		small.atlas = live.get_texture()
		small.region = Rect2(330,0,204,264)
		var inside := TextureRect.new()
		inside.texture = small
		inside.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		inside.position = Vector2(451,108)
		inside.size = Vector2(143,185)
		inside.mouse_filter = MOUSE_FILTER_IGNORE
		inside.modulate = Color(0.9,0.9,0.9)
		world.add_child(inside)
		world.move_child(inside,hero.get_index())
	cam = clampf(hero.position.x * K - 640,0,World.SIZE[where] * K - 1280)
	refresh_bag()

func watch(where:String):
	if live_world:
		live.remove_child(live_world)
		live_world.queue_free()
	live_world = World.new()
	live_world.setup(where,flags)
	live_world.scale = Vector2.ONE * (1180.0 / World.SIZE[where])
	live.add_child(live_world)

# ---------- картина крупным планом

func look(id:String):
	look_id = id
	for c in closeup.get_children():
		closeup.remove_child(c)
		c.queue_free()
	var shade := ColorRect.new()
	shade.color = Color(0.02,0.04,0.06,0.86)
	shade.size = VIEW
	closeup.add_child(shade)
	var area: Rect2
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.mouse_filter = MOUSE_FILTER_IGNORE
	if Story.LATER.has(id):
		var part := AtlasTexture.new()
		part.atlas = load("res://art/world/hall.png")
		part.region = Story.LATER[id][0]
		art.texture = part
		var high := 440.0
		area = Rect2(0,150,high * part.region.size.x / part.region.size.y,high)
		area.position.x = 640 - area.size.x / 2
	else:
		watch(id)
		art.texture = live.get_texture()
		area = Rect2(50,215,1180,1180.0 * 941 / World.SIZE[id])
	var frame := Panel.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel",box(Color("2a1a0c"),Color("c8923a"),6,10))
	frame.position = area.position - Vector2(16,16)
	frame.size = area.size + Vector2(32,32)
	closeup.add_child(frame)
	art.position = area.position
	art.size = area.size
	closeup.add_child(art)
	closeup.visible = true
	if Story.LATER.has(id):
		button("Step back",leave_look,closeup,Vector2(562,650),Vector2(156,46))
		talk(["Me: " + Story.LATER[id][1],"Me: My fingers just press against the canvas. This frame won't let me in yet."])
		return
	var zoom: float = 1180.0 / World.SIZE[id]
	var i := 0
	var taken := [12.0,12.0]
	var signs: Array = story.signs(id)
	signs.sort_custom(func(a,b): return a[0].x < b[0].x)
	for s in signs:
		var at: Vector2 = area.position + s[0] * zoom
		var l := Label.new()
		l.text = s[1]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_stylebox_override("normal",box(Color(INK,0.95),GOLD,8,1))
		text(l,17,Color.WHITE,closeup)
		l.reset_size()
		l.size = l.get_minimum_size()
		var up := i % 2 == 1
		l.position = Vector2(clampf(maxf(at.x - l.size.x / 2,taken[i % 2]),12,1268 - l.size.x),area.position.y - 30 - l.size.y if up else area.end.y + 30)
		taken[i % 2] = l.position.x + l.size.x + 12
		var thread := Line2D.new()
		thread.width = 2
		thread.default_color = GOLD
		thread.points = PackedVector2Array([at,Vector2(clampf(at.x,l.position.x + 10,l.position.x + l.size.x - 10),l.position.y + (l.size.y if up else 0.0))])
		closeup.add_child(thread)
		var dot := Polygon2D.new()
		var ring := PackedVector2Array()
		for a in 20:
			ring.append(Vector2.from_angle(a * TAU / 20) * 7)
		dot.polygon = ring
		dot.color = GOLD
		dot.position = at
		closeup.add_child(dot)
		var t := dot.create_tween().set_loops()
		t.tween_property(dot,"scale",Vector2(1.6,1.6),0.6)
		t.tween_property(dot,"scale",Vector2.ONE,0.6)
		i += 1
	button("Enter the painting",func(): travel(id),closeup,Vector2(420,640),Vector2(220,50))
	button("Step back",leave_look,closeup,Vector2(660,640),Vector2(200,50))

func leave_look():
	hush()
	closeup.visible = false
	watch("village")

# ---------- реплики

func say(line:String):
	talk(["Me: " + line])

func talk(list:Array, then:=Callable()):
	lines = list.duplicate()
	after = then
	next_line()

func next_line():
	if lines.is_empty():
		hush()
		var then := after
		after = Callable()
		if then.is_valid():
			then.call()
		return
	line = lines.pop_front()
	show_line()
	caption.visible = true
	caption.reset_size()
	caption.position = Vector2(640 - caption.get_combined_minimum_size().x / 2,18)
	if hero:
		hero.talking = line.begins_with("Me: ")
		get_tree().create_timer(1.2).timeout.connect(func():
			if is_instance_valid(hero):
				hero.talking = false)

func show_line():
	var cut := line.find(": ")
	who.text = tr(line.left(cut))
	words.text = tr(line.substr(cut + 2))

func hush():
	caption.visible = false
	lines = []

func talking() -> bool:
	return caption.visible

# ---------- сумка

func give(id:String):
	items.append(id)
	refresh_bag()
	hero.use_hands()

func take(id:String):
	items.erase(id)
	selected = ""
	refresh_bag()
	hero.use_hands()

func pick(id:String):
	if busy:
		return
	hush()
	if selected == id:
		selected = ""
	elif selected != "":
		var other := selected
		selected = ""
		story.combine(other,id)
	else:
		selected = id
		say(Story.ITEMS[id][1])
	refresh_bag()

func changed():
	world.refresh()
	if live_world:
		live_world.refresh()

func ring_bell():
	busy = true
	hush()
	world.refresh()
	hero.use_hands()
	var bell: Sprite2D = world.props["bell_ok"]
	bell.offset = Vector2(-110,-10)
	bell.position += Vector2(110,10) * 0.8
	var swing := create_tween()
	for i in 6:
		swing.tween_property(bell,"rotation",(0.16 - i * 0.025) * (1 if i % 2 else -1),0.22).set_trans(Tween.TRANS_SINE)
	swing.tween_property(bell,"rotation",0.0,0.2)
	for id in ["carp","key"]:
		var s: Sprite2D = world.props[id]
		var home := s.position
		s.position += Vector2(1150,-160)
		create_tween().tween_property(s,"position",home,2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(2.8).timeout
	busy = false
	story.after_bell()
	save_game()

# ---------- управление

func to_world(p:Vector2) -> Vector2:
	return Vector2(p.x + cam,p.y) / K

func on_stage_input(event:InputEvent):
	if event is InputEventMouseMotion:
		hover(event.position)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			selected = ""
			refresh_bag()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			click(event.position)

func hover(p:Vector2):
	if place == "house" or busy or talking():
		tip.text = ""
		return
	var s: Array = world.spot_at(to_world(p))
	tip.text = "" if s.is_empty() else tr(s[1])
	if selected != "":
		tip.text = tr(Story.ITEMS[selected][0]) + (" → " + tr(s[1]) if not s.is_empty() else "")
	stage.mouse_default_cursor_shape = CURSOR_ARROW if s.is_empty() else CURSOR_POINTING_HAND

func click(p:Vector2):
	if busy or place == "house":
		return
	if talking():
		next_line()
		return
	var at := to_world(p)
	var s: Array = world.spot_at(at)
	if s.is_empty():
		pending = []
		hero.go(world.on_floor(at))
	else:
		pending = [s,selected,at.x]
		hero.go(world.on_floor(s[3]))

func on_arrived():
	if pending.is_empty():
		return
	var job := pending
	pending = []
	var area: Rect2 = job[0][2]
	hero.face(area.get_center().x)
	var item: String = job[1] if items.has(job[1]) else ""
	if item != "":
		selected = ""
		refresh_bag()
	story.interact(job[0][0],item)
	if not busy:
		save_game()

func _input(event:InputEvent):
	# Пока идёт разговор, щелчок в любом месте листает реплики.
	if talking() and not busy and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var at: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		if language_button.get_rect().has_point(at):
			return
		if at.y < 720 and not (closeup.visible and at.y > 630):
			next_line()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE and talking() and not busy:
			next_line()
		elif event.keycode == KEY_ESCAPE and closeup.visible:
			leave_look()

func show_hints():
	hint_time = 4.0

func draw_marks():
	if hint_time <= 0 or not world or closeup.visible:
		return
	var glow := minf(1,hint_time)
	for s in world.spots():
		var c: Vector2 = s[2].get_center() * K - Vector2(cam,0)
		if s[0] == "dark":
			c = Vector2(1700 * K - cam,300)
		var r := 13 + 3 * sin(Time.get_ticks_msec() * 0.006)
		marks.draw_circle(c,r + 3,Color(INK,0.8 * glow))
		marks.draw_arc(c,r,0,TAU,32,Color(GOLD,glow),3,true)
		marks.draw_circle(c,4,Color(GOLD,glow))

func _process(delta:float):
	hint_time = maxf(0,hint_time - delta)
	marks.queue_redraw()
	if hero and world:
		var goal := clampf(hero.position.x * K - 640,0,World.SIZE[place] * K - 1280)
		cam = lerpf(cam,goal,1 - exp(-delta * 4))
		view.position.x = -roundf(cam)
	if caption.visible:
		# Высота панели уточняется после переноса строк.
		caption.size = caption.get_combined_minimum_size()
	var mouse := get_local_mouse_position()
	tip.reset_size()
	tip.position = Vector2(clampf(mouse.x + 16,4,1270 - tip.size.x),clampf(mouse.y - 34,4,780))

# ---------- язык

func load_language():
	var cfg := ConfigFile.new()
	var code: String = LANGUAGES[0][0]
	if cfg.load(settings_path) == OK:
		var saved = cfg.get_value("game","language",code)
		if LANGUAGES.any(func(l): return l[0] == saved):
			code = saved
	TranslationServer.set_locale(code)
	get_window().title = tr("Twelve Frames")

func following_language() -> Array:
	for i in LANGUAGES.size():
		if LANGUAGES[i][0] == TranslationServer.get_locale():
			return LANGUAGES[(i + 1) % LANGUAGES.size()]
	return LANGUAGES[0]

func show_language():
	# На кнопке язык, который включится по щелчку.
	language_button.text = following_language()[1]

func next_language():
	var cfg := ConfigFile.new()
	cfg.set_value("game","language",following_language()[0])
	if cfg.save(settings_path) != OK:
		push_warning("Language setting was not saved")
	TranslationServer.set_locale(following_language()[0])
	get_window().title = tr("Twelve Frames")
	show_language()
	tip.text = ""
	if talking():
		show_line()
	if closeup.visible and not Story.LATER.has(look_id):
		look(look_id)

# ---------- сохранение

func save_game():
	var cfg := ConfigFile.new()
	cfg.set_value("game","place",place)
	cfg.set_value("game","flags",flags)
	cfg.set_value("game","items",items)
	if cfg.save(save_path) != OK:
		note.text = "Could not save the game."
		note.visible = true

func load_game():
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	var f = cfg.get_value("game","flags",{})
	var i = cfg.get_value("game","items",[])
	var p = cfg.get_value("game","place","house")
	if f is Dictionary and i is Array and p is String and World.SIZE.has(p):
		flags = f
		items = i.filter(func(id): return Story.ITEMS.has(id))
		place = p

func ask_reset():
	var b: Button = bar.get_node("Reset")
	if b.text == "Sure?":
		b.text = "Restart"
		reset_game()
		return
	b.text = "Sure?"
	await get_tree().create_timer(3.0).timeout
	b.text = "Restart"

func reset_game():
	if busy:
		return
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	flags = {}
	items = []
	selected = ""
	pending = []
	hush()
	closeup.visible = false
	if world:
		view.remove_child(world)
		world.queue_free()
		world = null
		hero = null
	place = "house"
	last_exit = "house"
	cover.visible = true
	refresh_bag()
