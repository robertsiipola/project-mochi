extends SceneTree

var hill
var cat
var failed := false

func _initialize():
	call_deferred("run")

func check(ok: bool, message: String):
	print("PASS " if ok else "FAIL ", message)
	if not ok:
		failed = true

func run():
	for pair in [["left", KEY_LEFT], ["right", KEY_RIGHT], ["forward", KEY_UP], ["back", KEY_DOWN]]:
		check(InputMap.action_get_events(pair[0])[1].keycode == pair[1], pair[0])
	hill = load("res://hill.tscn").instantiate()
	root.add_child(hill)
	current_scene = hill
	cat = hill.get_node("Cat")
	for i in range(10):
		await physics_frame
	for step in ["Left1", "Left2", "Left3", "Summit"]:
		await hop_to(step)
	check(hill.get_node("Bell").rung, "long route rings bell")
	var press := InputEventAction.new()
	press.action = "restart"
	press.pressed = true
	hill._unhandled_input(press)
	await scene_changed
	hill = current_scene
	cat = hill.get_node("Cat")
	check(not hill.get_node("Bell").rung, "restart resets bell")
	Input.action_press("back")
	for i in range(84):
		await physics_frame
	Input.action_release("back")
	for i in range(15):
		await physics_frame
	check(cat.position.z < 6.8 and cat.is_on_floor(), "back on land after a fall " + str(cat.position))
	cat.position = cat.spawn
	for i in range(8):
		await physics_frame
	await hop_to("Right", 15)
	await hop_to("Summit")
	check(hill.get_node("Bell").rung, "short route rings bell")
	for i in range(95):
		await physics_frame
	quit(1 if failed else 0)

func hop_to(step: String, lead_in: int = 0):
	var target = hill.get_node(step).position
	var heading = target - cat.position
	heading.y = 0
	heading = heading.normalized()
	var x := "left" if heading.x < 0 else "right"
	var z := "forward" if heading.z < 0 else "back"
	Input.action_press(x, absf(heading.x))
	Input.action_press(z, absf(heading.z))
	for i in range(lead_in):
		await physics_frame
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	for i in range(65):
		var delta = target - cat.position
		delta.y = 0
		if delta.dot(heading) < 0.35:
			break
		await physics_frame
	Input.action_release(x)
	Input.action_release(z)
	for i in range(45):
		await physics_frame
	print(step, " cat ", cat.position," target ",target)
	check(absf(cat.position.y - target.y) < 0.1 and cat.is_on_floor(), "reached " + step)
