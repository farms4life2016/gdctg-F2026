@tool
class_name StaticVars
extends RefCounted

static var debug_mode := false

# controlled rng
static var prng := RandomNumberGenerator.new()
static var rng_seed := 2016:
	set(value):
		rng_seed = value
		prng.seed = rng_seed

# "constructor" that runs when the class is loaded, for static variable initialization
static func _static_init() -> void:
	prng.seed = rng_seed
