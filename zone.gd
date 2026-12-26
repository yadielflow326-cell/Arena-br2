extends Node3D

const START_RADIUS := 110.0
const END_RADIUS := 12.0
const DELAY := 20.0
const SHRINK_TIME := 160.0
const DPS := 4.0

var radius := START_RADIUS
var t := 0.0
var wall: MeshInstance3D

func _ready() -> void:
	wall = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.0
	cyl.height = 60.0
	cyl.radial_segments = 64
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(1.0, 0.15, 0.15, 0.25)
	cyl.material = mat
	wall.mesh = cyl
	wall.position.y = 30.0
	wall.scale = Vector3(radius, 1.0, radius)
	add_child(wall)

func _process(delta: float) -> void:
	t += delta
	if t > DELAY:
		radius = lerpf(START_RADIUS, END_RADIUS, clampf((t - DELAY) / SHRINK_TIME, 0.0, 1.0))
		wall.scale = Vector3(radius, 1.0, radius)
	for f in get_tree().get_nodes_in_group("fighters"):
		var p: Vector3 = f.global_position
		if Vector2(p.x, p.z).length() > radius and f.has_method("take_damage"):
			f.take_damage(DPS * delta)
