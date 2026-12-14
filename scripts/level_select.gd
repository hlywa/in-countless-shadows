extends Control

func _on_one_line_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/movable_type_lab.tscn")

func _on_whole_sonnet_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/sonnet_player.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")
