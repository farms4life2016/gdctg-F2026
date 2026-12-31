@tool
class_name ZenGarden
extends Node2D

# emitted when the game is over
signal completed(zgarden : ZenGarden)

@onready var slots_node: Node2D = $Slots

var slots: Array[Array] = []  # slots[row][col]

@onready var watering_stuff: Node2D = $WateringStuff
@onready var watering_can: Sprite2D = $WateringStuff/WateringCan

var _splash: Sprite2D
var _splash_time := 0.0

@onready var water_sound: AudioStreamPlayer = $WateringStuff/WaterSound
@onready var pop_sound: AudioStreamPlayer = $Slots/PopSound
var _water_volume := 0.0  # this must be init to zero or else u will hear
# water sounds (that fade to 0) when the game starts

var _previous_mouse_mode: Input.MouseMode

# for visualizing watering can range and other debug stuff
var debug_mode := StaticVars.debug_mode:
	set(value):
		debug_mode = value
		StaticVars.debug_mode = value
		for row in slots:
			for slot: Slot in row:
				slot.queue_redraw()

@onready var _f3overlay: Node2D = $F3Overlay

# controlled prng
static var rng_seed := 2016

# determines the distribution of plants
const stem_multiset := {
	"snowpea2": 2,
	"econeflower": 4,
	"sweed": 10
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
	_build_splashes()
	_build_slots()
	generate_layout()
	
	_f3overlay.z_index = 20  # draw on top of the slots
	_f3overlay.draw.connect(_draw_debug)
	
	# this might be overkill. just unhide the mouse at the end of the game!
	if not Engine.is_editor_hint():
		_previous_mouse_mode = Input.mouse_mode
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

# this assumes that GDC:TG destroys the microgame on-exit.
# alternatively, give the cursor back on-win if this doesn't work!
func _exit_tree() -> void:
	if not Engine.is_editor_hint():
		Input.mouse_mode = _previous_mouse_mode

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
			slot.watered.connect(_on_slot_watered)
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
			slots[i][j].x_offset = rng.randi_range(- Constants.MAX_PERTURBATION.x, Constants.MAX_PERTURBATION.x)
			slots[i][j].y_offset = rng.randi_range(- Constants.MAX_PERTURBATION.y, Constants.MAX_PERTURBATION.y)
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

func _build_splashes() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("splash.gdshader")
	mat.set_shader_parameter("other_texture", load("%s/splash_small.png" % Constants.IMAGE_PATH))

	_splash = Sprite2D.new()
	_splash.texture = load("%s/splash_large.png" % Constants.IMAGE_PATH)
	_splash.material = mat
	# _splash.z_index = 9
	_splash.visible = false
	watering_stuff.add_child(_splash)


func _update_splashes(pouring: bool, delta: float) -> void:
	_splash_time = _splash_time + delta if pouring else 0.0
	_splash.visible = pouring
	_splash.position = watering_can.position + Constants.SPLASH_SPRITE_OFFSET

	var wave := pingpong(_splash_time / Constants.SPLASH_INTERVAL, 1.0)  # 0 -> 1 -> 0
	var blend := lerpf(Constants.SPLASH_MIN_BLEND, Constants.SPLASH_MAX_BLEND, wave)
	_splash.material.set_shader_parameter("blend", blend)


# determines where the watering can would splash if you left-clicked rn
func get_splash_area() -> Rect2:
	var centre := slots_node.get_local_mouse_position() + Constants.SPLASH_OFFSET
	return Rect2(centre - Constants.SPLASH_SIZE / 2, Constants.SPLASH_SIZE)


# apparently mouse-button holding goes in _process and not unhandled input
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_f3overlay.queue_redraw()
	
	watering_can.position = get_local_mouse_position()
	var splash := get_splash_area()
	var grid_top := _first_slot_position().y - Constants.SLOT_SPACING.y / 4
	var pouring := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if (splash.end.y) <= grid_top:
		pouring = false
	# NOTE: we should really just hardcode a single constant here, not something
	# that depends on other constants. since this restriction comes from art.
	watering_can.rotation_degrees = Constants.WCAN_TILT_DEGREES if pouring else 0.0
	_update_splashes(pouring, delta)
	_update_water_sound(pouring, delta)
	
	if pouring:
		for row in slots:
			for slot: Slot in row:
				if not slot.needs_water():
					continue  # empty or already watered
				var base := slot.get_base_hitbox()
				if base.intersection(splash).get_area() >= base.get_area() * Constants.MIN_COVERAGE:
					slot.water()
					pop_sound.play()


func _update_water_sound(pouring: bool, delta: float) -> void:
	var target := Constants.WATER_DB_MAX if pouring else 0.0
	var fade_time := Constants.WATER_FADE
	_water_volume = move_toward(_water_volume, target, delta / fade_time)
	water_sound.volume_db = linear_to_db(_water_volume)

	if _water_volume > 0.0 and not water_sound.playing:
		water_sound.play()
	elif _water_volume == 0.0:
		water_sound.stop()
		
		
func _on_slot_watered(_slot: Slot) -> void:
	check_win_condition()

# check if all plants that need water have water.
# IMPORTANT ASSUMPTION: there is at least one plant
func check_win_condition(do_signal: bool = true) -> bool:
	# we could probably make this more efficient using a counter-based approach
	var win := true
	for i in range(0, Constants.ROWS):
		if (win):
			for j in range (0, Constants.COLS):
				# create plants and assign textures
				if slots[i][j].needs_water():
					win = false
					break
	
	# optional: emit completion signal upon winning
	if (do_signal and win):
		completed.emit(self)
	
	return win

func _draw_debug() -> void:
	if debug_mode:
		for row in slots:
			for slot: Slot in row:
				if slot.type != Slot.Type.EMPTY:
					_f3overlay.draw_rect(slot.get_base_hitbox(), Color.YELLOW, false, 2.0)
		# end for loops
		
		# watering can's logical range
		_f3overlay.draw_rect(get_splash_area(), Color(0.2, 0.5, 1.0, 0.5))
