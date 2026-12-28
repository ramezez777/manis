extends SceneTree
## Полное прохождение щелчками мыши. С параметром -- shots сохраняет кадры в user://shots.
var game
var failed := false
var shots := false

func _initialize():
	shots = "shots" in OS.get_cmdline_user_args()
	run.call_deferred()

func check(ok:bool, what:String):
	if not ok:
		failed = true
		printerr("FAIL: ",what)

func start():
	game = load("res://main.tscn").instantiate()
	game.save_path = "user://test_only.cfg"
	root.add_child(game)

func shot(title:String):
	if not shots:
		return
	DirAccess.make_dir_recursive_absolute("user://shots")
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shots/%s.png" % title)

func settle():
	var limit := Time.get_ticks_msec() + 9000
	while (game.busy or (game.hero and game.hero.moving)) and Time.get_ticks_msec() < limit:
		await process_frame
	check(Time.get_ticks_msec() < limit,"зависло ожидание в " + game.place)

func hush():
	while game.talking():
		game.next_line()

func use(id:String, item:="", title:=""):
	hush()
	var s: Array = game.world.spot(id)
	check(game.world.active(id),id + " недоступен")
	# Камера сначала доезжает до предмета, щелчок идёт в видимую точку.
	game.hero.speed = 40
	if item != "":
		check(game.items.has(item),"нет предмета " + item)
		game.pick(item)
		hush()
	var at: Vector2 = s[2].get_center()
	if id == "dark":
		at.x = 1800
	check(game.world.spot_at(at)[0] == id,"область перекрыта: " + id)
	game.cam = clampf(at.x * game.K - 640,0,game.World.SIZE[game.place] * game.K - 1280)
	game.click(Vector2(at.x * game.K - game.cam,at.y * game.K))
	check(game.pending.size() > 0 or not game.hero.moving,"щелчок не попал: " + id)
	await settle()
	if title != "":
		game.cam = clampf(game.hero.position.x * game.K - 640,0,game.World.SIZE[game.place] * game.K - 1280)
		await shot(title)

func go(where:String, title:=""):
	hush()
	if game.place != "hall":
		await use("exit")
		check(game.place == "hall","не вернулась в зал")
	if where != "hall":
		await use(where,"",title)
		check(game.closeup.visible,"картина не открылась")
		game.travel(where)
		await settle()
		check(game.place == where,"не вошла в " + where)
	hush()

func run():
	start()
	game.reset_game()
	await shot("01_house")
	game.start()
	await settle()
	await shot("02_hall")
	hush()
	await use("lock")
	await use("snow","","03_later")
	game.leave_look()
	await go("market","04_look_market")
	await shot("05_market")
	await use("queen","","06_queen")
	check(not game.items.has("key1"),"ключ без капусты")
	await use("rabbit","","07_forge")
	await use("cheese")
	await use("knight","","08_knight")
	await use("bed","","09_bed")
	await go("village","10_look_village")
	await shot("11_village")
	await use("dark")
	check(game.hero.position.x < 1500,"прошла сквозь тьму")
	await use("leaf")
	await use("lamp")
	await use("stone","lamp_off","12_stone")
	# Сохранение посреди игры.
	hush()
	game.save_game()
	game.free()
	start()
	check(game.place == "village" and game.items == ["leaf","lamp_off"],"сохранение не восстановилось")
	await go("market")
	await use("forge","lamp_off")
	await use("cheese","leaf")
	await use("bed","jug")
	await go("village")
	await use("stone","lamp_lit","13_lit")
	await use("moon","jug","14_moon")
	await use("bell","","15_bell")
	await go("market","16_look_market")
	await use("bed","jug_moon","17_grown")
	await use("bed")
	await use("queen","cabbage","18_fed")
	await use("slime","jug","19_slime")
	await use("knight")
	await go("village","20_look_village")
	await use("bell","mallet")
	check(not game.flags.has("rung"),"зазвонил треснутый колокол")
	await use("bell","jug_slime")
	await use("bell","mallet","21_carp")
	await use("carp")
	await go("hall")
	await shot("22_hall")
	await use("lock","key1")
	await use("lock","key2","23_end")
	check(game.story.opened() == 2,"замки не открылись")
	check(game.items.is_empty(),"лишние предметы: %s" % [game.items])
	hush()
	game.reset_game()
	check(game.place == "house" and game.flags.is_empty(),"сброс не сработал")
	await shot("24_reset")
	print("FAILED" if failed else "PASS: two linked worlds, hints, save/load and reset")
	quit(1 if failed else 0)
