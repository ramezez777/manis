extends RefCounted
## Сюжет: реплики, загадки и подсказки. Состояние лежит в game.flags и game.items.

const ITEMS := {
	"lamp_off":["Unlit lantern","A paper lantern. The wick inside is dry."],
	"lamp_lit":["Burning lantern","Fire from the forge. I can feel its warmth through the paper."],
	"leaf":["Maple leaf","Fairy-tale red. It never wilts."],
	"jug":["Empty jug","A clay jug. I could fill it with something."],
	"jug_moon":["Jug of moon water","The water glows. It chimes softly when I tilt it."],
	"jug_slime":["Jug of royal slime","Sticks to everything. Glue fit for a queen."],
	"cabbage":["Head of cabbage","A green ball in a hundred coats."],
	"mallet":["Wooden mallet","The knight used it to wake his squire."],
	"key1":["Market key","Golden, with a trefoil. Smells of cabbage."],
	"key2":["Carp's key","Cold and wet. There's a scale stuck to it."]}
const ICONS := {"key2":"key1"}

# Остальные картины: пока закрыты, но рассказывают, что в них понадобится.
const LATER := {
	"snow":[Rect2(88,108,146,184),"No smoke, no lights. They must be freezing. If only they had a living flame…"],
	"forest":[Rect2(274,108,138,182),"A stone door among the leaves. There's a maple leaf carved on it."],
	"islands":[Rect2(86,346,142,186),"The windmill has stopped, its sails are stuck. Something slippery would help."],
	"lighthouse":[Rect2(268,346,134,186),"The beam points one way only. As if it's waiting for someone."],
	"observatory":[Rect2(1092,110,136,180),"The telescope is aimed at the moon. Is it the same moon as in the village?"],
	"maze":[Rect2(1270,112,122,180),"Something glitters in the pavilion at the heart of the maze."],
	"volcano":[Rect2(1432,114,126,180),"I can feel the heat from here. I can't go in without water."],
	"crystals":[Rect2(1094,346,136,184),"The crystals are ringing. As if they're answering a bell somewhere."],
	"trees":[Rect2(1262,346,138,184),"All the little lanterns are lit, except one."],
	"deer":[Rect2(1440,346,118,184),"The deer is looking right at me. I think it's hungry."]}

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
			list.append([Vector2(990,640),"The forge is blazing.\nIt could light a flame"])
		if not has("watered"):
			list.append([Vector2(3440,720),"The garden bed is dry.\nIt needs water"])
		if not has("fed"):
			list.append([Vector2(1800,380),"The snail looks sad.\nThere's a key on her shell"])
		elif not has("slime_taken"):
			list.append([Vector2(2180,770),"The trail is shiny\nand sticky as glue"])
		if not has("jug_taken"):
			list.append([Vector2(2690,480),"The seller is gazing\nat the autumn painting"])
	else:
		if not has("leaf_taken"):
			list.append([Vector2(530,850),"A red leaf\non the pier"])
		if not has("lit"):
			list.append([Vector2(1320,600),"The stone lantern is out.\nIt needs fire"])
		else:
			if not has("watered"):
				list.append([Vector2(3058,740),"The water glows\nunder the moon"])
			if not has("bell_fixed"):
				list.append([Vector2(3868,620),"The bell is cracked.\nIt needs strong glue"])
			elif not has("rung"):
				list.append([Vector2(3868,620),"The bell is mended.\nWhat could strike it?"])
			elif not has("key2_taken"):
				list.append([Vector2(3300,480),"The carp has a key!"])
	return list

func arrival(where:String):
	match where:
		"hall":
			if not has("intro"):
				game.flags["intro"] = true
				game.talk(["Me: The door slammed shut! Twelve locks… and not a single key.",
					"Me: These paintings are alive. Somebody's feeler is poking out of a frame.",
					"Me: I'll take a closer look. Maybe one of them holds what another is missing."])
		"market":
			if not has("seen_market"):
				game.flags["seen_market"] = true
				game.talk(["Me: I'm inside the painting! And it has painted me a gown and a cape. I look like I belong here."])
		"village":
			if not has("seen_village"):
				game.flags["seen_village"] = true
				game.talk(["Me: A yukata and wooden sandals! Now I'm part of this print. There's light in the windows, but beyond the bridge it's pitch dark."])

func combine(a:String, b:String):
	var pair := [a,b]
	if "leaf" in pair and ("jug" in pair or "jug_moon" in pair):
		game.say("A leaf in a jug? Pretty, but pointless.")
	elif "mallet" in pair and "jug_slime" in pair:
		game.say("I can always glue the mallet to the jug later.")
	else:
		game.say("Those two are no use together.")

func interact(id:String, item:String):
	var handler := game.place + "_" + id as String
	if id == "exit":
		game.travel("hall")
	elif game.place == "hall" and id in ["market","village"]:
		if item != "":
			game.say("I have to enter the painting first.")
		else:
			game.look(id)
	elif LATER.has(id):
		game.look(id)
	elif has_method(handler):
		call(handler,item)

func nope(_item:String):
	game.say(["No, that doesn't fit here.","I don't think that will help.","I'll save it for something else."].pick_random())

