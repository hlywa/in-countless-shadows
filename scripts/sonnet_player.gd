extends Control

const PAPER := Color("#f4efe3")
const INK := Color("#181410")
const TEAL := Color("#477e7b")
const COPPER := Color("#a16b49")
const VIOLET := Color("#65558d")
const OXBLOOD := Color("#a4484d")
const STAGE := Rect2(105, 125, 775, 555)
const PILE := Rect2(902, 125, 273, 430)
const INTRO_HOLD := 4.35
const INTRO_FLY := 9.8
const VOLTA_LINE := 12 # Zero-based: "But were some child..." is line 13.
const TRAY_ROWS := 7
const TRAY_COLS := 2
const TRAY_PAGE_SIZE := TRAY_ROWS * TRAY_COLS
@export_range(-1, 13) var featured_line := -1
var tile_font_size := 20
var tile_height := 39.0
var gothic: Font
var body_font: Font
var pieces: Array[Dictionary] = []
var dragging := -1
var hover := -1
var grab := Vector2.ZERO
var mouse_at := Vector2.ZERO
var show_help := true
var rustle_voices: Array[AudioStreamPlayer] = []
var rustle_voice_index := 0
var intro_rustle_clock := 0.0
var ink_time := 0.0
var intro_elapsed := 0.0
var intro_hold := INTRO_HOLD
var intro_fly := INTRO_FLY
var intro_active := true
var tray_page := 0
var tray_indices: Array[int] = []
var undo_stack: Array[Dictionary] = []
var redo_stack: Array[Dictionary] = []
var drag_snapshot: Dictionary = {}
var composition: CompositionState
var reading_view := false
var show_detail := false
var feedback_message := ""
var feedback_color := INK
var feedback_age := 0.0
const SAVE_PATH := "user://composition.json"

# Include the tray page so undo returns the player to the same words.
func _snapshot() -> Dictionary:
	return {"lines":composition.capture(),"page":tray_page}

func _restore(state: Dictionary) -> void:
	if state.is_empty() or not state.has("lines"):
		return
	if not composition.restore(state["lines"]):
		return
	tray_page = clampi(int(state.get("page",0)),0,maxi(0,int((tray_indices.size()-1)/TRAY_PAGE_SIZE)))
	dragging = -1
	_layout_composition()
	queue_redraw()

func _undo() -> void:
	if undo_stack.is_empty():
		return
	redo_stack.append(_snapshot())
	_restore(undo_stack.pop_back())

func _redo() -> void:
	if redo_stack.is_empty():
		return
	undo_stack.append(_snapshot())
	_restore(redo_stack.pop_back())

func _line_left() -> float:
	return 129.0

func _stage_rect() -> Rect2:
	return STAGE

func _line_width_fits(ids: Array) -> bool:
	var x := _line_left()
	for id in ids:
		x += float(pieces[int(id)]["width"]) + 4.0
	return x <= _stage_rect().end.x - 10.0

func _line_top(line_number: int) -> float:
	return 123.0 + float(line_number) * 39.0

func _layout_composition() -> void:
	for id in range(pieces.size()):
		pieces[id]["raised"] = false
		if id != dragging:
			pieces[id]["pos"] = pieces[id]["tray_pos"]

	for line_number in range(composition.lines.size()):
		var x := _line_left()
		for id in composition.lines[line_number]:
			pieces[id]["raised"] = true
			pieces[id]["pos"] = Vector2(x, _line_top(line_number))
			x += float(pieces[id]["width"]) + 4.0

# The held word has already been lifted from the composition.
func _insertion_index(line_number: int, drop_x: float) -> int:
	var x := _line_left()
	var line: Array = composition.lines[line_number]
	for index in range(line.size()):
		var width: float = pieces[line[index]]["width"]
		if drop_x < x + width * 0.5:
			return index
		x += width + 4.0
	return line.size()

func _insert_piece(id: int, line_number: int, index: int) -> bool:
	if not composition.insert_word(id, line_number, index):
		return false
	_layout_composition()
	return true

