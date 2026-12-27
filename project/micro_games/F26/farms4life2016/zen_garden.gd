@tool
class_name ZenGarden
extends Node2D

@onready var slots_node: Node2D = $Slots

# Distance from one slot's centre to the next, in pixels.
@export var spacing := Vector2(100, 100):
	set(value):
		spacing = value
		_layout_slots()

# Nudges the whole grid away from the screen centre.
@export var offset := Vector2(0, 80):
	set(value):
		offset = value
		_layout_slots()

var slots: Array[Array] = []  # slots[row][col]

# for visualizing watering can range and other debug stuff
@export var debug_mode := true
var _overlay: Node2D

func _ready() -> void:
	_build_slots()
	generate_layout()
	
	_overlay = Node2D.new()
	_overlay.z_index = 1  # draw on top of the slots
	_overlay.draw.connect(_draw_debug)
	add_child(_overlay)

# returns (x,y) of top leftmost slot?
func _first_slot_position() -> Vector2:
	var grid_size := spacing * Vector2(Constants.COLS - 1, Constants.ROWS - 1)
	return Constants.SCREEN_SIZE / 2 - grid_size / 2 + offset

# Creates the 32 slots, once.
func _build_slots() -> void:
	for row in Constants.ROWS:
		var row_slots: Array[Slot] = []
		for col in Constants.COLS:
			var slot := Slot.new()
			slot.grid_pos = Vector2i(col, row)
			slots_node.add_child(slot)
			row_slots.append(slot)
		slots.append(row_slots)
	_layout_slots()


# Moves the slots. Runs again whenever spacing or offset changes.
func _layout_slots() -> void:
	if slots.is_empty():
		return  # nothing to move yet

	# Distance from the first slot's centre to the last one's.
	var first := _first_slot_position()

	for row in Constants.ROWS:
		for col in Constants.COLS:
			slots[row][col].position = first + spacing * Vector2(col, row)


# Hardcoded test pattern for now.
func generate_layout() -> void:
	slots[0][0].type = Slot.Type.WATERPHILIC
	slots[1][1].type = Slot.Type.WATERPHILIC
	slots[2][5].type = Slot.Type.WATERPHOBIC
	
	slots[0][0].stem = "snowpea"
	slots[1][1].stem = "snowpea"

# Which cells would a click at this point water?
func get_water_targets(point: Vector2) -> Array[Vector2i]:
	var g := (point - _first_slot_position()) / spacing  # slot units
	var low := Vector2i(g.floor())      # slot up and left of the click
	var nearest := Vector2i(g.round())  # slot closest to the click
	var corner := g.floor() + Vector2(0.5, 0.5)
	var d := (g - corner).abs() * spacing  # back to pixels

	var cells: Array[Vector2i] = []
	if d.length() <= Constants.RADIUS_2x2:
		cells = [low, low + Vector2i(1, 0), low + Vector2i(0, 1), low + Vector2i(1, 1)]
	elif d.x <= Constants.WIDTH_2x1 / 2:
		cells = [Vector2i(low.x, nearest.y), Vector2i(low.x + 1, nearest.y)]
	elif d.y <= Constants.WIDTH_2x1 / 2:
		cells = [Vector2i(nearest.x, low.y), Vector2i(nearest.x, low.y + 1)]
	else:
		cells = [nearest]

	# Drop cells that are off the board.
	var board := Rect2i(0, 0, Constants.COLS, Constants.ROWS)
	var result: Array[Vector2i] = []
	for cell in cells:
		if board.has_point(cell):
			result.append(cell)
	return result
	
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for cell in get_water_targets(get_local_mouse_position()):
			slots[cell.y][cell.x].water()


func _process(_delta: float) -> void:
	_overlay.visible = debug_mode
	_overlay.queue_redraw()


func _draw_debug() -> void:
	var first := _first_slot_position()
	var start := first - spacing / 2  # top-left of the board
	var board_size := spacing * Vector2(Constants.COLS, Constants.ROWS)

	# Drawn from lowest to highest priority.
	# Horizontal strips (green)
	for row in Constants.ROWS + 1:
		var y := start.y + row * spacing.y - Constants.WIDTH_2x1 / 2
		_overlay.draw_rect(Rect2(start.x, y, board_size.x, Constants.WIDTH_2x1), Color(0, 1, 0, 0.4))
	# Vertical strips (red)
	for col in Constants.COLS + 1:
		var x := start.x + col * spacing.x - Constants.WIDTH_2x1 / 2
		_overlay.draw_rect(Rect2(x, start.y, Constants.WIDTH_2x1, board_size.y), Color(1, 0, 0, 0.4))
	# Circles (blue)
	for row in Constants.ROWS + 1:
		for col in Constants.COLS + 1:
			var corner := start + spacing * Vector2(col, row)
			_overlay.draw_circle(corner, Constants.RADIUS_2x2, Color(0, 0.4, 1, 0.6))

	# Yellow boxes: what a click would water right now.
	if not Engine.is_editor_hint():
		for cell in get_water_targets(get_local_mouse_position()):
			var centre := first + spacing * Vector2(cell)
			_overlay.draw_rect(Rect2(centre - spacing / 2, spacing), Color.YELLOW, false, 4.0)
			
