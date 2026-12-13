extends Node3D

const obstacles = [
	{"weight": 8, "scene": null},
	{"weight": 13, "scene": preload("uid://d31pklmkda7r0")}, # rocks_1.tscn
	{"weight": 9, "scene": preload("uid://ccnlox5basiu3")}, # rocks_2.tscn
	{"weight": 5, "scene": preload("uid://cxv72ktph5w78")}, # rocks_3.tscn
	{"weight": 7, "scene": preload("uid://knfmyya5ibjb")}, # oil.tscn
	{"weight": 2, "scene": preload("uid://b7y2bwb3cyor3")}, # ufo.tscn
	{"weight": 3, "scene": preload("uid://b8egjqysysutl")}, # tree.tscn
	{"weight": 3, "scene": preload("uid://c7b5gtxlhlvtb")}, # cog_to_left.tscn
	{"weight": 3, "scene": preload("uid://cd5g2yi0agxra")}, # cog_to_right.tscn
	{"weight": 1, "scene": preload("uid://b32j5wpouvfe7")}, # meteor.tscn
	{"weight": 2, "scene": preload("uid://x2mh63feoyu2")}, # bridge.tscn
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
	if !SystemBridge.car.vincible:
		return null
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
