extends RefCounted
## Сюжет: реплики, загадки и подсказки. Состояние лежит в game.flags и game.items.

const ITEMS := {
	"lamp_off":["Погасший фонарь","Бумажный фонарь. Внутри сухой фитиль."],
	"lamp_lit":["Горящий фонарь","Огонь из кузницы. Греет даже сквозь бумагу."],
	"leaf":["Кленовый лист","Красный, как в сказке. Не вянет."],
	"jug":["Пустой кувшин","Глиняный кувшин. Можно что-нибудь набрать."],
	"jug_moon":["Кувшин лунной воды","Вода светится. Тихо звенит, если наклонить."],
	"jug_slime":["Кувшин королевской слизи","Липнет ко всему. Клей, достойный короны."],
	"cabbage":["Кочан капусты","Зелёный шар в ста рубашках."],
	"mallet":["Деревянная колотушка","Рыцарь будил ею оруженосца."],
	"key1":["Ключ с рынка","Золотой, с трилистником. Пахнет капустой."],
	"key2":["Ключ карпа","Холодный и мокрый. На нём чешуйка."]}
const ICONS := {"key2":"key1"}

# Остальные картины: пока закрыты, но рассказывают, что в них понадобится.
const LATER := {
	"snow":[Rect2(88,108,146,184),"Ни дыма, ни огонька. Замёрзли, наверное. Им бы живого огня…"],
	"forest":[Rect2(274,108,138,182),"Каменная дверь в листве. На ней вырезан кленовый лист."],
	"islands":[Rect2(86,346,142,186),"Мельница замерла, крылья заело. Смазать бы их чем-нибудь скользким."],
	"lighthouse":[Rect2(268,346,134,186),"Луч светит в одну сторону. Будто кого-то ждёт."],
	"observatory":[Rect2(1092,110,136,180),"Телескоп смотрит на луну. Интересно, на ту же, что и в деревне?"],
	"maze":[Rect2(1270,112,122,180),"В беседке посреди лабиринта что-то блестит."],
	"volcano":[Rect2(1432,114,126,180),"Жарко даже отсюда. Без воды туда нельзя."],
	"crystals":[Rect2(1094,346,136,184),"Кристаллы звенят. Словно отвечают какому-то колоколу."],
	"trees":[Rect2(1262,346,138,184),"Все фонарики горят, кроме одного."],
	"deer":[Rect2(1440,346,118,184),"Олень смотрит прямо на меня. Кажется, он голодный."]}

var game

func has(flag:String) -> bool:
	return game.flags.get(flag,false)

func opened() -> int:
	return int(has("lock1")) + int(has("lock2"))

## Что видно на картине из зала: [точка мира, подпись].
func signs(where:String) -> Array:
	var list := []
	if where == "market":
		if not has("lit"):
			list.append([Vector2(990,640),"Горн пылает.\nОт него можно зажечь огонь"])
		if not has("watered"):
			list.append([Vector2(3440,720),"Грядка засохла.\nНужна вода"])
		if not has("fed"):
			list.append([Vector2(1800,380),"Улитка грустит.\nУ неё на панцире ключ"])
		elif not has("slime_taken"):
			list.append([Vector2(2180,770),"След блестит\nи липнет, как клей"])
		if not has("jug_taken"):
			list.append([Vector2(2690,480),"Торговец смотрит\nна осеннюю картину"])
	else:
		if not has("leaf_taken"):
			list.append([Vector2(530,850),"Красный лист\nна пристани"])
		if not has("lit"):
			list.append([Vector2(1320,600),"Каменный фонарь погас.\nНужен огонь"])
		else:
			if not has("watered"):
				list.append([Vector2(3058,740),"Вода светится\nпод луной"])
			if not has("bell_fixed"):
				list.append([Vector2(3868,620),"Колокол треснул.\nНужен крепкий клей"])
			elif not has("rung"):
				list.append([Vector2(3868,620),"Колокол цел.\nЧем бы ударить?"])
			elif not has("key2_taken"):
				list.append([Vector2(3300,480),"У карпа ключ!"])
	return list

