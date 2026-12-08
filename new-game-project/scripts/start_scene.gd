extends Area2D

@onready var dark = get_node("/root/game/ColorRect")
@onready var game = get_node("/root/game")


func _input_event(viewport, event, shape_idx):
	# Check whether this is a left mouse click
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		visible = false
		dark.visible = true
		# Use switch_to so game.current stays in sync with the visible face
		game.switch_to(3)  # background4
