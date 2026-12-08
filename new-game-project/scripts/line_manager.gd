extends Node2D

@export var color_rect: ColorRect
@export var tv: Area2D
@export var ceiling: CanvasLayer



@export var circuit_scene: CanvasLayer
var start_node: Area2D = null   # Stores the start Area2D
var is_waiting_for_end: bool = false

# Line container
var line_container: Node2D

var connections: Array = []


func _ready():
	line_container = Node2D.new()
	line_container.name = "Lines"
	circuit_scene.add_child(line_container)

# Called by an Area2D when clicked; passes itself and whether it is a start or end point
func register_click(area: Area2D, is_start: bool):
	if is_start:
		# If we're still waiting for an end point but a new start point is clicked, switch the start point
		start_node = area
		is_waiting_for_end = true
		print("Start point set to: ", area.name)
	else:
		# End point clicked
		if start_node != null and is_waiting_for_end:
			connections.append([start_node, area])
			# Create the line
			_draw_line(start_node.global_position, area.global_position)
			print("Created line from ", start_node.name, " to ", area.name)
			# Reset state (each connection uses one pair; a new start point can be chosen afterwards)
			start_node = null
			is_waiting_for_end = false
		else:
			print("Please select a start point first!")

func _draw_line(p1: Vector2, p2: Vector2):
	var line = Line2D.new()
	line_container.add_child(line)   # Add directly to circuit_scene
	line.z_index = 2
	line.width = 4.0
	line.default_color = Color.YELLOW
	line.antialiased = true
	line.points = [p1, p2]
	print("Line added to circuit_scene, parent: ", line.get_parent())


func clear_all_lines():
	# Delete all Line2D children
	for child in line_container.get_children():
		child.queue_free()
	# Clear connection records
	connections.clear()
	# Reset state
	start_node = null
	is_waiting_for_end = false
	print("All lines cleared")
	

# ★ New: validation function (called by the Confirm button)
func check_answer():
	# 1. No lines at all -> fail immediately
	if connections.size() == 0:
		NotificationManager.show_message("Line connection error", 2.0)
		print("Error: no lines were drawn!")
		clear_all_lines()
		Global.line_connection_success = false
		return false
	
	# 2. More than 1 line -> fail (extra lines are not allowed)
	if connections.size() > 1:
		NotificationManager.show_message("Line connection error", 2.0)
		print("Error: extra lines connected! Only one is allowed.")
		clear_all_lines()
		Global.line_connection_success = false
		return false
	
	# 3. Exactly one line: check whether it is correct
	var start = connections[0][0]
	var end = connections[0][1]
	
	if start.name == "line_node2" and end.name == "line_node5":
		Global.line_connection_success = true
		NotificationManager.show_message("Line connection success! The power is back on!", 2.0)
		color_rect.visible = false
		var tv_sprite = tv.get_node("Sprite2D")
		tv_sprite.texture = load("res://assets/tv_power_on.png")
		var ceiling_sprite = ceiling.get_node("Sprite2D")
		ceiling_sprite.texture = load("res://assets/ceiling_turned_on.png")
		print("Correct! The circuit is connected properly.")
	else:
		Global.line_connection_success = false
		NotificationManager.show_message("Line connection error", 2.0)
		print("Error! The circuit is connected incorrectly.")
		clear_all_lines()
	
	return Global.line_connection_success
