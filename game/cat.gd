extends CharacterBody3D

const Shape = preload("res://shapes.gd")
const CREAM := Color("fff3db")
const INK := Color("392238")
const PINK := Color("ff8e97")
const GRAVITY := 24.0

@export var coat := Color("ff943f")
@export_range(1.0, 3.5, 0.05) var jump_height := 1.75
@export_range(2.0, 10.0, 0.1) var speed := 5.7

var model := Node3D.new()
var tail := Node3D.new()
var paws: Array[MeshInstance3D] = []
var grace := 0.0
var jump_buffer := 0.0
var time := 0.0
var stride := 0.0
var spawn: Vector3
var shadow: MeshInstance3D


func _ready() -> void:
	spawn = position
	add_child(model)
	Shape.oval(model, Vector3(0, 0.48, 0), Vector3(0.69, 0.8, 0.61), coat)
	Shape.oval(model, Vector3(0, 0.43, 0.17), Vector3(0.52, 0.59, 0.39), CREAM)
	Shape.oval(model, Vector3(0, 0.72, 0), Vector3(0.79, 0.22, 0.72), Color("088b98"))
	var head := Node3D.new()
	model.add_child(head)
	head.position.y = 1.09
	head.rotation.x = -0.37
	Shape.oval(head, Vector3(0, 0, 0), Vector3(1.16, 0.9, 0.94), coat)
	for side: int in [-1, 1]:
		var ear := Shape.drum(head, Vector3(side * 0.37, 0.39, 0), 0.03, 0.25, 0.51, coat)
		ear.rotation.z = -side * 0.22
		var inside := Shape.drum(head, Vector3(side * 0.39, 0.43, 0.092), 0.015, 0.145, 0.31, PINK)
		inside.rotation.z = ear.rotation.z
		Shape.oval(head, Vector3(side * 0.232, 0.04, 0.425), Vector3(0.115, 0.165, 0.084), INK)
		Shape.oval(head, Vector3(side * 0.222, 0.075, 0.462), Vector3.ONE * 0.038, Color.WHITE)
		Shape.oval(head, Vector3(side * 0.333, -0.08, 0.373), Vector3(0.145, 0.07, 0.05), PINK)
		Shape.oval(head, Vector3(side * 0.096, -0.09, 0.433), Vector3(0.24, 0.187, 0.115), CREAM)
		Shape.oval(model, Vector3(side * 0.326, 0.46, 0.07), Vector3(0.21, 0.35, 0.23), coat)
		paws.append(Shape.oval(model, Vector3(side * 0.186, 0.131, 0.06), Vector3(0.31, 0.26, 0.39), CREAM))
	Shape.oval(head, Vector3(0, -0.03, 0.504), Vector3(0.108, 0.069, 0.064), INK)
	for i in [-1, 0, 1]:
		Shape.oval(head, Vector3(i * 0.139, 0.235, -0.354), Vector3(0.099, 0.26, 0.144), Color("cf571d"))
	model.add_child(tail)
	tail.position = Vector3(0, 0.35, -0.19)
	for i in range(7):
		var angle := i * 0.25
		var tip := Vector3(0.12 * angle, 0.51 * (1.0 - cos(angle)), -0.56 * sin(angle))
		Shape.oval(tail, tip, Vector3.ONE * 0.205, CREAM if i >= 5 else coat)
	shadow = Shape.oval(self, Vector3.ZERO, Vector3(0.79, 0.015, 0.64), Color("669746"))
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _physics_process(delta: float) -> void:
	var stick := Input.get_vector("left", "right", "forward", "back")
	var camera := get_viewport().get_camera_3d()
	var heading := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, camera.rotation.y)
	velocity.x = move_toward(velocity.x, heading.x * speed, 40.0 * delta)
	velocity.z = move_toward(velocity.z, heading.z * speed, 40.0 * delta)
	if stick.length_squared() > 0.01:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(heading.x, heading.z), 0.26)

	# Accept slightly late and slightly early jumps.
	grace = 0.12 if is_on_floor() else maxf(0, grace - delta)
	jump_buffer = 0.15 if Input.is_action_just_pressed("jump") else maxf(0, jump_buffer - delta)
	velocity.y -= GRAVITY * delta
	if grace > 0 and jump_buffer > 0:
		velocity.y = sqrt(2.0 * jump_height * GRAVITY)
		jump_buffer = 0
		grace = 0
	move_and_slide()
	if position.y < -1.6:
		position = spawn
		velocity = Vector3.ZERO

	# A spot directly below the paws shows where the cat will land.
	var query := PhysicsRayQueryParameters3D.create(position + Vector3.UP * 0.15,
		position + Vector3.DOWN * 8, 1, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	shadow.visible = not hit.is_empty()
	if shadow.visible:
		shadow.global_position = hit.position + Vector3.UP * 0.015
	animate(delta, stick.length())


func animate(delta: float, amount: float) -> void:
	time += delta
	stride += delta * amount * 16
	var step := sin(stride) * amount if is_on_floor() else 0.0
	paws[0].position.z = 0.055 + step * 0.2
	paws[1].position.z = 0.055 - step * 0.2
	model.position.y = absf(step) * 0.088
	model.scale.y = 1.0 + 0.02 * sin(time * 4) + clampf(velocity.y * 0.012, -0.1, 0.12)
	tail.rotation.y = 0.6 * sin(time * 4)
	tail.rotation.x = sin(time * 3) * 0.14
