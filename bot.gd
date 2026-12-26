extends CharacterBody3D

const SPEED := 3.5
const GRAVITY := 18.0

var hp := 60.0
var outline: MeshInstance3D
var reveal_left := 0.0
var shoot_timer := 1.0
var alert_target: Node3D

func _ready() -> void:
	add_to_group("fighters")
	add_to_group("enemies")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	var body := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.4
	bm.height = 1.8
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.3, 0.8)
	bm.material = mat
	body.mesh = bm
	body.position.y = 0.9
	add_child(body)

	outline = MeshInstance3D.new()
	var om := CapsuleMesh.new()
	om.radius = 0.5
	om.height = 2.0
	var omat := StandardMaterial3D.new()
	omat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	omat.no_depth_test = true
	omat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	omat.albedo_color = Color(1.0, 0.2, 0.2, 0.55)
	om.material = omat
	outline.mesh = om
	outline.position.y = 0.9
	outline.visible = false
	add_child(outline)

func reveal(seconds: float, scanner: Node3D) -> void:
	reveal_left = seconds
	alert_target = scanner
	outline.visible = true

func _nearest_target() -> Node3D:
	var best: Node3D = null
	var best_d := 30.0
	if reveal_left > 0.0 and is_instance_valid(alert_target):
		best_d = 60.0
	for t in get_tree().get_nodes_in_group("targets"):
		if t == self or not is_instance_valid(t):
			continue
		var d := global_position.distance_to(t.global_position)
		if d < best_d:
			best_d = d
			best = t
	return best

func _physics_process(delta: float) -> void:
	if reveal_left > 0.0:
		reveal_left -= delta
		if reveal_left <= 0.0:
			outline.visible = false

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var vel_h := Vector3.ZERO
	var target := _nearest_target()
	if target:
		var to := target.global_position - global_position
		to.y = 0.0
		var dist := to.length()
		if dist > 0.1:
			rotation.y = atan2(-to.x, -to.z)
			if dist > 8.0:
				vel_h = to.normalized() * SPEED
		shoot_timer -= delta
		if dist < 25.0 and shoot_timer <= 0.0:
			shoot_timer = 0.8
			if randf() < 0.25 and target.has_method("take_damage"):
				target.take_damage(8.0)
	velocity.x = vel_h.x
	velocity.z = vel_h.z
	move_and_slide()

func take_damage(amount: float) -> void:
	hp -= amount
	if hp <= 0.0:
		remove_from_group("enemies")
		remove_from_group("fighters")
		queue_free()