func _notify(message: String, color: Color = INK) -> void:
	feedback_message = message
	feedback_color = color
	feedback_age = 5.0
	queue_redraw()

func _save_composition() -> void:
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file == null:
		_notify("Could not save the composition.",OXBLOOD)
		return
	file.store_string(JSON.stringify({"version":1,"lines":composition.capture()}))
	_notify("Composition saved.",TEAL)

func _load_composition() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		_notify("No saved composition yet.",OXBLOOD)
		return
	_restore_saved_composition(FileAccess.get_file_as_string(SAVE_PATH))

func _restore_saved_composition(contents: String) -> void:
	var parsed: Variant = JSON.parse_string(contents)
	# Godot reads JSON numbers as floats. Check the type before comparing the version.
	if not (parsed is Dictionary and parsed.get("lines") is Array
			and parsed.get("version") is float and parsed["version"] == 1.0):
		_notify("Save format not recognized.", OXBLOOD)
		return
	var restored: Array = []
	for line in parsed["lines"]:
		if not (line is Array):
			_notify("Invalid saved composition.", OXBLOOD)
			return
		var ids: Array = []
		for value in line:
			if not (value is float or value is int) or float(value) != floorf(float(value)):
				_notify("Invalid word ID in save.", OXBLOOD)
				return
			ids.append(int(value))
		restored.append(ids)
	var previous := _snapshot()
	if not composition.restore(restored):
		_notify("Saved composition has invalid or duplicate words.", OXBLOOD)
		return
	for line in composition.lines:
		if not _line_width_fits(line):
			_restore(previous)
			_notify("Saved line exceeds the page width.", OXBLOOD)
			return
	undo_stack.append(previous)
	redo_stack.clear()
	_layout_composition()
	_notify("Composition loaded.",TEAL)

func _export_text() -> void:
	var file := FileAccess.open("user://sonnet17-recomposed.txt",FileAccess.WRITE)
	if file == null:
		_notify("Could not export text.",OXBLOOD)
		return
	for line in composition.as_words(pieces):
		file.store_line(" ".join(PackedStringArray(line)))
	_notify("Text exported to the game data folder.",TEAL)

func _process(delta: float) -> void:
	if feedback_age > 0.0:
		feedback_age = maxf(0.0, feedback_age - delta)
		if feedback_age == 0.0:
			feedback_message = ""
		queue_redraw()
	if intro_active:
		intro_elapsed += delta
		if intro_elapsed >= intro_hold and intro_elapsed < intro_hold + intro_fly:
			intro_rustle_clock += delta
			if intro_rustle_clock >= 0.17:
				intro_rustle_clock = 0.0
				_paper_sound(0.035)
		queue_redraw()
		if intro_elapsed >= intro_hold + intro_fly:
			intro_active = false
			for i in range(pieces.size()):
				pieces[i]["pos"] = pieces[i]["tray_pos"]
			queue_redraw()
	elif dragging >= 0:
		ink_time += delta
		queue_redraw()

func _ready() -> void:
	gothic = load("res://assets/fonts/UnifrakturCook/UnifrakturCook-Bold.ttf") if ResourceLoader.exists("res://assets/fonts/UnifrakturCook/UnifrakturCook-Bold.ttf") else ThemeDB.fallback_font
	body_font = _verse_font()
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	grab_focus()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_active = featured_line < 0
	_scatter()
	if not intro_active:
		_layout_composition()
	_make_paper_audio()
	queue_redraw()

func _verse_font() -> Font:
	return load("res://assets/fonts/EB_Garamond/EBGaramond-VariableFont_wght.ttf") if ResourceLoader.exists("res://assets/fonts/EB_Garamond/EBGaramond-VariableFont_wght.ttf") else gothic

