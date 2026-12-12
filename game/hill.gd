extends Node3D

const Shape = preload("res://shapes.gd")
@onready var cat: CharacterBody3D = $Cat
@onready var camera: Camera3D = $Camera
var yaw := 0.0


func _ready() -> void:
	decorate()
	follow_cat(1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		yaw -= event.relative.x * 0.008


func _process(delta: float) -> void:
	follow_cat(1.0 - exp(-9.0 * delta))
	if not $Bell.rung and cat.position.distance_to($Bell.position + Vector3.UP * 0.31) < 1.12:
		$Bell.ring()
		$HUD/Goal.text = "You rang the bell!   R to play again"


func follow_cat(weight: float) -> void:
	var focus := cat.position * Vector3(1, 0.53, 1) + Vector3.UP * 1.07
	var offset := Vector3(0, 7.6, 8.15).rotated(Vector3.UP, yaw)
	camera.position = camera.position.lerp(focus + offset, weight)
	camera.rotation = Vector3(deg_to_rad(-35), yaw, 0)


func decorate() -> void:
	Shape.drum(self, Vector3.DOWN * 1.54, 60, 60, 0.5, Color("3fbad0"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 15
	for i in range(18):
		var pos := Vector3(0, -2.6, -rng.randf_range(19, 34)).rotated(Vector3.UP, i * TAU / 18)
		var height := rng.randf_range(6, 21)
		Shape.oval(self, pos, Vector3(9, height, 9), Color("57bba2"))
		Shape.oval(self, pos + Vector3(4, 0, 2), Vector3(7, height * 0.6, 7), Color("95d982"))
	for i in range(76):
		var pos := Vector3(0, -1.285, -rng.randf_range(7.5, 24)).rotated(Vector3.UP, i * TAU / 76)
		Shape.oval(self, pos, Vector3(rng.randf_range(0.45, 2.5), 0.012, 0.14), Color("bdf8f6"))
	for pos: Vector3 in [Vector3(-5.4, 0, 2.4), Vector3(5.25, 0, 1.7), Vector3(4.5, 0, -2.55)]:
		tree(pos, rng.randf_range(0.8, 1.08))
	for i in range(37):
		var pos := Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-3.2, 6.7))
		if pos.distance_to($Island.position) > 6.8 or absf(pos.x) < 1:
			continue
		flower(pos, Color("fff7ec") if i % 2 else Color("ff9e67"))
	for step in [$Left1, $Left2, $Left3, $Right, $Summit]:
		for i in range(3):
			var side := 1 if step == $Right else -1
			flower(step.position + Vector3(side * (1.0 + 0.17 * (i % 2)), 0, i * 0.29 - 0.3), Color("fff8e4"))


func tree(pos: Vector3, size: float) -> void:
	var trunk := Node3D.new()
	add_child(trunk)
	trunk.position = pos
	trunk.scale = Vector3.ONE * size
	Shape.drum(trunk, Vector3.UP, 0.17, 0.29, 2, Color("a15a4b"))
	Shape.oval(trunk, Vector3(0, 2.6, 0), Vector3(2.4, 2.8, 2.3), Color("ff92a7"))
	Shape.oval(trunk, Vector3(0.6, 2.23, 0.31), Vector3(1.87, 1.66, 1.84), Color("ffb2b9"))
	Shape.oval(trunk, Vector3(-0.74, 2.24, 0), Vector3(1.59, 2.1, 1.62), Color("fa839e"))
	for i in range(5):
		var point := Vector3(0.75, 0.15, 0).rotated(Vector3.UP, i * TAU / 5)
		Shape.oval(trunk, point, Vector3(1, 0.85, 0.93), Color("57b470"))


func flower(pos: Vector3, color: Color) -> void:
	Shape.oval(self, pos + Vector3.UP * 0.065, Vector3(0.33, 0.15, 0.27), Color("4ca969"))
	for petal in range(5):
		var point := Vector3(0.094, 0, 0).rotated(Vector3.UP, petal * TAU / 5).rotated(Vector3.RIGHT, 0.77)
		Shape.oval(self, pos + point + Vector3.UP * 0.2, Vector3.ONE * 0.126, color)
	Shape.oval(self, pos + Vector3(0, 0.22, 0.04), Vector3.ONE * 0.12, Color("ffb227"))
