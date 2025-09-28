extends ProgressBar

@export var player: Player

func _ready():
	player = get_tree().get_root().get_node("Main/Player")
	if player != null:
		player.healthchanged.connect(update)
		update()
	else:
		print("Player reference not set!")

func update():
	if player != null and player.maxhealth > 0:
		value = float(player.health) * 100.0 / float(player.maxhealth)
		update()
	else:
		print("Player reference not set!")
