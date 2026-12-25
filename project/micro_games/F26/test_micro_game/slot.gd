@tool
class_name Slot
extends Node2D

# idk what signals are, to be investigated later
signal watered(slot: Slot)

# a slot is empty (no plant), or it's a plant that likes or dislikes getting wet
enum Type { EMPTY, WATERPHILIC, WATERPHOBIC }

const PLACEHOLDER_SIZE := Vector2(70, 70)

var grid_pos := Vector2i.ZERO  # x = column, y = row
var is_watered := false

var type := Type.EMPTY:
	set(value):
		type = value
		queue_redraw()

# Your own art goes here later.
var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()


func water() -> void:
	is_watered = true
	queue_redraw()
	watered.emit(self)


func reset() -> void:
	is_watered = false
	queue_redraw()


func needs_water() -> bool:
	return type == Type.WATERPHILIC and not is_watered


# Plain outlines until there is art.
func _draw() -> void:
	var rect := Rect2(-PLACEHOLDER_SIZE / 2, PLACEHOLDER_SIZE)
	if texture:
		draw_texture(texture, -texture.get_size() / 2)
	else:
		var color := Color.BLACK
		if type == Type.WATERPHILIC:
			color = Color.GREEN
		elif type == Type.WATERPHOBIC:
			color = Color.RED
		draw_rect(rect, color, false, 3.0)

	if is_watered:
		draw_rect(rect, Color(0.2, 0.5, 1.0, 0.35))
