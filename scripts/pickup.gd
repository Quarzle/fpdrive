extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var num = randi_range(0, 22)
	if num < 3:
			$BatteryIcon.show()
			$Area3D.add_to_group("grants_charge")
	elif num < 4 and SystemBridge.car.get_node("Hearts").health < 10:
			$HeartIcon.show()
			$Area3D.add_to_group("grants_health")
	elif num < 5:
			$SuperStarIcon.show()
			$Area3D.add_to_group("grants_mult")
	elif num < 7:
			$StarIcon.show()
			$Area3D.add_to_group("grants_score")
	else:
		$Area3D.process_mode = Node.PROCESS_MODE_DISABLED


func notify():
	visible = false
	pass
	# $GPUParticles3D.emitting = true
