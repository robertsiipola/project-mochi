extends SceneTree

# Use a nonzero device ID to catch bindings accidentally limited to controller 0.
const PAD := 2
var failed := false


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	failed = failed or not ok


func axis(index: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = PAD
	event.axis = index
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func button(index: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = PAD
	event.button_index = index
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func hop(cat: CharacterBody3D, target: Vector3, run_up: int) -> void:
	var distance := Vector2(target.x - cat.position.x, target.z - cat.position.z)
	var stick := distance.normalized()
	axis(JOY_AXIS_LEFT_X, stick.x)
	axis(JOY_AXIS_LEFT_Y, stick.y)
	for tick in range(ceili(distance.length() * Engine.physics_ticks_per_second / cat.speed)):
		if tick == run_up:
			button(JOY_BUTTON_A, true)
		elif tick == run_up + 1:
			button(JOY_BUTTON_A, false)
		await physics_frame
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_LEFT_Y, 0)
	for i in range(30):
		await physics_frame
	check(cat.is_on_floor() and absf(cat.position.y - target.y) < 0.1, "landed on shortcut platform")


func run() -> void:
	var hill := preload("res://hill.tscn").instantiate()
	root.add_child(hill)
	current_scene = hill
	var cat: CharacterBody3D = hill.get_node("Cat")
	var hints: Label = hill.get_node("HUD/Controls")
	var goal: Label = hill.get_node("HUD/Goal")
	for i in range(10):
		await physics_frame

	axis(JOY_AXIS_LEFT_X, 0.1)
	axis(JOY_AXIS_RIGHT_X, -0.1)
	for i in range(5):
		await physics_frame
	check(is_zero_approx(cat.velocity.x) and is_zero_approx(hill.yaw), "idle sticks do not drift")
	axis(JOY_AXIS_LEFT_X, 0.6)
	for i in range(12):
		await physics_frame
	check(cat.velocity.x > 0.0 and cat.velocity.x < cat.speed, "partial stick walks")
	check("Right stick" in hints.text, "controller prompts appear")
	axis(JOY_AXIS_LEFT_X, 0.0)
	axis(JOY_AXIS_LEFT_Y, -1.0)
	for i in range(12):
		await physics_frame
	check(is_equal_approx(cat.velocity.z, -cat.speed), "full stick runs forward")
	axis(JOY_AXIS_LEFT_Y, 0.0)
	for pair in [[JOY_BUTTON_DPAD_UP, "forward"], [JOY_BUTTON_DPAD_DOWN, "back"],
			[JOY_BUTTON_DPAD_LEFT, "left"], [JOY_BUTTON_DPAD_RIGHT, "right"]]:
		button(pair[0], true)
		check(Input.is_action_pressed(pair[1]), "D-pad " + pair[1])
		button(pair[0], false)

	button(JOY_BUTTON_A, true)
	for i in range(5):
		await physics_frame
	check(cat.velocity.y > 0 and not cat.is_on_floor(), "bottom button jumps")
	button(JOY_BUTTON_A, false)
	axis(JOY_AXIS_RIGHT_X, 1.0)
	for i in range(15):
		await physics_frame
	check(hill.yaw < -0.3, "right stick turns right")
	axis(JOY_AXIS_RIGHT_X, -1.0)
	for i in range(15):
		await physics_frame
	axis(JOY_AXIS_RIGHT_X, 0.0)
	check(absf(hill.yaw) < 0.05, "opposite turn returns to starting angle")

	# Play the shortcut from the starting point with only gamepad events.
	cat.position = cat.spawn
	cat.velocity = Vector3.ZERO
	for i in range(10):
		await physics_frame
	await hop(cat, hill.get_node("Right").position, 15)
	await hop(cat, hill.get_node("Summit").position, 0)
	check(hill.get_node("Bell").rung and "R to play" not in goal.text, "controller replay hint")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	check("WASD" in hints.text and "R to play" in goal.text, "keyboard prompts return")
	var release := key.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	button(JOY_BUTTON_START, true)
	button(JOY_BUTTON_START, false)
	for i in range(5):
		await process_frame
	check(current_scene != hill and not current_scene.get_node("Bell").rung, "Start restarts")
	quit(1 if failed else 0)
