@tool
class_name ZenGarden
extends Node2D
# assume that this is a singleton class, so all non-static vars
# are actually static vars cuz there is only one!

@onready var slots_node: Node2D = $Slots

# Distance from one slot's centre to the next, in pixels.
static var spacing := Vector2(100, 100)

# Nudges the whole grid away from the screen centre.
static var offset := Vector2(0, 80)

static var slots: Array[Array] = []  # slots[row][col]

# for visualizing watering can range and other debug stuff
static var debug_mode := false:
	set(value):
		debug_mode = value
		for row in slots:
			for slot: Slot in row:
				slot.queue_redraw()

var _overlay: Node2D

# controlled prng
static var rng_seed := 2016

# determines the distribution of plants
const stem_multiset := {
	"snowpea": 2,
	"econeflower": 4,
	"sweed": 5
}

static func multiset_to_array(multiset: Dictionary) -> Array:
	var output = []
	
	for key in multiset:
		for i in range(multiset[key]):
			output.append({"key": key, "flipped": (i % 2 == 0)})
	return output

# apparently this is known as Fisher–Yates shuffle, which gives all permuations equal chance
# https://en.wikipedia.org/wiki/Fisher%E2%80%93Yates_shuffle
func shuffle_array(array: Array, prng: RandomNumberGenerator) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := prng.randi_range(0, i)
		var temp = array[i]
		array[i] = array[j]
		array[j] = temp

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

# generates layout of plants
func generate_layout() -> void:
	
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	
	# plant distribution according to the multiset
	var stems := multiset_to_array(stem_multiset)
	shuffle_array(stems, rng)
	var k := 0
	
	# place all the plants first
	for i in range(0, Constants.ROWS):
		for j in range (0, Constants.COLS):
			# create plants and assign textures
			slots[i][j].type = Slot.Type.WATERPHILIC
			slots[i][j].stem = stems[k]["key"]
			k = (k + 1) % stems.size()
			
			# small pertubation for variety. randint includes both ends of the range
			slots[i][j].x_offset = rng.randi_range(- Constants.MAX_PERTURBATION.x, Constants.MAX_PERTURBATION.x)
			slots[i][j].y_offset = rng.randi_range(- Constants.MAX_PERTURBATION.y, Constants.MAX_PERTURBATION.y)
			slots[i][j].flipped = stems[k]["flipped"]
			

# Determines the cells that a click at this point would water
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
	
	# click to water
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for cell in get_water_targets(get_local_mouse_position()):
			slots[cell.y][cell.x].water()
			
	# keyboard inputs (can turn off during release!)
	if event is InputEventKey and event.pressed and not event.echo:
		
		# press F12 to take a screenshot
		if event.keycode == KEY_F12:
			await RenderingServer.frame_post_draw
			var img = get_viewport().get_texture().get_image()
			img.save_png("user://screenshot_%d.png" % Time.get_unix_time_from_system())
			print("Screenshot saved: ", img.get_size())
		
		# press F3 to toggle debug mode
		elif event.keycode == KEY_F3:
			debug_mode = not debug_mode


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
			
