extends CharacterBody3D

const Abilities = preload("res://abilities.gd")
const DecoyScript = preload("res://decoy.gd")

const SPEED := 7.0
const JUMP := 6.0
const GRAVITY := 18.0
const FIRE_RATE := 0.15
const DAMAGE := 20.0
const GHOST_CD := 12.0
const RADAR_CD := 20.0
const RADAR_RANGE := 40.0
const ASSIST_ANGLE := 6.0
const ASSIST_STRENGTH := 0.5

var hp := 100.0
var aim_assist := true
var fire_held := false
var ghost_left := 0.0
var radar_left := 0.0
var fire_timer := 0.0

var head: Node3D
var cam: Camera3D
var move_id := -1
var look_id := -1
var move_origin := Vector2.ZERO
var move_vec := Vector2.ZERO

func _ready() -> void:
	add_to_group("fighters")
	add_to_group("targets")
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)
	head = Node3D.new()
	head.position.y = 1.6
	add_child(head)
	cam = Camera3D.new()
	head.add_child(cam)
	cam.current = true

func _unhandled_input(event: InputEvent) -> void:
	var vp := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < vp.x * 0.5 and move_id == -1:
				move_id = event.index
				move_origin = event.position
			elif event.position.x >= vp.x * 0.5 and look_id == -1:
				look_id = event.index
		else:
			if event.index == move_id:
				move_id = -1
				move_vec = Vector2.ZERO
			if event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_id:
			move_vec = ((event.position - move_origin) / 80.0).limit_length(1.0)
		elif event.index == look_id:
			rotate_y(-event.relative.x * 0.004)
			head.rotation.x = clampf(head.rotation.x - event.relative.y * 0.004, -1.2, 1.2)

func _physics_process(delta: float) -> void:
	if hp <= 0.0:
		return
	ghost_left = maxf(0.0, ghost_left - delta)
	radar_left = maxf(0.0, radar_left - delta)

	var input := move_vec
	if move_id == -1:
		input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var dir := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP
	move_and_slide()

	fire_timer -= delta
	if fire_held and fire_timer <= 0.0:
		fire_timer = FIRE_RATE
		_fire()

func _fire() -> void:
	var origin := cam.global_position
	var dir := -cam.global_transform.basis.z
	if aim_assist:
		var targets := get_tree().get_nodes_in_group("enemies")
		dir = Abilities.assist_direction(origin, dir, targets, ASSIST_ANGLE, ASSIST_STRENGTH)
	var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * 100.0, 0xFFFFFFFF, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(DAMAGE)

func use_ghost() -> void:
	if ghost_left > 0.0 or hp <= 0.0:
		return
	ghost_left = GHOST_CD
	var d := DecoyScript.new()
	get_parent().add_child(d)
	d.global_position = global_position

func use_radar() -> void:
	if radar_left > 0.0 or hp <= 0.0:
		return
	radar_left = RADAR_CD
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.global_position.distance_to(global_position) <= RADAR_RANGE:
			e.reveal(3.0, self)

func take_damage(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