# ---------- зал

func hall_lock(item:String):
	if item in ["key1","key2"]:
		game.take(item)
		game.flags["lock1" if item == "key1" else "lock2"] = true
		game.changed()
		if opened() == 2:
			game.talk(["Me: Click! The second lock drops to the floor.","Me: There's someone behind the door… Footsteps. And they've stopped.",
				"Narrator: Two of the twelve locks are open. The demo ends here, but you can keep exploring the worlds."])
		else:
			game.talk(["Me: Click! That's one.","Me: Only… um… eleven to go."])
	elif item != "":
		game.say("A lock needs a key, not this.")
	elif game.items.has("key1") or game.items.has("key2"):
		game.say("I have a key! I should pick it from my bag and use it on the lock.")
	else:
		game.say(tr("The door says \"Every painting has its key\". Locks left: %d.") % (12 - opened()))

# ---------- рынок

func market_forge(item:String):
	if item == "lamp_off":
		game.take("lamp_off")
		game.give("lamp_lit")
		game.talk(["Me: The wick caught at the first spark!","Rabbit: Take care of it. Neither wind nor water can put out my fire."])
	elif item == "leaf":
		game.say("Burn such a beautiful leaf? Never.")
	elif item != "":
		nope(item)
	else:
		game.say("So hot! I could light something from this fire.")

func market_rabbit(item:String):
	if item == "lamp_off":
		game.talk(["Rabbit: A lantern? Stick it right into the forge, don't be shy."])
	elif item != "":
		game.talk(["Rabbit: Not for me. My paws are full of trumpet."])
	else:
		game.talk(["Me: Why are you playing a trumpet into the furnace?","Rabbit: The master said \"Blow on the coals\". He never said with what.","Me: Does it help?",
			"Rabbit: Very much. This is a living flame, it burns even where there's water all around."])

func market_stall(item:String):
	if item == "leaf":
		game.talk(["Stall keeper: What a leaf! But I have nothing to trade. Show it to the cheesemonger, he adores autumn."])
	elif item != "":
		nope(item)
	elif has("fed"):
		game.talk(["Stall keeper: The Queen has eaten! Now she'll spend three days thinking about supper."])
	else:
		game.talk(["Me: May I have a cabbage?","Stall keeper: These are painted, dear. Just for show.",
			"Her husband: Real ones grow in the bed by the east wall. Or did, until the soil dried up."])

func market_queen(item:String):
	if item == "cabbage":
		game.take("cabbage")
		game.give("key1")
		game.flags["fed"] = true
		game.changed()
		game.talk(["Queen: Green. Ball. In a hundred coats.","Queen: …","Queen: Tasty.",
			"Me: The key slid off her shell right into my hands!","Me: And the Queen has left a shiny trail. It's so sticky!"])
	elif item != "":
		game.talk(["Queen: This… is… not… lunch."])
	elif has("fed"):
		game.talk(["Queen: I… shall think… about supper."])
	else:
		game.talk(["Me: Your Majesty, may I take the key?","Queen: First… lunch.","Queen: I want a green ball… in a hundred coats."])

func market_knight(item:String):
	if item != "" and item != "cabbage":
		game.talk(["Knight: Thank you, but I'm on duty."])
	elif item == "cabbage":
		game.talk(["Knight: Cabbage! Not for me, quick, take it to Her Majesty!"])
	elif not has("fed"):
		game.talk(["Knight: Her Majesty has been choosing her lunch for three days. And I've been kneeling all this time.",
			"Knight: Feed her, and I'll give you the loudest thing I own."])
	elif not has("mallet_taken"):
		game.flags["mallet_taken"] = true
		game.give("mallet")
		game.talk(["Knight: She ate! Take this mallet. I used it to wake my squire, they could hear it three kingdoms away.","Me: Won't you get up?","Knight: My legs have gone numb."])
	else:
		game.talk(["Knight: One more minute. I can already feel the right leg."])

func market_cheese(item:String):
	if item == "leaf":
		game.take("leaf")
		game.give("jug")
		game.flags["jug_taken"] = true
		game.talk(["Cheesemonger: Red! A real one! It's always summer here, I've never seen anything like it.","Cheesemonger: Take the jug. It's a good one, just empty."])
	elif item != "":
		game.talk(["Cheesemonger: No, no. I'd like something… autumnal."])
	elif has("jug_taken"):
		game.talk(["Cheesemonger: I hung the leaf above the cheese. Now it's October in my shop."])
	else:
		game.talk(["Me: What's that jug under your counter?","Cheesemonger: Yours for a little piece of autumn. We never get any here, the artist didn't paint it."])

func market_slime(item:String):
	if item == "jug":
		game.take("jug")
		game.give("jug_slime")
		game.flags["slime_taken"] = true
		game.changed()
		game.say("A full jug of royal slime. It sets hard as stone!")
	elif item != "":
		nope(item)
	else:
		game.say("It sticks to my shoe like mad. Great glue, if only I had something to collect it in.")

