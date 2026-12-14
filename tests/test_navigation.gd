extends SceneTree
## Headless guard for shared navigation and the introductory escape path.
const Navigation = preload("res://scripts/puzzle_navigation.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(1280, 720)
	var failures := 0
	var center := Navigation.MENU_RECT.get_center()
	var menu_click := InputEventMouseButton.new()
	menu_click.button_index = MOUSE_BUTTON_LEFT
	menu_click.pressed = true
	menu_click.position = center
	if not Navigation.is_menu_press(menu_click):
		push_error("Main-menu button does not accept primary clicks.")
		failures += 1
	menu_click.position = Vector2(200, 200)
	if Navigation.is_menu_press(menu_click):
		push_error("Outside click was mistaken for menu navigation.")
		failures += 1
	menu_click.position = center
	menu_click.pressed = false
	if Navigation.is_menu_press(menu_click):
		push_error("Release was mistaken for menu navigation.")
		failures += 1
	var turn := load("res://scenes/volta_level.tscn") as PackedScene
	if turn == null:
		push_error("Turn scene missing.")
		failures += 1
	else:
		var instance := turn.instantiate()
		if instance == null:
			push_error("Turn scene cannot be instantiated.")
			failures += 1
		else:
			if not instance.get("showing_introduction"):
				push_error("Turn introduction no longer starts visible.")
				failures += 1
			instance.free()
	for route in [
		["TitleScreen/LevelSelectButton", "res://scenes/level_select.tscn"],
		["OneLine", "res://scenes/movable_type_lab.tscn"],
		["TitleScreen/LevelSelectButton", "res://scenes/level_select.tscn"],
		["WholeSonnet", "res://scenes/sonnet_player.tscn"],
		["TitleScreen/LevelSelectButton", "res://scenes/level_select.tscn"],
		["Back", "res://main.tscn"],
		["TitleScreen/StartButton", "res://scenes/movable_type_lab.tscn"]
	]:
		if current_scene == null or not current_scene.has_node(route[0]):
			change_scene_to_file("res://main.tscn")
			await scene_changed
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
