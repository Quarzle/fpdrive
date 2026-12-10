# @tool
extends HBoxContainer

var texture_empty = preload("res://textures/battery_empty.png")
var texture_full = preload("res://textures/battery_full.png")

# @export var energy := 0

func set_energy(amount):
	var i = 0 
	for texture_rect in get_children():
		if i >= amount:
			texture_rect.texture = texture_empty
		else:
			texture_rect.texture = texture_full
		i += 1

# func _process(_delta: float) -> void:
# 	set_energy(energy)