func arrival(where:String):
	match where:
		"hall":
			if not has("intro"):
				game.flags["intro"] = true
				game.talk(["Я: Дверь захлопнулась! Двенадцать замков… и ни одного ключа.",
					"Я: А картины-то живые. Из рамы торчит чей-то усик.",
					"Я: Подойду поближе и рассмотрю. Вдруг в одной найдётся то, чего не хватает в другой."])
		"market":
			if not has("seen_market"):
				game.flags["seen_market"] = true
				game.talk(["Я: Я внутри картины! А вместо шапки бант. Ладно, могло быть и хуже."])
		"village":
			if not has("seen_village"):
				game.flags["seen_village"] = true
				game.talk(["Я: Вода до самых крыш, а в окнах свет. За мостом совсем темно."])

func combine(a:String, b:String):
	var pair := [a,b]
	if "leaf" in pair and ("jug" in pair or "jug_moon" in pair):
		game.say("Лист в кувшине? Красиво, но зачем.")
	elif "mallet" in pair and "jug_slime" in pair:
		game.say("Приклеить колотушку к кувшину я всегда успею.")
	else:
		game.say("Вместе они ни на что не годятся.")

func interact(id:String, item:String):
	var handler := game.place + "_" + id as String
	if id == "exit":
		game.travel("hall")
	elif game.place == "hall" and id in ["market","village"]:
		if item != "":
			game.say("Сначала надо войти в картину.")
		else:
			game.look(id)
	elif LATER.has(id):
		game.look(id)
	elif has_method(handler):
		call(handler,item)

func nope(_item:String):
	game.say(["Нет, сюда это не подходит.","Не думаю, что это поможет.","Приберегу для чего-нибудь другого."].pick_random())

# ---------- зал

func hall_lock(item:String):
	if item in ["key1","key2"]:
		game.take(item)
		game.flags["lock1" if item == "key1" else "lock2"] = true
		game.changed()
		if opened() == 2:
			game.talk(["Я: Щёлк! Второй замок упал на пол.","Я: За дверью кто-то есть… Шаги. И они остановились.",
				"Рассказчик: Два замка из двенадцати открыты. Здесь демоверсия заканчивается, но по мирам можно гулять дальше."])
		else:
			game.talk(["Я: Щёлк! Есть один.","Я: Осталось… м-м… одиннадцать."])
	elif item != "":
		game.say("Замку нужен ключ, а не это.")
	elif game.items.has("key1") or game.items.has("key2"):
		game.say("Ключ у меня! Надо выбрать его в сумке и вставить в замок.")
	else:
		game.say("На двери надпись «У каждой картины свой ключ». Осталось замков — %d." % (12 - opened()))

# ---------- рынок

func market_forge(item:String):
	if item == "lamp_off":
		game.take("lamp_off")
		game.give("lamp_lit")
		game.talk(["Я: Фитиль занялся с первой искры!","Заяц: Береги его. Мой огонь не гаснет ни от ветра, ни от воды."])
	elif item == "leaf":
		game.say("Сжечь такой красивый лист? Ни за что.")
	elif item != "":
		nope(item)
	else:
		game.say("Жарко! От такого огня можно что-нибудь зажечь.")

func market_rabbit(item:String):
	if item == "lamp_off":
		game.talk(["Заяц: Фонарь? Так суй его прямо в горн, не стесняйся."])
	elif item != "":
		game.talk(["Заяц: Мне не надо. У меня руки трубой заняты."])
	else:
		game.talk(["Я: Почему вы трубите в печку?","Заяц: Так ведь горн! Мастер велел «дуй в горн». Вот, дую.","Я: И помогает?",
			"Заяц: Ещё как. Этот огонь зовут живым, он горит даже там, где кругом вода."])

func market_stall(item:String):
	if item == "leaf":
		game.talk(["Торговка: Какой лист! Но мне нечего дать взамен. Покажи его сырнику, он осень обожает."])
	elif item != "":
		nope(item)
	elif has("fed"):
		game.talk(["Торговка: Королева поела! Теперь три дня будет думать об ужине."])
	else:
		game.talk(["Я: Можно кочан капусты?","Торговка: Эти нарисованные, милая. Для красоты.",
			"Торговец: Настоящая растёт на грядке у восточной стены. Росла. Пока земля не высохла."])

