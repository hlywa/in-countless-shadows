extends Control
const REVEAL_DURATION := 3.1
var elapsed := 0.0
var ink_material: ShaderMaterial

@onready var title_label: Label = $Title
@onready var menu_buttons: Array[Button] = [$StartButton, $LevelSelectButton, $SettingsButton]

func _ready() -> void:
	ink_material = ShaderMaterial.new()
	ink_material.shader = preload("res://assets/title_ink.gdshader")
	title_label.material = ink_material
	ink_material.set_shader_parameter("progress",0.0)
	ink_material.set_shader_parameter("glyph_count",float(maxi(1,title_label.text.length())))
	for button in menu_buttons:
		button.modulate.a = 0.0
		button.disabled = true

func _process(delta: float) -> void:
	elapsed += delta
	var t := clampf(elapsed / REVEAL_DURATION,0.0,1.0)
	ink_material.set_shader_parameter("progress", t)
	var opacity := smoothstep(1.35, 2.05, elapsed)
	for button in menu_buttons:
		button.modulate.a = opacity
		button.disabled = opacity == 0.0
	if elapsed >= REVEAL_DURATION:
		set_process(false)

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
