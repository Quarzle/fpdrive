extends Node3D

const look_strength = 0.75
const road_width = 12

var steer_speed = 3

@export var camera: Camera3D
@export var arm: Arm
@export var wheel: Node3D
@export var lever: Node3D

@export var wheel_x: float = -2.25
@export var dashboard_y: float = 0.85
@export var fallback_distance: float = 1.5
@export var follow_speed: float = 12.0
@export var max_look_distance: float = 2.5

var steering_wheel_hand_angle_start := 0.0
var steering_wheel_rotation_offset = 0
var velocity = Vector3(0, 0, 0)
var previous_direction = 0
var squeal_ready: int = 0

var control_timer := 0.0

var targeting_buttons = true

var barrier_hits_left = 0
var invulnerability_period = 0
var vincible = true

var boosting = false

var button_abilities = []
var reactivation_delay = 0

func _ready() -> void:
	SystemBridge.car = self
	camera.fov = 75.0
	$EngineSound.play()
	$Music.play()
	$MusicItems.play()
	$Music.volume_db = -13
	$MusicItems.volume_db = -60
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var remapped = -((event.position / get_viewport().get_visible_rect().size) - Vector2(0, 0.5))
		camera.rotation = Vector3(remapped.y * look_strength, 90 + remapped.x * look_strength, 0)

		# arm.global_position = camera.global_position - camera.global_basis.z * 2.0
		# print(arm.position)


func _process(delta: float) -> void:
	reactivation_delay -= delta
	var mouse_pos := get_viewport().get_mouse_position()

	# Calculate the mouse ray and target in this node's local space.
	var ray_origin_local := to_local(camera.project_ray_origin(mouse_pos))
	var ray_dir_local := global_basis.inverse() * camera.project_ray_normal(mouse_pos)
	ray_dir_local = ray_dir_local.normalized()

	var target_local: Variant = null

	var wheel_plane := Plane(Vector3.RIGHT, wheel_x)
	target_local = get_valid_plane_hit(wheel_plane, ray_origin_local, ray_dir_local)

	if target_local != null:
		targeting_buttons = false

	if target_local == null:
		var dashboard_plane := Plane(Vector3.UP, dashboard_y)
		target_local = get_valid_plane_hit(dashboard_plane, ray_origin_local, ray_dir_local)

		if target_local != null:
			targeting_buttons = true

	if target_local == null:
		target_local = ray_origin_local + ray_dir_local * fallback_distance

	if Input.is_action_pressed("Press") and vincible:
		if targeting_buttons:
			target_local.y -= 0.1
			var buttons = [$button1, $button2]
			var i = 0
			for button in buttons:
				if button.global_position.distance_squared_to(arm.global_position) < 0.06:
					if len(button_abilities) > i and button.on_cooldown == false:
						activate_ability(button_abilities[i])
					button.press(12)
				i += 1
		else:
			arm.set_arm_mode(arm.Mode.GRAB)
			target_local.y -= 0.02
	else:
		if arm.position.y < 2 && targeting_buttons:
			arm.set_arm_mode(arm.Mode.POINTER)
		else:
			arm.set_arm_mode(arm.Mode.BASE)

	# Move the arm toward the target.
	var target_global := to_global(target_local)
	arm.global_position = arm.global_position.lerp(target_global, (1.0 - exp(-follow_speed * delta)) * (1/Engine.time_scale))

	var wheel_neutral := PI / 12.0
	var arm_local := to_local(arm.global_position)
	var wheel_local := to_local(wheel.global_position)
	var hand_offset := arm_local - wheel_local
	var hand_angle := atan2(hand_offset.y, hand_offset.z)

	if wheel.global_position.distance_squared_to(arm.global_position) < 0.7:
		if Input.is_action_just_pressed("Press") and arm.get_arm_mode() == Arm.Mode.GRAB:
			steering_wheel_hand_angle_start = hand_angle
			steering_wheel_rotation_offset = wheel.rotation.x - wheel_neutral

		if arm.get_arm_mode() == Arm.Mode.GRAB:
			var hand_angle_change := wrapf(hand_angle - steering_wheel_hand_angle_start, -PI, PI)
			var proposed_rotation = steering_wheel_rotation_offset - hand_angle_change
			
			if UI.has_powerup("Prismatic Fibre"):
				wheel.rotation.x = clamp(proposed_rotation, -PI / 2.0, PI / 2.0) + wheel_neutral
			else:
				wheel.rotation.x = clamp(proposed_rotation, -PI / 3.0, PI / 3.0) + wheel_neutral

			var arm_target_x = -wrapf(hand_angle, -PI, PI) + PI / 2.0
			var arm_target_rotation = Quaternion(Vector3.RIGHT, arm_target_x)
			arm.quaternion = arm.quaternion.slerp(arm_target_rotation, 0.35)
		else:
			arm.quaternion = arm.quaternion.slerp(Quaternion.IDENTITY, 0.4)
			wheel.rotation.x = ((wheel.rotation.x - wheel_neutral) * 0.95) + wheel_neutral
	else:
		arm.quaternion = arm.quaternion.slerp(Quaternion.IDENTITY, 0.4)
		wheel.rotation.x = ((wheel.rotation.x - wheel_neutral) * 0.95) + wheel_neutral
	
	if lever.global_position.distance_squared_to(arm.global_position) < 0.15:
		if Input.is_action_pressed("Press"):
			lever.rotation.z = 3 * (arm.position.y) - 3.55
		else:
			lever.rotation.z = lerp_angle(lever.rotation.z, 0, 0.3)
	else:
		lever.rotation.z = lerp_angle(lever.rotation.z, 0, 0.3)
	
	if lever.rotation.z < -1.0 && vincible:
		# $SwitchSound.play()
		if !UI.attempt_leap():
			$SwitchSound.play()
			$EnergyAlert.blink(3)
		else:
			$EmpoweredSwitchSound.play()
			ascend()
		# print("Activate!")
	
	match len(button_abilities):
		1:
			$button1.show()
		2:
			$button1.show()
			$button2.show()
		_:
			$button1.hide()
			$button2.hide()


