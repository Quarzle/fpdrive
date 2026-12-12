extends Node3D

const SEGMENT_LENGTH := 80.0
const SEGMENT_COUNT := 4

var road_segment = load("uid://ba5k6mh6vu0ip") # scenes/road_segment.tscn

var segments: Array[Node3D] = []
var speed := 27.0
var accel := 0.12
var distance := 0.0
var previous_step := 0

var score = 0
var score_level_mult_bonus = 0

var passive_energy_gain_checker = 0
var segments_per_energy_gain = 3

func _ready() -> void:
	SystemBridge.generator = self
	for i in range(SEGMENT_COUNT):
		var segment := road_segment.instantiate() as Node3D
		add_child(segment)
		segments.append(segment)


func _physics_process(delta: float) -> void:
	# print(speed)

	var speed_additions = 0
	if UI.has_powerup("Oil"):
		speed_additions += 6
	distance += (speed + speed_additions) * delta

	var score_mult = 1 + score_level_mult_bonus
	if UI.has_powerup("Lucky Star"):
		score_mult += 0.5

	UI.get_node("ScoreMultLabel").text = "x"+str((score_mult*1))
	var sets : LabelSettings = UI.get_node("ScoreMultLabel").label_settings
	sets.font_color.r = clamp(1 - ((score_mult-1)/5), 0, 1)
	sets.font_color.b = clamp(1 - ((score_mult-1)/5), 0, 1)

	if SystemBridge.car.vincible:
		score += (speed + speed_additions) * delta * score_mult * (1/Engine.time_scale)
		UI.get_node("ScoreLabel").text = "Score: "+str(int(score*1))
		speed += accel * delta

	var current_step := floori(distance / SEGMENT_LENGTH)
	for _i in range(current_step - previous_step):
		var recycled = segments.pop_front()
		segments.push_back(recycled)
		recycled.regenerate()


	previous_step = current_step

	var offset := fposmod(distance, SEGMENT_LENGTH)
	for i in range(segments.size()):
		segments[i].position.x = offset - i * SEGMENT_LENGTH

	if current_step % segments_per_energy_gain == 0:
		passive_energy_gain_checker = 0
	
	if current_step % segments_per_energy_gain == segments_per_energy_gain - 1 && passive_energy_gain_checker == 0 && SystemBridge.car.vincible:
		passive_energy_gain_checker = 1
		UI.gain_energy(1)
		if UI.has_powerup("Mysterious Capacitor"):
			UI.gain_energy(1)
