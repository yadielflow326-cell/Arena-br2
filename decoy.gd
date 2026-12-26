extends StaticBody3D

var life := 4.0

func _ready() -> void:
	add_to_group("targets")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.4
	mesh.height = 1.8
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.9, 1.0, 0.45)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	mi.mesh = mesh
	mi.position.y = 0.9
	add_child(mi)

func _process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		remove_from_group("targets")
		queue_free()

func take_damage(_amount: float) -> void:
	remove_from_group("targets")
	queue_free()
