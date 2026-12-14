extends Control

const STAMP_DURATION := 0.16
const PAUSE_BETWEEN_WORDS := 0.29

@onready var menu_buttons: Array[Button] = [$StartButton, $LevelSelectButton, $SettingsButton]

func _ready() -> void:
	for button in menu_buttons:
		button.modulate.a = 0.0
		button.disabled = true

	var stamps := create_tween()
	for word: Label in $Title.get_children():
		word.modulate.a = 0.0
		stamps.tween_property(word, "modulate:a", 1.0, 0.0)
		stamps.tween_property(word, "scale:y", 1.0, STAMP_DURATION).from(1.08)
		stamps.tween_interval(PAUSE_BETWEEN_WORDS)
	stamps.tween_callback(_show_menu)

func _show_menu() -> void:
	for button in menu_buttons:
		button.disabled = false
		create_tween().tween_property(button, "modulate:a", 1.0, 0.7)

func _on_begin_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/movable_type_lab.tscn")

func _on_level_select_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func _on_settings_pressed() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Settings"
	dialog.min_size = Vector2i(350, 150)
	var toggle := CheckButton.new()
	toggle.text = "Sound"
	toggle.button_pressed = GameSettings.sound_enabled
	toggle.custom_minimum_size = Vector2(300, 60)
	toggle.toggled.connect(func(enabled: bool) -> void:
		GameSettings.set_sound_enabled(enabled)
	)
	dialog.add_child(toggle)
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
