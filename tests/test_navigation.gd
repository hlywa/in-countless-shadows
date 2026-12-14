extends SceneTree
## Exercise the menu routes in the playable build.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(1280, 720)
	var failures := 0
	change_scene_to_file("res://main.tscn")
	await scene_changed
	for route in [
		["TitleScreen/LevelSelectButton", "res://scenes/level_select.tscn"],
		["OneLine", "res://scenes/movable_type_lab.tscn"],
		["MainMenu", "res://main.tscn"],
		["TitleScreen/LevelSelectButton", "res://scenes/level_select.tscn"],
		["WholeSonnet", "res://scenes/sonnet_player.tscn"],
		["MainMenu", "res://main.tscn"],
		["TitleScreen/LevelSelectButton", "res://scenes/level_select.tscn"],
		["Back", "res://main.tscn"],
		["TitleScreen/StartButton", "res://scenes/movable_type_lab.tscn"]
	]:
		var button := current_scene.get_node_or_null(route[0]) as Button
		if button != null and button.disabled:
			var timeout := create_timer(3.1)
			while button.disabled and timeout.time_left > 0.0:
				await process_frame
		if button == null or button.disabled:
			push_error("Missing active button: " + route[0])
			failures += 1
			break
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = button.get_global_rect().get_center()
		click.pressed = true
		root.push_input(click, true)
		click = click.duplicate()
		click.pressed = false
		root.push_input(click, true)
		await process_frame
		await process_frame
		if current_scene == null or current_scene.scene_file_path != route[1]:
			push_error("Button did not open " + route[1])
			failures += 1
			break
	print("Navigation tests: PASS" if failures == 0 else "Navigation tests: %d failures" % failures)
	quit(0 if failures == 0 else 1)
