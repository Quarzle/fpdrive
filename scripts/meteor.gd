extends MeshInstance3D

@export var offset: float

var speed = 64
var distance = 400
var origin

var shook = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	origin = position
	position -= Vector3(distance, -distance, distance) + (speed*offset*Vector3(1, -1, 1))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if position.x < origin.x:
		position += Vector3(speed, -speed, speed) * delta
	elif !shook:
		shook = true
		$HitSound.play()
		SystemBridge.car.screen_shake()

