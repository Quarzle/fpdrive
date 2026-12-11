extends Control

@export var energy_display: Node

var energy = 0


func _ready() -> void:
	$Blocker.modulate.a = 0


func gain_energy(amount):
	energy += amount
	energy_display.set_energy(energy)


func reset():
	energy = 0
	energy_display.set_energy(energy)


func attempt_leap():
	if energy >= 11:
		reset()
		ascend()
		return true
	else:
		return false


func ascend():
	var blocker : ColorRect = $Blocker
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


func descend():
	var blocker : ColorRect = $Blocker
	blocker.modulate.a = 1
	blocker.mouse_filter = Control.MOUSE_FILTER_PASS
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	for i in range(25):
		await get_tree().create_timer(0.015).timeout
		blocker.modulate.a -= 1/25.0
