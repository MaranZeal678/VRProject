extends Node3D

@onready var game_manager = get_node_or_null("/root/Node3D/GameManager")
@onready var left_controller : XRController3D = get_node_or_null("/root/Node3D/VRPlayer/LeftController")
@onready var right_controller : XRController3D = get_node_or_null("/root/Node3D/VRPlayer/RightController")

const COLLECTION_DISTANCE = 8.0

@export var item_name: String = "" # e.g., "harp", "coin"

var _base_y := 0.0
var _bob_time := 0.0
var _is_collecting := false

func _ready():
	add_to_group("objective")
	_base_y = position.y
	_bob_time = randf() * TAU # Random start phase so items don't bob in sync
	# Disable collision on children to prevent physical repulsion
	for child in get_children():
		disable_collision_recursive(child)

func disable_collision_recursive(node: Node):
	if node is CollisionObject3D:
		node.collision_layer = 0
		node.collision_mask = 0
	for child in node.get_children():
		disable_collision_recursive(child)

func _process(delta):
	if _is_collecting:
		return
	
	# Idle bobbing and rotating removed to keep static position
	# _bob_time += delta * 2.0
	# position.y = _base_y + sin(_bob_time) * 0.3
	# rotate_y(delta * 0.5)

	
	# Poll for button B press on nearby controllers
	check_controller(left_controller)
	check_controller(right_controller)

func check_controller(controller: XRController3D):
	if !controller or !controller.get_is_active():
		return
		
	var pos2d = Vector2(global_position.x, global_position.z)
	var ctrl2d = Vector2(controller.global_position.x, controller.global_position.z)
	var dist = pos2d.distance_to(ctrl2d)
	
	if dist < COLLECTION_DISTANCE and abs(global_position.y - controller.global_position.y) < 10.0:
		# Check if Button B is pressed (by_button)
		if controller.is_button_pressed("by_button"):
			collect()

func collect():
	if _is_collecting:
		return
	_is_collecting = true
	set_process(false)
	
	if game_manager:
		if game_manager.has_method("collect_item_named"):
			game_manager.collect_item_named(item_name)
		else:
			game_manager.collect_item()
	
	# Play collection animation: flash, spin up, and shrink to nothing
	play_collect_animation()

func play_collect_animation():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Spin rapidly (rotate 4 full turns over 0.6s)
	var target_rot = rotation.y + TAU * 4
	tween.tween_property(self, "rotation:y", target_rot, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	
	# Shrink to nothing
	tween.tween_property(self, "scale", Vector3.ZERO, 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	
	# Float upward slightly while collecting
	tween.tween_property(self, "position:y", position.y + 1.5, 0.6).set_ease(Tween.EASE_OUT)
	
	# After the parallel tweens finish, remove the node
	tween.chain().tween_callback(queue_free)
