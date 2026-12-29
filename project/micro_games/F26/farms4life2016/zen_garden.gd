@tool
class_name ZenGarden
extends Node2D
# assume that this is a singleton class, so all non-static vars
# are actually static vars cuz there is only one!

@onready var slots_node: Node2D = $Slots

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
	var grid_size := Constants.SLOT_SPACING * Vector2(Constants.COLS - 1, Constants.ROWS - 1)
	return Constants.SCREEN_SIZE / 2 - grid_size / 2 + Constants.GRID_OFFSET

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
			slots[row][col].position = first + Constants.SLOT_SPACING * Vector2(col, row)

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
			
			# small pertubation for variety. randint includes both ends of the range
			# slots[i][j].x_offset = rng.randi_range(- Constants.MAX_PERTURBATION.x, Constants.MAX_PERTURBATION.x)
			# slots[i][j].y_offset = rng.randi_range(- Constants.MAX_PERTURBATION.y, Constants.MAX_PERTURBATION.y)
			slots[i][j].flipped = stems[k]["flipped"]
			
			k = (k + 1) % stems.size()
	
	
func _unhandled_input(event: InputEvent) -> void:
	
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


# determines where the watering can would splash if you left-clicked rn
func get_splash_area() -> Rect2:
	var centre := slots_node.get_local_mouse_position() + Constants.SPLASH_OFFSET
	return Rect2(centre - Constants.SPLASH_SIZE / 2, Constants.SPLASH_SIZE)


# apparently mouse-button holding goes in _process and not unhandled input
func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_overlay.queue_redraw()
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return

	var splash := get_splash_area()
	for row in slots:
		for slot: Slot in row:
			if not slot.needs_water():
				continue  # empty or already watered
			var base := slot.get_base_hitbox()
			if base.intersection(splash).get_area() >= base.get_area() * Constants.MIN_COVERAGE:
				slot.water()


func _draw_debug() -> void:
	if debug_mode:
		for row in slots:
			for slot: Slot in row:
				if slot.type != Slot.Type.EMPTY:
					_overlay.draw_rect(slot.get_base_hitbox(), Color.YELLOW, false, 2.0)
	# Always shown, as a stand-in for the watering can.
	_overlay.draw_rect(get_splash_area(), Color(0.2, 0.5, 1.0, 0.5))
