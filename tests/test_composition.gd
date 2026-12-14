extends SceneTree
# Run: godot --headless --path . --script res://tests/test_composition.gd
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene: PackedScene = load("res://scenes/sonnet_player.tscn")
	var player = scene.instantiate()
	root.add_child(player)
	await process_frame
	var state: CompositionState = player.composition
	check(state.placed_count() == 0,"Initial stage should be empty")
	check(player.form_report["complete"], "The opening shows the intact poem")
	player._process(player.intro_hold + player.intro_fly)
	check(player.form_report["filled"] == 0, "Releasing the type leaves an empty composition")
	for n in range(CompositionState.LINE_COUNT):
		var top: float = player._line_top(n)
		for y in [top, top + player.LINE_SPACING - 0.1]:
			var target: Dictionary = player._drop_target(Vector2(player._line_left(), y), 0)
			check(target.get("line", -1) == n, "Drops across row %d should reach that line" % (n + 1))
	var below_page := Vector2(player._line_left(), player._stage_rect().end.y)
	check(not player._drop_target(below_page, 0)["valid"], "Reject a drop below the last line")
	await process_frame
	for route in [["Next", 1], ["Previous", 0], ["Previous", player.tray_page_count - 1], ["Next", 0]]:
		var button := player.get_node("WordBankPages/" + str(route[0])) as Button
		for pressed in [true, false]:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.position = button.get_global_rect().get_center()
			click.pressed = pressed
			root.push_input(click, true)
		check(player.tray_page == route[1], "%s should open page %d" % [route[0], route[1] + 1])
	var original: Array = []
	for n in range(14):
		original.append([])
	for i in range(player.pieces.size()):
		var n: int = player.pieces[i]["line"]
		original[n].append(i)
	check(state.restore(original),"Original word ordering must be restorable")
	player._layout_composition()
	var model: Dictionary = player.form_report
	check(model["complete"],"Reconstructed original must contain all words")
	check(model["filled"] == 14,"Reconstructed original must fill fourteen lines")
	check(model["rhymes"] == 7,"All seven original editorial rhyme relationships should be recognized")
	check(model["tentative_rhymes"] == 3,"Three original rhyme relationships remain editorial hypotheses")
	var original_snapshot := state.capture()
	check(not state.insert_word(-1,0,0),"Invalid word ID must be rejected")
	check(not state.insert_word(0,14,0),"Invalid line must be rejected")
	check(not state.restore([[0]]),"Invalid number of lines must be rejected")
	var duplicate: Array = state.capture()
	duplicate[1].append(duplicate[0][0])
	check(not state.restore(duplicate),"Duplicate IDs must be rejected")
	check(state.capture() == original_snapshot,"Rejected restores must not mutate composition")
	for version in [2, "1", null]:
		player.feedback_message = ""
		player._restore_saved_composition(JSON.stringify({"version": version, "lines": original}))
		check(player.feedback_message == "Save format not recognized.", "Reject unsupported save version %s" % [version])
		check(state.capture() == original_snapshot, "A rejected save must preserve the current word order")
		check(player.undo_stack.is_empty() and player.redo_stack.is_empty(), "A rejected save must preserve history")
	state.remove_word(0)
	check(state.placed_count() == player.pieces.size()-1,"Removing a word makes poem incomplete")
	player._layout_composition()
	check(not player.form_report["complete"],"Incomplete composition must not pass")
	check(state.restore(original_snapshot),"Undo-like restoration must work")
	var before := state.capture()
	check(state.insert_word(0,1,0),"Word must move to a new line")
	check(state.find_line(0) == 1,"Word moves between lines by ID")
	check(state.capture() != before,"Alternative arrangement changes composition")
	check(state.restore(before),"Snapshot restores exact ordered IDs")
	var poetry = load("res://scripts/poem_data.gd")
	var separated: Array = []
	for n in range(14):
		separated.append([])
	separated[0] = ["life","tomb"]
	separated[12] = ["child","rhyme"]
	var readings: Array[String] = poetry.reading_hypotheses(separated)
	check(readings.size() >= 2,"Multiple arrangement-sensitive readings can coexist")
	separated[0] = ["life"]
	separated[12] = ["child"]
	check(poetry.reading_hypotheses(separated).size() < readings.size(),"Moving words changes readings")
	player.get_node("MainMenu").grab_focus()
	var read_key := InputEventKey.new()
	read_key.keycode = KEY_R
	read_key.pressed = true
	root.push_input(read_key, true)
	check(player.reading_view, "R must open the poem when Main menu has keyboard focus")
	check(not player.page_controls.visible, "The reading view hides the word bank buttons")
	read_key.echo = true
	root.push_input(read_key, true)
	check(player.reading_view, "Holding R must leave the poem open")
	print("Composition regression: PASS" if failures == 0 else "Composition regression: %d failures" % failures)
	quit(0 if failures == 0 else 1)
