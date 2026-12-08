extends Node

var _canvas_layer: CanvasLayer
var _panel: Panel
var _label: Label
var _timer: Timer

# Panel padding (distance between the text and the border; adjust to taste)
const PADDING = 15   # Leave 15 px of blank space on each side

func _ready():
	# CanvasLayer
	_canvas_layer = CanvasLayer.new()
	_canvas_layer.layer = 100
	add_child(_canvas_layer)
	
	# Panel (initial size is arbitrary; it gets resized in show_message)
	_panel = Panel.new()
	_panel.size = Vector2(200, 80)  # Temporary size
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = Color(0.1, 0.1, 0.1, 0.85)
	style_box.corner_radius_top_left = 10
	style_box.corner_radius_top_right = 10
	style_box.corner_radius_bottom_left = 10
	style_box.corner_radius_bottom_right = 10
	_panel.add_theme_stylebox_override("panel", style_box)
	_canvas_layer.add_child(_panel)
	
	# Label
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 32)
	_label.add_theme_color_override("font_color", Color.WHITE)
	# Add to the panel first; position is adjusted in show_message
	_panel.add_child(_label)
	
	# Hidden by default
	_canvas_layer.visible = false
	
	# Timer
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_hide_message)

# ===== Core function: show a message (auto-resizes) =====
func show_message(text: String, duration: float = 2.0):
	# 1. Set the text
	_label.text = text
	
	# 2. Force the Label's layout to update and get its minimum size
	# Note: the Label must be in the scene tree to be measured correctly, but it already is here
	var label_min_size = _label.get_minimum_size()
	
	# 3. Calculate the panel size (text size + padding)
	var panel_size = Vector2(
		label_min_size.x + PADDING * 2,
		label_min_size.y + PADDING * 2
	)
	_panel.size = panel_size
	
	# 4. Place the Label in the center of the panel (relative to the panel)
	_label.position = Vector2(PADDING, PADDING)
	_label.size = label_min_size  # Set the label to its minimum size so the text isn't clipped
	
	# 5. Recalculate the panel position (centered on screen)
	var screen_size = Vector2(1504,1080)
	_panel.position = Vector2(
		(screen_size.x - panel_size.x) / 2,
		60  # 60 px from the top of the screen
	)
	
	# 6. Show
	_canvas_layer.visible = true
	
	# 7. Start the timer
	_timer.stop()
	_timer.wait_time = duration
	_timer.start()

func _hide_message():
	_canvas_layer.visible = false