func market_queen(item:String):
	if item == "cabbage":
		game.take("cabbage")
		game.give("key1")
		game.flags["fed"] = true
		game.changed()
		game.talk(["Королева: Зелёный. Шар. В ста рубашках.","Королева: …","Королева: Вкусно.",
			"Я: Ключ сам соскользнул с панциря прямо мне в руки!","Я: А за королевой остался блестящий след. Липкий какой!"])
	elif item != "":
		game.talk(["Королева: Это… не… обед."])
	elif has("fed"):
		game.talk(["Королева: Я… подумаю… об ужине."])
	else:
		game.talk(["Я: Ваше Величество, можно взять ключ?","Королева: Сначала… обед.","Королева: Хочу зелёный шар… в ста рубашках."])

func market_knight(item:String):
	if item != "" and item != "cabbage":
		game.talk(["Рыцарь: Благодарю, но я на службе."])
	elif item == "cabbage":
		game.talk(["Рыцарь: Капуста! Не мне, скорее Её Величеству!"])
	elif not has("fed"):
		game.talk(["Рыцарь: Её Величество уже три дня выбирает обед. А я всё это время стою на коленях.",
			"Рыцарь: Накорми её, и я отдам тебе самое громкое, что у меня есть."])
	elif not has("mallet_taken"):
		game.flags["mallet_taken"] = true
		game.give("mallet")
		game.talk(["Рыцарь: Она поела! Держи колотушку. Я будил ею оруженосца, слышно было в трёх королевствах.","Я: А вы не встанете?","Рыцарь: Ноги затекли."])
	else:
		game.talk(["Рыцарь: Ещё минутку. Правую ногу я уже чувствую."])

func market_cheese(item:String):
	if item == "leaf":
		game.take("leaf")
		game.give("jug")
		game.flags["jug_taken"] = true
		game.talk(["Сырник: Красный! Настоящий! У нас тут вечное лето, я такого никогда не видел.","Сырник: Бери кувшин. Он хороший, только пустой."])
	elif item != "":
		game.talk(["Сырник: Нет-нет. Мне бы чего-нибудь… осеннего."])
	elif has("jug_taken"):
		game.talk(["Сырник: Повесил лист над сыром. Теперь у меня в лавке октябрь."])
	else:
		game.talk(["Я: Что это у вас за кувшин под прилавком?","Сырник: Отдам за кусочек осени. У нас на рынке её не бывает, художник не нарисовал."])

func market_slime(item:String):
	if item == "jug":
		game.take("jug")
		game.give("jug_slime")
		game.flags["slime_taken"] = true
		game.changed()
		game.say("Полный кувшин королевской слизи. Застывает, как камень!")
	elif item != "":
		nope(item)
	else:
		game.say("Липнет к ботинку намертво. Отличный клей, набрать бы его во что-нибудь.")

func market_bed(item:String):
	if has("watered"):
		if item != "":
			nope(item)
		elif has("fed") or game.items.has("cabbage"):
			game.say("Растёт на глазах. Но мне хватит и одного кочана.")
		else:
			game.give("cabbage")
			game.say("Самый большой кочан! Тяжёлый.")
	elif item == "jug_moon":
		game.take("jug_moon")
		game.give("jug")
		game.flags["watered"] = true
		game.changed()
		game.talk(["Я: Земля пьёт лунную воду… Ой! Лезет! Сразу шесть кочанов!","Садовник: Вот это полив. Бери любой, заслужила."])
	elif item == "jug":
		game.say("Кувшин пустой, поливать нечем.")
	elif item != "":
		nope(item)
	else:
		game.say("Земля растрескалась. Здесь давно не было воды.")

func market_imp(item:String):
	if item == "jug":
		game.talk(["Садовник: Кувшин есть, полдела сделано. Теперь найди воду, в которой ночевала луна."])
	elif item == "jug_moon":
		game.talk(["Садовник: Она самая! Лей на грядку, не на меня!"])
	elif item != "":
		nope(item)
	elif has("watered"):
		game.talk(["Садовник: Шесть кочанов за одну секунду. Напишу об этом на полях."])
	else:
		game.talk(["Садовник: Не растёт. Лил колодезную, лил дождевую. Не хочет.","Садовник: Бабка моя говорила, нужна вода, в которой ночевала луна. А у нас и ночи-то нет."])

