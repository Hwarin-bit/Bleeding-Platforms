extends CanvasLayer

@onready var health_bar := $UI/HealthBar
@onready var health_label := $UI/HealthLabel

func _set_max_health(max_h: int) -> void:
	health_bar.max_value = max_h
	health_bar.value = max_h
	health_label.text = "HP: %d" % max_h

func _on_player_health_changed(new_health: int) -> void:
	health_bar.value = new_health
	health_label.text = "HP: %d" % new_health
