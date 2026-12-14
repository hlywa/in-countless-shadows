extends Control
const PAPER := Color("#f4efe3")
const INK := Color("#181410")
const MUTED_INK := Color("#655646")
const RULE := Color("#b39c7e")
const TYPE_FACE := Color("#faf2e2")
const OXBLOOD := Color("#823b37")
const FOLIO_FONT = preload("res://assets/fonts/EB_Garamond,UnifrakturCook/EB_Garamond/static/EBGaramond-Regular.ttf")
const MARGIN_FONT = preload("res://assets/fonts/EB_Garamond,UnifrakturCook/EB_Garamond/static/EBGaramond-Italic.ttf")
var level: Dictionary = {}
var order: Array = []
var selected := -1
var discovered := false
var ever_discovered := false
var showing_introduction := true
var introduction_button := Rect2(90,382,220,52)
var display_font: Font
var slots: Array[Rect2] = []
var next_button := Rect2(925,610,240,50)
var reset_button := Rect2(925,550,240,44)

func _ready() -> void:
	display_font = load("res://assets/fonts/UnifrakturCook/UnifrakturCook-Bold.ttf") if ResourceLoader.exists("res://assets/fonts/UnifrakturCook/UnifrakturCook-Bold.ttf") else FOLIO_FONT
	level = PuzzleLevels.get_level("sonnet17_turn")
	order = level["initial_order"].duplicate()
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func _unit(id: String) -> Dictionary:
	for unit in level["units"]:
		if str(unit["id"]) == id:
			return unit
	return {}

func _label(text: String, pos: Vector2, font_size: int, color: Color = INK, font: Font = FOLIO_FONT) -> void:
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _press_button(rect: Rect2, text: String, primary: bool) -> void:
	if primary:
		draw_rect(rect, INK)
		draw_rect(rect.grow(-4), RULE, false)
	else:
		draw_line(rect.position, Vector2(rect.end.x, rect.position.y), RULE)
		draw_line(Vector2(rect.position.x, rect.end.y), rect.end, RULE)
	_label(text, rect.position + Vector2(14, 31), 23, PAPER if primary else INK)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	_label("In Countless Shadows", Vector2(90, 55), 25, MUTED_INK, display_font)
	draw_line(Vector2(90, 80), Vector2(1190, 80), RULE, 1.5)
	draw_line(Vector2(90, 84), Vector2(1190, 84), RULE)
	_label("The Turn", Vector2(90, 152), 61)
	_label("SONNET XVII   ·   WILLIAM SHAKESPEARE", Vector2(92, 189), 18, MUTED_INK)
	PuzzleNavigation.draw_menu(self, FOLIO_FONT)

	if showing_introduction:
		draw_multiline_string(FOLIO_FONT, Vector2(90, 267),
			"The speaker wants his verse to keep someone’s memory alive. He worries future readers will think he exaggerated.",
			HORIZONTAL_ALIGNMENT_LEFT, 720, 30, -1, INK)
		_press_button(introduction_button, "Start puzzle", true)
		return

	_label(str(level["instruction"]), Vector2(90, 235), 24)
	var move_hint := "Choose a passage to move." if selected == -1 else "Choose a second passage to swap them."
	_label(move_hint, Vector2(90, 265), 22, OXBLOOD if selected != -1 else MUTED_INK, MARGIN_FONT)

	slots.clear()
	for i in range(order.size()):
		var rect := Rect2(90, 290 + i * 118, 785, 106)
		slots.append(rect)
		var is_selected := selected == i
		draw_rect(Rect2(rect.position + Vector2(0, 3), rect.size), RULE)
		draw_rect(rect, Color("#eedaca") if is_selected else TYPE_FACE)
		draw_rect(rect, OXBLOOD if is_selected else RULE, false, 2.0 if is_selected else 1.0)
		var gutter_x := rect.position.x + 50
		draw_line(Vector2(gutter_x, rect.position.y + 10), Vector2(gutter_x, rect.end.y - 10), RULE)
		_label(str(i + 1), rect.position + Vector2(19, 58), 25, OXBLOOD if is_selected else MUTED_INK)
		var unit := _unit(str(order[i]))
		_label(str(unit["label"]), rect.position + Vector2(69, 24), 18, MUTED_INK, MARGIN_FONT)
		var lines := str(unit["text"]).split("\n")
		for j in range(lines.size()):
			_label(lines[j], rect.position + Vector2(69, 56 + j * 31), 30)

	draw_line(Vector2(903, 290), Vector2(903, 660), RULE)
	_label("IN THIS ORDER", Vector2(925, 311), 16, MUTED_INK)
	var reading := PuzzleLevels.turn_reading(level, order)
	draw_multiline_string(FOLIO_FONT, Vector2(925, 349), str(reading["heading"]),
		HORIZONTAL_ALIGNMENT_LEFT, 260, 25, -1, OXBLOOD)
	var feedback := " ".join(PackedStringArray(reading["lines"]))
	draw_multiline_string(MARGIN_FONT, Vector2(925, 421), feedback,
		HORIZONTAL_ALIGNMENT_LEFT, 260, 20, -1, MUTED_INK)
	if discovered:
		_label("Volta · a turn in thought", Vector2(925, 528), 20, OXBLOOD, MARGIN_FONT)
	_press_button(reset_button, "Reset arrangement", false)
	if ever_discovered:
		_press_button(next_button, "Continue to rhyme", true)

func _gui_input(event: InputEvent) -> void:
	if PuzzleNavigation.is_menu_press(event):
		PuzzleNavigation.return_to_menu(self)
		accept_event()
		return
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	var point := get_local_mouse_position()
	if showing_introduction:
		if introduction_button.has_point(point):
			showing_introduction = false
			queue_redraw()
		accept_event()
		return
	if reset_button.has_point(point):
		order = level["initial_order"].duplicate()
		selected = -1
		discovered = false
		queue_redraw()
		accept_event()
		return
	if ever_discovered and next_button.has_point(point):
		get_tree().change_scene_to_file("res://scenes/rhyme_level.tscn")
		accept_event()
		return
	for i in range(slots.size()):
		if slots[i].has_point(point):
			if selected == -1:
				selected = i
			elif selected == i:
				selected = -1
			else:
				var previous: String = order[selected]
				order[selected] = order[i]
				order[i] = previous
				selected = -1
				discovered = PuzzleLevels.discovered_turn(level,order)
				if discovered:
					ever_discovered = true
			queue_redraw()
			accept_event()
			return
