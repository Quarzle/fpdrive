extends MeshInstance3D

@export var direction := 1

var diameter = 19
var speed = 8.5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _physics_process(delta: float) -> void:
	position.z += speed*delta*direction
	rotation.x += speed*delta*direction/(PI*2.8)