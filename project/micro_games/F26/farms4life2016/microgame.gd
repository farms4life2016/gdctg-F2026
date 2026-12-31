extends MicroGame

@onready var zgarden: ZenGarden = $ZenGarden

# Called when your micro game will start playing.
func _ready() -> void:
	default_game_duration = 12
	zgarden.completed.connect(_on_garden_completed)
	post_game_time = 2
	
	# micro_game_data.times_won is a counter that starts at zero
	# the first time u play and and increments after every win.
	zgarden.difficulty = micro_game_data.times_won

func _on_garden_completed(_zgarden: ZenGarden) -> void:
	trigger_game_won()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Called when the micro game's timer runs out.
func on_timeout():
	if (zgarden.check_win_condition(false)):
		trigger_game_won()
	else:
		trigger_game_lost()

# Called when thhe player wins your game.
func on_win():
	pass

# Called when thhe player loses your game.
func on_lose():
	pass