func market_bed(item:String):
	if has("watered"):
		if item != "":
			nope(item)
		elif has("fed") or game.items.has("cabbage"):
			game.say("They grow before my eyes. But one cabbage is enough for me.")
		else:
			game.give("cabbage")
			game.say("The biggest one! It's heavy.")
	elif item == "jug_moon":
		game.take("jug_moon")
		game.give("jug")
		game.flags["watered"] = true
		game.changed()
		game.talk(["Me: The soil is drinking the moon water… Oh! They're coming up! Six cabbages at once!","Gardener: Now that's what I call watering. Take any one, you've earned it."])
	elif item == "jug":
		game.say("The jug is empty, there's nothing to water with.")
	elif item != "":
		nope(item)
	else:
		game.say("The soil is cracked. It hasn't seen water in ages.")

func market_imp(item:String):
	if item == "jug":
		game.talk(["Gardener: You have a jug, that's half the job. Now find water the moon has slept in."])
	elif item == "jug_moon":
		game.talk(["Gardener: That's the one! Pour it on the bed, not on me!"])
	elif item != "":
		nope(item)
	elif has("watered"):
		game.talk(["Gardener: Six cabbages in one second. I'll write that in the margins."])
	else:
		game.talk(["Gardener: Nothing grows. I tried well water, I tried rain water. It won't have it.","Gardener: My gran used to say you need water the moon has slept in. But we don't even have nights here."])

# ---------- деревня

func village_leaf(_item:String):
	game.flags["leaf_taken"] = true
	game.give("leaf")
	game.changed()
	game.say("A maple leaf. As red as can be.")

func village_lamp(_item:String):
	game.flags["lamp_taken"] = true
	game.give("lamp_off")
	game.changed()
	game.say("The lantern is out, but the paper is whole. All it needs is fire.")

func village_windows(item:String):
	if item != "":
		nope(item)
	elif has("lit"):
		game.talk(["Voice behind the window: The bridge is lit! Will we hear the bell soon, too?"])
	else:
		game.talk(["Voice behind the window: We're not coming out. The Stone Lantern is dark, nobody can cross the bridge."])

func village_dark(item:String):
	if item == "lamp_lit":
		game.say("One small lantern isn't enough, the dark swallows it. But if I lit the big stone one…")
	else:
		game.say("I can't see a thing. One step and I'm in the water. I need light first.")

func village_stone(item:String):
	if has("lit"):
		if item != "":
			nope(item)
		else:
			game.talk(["Stone Lantern: Warmth… Go on, don't be afraid. Past the bridge the moon drinks from the lake, and farther on hangs a bell.",
				"Stone Lantern: The Carp used to come when it rang. But the bell cracked and fell silent."])
	elif item == "lamp_lit":
		game.take("lamp_lit")
		game.flags["lit"] = true
		game.changed()
		game.talk(["Stone Lantern: Aaah. I haven't burned in a hundred years.","Me: I can see the bridge! And the moon beyond it!"])
	elif item == "lamp_off":
		game.talk(["Stone Lantern: Two souls without a flame. Pleasant, but dark."])
	elif item != "":
		nope(item)
	else:
		game.talk(["Stone Lantern: Don't be scared. I speak rarely and to the point.","Stone Lantern: The flood put out my fire. Ordinary fire won't burn here, it's too damp. I need a living flame.",
			"Me: Where can I get one?","Stone Lantern: Where metal is forged. But we have no smithies. Look in another frame."])

func village_moon(item:String):
	if item == "jug":
		if has("watered"):
			game.say("I don't need more moon water. The jug will be useful for something else.")
		else:
			game.take("jug")
			game.give("jug_moon")
			game.say("I scooped it right out of the moonlight. The water glows!")
	elif item != "":
		nope(item)
	else:
		game.say("The moon is lying on the water. I can't carry it in my hands, I need a vessel.")

func village_bell(item:String):
	if item == "jug_slime":
		game.take("jug_slime")
		game.flags["bell_fixed"] = true
		game.changed()
		game.say("The slime ran into the crack and set. Good as new! Now it needs a proper strike.")
	elif item == "mallet" and not has("bell_fixed"):
		game.say("Clunk… A cracked bell won't sing. I have to glue it first.")
	elif item == "mallet" and not has("rung"):
		game.take("mallet")
		game.flags["rung"] = true
		game.ring_bell()
	elif item != "":
		nope(item)
	elif has("rung"):
		game.say("It's still humming softly.")
	elif has("bell_fixed"):
		game.say("The crack is gone. I should strike it with something heavy.")
	else:
		game.say("There's a crack running down the bell. What could I seal it with?")

func after_bell():
	game.talk(["Sky Carp: Who called?","Me: I did. Sorry it was so loud.",
		"Sky Carp: A hundred years of silence. Loud is just right. Take what I have been guarding."])

func village_carp(item:String):
	if not has("key2_taken"):
		game.flags["key2_taken"] = true
		game.give("key2")
		game.changed()
		game.talk(["Me: Another key! Thank you!","Sky Carp: Remember, child. The paintings can see each other, even when you're not looking."])
	elif item != "":
		nope(item)
	else:
		game.talk(["Sky Carp: Swim on. You have ten more frames."])