func _scatter() -> void:
	pieces.clear()
	tray_indices.clear()
	for line_number in range(PoemData.SONNET_LINES.size()):
		var words: PackedStringArray = PoemData.SONNET_LINES[line_number].split(" ", false)
		if featured_line >= 0 and line_number != featured_line:
			continue
		var x := _line_left()
		var y := _line_top(line_number)
		for word_index in range(words.size()):
			var word: String = words[word_index]
			var width := maxf(29.0, body_font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, tile_font_size).x + 8.0)
			var original_pos := Vector2(x, y)
			pieces.append({"word":word, "pos":original_pos, "original_pos":original_pos,
				"tray_pos":Vector2.ZERO, "width":width, "raised":false,
				"line":line_number, "word_index":word_index,
				"syllables":PoemData.syllable_count(word)})
			x += width + 4.0
	# Use the same word order in the bank each time the scene opens.
	var rng := RandomNumberGenerator.new()
	rng.seed = 17017
	for i in range(pieces.size()):
		tray_indices.append(i)
	for i in range(tray_indices.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var old := tray_indices[i]
		tray_indices[i] = tray_indices[j]
		tray_indices[j] = old
	for order in range(tray_indices.size()):
		var id := tray_indices[order]
		var slot := order % TRAY_PAGE_SIZE
		var col := slot % TRAY_COLS
		var row_index := int(slot / TRAY_COLS)
		var tx := PILE.position.x + 12.0 + float(col) * 130.0
		var ty := PILE.position.y + 28.0 + float(row_index) * 54.0
		pieces[id]["tray_pos"] = Vector2(tx, ty)
		pieces[id]["tray_page"] = int(order / TRAY_PAGE_SIZE)
	composition = CompositionState.new(pieces.size())

func _visible_piece(i: int) -> bool:
	if intro_active:
		if intro_elapsed <= intro_hold:
			return true
		var fraction := clampf((intro_elapsed - intro_hold) / intro_fly, 0.0, 1.0)
		var delay := float(i % 31) / 70.0
		var t := clampf((fraction - delay) / (1.0 - delay), 0.0, 1.0)
		return int(pieces[i]["tray_page"]) == 0 or t < 0.83
	if i == dragging or bool(pieces[i]["raised"]):
		return true
	return int(pieces[i]["tray_page"]) == tray_page

func _intro_position(i: int) -> Vector2:
	var original: Vector2 = pieces[i]["original_pos"]
	var destination: Vector2 = pieces[i]["tray_pos"]
	if intro_elapsed <= intro_hold:
		return original
	var fraction := clampf((intro_elapsed - intro_hold) / intro_fly, 0.0, 1.0)
	var delay := float(i % 31) / 70.0
	var t := clampf((fraction - delay) / (1.0 - delay), 0.0, 1.0)
	t = t * t * (3.0 - 2.0 * t)
	var lift := sin(t * PI) * (12.0 + float(i % 9) * 5.0)
	return original.lerp(destination, t) + Vector2(0.0, -lift)

func _scale() -> float:
	return maxf(0.001, minf(size.x / 1280.0, size.y / 720.0))

func _offset() -> Vector2:
	return (size - Vector2(1280,720) * _scale()) * 0.5

func _local_point(p: Vector2) -> Vector2:
	return (p - _offset()) / _scale()

func _rect(i: int) -> Rect2:
	var piece: Dictionary = pieces[i]
	return Rect2(_intro_position(i) if intro_active else Vector2(piece["pos"]), Vector2(piece["width"], tile_height))

func _draw_word_join(left_id: int, right_id: int) -> void:
	var left := PoemData.normalize_word(str(pieces[left_id]["word"]))
	var right := PoemData.normalize_word(str(pieces[right_id]["word"]))
	var marks: Array[String] = []
	var colors: Array[Color] = []
	for pair in PoemData.TENSIONS:
		if (left == pair[0] and right == pair[1]) or (left == pair[1] and right == pair[0]):
			marks.append("◇")
			colors.append(OXBLOOD)
	if PoemData.echo_key(left) == PoemData.echo_key(right):
		marks.append("↺")
		colors.append(VIOLET)
	marks.append_array(["?", "⌣"])
	colors.append_array([TEAL, VIOLET])
	var edge := _rect(left_id).end
	_ink_join(Vector2(edge.x + 3.0, edge.y - 18.0), colors[0], 1.0)
	for i in range(marks.size()):
		_write(marks[i], Vector2(edge.x - 8.0 + float(i) * 18.0, edge.y - 47.0), 12, colors[i])

func _original_line_words(line_number: int) -> Array[int]:
	var result: Array[int] = []
	for i in range(pieces.size()):
		if int(pieces[i]["line"]) == line_number:
			result.append(i)
	return result

func _draw_formal_overlay(model: Dictionary, intact: bool) -> void:
	if model.is_empty():
		return
	if not intact and not show_detail:
		return
	if intro_active and not intact:
		return
	for pair in model["pairs"]:
		if not intact and str(pair["evidence"]) == "unknown" and str(model["lines"][int(pair["a"])]["ending"]).is_empty() and str(model["lines"][int(pair["b"])]["ending"]).is_empty():
			continue
		var a: int = pair["a"]
		var b: int = pair["b"]
		var x := 866.0
		var ya := 145.0 + float(a)*39.0
		var yb := 145.0 + float(b)*39.0
		var relation_color: Color = COPPER if bool(pair["match"]) else Color(COPPER,0.32)
		draw_line(Vector2(x,ya),Vector2(x+9,ya),Color(relation_color,0.7),1.4)
		draw_line(Vector2(x+9,ya),Vector2(x+9,yb),Color(relation_color,0.43),1.1)
		draw_line(Vector2(x+9,yb),Vector2(x,yb),Color(relation_color,0.7),1.4)
		_write("≈?" if str(pair["evidence"]) == "possible" else ("≈" if bool(pair["match"]) else "≈?"),Vector2(x+11,(ya+yb)*0.5+5),12,COPPER)
	for n in range(14):
		var line: Dictionary = model["lines"][n]
		if bool(line["has_words"]):
			var mark := "∎" if bool(line["end_stopped"]) else "↳"
			_write(mark,Vector2(847,145.0+float(n)*39.0),12,VIOLET)
		_draw_line_marks(line)
		if int(line["syllables"]) == 10:
			draw_circle(Vector2(118,144.0+float(n)*39.0),2.4,TEAL)
	for key in model["echoes"]:
		var occurrences: Array = model["echoes"][key]
		if occurrences.size() > 1:
			for id in occurrences:
				var rect := _rect(int(id))
				draw_line(Vector2(rect.position.x+3,rect.end.y-2),Vector2(rect.end.x-3,rect.end.y-2),Color(VIOLET,0.65),1.5)
	if intact:
		_draw_volta_mark(VOLTA_LINE,true)
	else:
		for n in model["turns"]:
			_draw_volta_mark(int(n),false)

func _pause_mark_position(rect: Rect2) -> Vector2:
	return rect.position + Vector2(rect.size.x - 5, 8)

func _stress_mark_position(rect: Rect2) -> Vector2:
	return rect.position + Vector2(4, tile_height - 3)

func _draw_line_marks(line: Dictionary, pause_size := 12, stress_size := 11) -> void:
	for pause_index in line["internal_pauses"]:
		var pause_id: int = line["ids"][int(pause_index)]
		var pause_rect := _rect(pause_id)
		_write("‖",_pause_mark_position(pause_rect),pause_size,VIOLET)
	for id in line["ids"]:
		var rect := _rect(int(id))
		var count := int(pieces[int(id)]["syllables"])
		var marks := ""
		var stress: String = PoemData.stress_pattern(str(pieces[int(id)]["word"]))
		for k in range(count):
			var symbol: String = stress.substr(k,1) if k < stress.length() else "?"
			marks += "˘" if symbol == "0" else ("/" if symbol == "1" else "?")
			if k < count-1:
				marks += " "
		_write(marks,_stress_mark_position(rect),stress_size,Color(TEAL,0.83))

func _draw_volta_mark(line_number: int, intact: bool) -> void:
	var cy := 142.0 + float(line_number) * 39.0
	var x := 112.0
	draw_arc(Vector2(x,cy),14.0,-PI*0.62,PI*0.64,22,Color(OXBLOOD,0.8),2.0,true)
	draw_line(Vector2(x+10,cy+10),Vector2(x+16,cy+16),Color(OXBLOOD,0.8),2.0,true)
	_write("TURN?" if not intact else "VOLTA",Vector2(108,cy-20),11,OXBLOOD)

func _analyze_composition(intact: bool) -> Dictionary:
	if not intact:
		return PoemData.composition_report(composition.lines, pieces)
	var line_ids: Array = []
	for line_number in range(CompositionState.LINE_COUNT):
		line_ids.append(_original_line_words(line_number))
	return PoemData.composition_report(line_ids, pieces)

func _draw_form_report(model: Dictionary) -> void:
	var left := 910.0
	draw_line(Vector2(left,568),Vector2(1168,568),Color(INK,0.17),1.0)
	_write("YOUR COMPOSITION",Vector2(left,589),15,INK)
	_write("%d of 14 lines contain words" % int(model["filled"]),Vector2(left,611),15,TEAL)
	_write("%d of 7 rhyme pairs connected" % int(model["rhymes"]),Vector2(left,633),14,COPPER)
	_write("%d lines have ten syllables" % int(model["ten"]),Vector2(left,654),14,TEAL)
	if bool(model["complete"]):
		_write("All words placed. Press R to read.",Vector2(110,701),15,OXBLOOD)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size), PAPER)
	draw_set_transform(_offset(), 0.0, Vector2(_scale(),_scale()))
	_page()
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	PuzzleNavigation.draw_menu(self, body_font)

