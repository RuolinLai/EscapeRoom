extends Node2D

var inventory_items = [[null, null], [null, null], [null, null], [null, null], [null, null], [null, null]]

# Inventory container (2D node that holds the items)
@onready var inventory_container = $InventoryContainer

# ============== Layout parameters (adjust to match your slots) ==============
const SLOT_X = 208          # Width/height of each slot
const SLOT_Y = 211
const START_X = 1607            # X offset of the first slot's center (relative to the container)
const START_Y = 105            # Y offset of the first slot's center
const COLUMNS = 2
const ROWS = 6


func add_item(item_node: Node2D):
	# Loop to find the first empty slot
	for row in range(ROWS):
		for col in range(COLUMNS):
			if inventory_items[row][col] == null:
				# ----- 1. Move the item into the inventory container -----
				# Second argument true = keep the global position (prevents teleporting)
				item_node.reparent(inventory_container, true)
				
				# ----- 2. Calculate the slot center (relative to InventoryContainer) -----
				var pos_x = START_X + col * SLOT_X
				var pos_y = START_Y + row * SLOT_Y
				item_node.global_position = Vector2(pos_x, pos_y)
				Global.item_pos[item_node.name] = [row , col]
				
				# ----- 3. Make sure the collision shape is enabled (so it can be clicked!) -----
				if item_node.has_node("CollisionShape2D"):
					item_node.get_node("CollisionShape2D").disabled = false
				
				# ----- 4. Store the node in the array -----
				inventory_items[row][col] = item_node
				
				print("Item ", item_node.name, " added to inventory: row ", row, ", col ", col)
				return true
	
	print("Inventory is full!")
	return false

# Use / remove an item
func use_item(row, col):
	var item = inventory_items[row][col]
	if item == null:
		return false
	item.queue_free()
	
	# Clear it from the array
	inventory_items[row][col] = null
	
	
	print("Removed item: ", item.name)
	return true
	
#---------------------------------------------------------

# Names of all faces (index order: 0-5)
var face_names = ["background1" , "background2" , "background3" , "background4", "ceiling", "floor"]
var current = 0
# When entering the ceiling or floor, remember which wall we came from (0-3)
var entry_wall = 0

# Fixed transitions from walls: up -> ceiling (4), down -> floor (5), left/right -> adjacent wall (wraps around)
# For walls, each of the four directions returns the target index
func wall_target(wall_idx, direction):
	match direction:
		"up":   return 4          # Ceiling
		"down": return 5          # Floor
		"left": return (wall_idx - 1 + 4) % 4
		"right": return (wall_idx + 1) % 4
	return -1

# Ceiling map: the entry wall determines the exit wall (0-3) for each direction
var ceiling_map = {
	0: {"up": 2, "down": 0, "left": 3, "right": 1},  # Entered from bg1
	1: {"up": 3, "down": 1, "left": 0, "right": 2},  # Entered from bg2
	2: {"up": 0, "down": 2, "left": 1, "right": 3},  # Entered from bg3
	3: {"up": 1, "down": 3, "left": 2, "right": 0},  # Entered from bg4
}

# Floor map (uses the same logic as the ceiling; modify as needed)
var floor_map = {
	0: {"up": 0, "down": 2, "left": 3, "right": 1},   # Entered from bg1
	1: {"up": 1, "down": 3, "left": 0, "right": 2},   # Entered from bg2
	2: {"up": 2, "down": 0, "left": 1, "right": 3},   # Entered from bg3
	3: {"up": 3, "down": 1, "left": 2, "right": 0},   # Entered from bg4
}
# Note: floor directions can be set freely. The rule above is: up returns to the entry wall, down goes to the opposite wall, left/right go to adjacent walls.
@onready var start_scene = get_node("/root/game/start_scene")

func _ready():
	start_scene.visible = true

func move(direction: String):
	var target = -1
	if current < 4:  # Wall
		match direction:
			"up": target = 4
			"down": target = 5
			"left": target = (current - 1 + 4) % 4
			"right": target = (current + 1) % 4
		if target == 4 or target == 5:
			entry_wall = current
	elif current == 4:  # Ceiling
		if entry_wall in ceiling_map:
			target = ceiling_map[entry_wall][direction]
	elif current == 5:  # Floor
		if entry_wall in floor_map:
			target = floor_map[entry_wall][direction]
	if target != -1 and target != current:
		switch_to(target)

func _input(event):
	if event is InputEventKey and event.pressed:
		var dir = ""
		match event.keycode:
			KEY_UP: dir = "up"
			KEY_DOWN: dir = "down"
			KEY_LEFT: dir = "left"
			KEY_RIGHT: dir = "right"
		if dir != "":
			move(dir)


func switch_to(new_index):
	# Hide the current face
	get_node(face_names[current]).visible = false
	# Show the target face
	get_node(face_names[new_index]).visible = true
	current = new_index
	# If the new face is a wall, nothing else is needed; if it's the ceiling/floor, entry_wall has already been recorded
	print("Current face: ", face_names[current], " (entry wall: ", face_names[entry_wall] if current >=4 else "none", ")")
