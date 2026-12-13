extends Node3D

var health = 5

var scene = preload("uid://b5mxk8j3x32tg")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = 0
	add_health(5)


func add_health(amount):
	for i in range(amount):
		health += 1
		if health > 0:
			var instance = scene.instantiate()
			add_child(instance)
			instance.get_node("HeartBody").position.y = randf_range(-0.5, -0.25)
			instance.rotation.y = randf_range(PI, -PI)
			instance.position.z += randf_range(0, 0.1)
			instance.position.x += randf_range(0, 0.1)


func remove_health(amount):
	if get_parent().get_node("HeartParticles").emitting:
		get_parent().get_node("HeartParticles2").emitting = true
	else:
		get_parent().get_node("HeartParticles").emitting = true
	health -= amount
	if health > 0:
		for i in range(amount):
			get_child(i).queue_free()
	else:
		for child in get_children():
			child.queue_free()