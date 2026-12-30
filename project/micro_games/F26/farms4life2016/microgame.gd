extends MicroGame

@onready var zgarden: ZenGarden = $ZenGarden

# Called when your micro game will start playing.
func _ready() -> void:
	default_game_duration = 12


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Called when the micro game's timer runs out.
func on_timeout():
	if (zgarden.check_win_condition()):
		trigger_game_won()
	else:
		trigger_game_lost()

# Called when thhe player wins your game.
func on_win():
	pass

# Called when thhe player loses your game.
func on_lose():
	pass
