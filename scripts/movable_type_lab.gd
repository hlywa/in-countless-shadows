extends "res://scripts/sonnet_player.gd"
## The Sonnet Player's word bank and composition, focused on one verse.

const PROOF_PAPER := Color("#f2eee3")
const TITLE_INK := Color("#171411")
const EDITOR_LINK := Rect2(495, 589, 290, 52)
const VERSE_STAGE := Rect2(120, 243, 1040, 124)
const TYPE_TRAY := Rect2(90, 432, 1100, 116)
const WORD_GAP := 26.0
const PAUSE_SIZE := 21
const STRESS_SIZE := 19
const IMPRESSION_DURATION := 0.30
const VERSE_FONT := preload("res://assets/fonts/EB_Garamond,UnifrakturCook/EB_Garamond/static/EBGaramond-Regular.ttf")

var verse_left := VERSE_STAGE.position.x + 10.0
var impression_word := -1
var impression_age := 0.0

func _ready() -> void:
	tile_font_size = 34
	tile_height = 63.0
	super._ready()
	mouse_exited.connect(queue_redraw)
	var width := 0.0
	for id in tray_indices:
		width += float(pieces[id]["width"])
	verse_left = (1280.0 - width - 4.0 * (tray_indices.size() - 1)) / 2.0
	intro_hold = 2.8
	intro_fly = 1.3
	intro_active = true
	_center_original_line()
	var bank_width := width + WORD_GAP * (tray_indices.size() - 1)
	var x := (1280.0 - bank_width) / 2.0
	for id in tray_indices:
		pieces[id]["tray_pos"] = Vector2(x, TYPE_TRAY.get_center().y - tile_height / 2.0)
		x += float(pieces[id]["width"]) + WORD_GAP
	_layout_composition()

func _center_original_line() -> void:
	var x := verse_left
	for piece in pieces:
		piece["original_pos"] = Vector2(x, _line_top(featured_line))
		x += float(piece["width"]) + 4.0

func _line_is_complete() -> bool:
	var ids: Array = composition.lines[featured_line]
	if ids.size() != pieces.size():
		return false
	for i in range(ids.size()):
		if int(pieces[ids[i]]["word_index"]) != i:
			return false
	return true

func _line_left() -> float:
	return verse_left

func _stage_rect() -> Rect2:
	return VERSE_STAGE

func _verse_font() -> Font:
	return VERSE_FONT

func _line_top(_line_number: int) -> float:
	return 273.0

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PROOF_PAPER)
	draw_set_transform(_offset(), 0.0, Vector2.ONE * _scale())
	_page()
	draw_set_transform(Vector2.ZERO)

func _page() -> void:
	_write("In Countless Shadows", Vector2(105, 62), 29, TITLE_INK, true)
	draw_line(Vector2(105, 87), Vector2(1175, 87), Color(INK, 0.30), 1)
	draw_line(Vector2(105, 91), Vector2(1175, 91), Color(INK, 0.16), 1)
	PuzzleNavigation.draw_menu(self, body_font)
	_center("SONNET XVII", 151, 18)
	var line: Dictionary = {}
	if intro_active:
		if intro_elapsed < intro_hold:
			_center("Read the line", 211, 34)
	else:
		var complete := _line_is_complete()
		line = _analyze_composition(false)["lines"][featured_line]
		_center("The line is set" if complete else "Drag the words up to rebuild the line", 211, 34)
		draw_rect(VERSE_STAGE, Color(INK, 0.035))
		if line["has_words"]:
			_draw_line_marks(line, PAUSE_SIZE, STRESS_SIZE)
			_center("%d of 10 syllables" % int(line["syllables"]), 401, 25)
		if int(line["ids"].size()) == pieces.size() and not complete:
			_center("Drag a word along the line to change its place.", 570, 24)
		if complete:
			draw_rect(EDITOR_LINK, INK)
			draw_rect(EDITOR_LINK.grow(-4), Color(PAPER, 0.5), false)
			draw_string(body_font, EDITOR_LINK.position + Vector2(0, 34), "Set the whole sonnet",
				HORIZONTAL_ALIGNMENT_CENTER, EDITOR_LINK.size.x, 25, PAPER)
	draw_line(Vector2(VERSE_STAGE.position.x, 316), Vector2(VERSE_STAGE.end.x, 316), Color(INK, 0.27))
	if not intro_active or intro_elapsed >= intro_hold:
		draw_rect(TYPE_TRAY, Color("#e6d8c1"))
		draw_rect(TYPE_TRAY, Color("#a89376"), false)
		draw_rect(TYPE_TRAY.grow(-5), Color("#b5a083"), false)
	for i in range(pieces.size()):
		if i != dragging:
			if not intro_active and not bool(pieces[i]["raised"]):
				var tile := _rect(i)
				draw_rect(tile, Color("#f7eedc"))
				draw_rect(tile, Color("#bbab90"), false)
			_draw_piece(i)
	if dragging >= 0:
		var target := _drop_target(mouse_at, dragging)
		if target["valid"]:
			var x: float = target["x"]
			var y := _line_top(featured_line)
			draw_line(Vector2(x, y - 10), Vector2(x, y + tile_height), INK, 2)
		_draw_piece(dragging)
	elif not feedback_message.is_empty():
		_center("Drop the word in the area above the tray.", 580, 23)
	if not intro_active and dragging < 0:
		_draw_mark_tooltip(line)

