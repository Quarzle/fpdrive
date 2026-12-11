extends Label3D

const blink_speed = 8

var fade_counter = 0


func blink(times):
	fade_counter = 2*PI*times/blink_speed


func _process(delta: float) -> void:
	if fade_counter > 0:
		fade_counter -= delta
	else:
		fade_counter = 0
	modulate[3] = (-cos(fade_counter * blink_speed) + 1) / 2
	outline_modulate[3] = modulate[3]