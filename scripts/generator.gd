extends Node3D

var road_segment = load("uid://ba5k6mh6vu0ip") # scenes/road_segment.tscn

var segments = []
var speed = 10

var distance = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var s1 = road_segment.instantiate()
	add_child(s1)
	segments.append(s1)

	var s2 = road_segment.instantiate()
	add_child(s2)
	segments.append(s2)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var s1 = segments[0]
	var s2 = segments[0]