func get_valid_plane_hit(plane: Plane, ray_origin: Vector3, ray_dir: Vector3):
	var hit = plane.intersects_ray(ray_origin, ray_dir)

	if hit == null:
		return null

	if ray_origin.distance_to(hit) > max_look_distance:
		return null

	return hit


func _physics_process(delta: float) -> void:

	invulnerability_period -= delta
	control_timer -= delta


	for heart in $Hearts.get_children():
		heart.get_node("HeartBody").linear_velocity.z -= velocity.z * delta * 0.15

	var handling_mult = 1
	if UI.has_powerup("Oil"):
		handling_mult *= 1.25
	if UI.has_powerup("Backup Joystick"):
		handling_mult *= 1.4
	if UI.has_powerup("Tungsten Cube"):
		handling_mult *= 0.8

	handling_mult = clamp(handling_mult, 0.5, 1.75)
	
	var direction = (wheel.rotation.x - (PI/12)) * steer_speed * handling_mult

	if control_timer < 0:
		velocity.z += direction
	
	# Screech noises
	if sign(direction) != sign(previous_direction) and direction != 0 and vincible:
		if sign(direction) != sign(velocity.z):
			if direction > 0:
				squeal_ready = 1
			else:
				squeal_ready = -1
	if squeal_ready != 0 and sign(velocity.z) == squeal_ready and vincible && abs(velocity.z) > 23.0:
		$ScreechSound.play()
		squeal_ready = 0

	previous_direction = direction

	position += velocity * delta

	if abs(position.z) > road_width:
		position -= velocity * delta

	if control_timer < 0:
		velocity *= 0.9
	else:
		velocity *= 0.98

	if control_timer < 0:
		rotation.y = velocity.z * 0.01
	else:
		rotation.y = lerp(rotation.y, velocity.z * 0.01, 0.3)


