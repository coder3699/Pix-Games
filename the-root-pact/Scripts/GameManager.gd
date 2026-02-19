# GameManager.gd
extends Node

enum GameState { ACT1, ACT2, ACT3, ENDING }
var current_state = GameState.ACT1
var player = null
var leo = null

var timer_label: Label
var timer_node: Timer

func _ready():
	# Create UI for timer
	var canvas = CanvasLayer.new()
	canvas.name = "CanvasLayer"
	add_child(canvas)
	var label = Label.new()
	label.name = "TimerLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 48)
	label.modulate = Color.RED
	label.visible = false
	canvas.add_child(label)
	timer_label = label
	
	# Timer node for countdown
	timer_node = Timer.new()
	timer_node.name = "CountdownTimer"
	timer_node.one_shot = true
	timer_node.timeout.connect(_on_timer_timeout)
	add_child(timer_node)
	
	# Find player after scene loads
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")

func start_game():
	DialogueSystem.show_dialogue("The letter crinkles in your pocket... 'He's still waiting'")

func transition_to_act2():
	current_state = GameState.ACT2
	# Spawn Leo
	var leo_scene = preload("res://Scenes/Props/Leo.tscn")
	leo = leo_scene.instantiate()
	if player:
		leo.global_position = player.global_position + Vector3(20, 0, 20)
	get_tree().current_scene.add_child(leo)
	
	DialogueSystem.show_dialogue("Leo... is that you?")
	await get_tree().create_timer(2.0).timeout
	DialogueSystem.show_dialogue("He's rooted to the tree. The Hollow Kind has fed on him for 20 years.")

func transition_to_act3():
	current_state = GameState.ACT3
	DialogueSystem.show_dialogue("LEO: Run, Sam! It's a trap!")
	start_timer(60)

func start_timer(seconds: int):
	timer_label.text = str(seconds)
	timer_label.visible = true
	timer_node.wait_time = 1.0
	timer_node.start()
	_countdown(seconds)

func _countdown(seconds: int):
	for i in range(seconds, 0, -1):
		timer_label.text = str(i)
		await get_tree().create_timer(1.0).timeout
	timer_label.visible = false
	if current_state == GameState.ACT3:
		trigger_ending("bad")

func _on_timer_timeout():
	pass

func trigger_ending(choice: String):
	if choice == "good":
		DialogueSystem.show_dialogue("THE PROMISE IS KEPT")
	else:
		DialogueSystem.show_dialogue("THE FOREST WAITS")
	await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file("res://Scenes/UI/EndingScreen.tscn")
