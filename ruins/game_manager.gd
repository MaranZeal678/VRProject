extends Node

signal item_collected(count)

var total_items := 7
var collected_count := 0

@onready var ui_label : Label3D = get_node("../VRPlayer/XRCamera3D/CollectionLabel")
@onready var timer_label : Label3D = get_node("../VRPlayer/XRCamera3D/TimerLabel")
@onready var result_viewport = get_node("../VRPlayer/XRCamera3D/ResultViewport")

var inventory_ui = null
var collected_items = []
var time_left := 300.0 # 5 minutes
var game_started := false
var game_over := false
var game_won := false

func _ready():
	# Wait a frame for the UI to register
	await get_tree().process_frame
	var inv_nodes = get_tree().get_nodes_in_group("inventory")
	if inv_nodes.size() > 0:
		inventory_ui = inv_nodes[0]
	
	if result_viewport:
		result_viewport.visible = false
		
	# Setup tutorial listener
	var tutorial_viewport = get_node("../VRPlayer/XRCamera3D/TutorialViewport")
	if tutorial_viewport:
		# Viewport2DIn3D might not have the instance immediately
		await get_tree().create_timer(0.5).timeout
		var tutorial_instance = tutorial_viewport.get_scene_instance()
		if tutorial_instance and tutorial_instance.has_signal("tutorial_finished"):
			tutorial_instance.tutorial_finished.connect(_on_tutorial_finished)
		else:
			# Safety start if tutorial is missing
			game_started = true

func _on_tutorial_finished():
	game_started = true

func _process(delta):
	if game_over or !game_started:
		return
		
	time_left -= delta
	if time_left <= 0:
		time_left = 0
		handle_time_up()
	
	update_timer_display()

func update_timer_display():
	if !timer_label:
		return
	var mins = int(time_left) / 60
	var secs = int(time_left) % 60
	timer_label.text = "%01d:%02d" % [mins, secs]
	if time_left < 30:
		timer_label.modulate = Color(1, 0, 0) # Red warning

func handle_time_up():
	game_over = true
	show_result_screen(false)

func collect_item_named(item_name: String):
	if game_over: return
	
	if item_name not in collected_items:
		collected_items.append(item_name)
		collected_count += 1
		item_collected.emit(collected_count)
		
		# Show specific message with enhanced animation
		show_collection_animation(item_name.capitalize() + " found!")
		
		# Update inventory UI
		if inventory_ui:
			inventory_ui.highlight_item(item_name)
			
		# Check for win
		if collected_count >= total_items:
			# Small delay before showing win screen so player sees the last collection
			await get_tree().create_timer(1.5).timeout
			show_result_screen(true)

func show_result_screen(won: bool):
	game_over = true
	game_won = won
	
	if result_viewport:
		var instance = result_viewport.get_scene_instance()
		if instance:
			var title = instance.get_node("Title")
			var subtitle = instance.get_node("Subtitle")
			if won:
				title.text = "YOU WON!"
				title.modulate = Color(0, 1, 0.4)
				subtitle.text = "All 7 treasures collected!"
			else:
				title.text = "MISSION FAILED"
				title.modulate = Color(1, 0.2, 0.2)
				subtitle.text = "You ran out of time."
		
		result_viewport.visible = true

func _input(event):
	pass # Handling via XRController input is safer

func show_collection_animation(message: String = "Collectible found!"):
	if ui_label:
		ui_label.text = message + " (" + str(collected_count) + "/" + str(total_items) + ")"
		ui_label.visible = true
		ui_label.pixel_size = 0.002
		ui_label.modulate = Color(1, 1, 0.4, 0) # Start transparent with golden tint
		
		var tween = create_tween()
		# Phase 1: Scale up and fade in with golden glow
		tween.tween_property(ui_label, "modulate", Color(1, 1, 0.4, 1), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.parallel().tween_property(ui_label, "pixel_size", 0.0028, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		# Phase 2: Flash white briefly
		tween.tween_property(ui_label, "modulate", Color(1, 1, 1, 1), 0.15)
		# Phase 3: Settle back to normal size and color
		tween.tween_property(ui_label, "pixel_size", 0.002, 0.2).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(ui_label, "modulate", Color(1, 1, 1, 1), 0.1)
		# Phase 4: Hold visible
		tween.tween_interval(2.0)
		# Phase 5: Fade out smoothly
		tween.tween_property(ui_label, "modulate:a", 0.0, 1.0).set_ease(Tween.EASE_IN)
		tween.tween_callback(func(): ui_label.visible = false)
