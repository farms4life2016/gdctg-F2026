extends MicroGame

@onready var zgarden: ZenGarden = $ZenGarden

const waifumons: Array[int] = [134, 282, 654, 908]
static var fixed_index := randi_range(0, 3)

# Called when your micro game will start playing.
func _ready() -> void:
	
	var prng_seed := 2016 * run_data.score + waifumons[fixed_index] * run_data.lives + micro_game_data.times_played
	StaticVars.rng_seed = prng_seed
	
	default_game_duration = 12
	zgarden.completed.connect(_on_garden_completed)
	post_game_time = 2
	
	# micro_game_data.times_won is a counter that starts at zero
	# the first time u play and and increments after every win.
	zgarden.start(micro_game_data.times_won)

func _on_garden_completed(_zgarden: ZenGarden) -> void:
	trigger_game_won()

# Called when the micro game's timer runs out.
func on_timeout():
	if (zgarden.check_win_condition(false)):
		trigger_game_won()
	else:
		trigger_game_lost()
