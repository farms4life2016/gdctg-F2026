@tool
class_name Slot
extends Node2D

# idk what signals are, to be investigated later
signal watered(slot: Slot)

# a slot is empty (no plant), or it's a plant that likes or dislikes getting wet
enum Type { EMPTY, WATERPHILIC, WATERPHOBIC }

const PLACEHOLDER_SIZE := Vector2(70, 70)
const PLANT_SIZE := Vector2(120, 120)
const PLANT_SCALE := 0.8
const PLANT_Y_OFFSET := 10  # positive moves the plant down

var grid_pos := Vector2i.ZERO  # x = column, y = row
var is_watered := false
var is_dead := false

# for variety
var x_offset := 0
var y_offset := 0
var flipped := false

var type := Type.EMPTY:
	set(value):
		type = value
		queue_redraw()

var _base_texture: Texture2D
var _watered_texture: Texture2D

# Setting the stem loads both of its images.
var stem := "":
	set(value):
		stem = value
		if stem == "":
			_base_texture = null
			_watered_texture = null
		else: # res://micro_games/F26/farms4life2016/images/snowpea.png
			_base_texture = load("%s/%s_base.png" % [Constants.IMAGE_PATH, stem])
			_watered_texture = load("%s/%s.png" % [Constants.IMAGE_PATH, stem])
		queue_redraw()

func water() -> void:
	is_watered = true
	# waterphobes die if watered
	if type == Type.WATERPHOBIC:
		is_dead = true
	queue_redraw()
	watered.emit(self)

# why do we even need this function?
func reset() -> void:
	is_watered = false
	is_dead = false
	queue_redraw()


func needs_water() -> bool:
	return type == Type.WATERPHILIC and not is_watered


# Plain outlines until there is art.
func _draw() -> void:
	
	var rect := Rect2(-PLACEHOLDER_SIZE / 2, PLACEHOLDER_SIZE)
	
	if ZenGarden.debug_mode:
		var color := Color.BLACK
		if type == Type.WATERPHILIC:
			color = Color.GREEN
		elif type == Type.WATERPHOBIC:
			color = Color.RED
		draw_rect(rect, color, false, 3.0)

	var texture := _watered_texture if is_watered else _base_texture
	if texture:
		var size := PLANT_SIZE * PLANT_SCALE
		var top_left := Vector2(-size.x / 2, rect.end.y - size.y + PLANT_Y_OFFSET)
		var mirror := Vector2(-1 if flipped else 1, 1)
		# Shift and mirror only what is drawn next.
		draw_set_transform(Vector2(x_offset, y_offset), 0.0, mirror)
		draw_texture_rect(texture, Rect2(top_left, size), false)
		draw_set_transform(Vector2.ZERO)  # back to normal
	elif is_watered:
		draw_rect(rect, Color(0.2, 0.5, 1.0, 0.35))
		
	if is_dead:
		draw_line(rect.position, rect.end, Color.BLACK, 5.0)
		draw_line(Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), Color.BLACK, 5.0)
