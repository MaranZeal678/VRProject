extends Control

@onready var harp_icon = $ColorRect/GridContainer/HarpIcon
@onready var coin_icon = $ColorRect/GridContainer/CoinIcon
@onready var dragon_icon = $ColorRect/GridContainer/DragonIcon
@onready var goblin_icon = $ColorRect/GridContainer/GoblinIcon
@onready var sword_icon = $ColorRect/GridContainer/SwordIcon
@onready var tesseract_icon = $ColorRect/GridContainer/TesseractIcon
@onready var saket_icon = $ColorRect/GridContainer/SaketIcon

var is_visible = false

# Map item names to their icon nodes
var _icon_map := {}

func _ready():
	add_to_group("inventory")
	# Build the icon lookup map
	_icon_map = {
		"harp": harp_icon,
		"coin": coin_icon,
		"dragon": dragon_icon,
		"goblin_artifact": goblin_icon,
		"shortsword": sword_icon,
		"tesseract": tesseract_icon,
		"saket": saket_icon,
	}
	# Start all icons dimmed
	for icon in _icon_map.values():
		if icon:
			icon.modulate = Color(0.2, 0.2, 0.2)

func toggle_inventory():
	is_visible = !is_visible
	visible = is_visible

func highlight_item(item_name: String):
	if _icon_map.has(item_name) and _icon_map[item_name]:
		var icon = _icon_map[item_name]
		# Animate the highlight — quick flash then settle to full brightness
		var tween = create_tween()
		tween.tween_property(icon, "modulate", Color(2, 2, 0.5), 0.15) # Bright golden flash
		tween.tween_property(icon, "modulate", Color(1, 1, 1), 0.3) # Settle to normal
