extends Control

var powerup = null
var mouse_inside = false

var chosen = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !powerup:
		print("No powerup provided")
		return
	$VBoxContainer/TextureRect.texture = powerup["texture"]
	$VBoxContainer/Label.text = "[b]" + powerup["name"] + "[/b] \n" + powerup["text"]


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("Press") && mouse_inside:
		$VBoxContainer.hide()
		UI.chosen_powerups.append(powerup)
		chosen = true
		UI.descend()


func _on_v_box_container_mouse_entered() -> void:
	mouse_inside = true
	$AudioStreamPlayer.play()
	var tween := create_tween()
	tween.tween_property($VBoxContainer, "scale", Vector2(1.1, 1.1), 0.2)


func _on_v_box_container_mouse_exited() -> void:
	mouse_inside = false
	var tween := create_tween()
	tween.tween_property($VBoxContainer, "scale", Vector2(1, 1), 0.2)
