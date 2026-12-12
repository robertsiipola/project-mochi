@tool
extends StaticBody3D

const Shape = preload("res://shapes.gd")
@export var radius := 1.6
@export var depth := 2.0
@export var grass := Color("91d75b")


func _ready() -> void:
	# The node origin is the center of the landing surface.
	var collider := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.height = depth
	cylinder.radius = radius
	collider.shape = cylinder
	collider.position.y = -depth * 0.5
	add_child(collider)
	Shape.drum(self, Vector3.DOWN * (0.5 * depth), radius * 0.97, radius * 0.93, depth - 0.16, Color("d38c57"))
	Shape.drum(self, Vector3.DOWN * 0.34, radius * 0.99, radius * 0.97, 0.2, Color("ffce82"))
	Shape.drum(self, Vector3.DOWN * 0.2, radius + 0.04, radius, 0.18, Color("67b966"))
	Shape.drum(self, Vector3.DOWN * 0.07, radius - 0.04, radius + 0.04, 0.14, grass)