func _write(t: String, at: Vector2, font_size: int, color: Color, use_gothic := false) -> void:
	draw_string(gothic if use_gothic else body_font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _write_fitted(t: String, at: Vector2, font_size: int, color: Color, max_width: float) -> void:
	draw_string(body_font,at,t,HORIZONTAL_ALIGNMENT_LEFT,max_width,font_size,color,TextServer.JUSTIFICATION_NONE,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL)

func _page() -> void:
	_write("In Countless Shadows", Vector2(105,73), 40, INK, true)
	draw_line(Vector2(105,87),Vector2(1175,87),Color(INK,0.16),1.0)
	for line_index in range(14):
		var baseline_y := 154.0 + float(line_index) * 39.0
		var line_color := Color(INK, 0.085 if line_index == 12 else 0.038)
		draw_line(Vector2(129,baseline_y),Vector2(862,baseline_y),line_color,1.0)
		if line_index == 3 or line_index == 7 or line_index == 11:
			draw_line(Vector2(129,baseline_y + 8.0),Vector2(862,baseline_y + 8.0),Color(INK,0.065),1.0)
	if show_help and not intro_active and composition.placed_count() == 0 and dragging < 0:
		_write("Lift a word from the ink at right.",Vector2(300,385),22,Color(INK,0.28))
	_write("SONNET XVII  ·  WORD BANK",Vector2(907,116),15,INK)
	if not intro_active:
		_write("PAGE %d / %d    ‹  ›" % [tray_page + 1, int(ceil(float(tray_indices.size()) / float(TRAY_PAGE_SIZE)))], Vector2(909,548), 16, INK)
	elif intro_elapsed < intro_hold:
		_write("CLICK TO RELEASE THE TYPE", Vector2(110,106), 14, Color(INK,0.45))
	draw_line(Vector2(892,104),Vector2(892,678),Color(INK,0.13),1.0)
	if not intro_active:
		_write("Arrange the words to explore how a sonnet works. H: poetic marks.",Vector2(129,113),15,Color(INK,0.65))
	var intact := intro_active and intro_elapsed <= intro_hold
	var model := _analyze_composition(intact) if not intro_active or intact else {}
	if not intro_active:
		_draw_form_report(model)
		_write("S Save  ·  L Load  ·  E Export  ·  R Read",Vector2(910,679),13,Color(INK,0.7))
	_draw_formal_overlay(model,intact)
	if show_detail and not intro_active:
		for line in composition.lines:
			for i in range(1, line.size()):
				_draw_word_join(line[i - 1], line[i])
	for i in range(pieces.size()):
		if i != dragging and _visible_piece(i):
			_draw_piece(i)
	if dragging >= 0:
		_draw_piece(dragging)
		_draw_drop_preview()
	if reading_view and not intro_active:
		_draw_reading_view(model)
	if not reading_view and dragging < 0 and not feedback_message.is_empty():
		_write_fitted(feedback_message,Vector2(110,701),15,feedback_color,760.0)

func _drop_target(p: Vector2, id: int) -> Dictionary:
	var line_number := featured_line if featured_line >= 0 else roundi((p.y - 142.5) / 39.0)
	var target_y := _line_top(line_number) + 19.5
	if not _stage_rect().has_point(p) or line_number < 0 or line_number >= 14 or (featured_line < 0 and absf(p.y-target_y) > 19.0):
		return {"valid":false,"reason":"Move the word onto a line in the poem."}
	var index := _insertion_index(line_number, p.x)
	var candidate: Array = composition.lines[line_number].duplicate()
	candidate.insert(index,id)
	if not _line_width_fits(candidate):
		return {"valid":false,"reason":"This line has no room. Try a shorter arrangement or another line."}
	var x := _line_left()
	for i in range(index):
		x += float(pieces[int(candidate[i])]["width"]) + 4.0
	return {"valid":true,"line":line_number,"index":index,"x":x}

func _draw_drop_preview() -> void:
	var target := _drop_target(mouse_at,dragging)
	if bool(target["valid"]):
		var x: float = target["x"]
		var y := _line_top(target["line"])
		draw_rect(Rect2(129,y-2,733,36),Color(TEAL,0.055))
		draw_line(Vector2(x,y-4),Vector2(x,y+30),TEAL,2.5)
		_write("Place in line %d, position %d" % [int(target["line"])+1,int(target["index"])+1],Vector2(110,701),15,TEAL)
	else:
		_write_fitted(str(target["reason"]),Vector2(110,701),15,OXBLOOD,760.0)

func _draw_reading_view(model: Dictionary) -> void:
	draw_rect(Rect2(93,92,1095,610),PAPER)
	draw_rect(Rect2(93,92,1095,610),Color(INK,0.25),false,1.0)
	_write("YOUR SONNET  ·  R TO RETURN",Vector2(124,126),20,INK)
	for n in range(14):
		var ids: Array = model["lines"][n]["ids"]
		var words: PackedStringArray = []
		for id in ids:
			words.append(str(pieces[int(id)]["word"]))
		_write_fitted("%2d   %s" % [n+1," ".join(words)],Vector2(126,162+n*30),17,INK,990.0)
	_write("FORM: %d / 14 TEN-SYLLABLE LINES  ·  %d / 7 RHYME PAIRS" % [int(model["ten"]),int(model["rhymes"])],Vector2(125,613),14,COPPER)
	var interpretation := "No reading is prescribed. Consider what the arrangement makes possible."
	if not model["hypotheses"].is_empty():
		interpretation = str(model["hypotheses"][0])
	_write_fitted(interpretation,Vector2(125,649),15,OXBLOOD,1000.0)
	_write("S SAVE   E EXPORT   L LOAD   R CLOSE",Vector2(125,680),12,INK)

func _draw_piece(i: int) -> void:
	var r := _rect(i)
	var word: String = str(pieces[i]["word"])
	var active := i == hover or i == dragging
	var on_page := bool(pieces[i]["raised"]) and not intro_active
	if active:
		draw_rect(r.grow(4),Color(INK,0.045))
		_ink_outline(r,INK)
		if i == dragging:
			var phase := fposmod(ink_time * 26.0,19.0)
			for drop in range(3):
				var drip_x := r.position.x + 10.0 + float(drop) * maxf(9.0,(r.size.x-20.0)/3.0)
				var drip_y := r.end.y + fposmod(phase + float(drop)*7.0,21.0)
				draw_line(Vector2(drip_x,r.end.y),Vector2(drip_x,drip_y),Color(INK,0.55),1.5,true)
				draw_circle(Vector2(drip_x,drip_y),2.2,Color(INK,0.72))
	elif on_page:
		draw_line(r.position+Vector2(4,tile_height-2),r.position+Vector2(r.size.x-4,tile_height-2),Color(INK,0.15),1.0)
	_write(word,r.position+Vector2(4,tile_font_size+3),tile_font_size,INK)
	if i == dragging:
		for j in range(pieces.size()):
			if i == j or not bool(pieces[j]["raised"]):
				continue
			var target := _rect(j)
			var distance := (r.position - Vector2(target.end.x+9,target.position.y)).length()
			if distance < 46.0:
				_ink_outline(target,INK)
				_ink_join(Vector2(target.end.x+5,target.get_center().y),INK,1.0 - distance / 55.0)

func _gui_input(event: InputEvent) -> void:
	if featured_line < 0 and PuzzleNavigation.is_menu_press(event):
		PuzzleNavigation.return_to_menu(self)
		accept_event()
		return
	if not intro_active and dragging < 0 and event is InputEventKey and event.pressed and not event.echo:
		if featured_line < 0 and event.keycode == KEY_H:
			show_detail = not show_detail
			queue_redraw()
			accept_event()
			return
		if featured_line < 0 and event.keycode == KEY_R:
			reading_view = not reading_view
			queue_redraw()
			accept_event()
			return
		if featured_line < 0 and event.keycode == KEY_S and not event.is_command_or_control_pressed():
			_save_composition()
			queue_redraw()
			accept_event()
			return
		if featured_line < 0 and event.keycode == KEY_L:
			_load_composition()
			queue_redraw()
			accept_event()
			return
		if featured_line < 0 and event.keycode == KEY_E:
			_export_text()
			queue_redraw()
			accept_event()
			return
		if event.is_command_or_control_pressed() and event.keycode == KEY_Z:
			if event.shift_pressed:
				_redo()
			else:
				_undo()
			accept_event()
			return
		if event.is_command_or_control_pressed() and event.keycode == KEY_Y:
			_redo()
			accept_event()
			return
	if intro_active:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			intro_elapsed = maxf(intro_elapsed, intro_hold)
			_paper_sound(0.065)
			queue_redraw()
			accept_event()
		return
	if reading_view:
		return
	if event is InputEventMouseMotion:
		mouse_at = _local_point(event.position)
		if dragging >= 0:
			pieces[dragging]["pos"] = mouse_at - grab
		else:
			hover = -1
			for i in range(pieces.size()-1,-1,-1):
				if _visible_piece(i) and _rect(i).grow(4).has_point(mouse_at):
					hover = i
					break
		queue_redraw()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN and PILE.has_point(_local_point(event.position)):
		tray_page = mini(tray_page + 1, int((tray_indices.size() - 1) / TRAY_PAGE_SIZE))
		queue_redraw()
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP and PILE.has_point(_local_point(event.position)):
		tray_page = maxi(0, tray_page - 1)
		queue_redraw()
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p := _local_point(event.position)
		if event.pressed:
			if featured_line < 0 and Rect2(900,517,275,40).has_point(p):
				tray_page = (tray_page + 1) % int(ceil(float(tray_indices.size()) / float(TRAY_PAGE_SIZE)))
				queue_redraw()
				accept_event()
				return
			for i in range(pieces.size()-1,-1,-1):
				if _visible_piece(i) and _rect(i).grow(4).has_point(p):
					var old_line := composition.find_line(i)
					drag_snapshot = _snapshot()
					mouse_at = p
					composition.remove_word(i)
					dragging = i
					hover = i
					grab = p - Vector2(pieces[i]["pos"])
					if old_line >= 0:
						_layout_composition()
					show_help = false
					_paper_sound(0.07)
					accept_event()
					queue_redraw()
					return
		elif dragging >= 0:
			_finish_drag(p)
			accept_event()

func _finish_drag(drop: Vector2) -> void:
	var id := dragging
	dragging = -1
	var target := _drop_target(drop, id)
	if not target["valid"]:
		_restore(drag_snapshot)
		_notify(target["reason"], OXBLOOD)
		return
	if not _insert_piece(id, target["line"], target["index"]):
		_restore(drag_snapshot)
		_notify("That word cannot fit on this line.", OXBLOOD)
		return

	undo_stack.append(drag_snapshot)
	redo_stack.clear()
	if featured_line < 0:
		_show_placement_feedback()
	_paper_sound(0.09)
	queue_redraw()

func _show_placement_feedback() -> void:
	var report := _analyze_composition(false)
	var message := "Word placed. Try another word to see what changes."
	if report["complete"]:
		message = "All words placed. Press R to read your poem."
	elif not report["rhyme_obligations"].is_empty():
		var obligation: Dictionary = report["rhyme_obligations"][0]
		var target_word := str(obligation["left"]) if not str(obligation["left"]).is_empty() else str(obligation["right"])
		message = "Lines %d and %d: find a rhyme for '%s'." % [int(obligation["a"]) + 1, int(obligation["b"]) + 1, target_word]
	elif int(report["rhymes"]) > 0:
		message = "%d rhyme pairs now connect." % int(report["rhymes"])
	_notify(message, TEAL)

func _ink_outline(r: Rect2, ink_color: Color) -> void:
	var edge := r.grow(3.0)
	draw_rect(edge,Color(ink_color,0.07))
	draw_rect(edge,Color(ink_color,0.85),false,2.0)
	for k in range(4):
		var x := edge.position.x + 7.0 + float(k) * (edge.size.x - 14.0) / 4.0
		var y := edge.end.y + float((k * 7 + 3) % 5)
		draw_circle(Vector2(x,y),2.0 + float(k % 2),Color(ink_color,0.74))
		draw_line(Vector2(x,edge.end.y),Vector2(x,y+3.0+float(k % 3)*3.0),Color(ink_color,0.6),1.8,true)

func _ink_join(center: Vector2, ink_color: Color, strength: float) -> void:
	var alpha := clampf(strength,0.15,1.0)
	draw_circle(center,8.0,Color(ink_color,0.38*alpha))
	draw_circle(center+Vector2(3,1),5.0,Color(ink_color,0.85*alpha))
	draw_circle(center+Vector2(-4,-2),3.0,Color(ink_color,0.75*alpha))
	for k in range(3):
		var dx := float(k-1)*5.0
		var length := 7.0 + float((k*7+3)%9)
		draw_line(center+Vector2(dx,3),center+Vector2(dx,length),Color(ink_color,0.7*alpha),2.0,true)
		draw_circle(center+Vector2(dx,length),2.5,Color(ink_color,0.7*alpha))

func _make_paper_audio() -> void:
	var sample_rate := 22050
	var sample_count := 6200
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1701701
	var previous := 0.0
	for n in range(sample_count):
		var phase := float(n) / float(sample_count)
		var envelope := pow(sin(phase * PI), 1.6)
		var noise := rng.randf_range(-1.0, 1.0)
		previous = lerpf(previous, noise, 0.075)
		var grain := 0.74 + 0.26 * sin(phase * TAU * 13.0)
		var value := int(clampf(previous * envelope * grain * 0.18, -1.0, 1.0) * 32767.0)
		if value < 0:
			value += 65536
		samples[n * 2] = value & 255
		samples[n * 2 + 1] = (value >> 8) & 255
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = samples
	# Let paper sounds overlap when several words move at once.
	for i in range(6):
		var voice := AudioStreamPlayer.new()
		voice.stream = wav
		add_child(voice)
		rustle_voices.append(voice)

func _paper_sound(volume: float) -> void:
	if rustle_voices.is_empty():
		return
	var voice: AudioStreamPlayer = rustle_voices[rustle_voice_index]
	rustle_voice_index = (rustle_voice_index + 1) % rustle_voices.size()
	voice.volume_db = linear_to_db(maxf(volume, 0.001))
	voice.pitch_scale = randf_range(0.83, 1.06)
	voice.play()
