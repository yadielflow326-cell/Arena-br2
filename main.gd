extends Node3D

var player
var hp_label: Label
var info_label: Label
var msg_label: Label
var btn_ghost: Button
var btn_radar: Button
var restart_btn: Button
var ended := false

func _ready() -> void:
	randomize()
	_build_world()
	player = preload("res://player.gd").new()
	add_child(player)
	player.position = Vector3(0, 1, 0)
	add_child(preload("res://zone.gd").new())
	for i in 12:
		var b = preload("res://bot.gd").new()
		add_child(b)
		var a := randf() * TAU
		var r := randf_range(25.0, 100.0)
		b.position = Vector3(cos(a) * r, 1, sin(a) * r)
	_build_hud()

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	var sb := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	sb.add_child(col)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	bm.material = mat
	mi.mesh = bm
	sb.add_child(mi)
	add_child(sb)
	sb.position = pos

func _build_world() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.7, 0.9)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.6)
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)

	_box(Vector3(0, -0.5, 0), Vector3(300, 1, 300), Color(0.3, 0.55, 0.3))

	for i in 45:
		var a := randf() * TAU
		var r := randf_range(8.0, 110.0)
		var size := Vector3(randf_range(2, 6), randf_range(2, 5), randf_range(2, 6))
		_box(Vector3(cos(a) * r, size.y / 2.0, sin(a) * r), size, Color(0.55, 0.5, 0.45))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var tl := VBoxContainer.new()
	tl.position = Vector2(20, 20)
	layer.add_child(tl)
	hp_label = Label.new()
	info_label = Label.new()
	tl.add_child(hp_label)
	tl.add_child(info_label)
	var chk := CheckButton.new()
	chk.text = "Asistencia de puntería"
	chk.button_pressed = true
	chk.toggled.connect(func(on: bool): player.aim_assist = on)
	tl.add_child(chk)

	var br := HBoxContainer.new()
	br.anchor_left = 1.0
	br.anchor_right = 1.0
	br.anchor_top = 1.0
	br.anchor_bottom = 1.0
	br.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	br.grow_vertical = Control.GROW_DIRECTION_BEGIN
	br.offset_right = -20
	br.offset_bottom = -20
	layer.add_child(br)

	btn_ghost = Button.new()
	btn_ghost.custom_minimum_size = Vector2(150, 100)
	btn_ghost.pressed.connect(func(): player.use_ghost())
	br.add_child(btn_ghost)

	btn_radar = Button.new()
	btn_radar.custom_minimum_size = Vector2(150, 100)
	btn_radar.pressed.connect(func(): player.use_radar())
	br.add_child(btn_radar)

	var fire := Button.new()
	fire.text = "Disparar"
	fire.custom_minimum_size = Vector2(170, 100)
	fire.button_down.connect(func(): player.fire_held = true)
	fire.button_up.connect(func(): player.fire_held = false)
	br.add_child(fire)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cc)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(vb)
	msg_label = Label.new()
	msg_label.add_theme_font_size_override("font_size", 48)
	vb.add_child(msg_label)
	restart_btn = Button.new()
	restart_btn.text = "Jugar de nuevo"
	restart_btn.visible = false
	restart_btn.pressed.connect(func(): get_tree().reload_current_scene())
	vb.add_child(restart_btn)

func _process(_delta: float) -> void:
	if player == null:
		return
	hp_label.text = "HP: %d" % int(ceil(player.hp))
	var n := get_tree().get_nodes_in_group("enemies").size()
	info_label.text = "Enemigos: %d" % n
	if player.ghost_left <= 0.0:
		btn_ghost.text = "Fantasma"
	else:
		btn_ghost.text = "Fantasma %d" % int(ceil(player.ghost_left))
	if player.radar_left <= 0.0:
		btn_radar.text = "Radar"
	else:
		btn_radar.text = "Radar %d" % int(ceil(player.radar_left))
	if not ended:
		if player.hp <= 0.0:
			_end("Eliminado")
		elif n == 0:
			_end("¡Victoria!")

func _end(text: String) -> void:
	ended = true
	msg_label.text = text
	restart_btn.visible = true
