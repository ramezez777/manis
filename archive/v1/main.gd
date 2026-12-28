extends Control

const SAVE := "user://frames.cfg"
const GOLD := Color("ffcf77")
const INK := Color("102431")
const ART := {
	"house": preload("res://art/house.png"),
	"hall": preload("res://art/hall.png"),
	"snail": preload("res://art/snail.png"),
	"koi": preload("res://art/koi.png")
}
const FRAMES := [Vector2(395,343),Vector2(392,151),Vector2(112,146),
	Vector2(260,146),Vector2(112,343),Vector2(260,343),
	Vector2(884,146),Vector2(1024,146),Vector2(1148,146),
	Vector2(884,343),Vector2(1024,343),Vector2(1148,343)]
var scene := "house"
var opened := 0
var key := false
var cabbage := false
var lights := 0
var dialog := Label.new()
var picture := TextureRect.new()
var actions := Control.new()
var heading := Label.new()
var save_path := SAVE

func _ready():
	picture.size = Vector2(1280,720)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(picture)
	add_child(actions)
	for label in [heading,dialog]:
		label.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(label)
	heading.position = Vector2(30,730)
	heading.add_theme_color_override("font_color",GOLD)
	heading.add_theme_font_size_override("font_size",17)
	dialog.position = Vector2(30,756)
	dialog.size = Vector2(1030,62)
	dialog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.add_theme_font_size_override("font_size",21)
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		opened = clampi(int(cfg.get_value("game","opened",0)),0,2)
		key = opened < 2 and cfg.get_value("game","key",false) == true
		scene = "hall"
	show_scene()

func save_game():
	var cfg := ConfigFile.new()
	cfg.set_value("game","opened",opened)
	cfg.set_value("game","key",key)
	if cfg.save(save_path) != OK:
		dialog.text += " Не удалось сохранить игру."

func button(title:String, center:Vector2, action:Callable, width:=46, hint:=""):
	var b := Button.new()
	b.text = title
	b.tooltip_text = hint
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",20)
	for state in ["normal","hover","pressed","focus"]:
		var box := StyleBoxFlat.new()
		box.bg_color = INK if state == "normal" else Color("884020")
		box.border_color = GOLD
		box.set_border_width_all(2)
		box.set_corner_radius_all(23)
		b.add_theme_stylebox_override(state,box)
	b.size = Vector2(width,46)
	b.position = center - b.size/2
	b.pressed.connect(action)
	actions.add_child(b)

func show_scene():
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	picture.texture = ART[scene]
	picture.modulate.a = 0.65
	create_tween().tween_property(picture,"modulate:a",1.0,0.28)
	match scene:
		"house":
			heading.text = "ДВЕНАДЦАТЬ РАМ    /    Пролог"
			dialog.text = "На чердаке горит свет. А ведь бабушка говорила, что здесь уже лет сорок никто не живёт…"
			button("Войти",Vector2(1170,770),enter_hall,156)
			button("?",Vector2(895,135),func(): dialog.text = "Кто-то отдёрнул занавеску. Или это просто ветер?")
		"hall":
			heading.text = "ГАЛЕРЕЯ    /    Открыто замков  %d из 12"%opened
			for i in range(opened):
				var mark := Label.new()
				mark.text = "×"
				mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				mark.size = Vector2(42,46)
				mark.position = Vector2(560+66*i,170)
				mark.add_theme_font_size_override("font_size",32)
				var bg := StyleBoxFlat.new()
				bg.bg_color = INK
				bg.set_corner_radius_all(20)
				mark.add_theme_stylebox_override("normal",bg)
				actions.add_child(mark)
			if key:
				dialog.text = "Ключ дрожит в ладони. Попробую вставить его в замок."
				button("Открыть",Vector2(647,485),unlock,152)
			elif opened == 2:
				dialog.text = "Два замка открыты. За дверью послышались шаги… Здесь заканчивается демоверсия."
				button("Сначала",Vector2(1170,770),reset_game,156)
			else:
				dialog.text = "Дверь захлопнулась! Из рамы торчит чей-то усик…" if opened == 0 else "Слышно, как плещется вода. Звук идёт из картины над улиткой."
				button(str(opened+1),FRAMES[opened],enter_world,46,"Шагнуть в картину")
				button("?",Vector2(647,485),func(): dialog.text = "На двери надпись «У каждой картины свой ключ».")
		"snail":
			heading.text = "I    /    Её Медлительность"
			dialog.text = "Рыцарь шепчет «Её Величество уже три дня выбирает обед. А я всё это время стою на коленях»."
			button("?",Vector2(149,419),take_cabbage,46,"Прилавок")
			button("?",Vector2(492,316),feed,46,"Королева")
			button("?",Vector2(994,437),func(): dialog.text = "Рыцарь вздыхает «Она просит зелёный шар в ста рубашках. Где я ей такого портного найду?»")
			button("В зал",Vector2(1170,770),enter_hall,156)
		"koi":
			heading.text = "II    /    Деревня под водой"
			dialog.text = "Карп говорит «Зажги огни по порядку. Сперва тот, что у тебя в руке, затем на мосту, последним у дома»."
			button("•",Vector2(379,427),light.bind(0),46,"Фонарь в руке")
			button("•",Vector2(837,478),light.bind(1),46,"Мост")
			button("•",Vector2(1190,387),light.bind(2),46,"Дом")
			button("В зал",Vector2(1170,770),enter_hall,156)

func enter_hall():
	scene = "hall"
	show_scene()
	save_game()

func enter_world():
	scene = "snail" if opened == 0 else "koi"
	lights = 0
	cabbage = false
	show_scene()

func take_cabbage():
	cabbage = true
	dialog.text = "Торговка протягивает мне кочан. «Только забери. Он уже начал пускать корни»."

func feed():
	if not cabbage:
		dialog.text = "«Без обеда ключа не дам». Может, рыцарь знает, что она любит?"
		return
	key = true
	enter_hall()

func light(index:int):
	if index != lights:
		lights = 0
		dialog.text = "Ветер задул огни. Начну заново. Рука, мост, дом."
		return
	lights += 1
	dialog.text = "Зажжено огней — %d из 3."%lights
	if lights == 3:
		key = true
		enter_hall()

func unlock():
	if key:
		opened += 1
		key = false
		enter_hall()

func reset_game():
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	opened = 0
	key = false
	scene = "house"
	show_scene()
