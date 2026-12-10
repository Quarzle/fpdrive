extends Node3D

const obstacles = [
	{"weight": 4, "scene": null},
	{"weight": 5, "scene": preload("uid://d31pklmkda7r0")}, # rocks_1.tscn
	{"weight": 3, "scene": preload("uid://knfmyya5ibjb")}, # oil.tscn
	{"weight": 100, "scene": preload("uid://b7y2bwb3cyor3")}, # ufo.tscn
]

var obs_node = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func regenerate():
	if obs_node:
		obs_node.free()
	var obs = pick_obstacle()
	if obs == null:
		return
	obs_node = obs.instantiate()
	add_child(obs_node)


func pick_obstacle():
	var total_weight = 0
	for obstacle in obstacles:
		total_weight += obstacle["weight"]

	var selected = randi_range(0, total_weight)
	var counter = 0
	for obstacle in obstacles:
		counter += obstacle["weight"]
		if counter >= selected:
			return obstacle["scene"]
	
	for obstacle in obstacles:
		return obstacle["scene"]
