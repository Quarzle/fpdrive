extends Control

const mini_item = preload("uid://dkd171xca4hlh")

var first_time_play = true

var teaching = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MenuMusic.play()
	teaching = false
	SystemBridge.master_scene = self
	$TitleScreen.visible = true
	get_tree().paused = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	# if Input.is_action_just_pressed("Press") and get_tree().paused == true:
	# 	restart()


func game_over():
	$MenuMusic.play()
	teaching = false
	$CrashSound.play()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	$EndScreen.visible = true
	$EndScreen/ScoreLabel.text = "Score: "+str(int(SystemBridge.generator.score))
	for item in UI.chosen_powerups:
		if !item:
			continue
		var display : TextureRect = mini_item.instantiate()
		display.texture = item["texture"]
		$EndScreen/ItemContainer.add_child(display)
	

func restart():
	teaching = false
	$MenuSound.play()
	$LoadingScreen.visible = true
	$EndScreen.visible = false
	$TitleScreen.visible = false
	$TutorialScreen.visible = false
	$MenuMusic.stop()
	await get_tree().process_frame
	if get_node("World"):
		$World.free()
	for child in $EndScreen/ItemContainer.get_children():
		child.queue_free()
	UI.full_reset()
	var world = load("res://scenes/world.tscn").instantiate()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	get_tree().paused = false
	$LoadingScreen.visible = false


func _on_button_pressed() -> void:
	if teaching:
		return
	if first_time_play:
		teaching = true
		$TutorialScreen/ContinueText.visible = false
		$MenuSound.play()
		first_time_play = false
		$TutorialScreen.visible = true
		$TutorialScreen/Info1.visible = true
		$TutorialScreen/Info2.visible = false

		await get_tree().create_timer(1).timeout
		$TutorialScreen/ContinueText.visible = true

		while !Input.is_action_just_pressed("Press"):
			await get_tree().process_frame

		$MenuSound.play()
		$TutorialScreen/ContinueText.visible = false
		$TutorialScreen/Info1.visible = false
		$TutorialScreen/Info2.visible = true

		await get_tree().create_timer(1).timeout
		$TutorialScreen/ContinueText.visible = true

		while !Input.is_action_just_pressed("Press"):
			await get_tree().process_frame
		
	restart()


func _on_menu_button_pressed() -> void:
	$MenuSound.play()
	$TutorialScreen.visible = false
	$LoadingScreen.visible = false
	$EndScreen.visible = false
	$TitleScreen.visible = true
