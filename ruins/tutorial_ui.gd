extends Control

signal tutorial_finished

@onready var main_container = $MainContainer
@onready var timer_label = $MainContainer/TimerLabel

var time_left = 30.0

func _ready():
	visible = true
	main_container.modulate.a = 1.0

func _process(delta):
	time_left -= delta
	if time_left <= 0:
		fade_out()
		set_process(false)
	else:
		timer_label.text = "Starting in %ds..." % ceil(time_left)

func fade_out():
	var tween = create_tween()
	tween.tween_property(main_container, "modulate:a", 0.0, 1.5)
	# Since this is now in a Viewport2DIn3D, we want to hide the whole viewport node
	# But queue_free on this script will work for the scene logic
	tween.tween_callback(func():
		tutorial_finished.emit()
		queue_free()
	)
	# Also tell the parent viewport to hide if possible
	var parent = get_parent()
	if parent and parent.name == "Viewport":
		var grand_parent = parent.get_parent()
		if grand_parent and grand_parent.has_method("set_visible"):
			tween.tween_callback(func(): grand_parent.visible = false)
