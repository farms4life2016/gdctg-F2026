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
@export var offset := Vector2(0, -20):
	set(value):
		offset = value
		_layout_slots()

var slots: Array[Array] = []  # slots[row][col]


func _ready() -> void:
	_build_slots()
	generate_layout()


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
	var grid_size := spacing * Vector2(Constants.COLS - 1, Constants.ROWS - 1)
	var first := Constants.SCREEN_SIZE / 2 - grid_size / 2 + offset

	for row in Constants.ROWS:
		for col in Constants.COLS:
			slots[row][col].position = first + spacing * Vector2(col, row)


# Hardcoded test pattern for now.
func generate_layout() -> void:
	slots[0][0].type = Slot.Type.WATERPHILIC
	slots[1][1].type = Slot.Type.WATERPHILIC
	slots[2][5].type = Slot.Type.WATERPHOBIC
