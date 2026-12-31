@tool
class_name GardenPattern
extends Resource

@export var name: String
@export var layout: Array[String]
@export var multiset: Dictionary[String, int]
@export var case_matters: bool

func _init(
		p_name: String,
		p_layout: Array[String] = [],
		p_multiset: Dictionary[String, int] = {},
		p_case_matters := false) -> void:
	name = p_name
	layout = p_layout
	multiset = p_multiset
	case_matters = p_case_matters