# ---------- деревня

func village_leaf(_item:String):
	game.flags["leaf_taken"] = true
	game.give("leaf")
	game.changed()
	game.say("Кленовый лист. Красный-красный.")

func village_lamp(_item:String):
	game.flags["lamp_taken"] = true
	game.give("lamp_off")
	game.changed()
	game.say("Фонарь не горит, но бумага целая. Нужен только огонь.")

func village_windows(item:String):
	if item != "":
		nope(item)
	elif has("lit"):
		game.talk(["Голос за окном: Мост светится! Значит, скоро и колокол услышим?"])
	else:
		game.talk(["Голос за окном: Не выйдем. Каменный Фонарь погас, по мосту ходить нельзя."])

func village_dark(item:String):
	if item == "lamp_lit":
		game.say("Одного фонарика мало, тьма его глотает. Вот если зажечь большой, каменный…")
	else:
		game.say("Ничего не видно. Шагну и окажусь в воде. Сначала нужен свет.")

func village_stone(item:String):
	if has("lit"):
		if item != "":
			nope(item)
		else:
			game.talk(["Каменный Фонарь: Тепло… Иди смело. За мостом луна пьёт из озера, а дальше висит колокол.",
				"Каменный Фонарь: На его звон приплывал Карп. Но колокол треснул и замолчал."])
	elif item == "lamp_lit":
		game.take("lamp_lit")
		game.flags["lit"] = true
		game.changed()
		game.talk(["Каменный Фонарь: А-а-ах. Сто лет не горел.","Я: Мост видно! И луну за ним!"])
	elif item == "lamp_off":
		game.talk(["Каменный Фонарь: Две погасшие души. Приятно, но темно."])
	elif item != "":
		nope(item)
	else:
		game.talk(["Каменный Фонарь: Не пугайся. Я говорю редко и по делу.","Каменный Фонарь: Мой огонь залило. Обычный тут не горит, слишком сыро. Нужен живой.",
			"Я: А где его взять?","Каменный Фонарь: Там, где куют. Но у нас кузниц нет. Поищи в другой раме."])

func village_moon(item:String):
	if item == "jug":
		if has("watered"):
			game.say("Лунной воды больше не нужно. Кувшин пригодится для другого.")
		else:
			game.take("jug")
			game.give("jug_moon")
			game.say("Зачерпнула прямо из лунной дорожки. Вода светится!")
	elif item != "":
		nope(item)
	else:
		game.say("Луна лежит на воде. Ладонями не донести, нужна посудина.")

func village_bell(item:String):
	if item == "jug_slime":
		game.take("jug_slime")
		game.flags["bell_fixed"] = true
		game.changed()
		game.say("Слизь затекла в трещину и застыла. Как новенький! Теперь бы ударить посильнее.")
	elif item == "mallet" and not has("bell_fixed"):
		game.say("Бр-ряк… Треснутый колокол не поёт. Сначала надо его склеить.")
	elif item == "mallet" and not has("rung"):
		game.take("mallet")
		game.flags["rung"] = true
		game.ring_bell()
	elif item != "":
		nope(item)
	elif has("rung"):
		game.say("Он до сих пор тихонько гудит.")
	elif has("bell_fixed"):
		game.say("Трещины нет. Ударить бы чем-нибудь тяжёлым.")
	else:
		game.say("По колоколу идёт трещина. Чем же её заклеить?")

func after_bell():
	game.talk(["Небесный Карп: Кто звал?","Я: Я. Извините, что так громко.",
		"Небесный Карп: Сто лет тишины. Громко в самый раз. Возьми то, что я стерёг."])

func village_carp(item:String):
	if not has("key2_taken"):
		game.flags["key2_taken"] = true
		game.give("key2")
		game.changed()
		game.talk(["Я: Второй ключ! Спасибо!","Небесный Карп: Помни, девочка. Картины видят друг друга, даже когда ты не смотришь."])
	elif item != "":
		nope(item)
	else:
		game.talk(["Небесный Карп: Плыви. У тебя ещё десять рам."])
