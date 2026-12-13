extends MeshInstance3D

@export var offset: float

var base_speed = 70
var speed = base_speed
var distance = 400
var origin

var shook = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	origin = position
	position -= Vector3(distance, -distance, distance) + (speed*offset*Vector3(1, -1, 1))
	$Collision.process_mode = Node.PROCESS_MODE_DISABLED
	$Particles.emitting = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	speed = base_speed + ((SystemBridge.generator.speed) - 28) * 2.15
	
	if position.x < origin.x:
		position += Vector3(speed, -speed, speed) * delta
	elif !shook && SystemBridge.car.vincible:
		$Collision.process_mode = Node.PROCESS_MODE_INHERIT
		shook = true
		$HitSound.play()
		SystemBridge.car.screen_shake()
		$Particles.emitting = true
