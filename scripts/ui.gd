extends Control

enum PowerupType {
	PASSIVE,
	ACTIVATED,
	INSTANT,
}

const POWERUPS = [
	{
		"name": "Tungsten Cube",
	 	"type": PowerupType.PASSIVE, 
		"text": "Reduces handling but the first instance of damage is ignored on each level",
		"texture": preload("uid://b6wj4sgp8hvbl")
	},
	{
		"name": "Robot Pancake",
	 	"type": PowerupType.INSTANT, 
		"text": "Gain 2 HP",
		"texture": preload("uid://co66ur8s1xpta")
	},
	{
		"name": "Robot Pancake",
	 	"type": PowerupType.INSTANT, 
		"text": "Gain 2 HP",
		"texture": preload("uid://co66ur8s1xpta")
	},
	{
		"name": "Oil",
	 	"type": PowerupType.PASSIVE, 
		"text": "Increase handling, speed, and score",
		"texture": preload("uid://owc8jhctkjwf")
	},
	{
		"name": "Lucky Star",
	 	"type": PowerupType.PASSIVE, 
		"text": "Gain 0.5 additional score multiplier",
		"texture": preload("uid://ducrckur87dyd")
	},
	{
		"name": "Regenerative Breaks",
	 	"type": PowerupType.PASSIVE, 
		"text": "Taking damage grants 1 energy",
		"texture": preload("uid://bl4b34iq20dau")
	},
	{
		"name": "Backup Joystick",
	 	"type": PowerupType.PASSIVE, 
		"text": "Massively increases car handling",
		"texture": preload("uid://ct4i4ex2qfwi1")
	},
	{
		"name": "Time Dilation Button",
	 	"type": PowerupType.ACTIVATED, 
		"text": "Press the button to slow time temporarily",
		"texture": preload("uid://bmc8mwvof3hu1")
	},
	{
		"name": "Alien Scrap Plating",
	 	"type": PowerupType.INSTANT, 
		"text": "Gain 1 health. The next 3 times you are damaged are blocked",
		"texture": preload("uid://b73c16uunug33")
	},
	{
		"name": "Retro Rocket",
	 	"type": PowerupType.ACTIVATED, 
		"text": "Press the button boost forward and become invincible",
		"texture": preload("uid://bjgprq6i5wexm")
	},
	{
		"name": "Hoarder's Sack",
	 	"type": PowerupType.PASSIVE, 
		"text": "Whenever you get a pickup, double it.",
		"texture": preload("uid://dt1dd2560swwa")
	},
	{
		"name": "Mysterious Capacitor",
	 	"type": PowerupType.PASSIVE, 
		"text": "Gain double passive energy generation",
		"texture": preload("uid://chblaqi6j242l")
	},
	{
		"name": "Prismatic Fibre",
	 	"type": PowerupType.PASSIVE, 
		"text": "The steering wheel can turn further in either direction",
		"texture": preload("uid://c5ok208a2x4u2")
	},
]

const powerup_scene = preload("res://scenes/powerup.tscn")


var powerups_left = []
var chosen_powerups = []
var is_descending := false

@export var energy_display: Node
@onready var blocker : ColorRect = $Blocker

var energy = 0


func _ready() -> void:
	powerups_left = POWERUPS.duplicate(false)
	$Blocker.modulate.a = 0

	# FOR DEBUG
	# await get_tree().create_timer(1).timeout
	# chosen_powerups = powerups_left
	# apply_instant_powerups()


func gain_energy(amount):
	$EnergyGainSound.play()
	energy += amount
	energy_display.set_energy(energy)


func reset():
	Engine.time_scale = 1
	energy = 0
	energy_display.set_energy(energy)


func full_reset():
	reset()
	powerups_left = POWERUPS.duplicate(false)
	chosen_powerups = []


func attempt_leap():
	if energy >= 11:
		reset()
		ascend()
		return true
	else:
		return false


func ascend():
	blocker.modulate.a = 0
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	var upgrade_text : RichTextLabel = blocker.get_node("SelectLabel")
	upgrade_text.visible_characters = 0

	for i in range(25):
		await get_tree().create_timer(0.015).timeout
		blocker.modulate.a += 1/25.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	await get_tree().create_timer(0.5).timeout

	for i in range(20):
		await get_tree().create_timer(0.03).timeout
		upgrade_text.visible_characters += 1

	create_powerups()


func descend():
	if is_descending:
		return
	is_descending = true
	$PowerUpSound.play()
	SystemBridge.car.descend()
	blocker.modulate.a = 1
	blocker.mouse_filter = Control.MOUSE_FILTER_PASS
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

	apply_instant_powerups()

	for i in range(25):
		await get_tree().create_timer(0.015).timeout
		blocker.modulate.a -= 1/25.0

	for kid in blocker.get_node("HBoxContainer").get_children():
		if !kid.chosen:
			powerups_left.append(kid.powerup)
		kid.queue_free()

	is_descending = false


func create_powerups():
	powerups_left.shuffle()
	for i in range(3):
		var instance = powerup_scene.instantiate()
		instance.powerup = powerups_left.pop_back()
		# instance.get_node("VBoxContainer/Label").text = "Placeholder"
		blocker.get_node("HBoxContainer").add_child(instance)


func apply_instant_powerups():
	var new_list = []
	for powerup in chosen_powerups:
		if !powerup:
			SystemBridge.generator.score += 1000
			continue
		if powerup["type"] == PowerupType.INSTANT:
			if powerup["name"] == "Robot Pancake":
				SystemBridge.car.get_node("Hearts").add_health(2)
			if powerup["name"] == "Alien Scrap Plating":
				SystemBridge.car.get_node("Hearts").add_health(1)
				SystemBridge.car.barrier_hits_left += 3
		else:
			new_list.append(powerup)
			if powerup["type"] == PowerupType.ACTIVATED and !powerup in SystemBridge.car.button_abilities:
				SystemBridge.car.button_abilities.append(powerup)
	chosen_powerups = new_list
				

func has_powerup(p_name):
	for powerup in chosen_powerups:
		if powerup["name"] == p_name:
			return true
	return false
