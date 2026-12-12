# The prototype is built entirely from Godot primitives.
@tool
extends RefCounted

static func part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	piece.material_override = material
	parent.add_child(piece)
	return piece


static func oval(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 20
	sphere.rings = 10
	var piece := part(parent, sphere, pos, color)
	piece.scale = size
	return piece


static func drum(parent: Node3D, pos: Vector3, top: float, base: float, height: float, color: Color) -> MeshInstance3D:
	var drum_mesh := CylinderMesh.new()
	drum_mesh.top_radius = top
	drum_mesh.bottom_radius = base
	drum_mesh.height = height
	drum_mesh.radial_segments = 48
	return part(parent, drum_mesh, pos, color)
