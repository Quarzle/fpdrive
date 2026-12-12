extends Node3D

@export var button_part: Node3D
var locked = false
var on_cooldown = false

@onready var base_position = button_part.position

func press(cooldown):
	if locked || !visible:
		return
	locked = true

	var wait = false
	if on_cooldown:
		$CooldownAlert.blink(2)
	else:
		wait = true
		on_cooldown = true


	$ButtonDownAudio.play()

	var tween1 := create_tween()
	tween1.tween_property(button_part, "position", base_position + Vector3(0, -0.095, 0), 0.15)
	
	while Input.is_action_pressed("Press") && SystemBridge.car.arm.global_position.distance_squared_to(global_position) < 0.065:
		await get_tree().process_frame

	$ButtonUpAudio.play()
	
	var tween2 := create_tween()
	tween2.tween_property(button_part, "position", base_position, 0.15)
	locked = false

	if wait:
		await get_tree().create_timer(cooldown).timeout
		on_cooldown = false
