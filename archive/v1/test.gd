extends SceneTree

var game
func _initialize():
	run.call_deferred()

func start():
	game = load("res://main.tscn").instantiate()
	game.save_path = "user://test_only.cfg"
	root.add_child(game)

func click(index):
	game.actions.get_child(index).pressed.emit()

func run():
	start()
	game.reset_game()
	click(0)
	click(0)
	click(1)
	assert(not game.key)
	click(0)
	click(1)
	assert(game.key and game.scene == "hall")
	game.free()
	start()
	assert(game.key)
	click(0)
	assert(game.opened == 1)
	click(1)
	assert(game.scene == "koi")
	click(0)
	click(2)
	assert(game.lights == 0)
	for i in range(3):
		click(i)
	assert(game.key)
	click(1)
	assert(game.opened == 2)
	game.free()
	start()
	assert(game.opened == 2 and not game.key)
	click(2)
	assert(game.scene == "house")
	print("PASS: two worlds, wrong choices, save/load and reset")
	quit()