func _mark_tooltip(line: Dictionary, point: Vector2) -> String:
	for pause_index in line["internal_pauses"]:
		var mark := _pause_mark_position(_rect(line["ids"][pause_index]))
		if Rect2(mark - Vector2(8, PAUSE_SIZE), Vector2(28, PAUSE_SIZE + 8)).has_point(point):
			return "Pause · Punctuation suggests a break in the line."
	for id in line["ids"]:
		var rect := _rect(id)
		var mark := _stress_mark_position(rect)
		if Rect2(mark - Vector2(4, STRESS_SIZE), Vector2(rect.size.x, STRESS_SIZE + 6)).has_point(point):
			return "/ stressed     ˘ unstressed     ? uncertain"
	return ""

func _draw_mark_tooltip(line: Dictionary) -> void:
	var pointer := get_local_mouse_position()
	if not Rect2(Vector2.ZERO, size).has_point(pointer):
		return
	var point := _local_point(pointer)
	var text := _mark_tooltip(line, point)
	if text.is_empty():
		return
	var width := body_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 28
	var x := clampf(point.x - width / 2.0, 24, 1256 - width)
	var bubble := Rect2(x, point.y + 15, width, 38)
	draw_rect(bubble, INK)
	_write(text, bubble.position + Vector2(14, 26), 22, PAPER)

func _center(label: String, baseline: float, font_size: int) -> void:
	draw_string(body_font, Vector2(0, baseline), label, HORIZONTAL_ALIGNMENT_CENTER, 1280, font_size, INK)

func _gui_input(event: InputEvent) -> void:
	if PuzzleNavigation.is_primary_press(event):
		var point := _local_point(event.position)
		if not intro_active and _line_is_complete() and EDITOR_LINK.has_point(point):
			get_tree().change_scene_to_file("res://scenes/sonnet_player.tscn")
			accept_event()
			return
		if PuzzleNavigation.MENU_RECT.has_point(point):
			PuzzleNavigation.return_to_menu(self)
			accept_event()
			return
		feedback_message = ""
	super._gui_input(event)

func _insert_piece(id: int, line_number: int, index: int) -> bool:
	if not super._insert_piece(id, line_number, index):
		return false
	impression_word = id
	impression_age = 0.0
	return true

func _process(delta: float) -> void:
	super._process(delta)
	if impression_word >= 0:
		impression_age += delta
		if impression_age >= IMPRESSION_DURATION:
			impression_word = -1
		queue_redraw()

func _draw_piece(i: int) -> void:
	super._draw_piece(i)
	if i != impression_word or i == dragging or not pieces[i]["raised"]:
		return
	var progress := impression_age / IMPRESSION_DURATION
	var r := _rect(i)
	var offset_y := -sin(progress * PI) * 5.0
	_write(pieces[i]["word"], r.position + Vector2(4, tile_font_size + 3 + offset_y), tile_font_size, Color(INK, (1.0 - progress) * 0.42))