func _on_hitbox_area_entered(area: Area3D) -> void:
	if area.is_in_group("damager") && vincible && invulnerability_period <= 0:
		if UI.has_powerup("Regenerative Breaks"):
			UI.gain_energy(1)

		if area.is_in_group("push_left"):
			velocity.z = 21
			control_timer = 0.5
		if area.is_in_group("push_right"):
			velocity.z = -21
			control_timer = 0.5

		if boosting:
			control_timer = 0.1
			invulnerability_period = 0.0
			$BarrierSound.play()
			return

		if barrier_hits_left > 0:
			control_timer = 0.2
			barrier_hits_left -= 1
			invulnerability_period = 1.1
			$BarrierSound.play()
			return
		
		for string in area.get_groups():
			match string:
				"lvl2":
					$CrashSound.play()
					$Hearts.remove_health(1)
					invulnerability_period = 0.2		
				_:
					pass
		if $Hearts.health <= 0:
			die()

	if area.is_in_group("pickup") and vincible:
		var type = -1
		if area.is_in_group("grants_health"):
			type = 0
			$Hearts.add_health(1)
			area.get_parent().notify()
			$PickupCollectSound.play()

		if area.is_in_group("grants_charge"):
			type = 1
			UI.gain_energy(1)
			area.get_parent().notify()
			$PickupCollectSound.play()

		if area.is_in_group("grants_mult"):
			type = 2
			SystemBridge.generator.score_level_mult_bonus += 0.1
			area.get_parent().notify()
			$PickupCollectSound.play()

		if area.is_in_group("grants_score"):
			type = 3
			SystemBridge.generator.score += 1000
			area.get_parent().notify()
			$PickupCollectSound.play()

		await get_tree().create_timer(0.3).timeout
		if UI.has_powerup("Hoarder's Sack") and vincible:
			if type == 0:
				$Hearts.add_health(1)
				$PickupCollectSound.play()

			if type == 1:
				UI.gain_energy(1)
				$PickupCollectSound.play()

			if type == 2:
				SystemBridge.generator.score_level_mult_bonus += 0.1
				$PickupCollectSound.play()

			if type == 3:
				SystemBridge.generator.score += 1000
				$PickupCollectSound.play()


func die():
	$EngineSound.stop()
	SystemBridge.master_scene.game_over()
	# UI.full_reset()
	# get_tree().reload_current_scene.call_deferred()


func ascend():
	SystemBridge.generator.score_level_mult_bonus += 0.2
	# barrier_hits_left = 0
	if UI.has_powerup("Tungsten Cube") and barrier_hits_left <= 0: # done twice so plating works
		barrier_hits_left = 1
	SystemBridge.generator.speed += 5
	camera.fov = 75
	vincible = false
	for i in range(25):
		SystemBridge.generator.speed += 2
		camera.fov += 4
		await get_tree().create_timer(0.01).timeout
	position.z = 0
	$EngineSound.stop()
	$Music.volume_db = -60
	$MusicItems.volume_db = -15.5
	if $Hearts.health < 5:
		$Hearts.add_health(1)


func descend():
	$Music.volume_db = -13
	$MusicItems.volume_db = -60
	$EngineSound.play()
	SystemBridge.generator.speed -= 5
	position.z = 0
	for i in range(25):
		SystemBridge.generator.speed -= 2
		camera.fov -= 4
		await get_tree().create_timer(0.01).timeout
	camera.fov = 75
	vincible = true
	if UI.has_powerup("Tungsten Cube") and barrier_hits_left <= 0:
		barrier_hits_left = 1


func activate_ability(ability):
	if reactivation_delay > 0:
		return
	reactivation_delay = 0.1
	# print("activating:", ability)
	match ability["name"]:
		"Time Dilation Button":
			$TimeStopSound.play()
			Engine.time_scale = 0.45
			await get_tree().create_timer(4, true, true, true).timeout
			Engine.time_scale = 1
		"Retro Rocket":
			boosting = true
			SystemBridge.generator.speed += 10
			SystemBridge.generator.score_level_mult_bonus *= 2
			steer_speed += 0.8
			$BoostSound.play()
			lerp_fov(2)
			# camera.fov += 10
			await get_tree().create_timer(4).timeout
			$BoostSound.stop()
			# camera.fov -= 10
			lerp_fov(-2)
			boosting = false
			steer_speed -= 0.8
			SystemBridge.generator.speed -= 10
			SystemBridge.generator.score_level_mult_bonus /= 2


func lerp_fov(mult):
	for i in range(12):
		camera.fov += 1 * mult
		await get_tree().create_timer(0.01).timeout


func screen_shake():
	var intensity = 0.02
	var initial_position = camera.position
	for i in range(10):
		camera.position = initial_position + Vector3(randf_range(-intensity, intensity), randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		intensity += 0.005
		await get_tree().create_timer(0.01).timeout
	for i in range(10):
		camera.position = initial_position + Vector3(randf_range(-intensity, intensity), randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		intensity -= 0.01
		await get_tree().create_timer(0.01).timeout
	# print("shake")
