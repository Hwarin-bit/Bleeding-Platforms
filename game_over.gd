extends Control

func _on_RestartButton_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_restart_button_pressed() -> void:
	pass # Replace with function body.
