class_name Arm extends Node3D

enum Mode {
	BASE,
	GRAB,
	POINTER
}

@onready var _meshes = {
	Mode.BASE: $HandBase,
	Mode.GRAB: $HandGrab,
	Mode.POINTER: $HandPointer,
}

var _arm_mode = Mode.BASE

func _ready() -> void:
	for child in get_children():
		child.visible = false
	set_arm_mode(Mode.BASE)


func set_arm_mode(mode):
	_meshes[_arm_mode].visible = false
	_arm_mode = mode
	_meshes[_arm_mode].visible = true


func get_arm_mode():
	return _arm_mode
