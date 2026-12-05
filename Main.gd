extends Node3D

const ARENA_RADIUS := 5.2
var beys: Array[RigidBody3D] = []
var running := false
var elapsed := 0.0
var status_label: Label
var timer_label: Label
var launch_button: Button

func _ready() -> void:
	_build_world()
	_build_ui()
	_create_bey("SUPER HYPERION", Vector3(-1.6, 0.65, 0), Color(0.95, 0.16, 0.1), 1)
	_create_bey("RIVAL", Vector3(1.6, 0.65, 0), Color(0.12, 0.42, 1.0), -1)
	status_label.text = "Prepare seus Beys!"

func _mat(c: Color, metal := 0.2, rough := 0.35) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	return m

func _build_world() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025, 0.035, 0.065)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.7, 0.85)
	env.ambient_light_energy = 0.8
	env_node.environment = env
	add_child(env_node)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 10.5, 13.5)
	cam.rotation_degrees = Vector3(-35, 0, 0)
	cam.current = true
	add_child(cam)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.5
	add_child(light)

	var stadium := StaticBody3D.new()
	stadium.name = "Stadium"
	add_child(stadium)
	var floor := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = ARENA_RADIUS
	disk.bottom_radius = ARENA_RADIUS
	disk.height = 0.35
	floor.mesh = disk
	floor.position.y = -0.2
	floor.material_override = _mat(Color(0.09, 0.13, 0.22), 0.35)
	stadium.add_child(floor)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = ARENA_RADIUS
	shape.height = 0.35
	collision.shape = shape
	collision.position.y = -0.2
	stadium.add_child(collision)

	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = ARENA_RADIUS - 0.2
	torus.outer_radius = ARENA_RADIUS
	rim.mesh = torus
	rim.position.y = 0.12
	rim.material_override = _mat(Color(0.05, 0.72, 0.95), 0.45)
	stadium.add_child(rim)

func _create_bey(label: String, spawn: Vector3, color: Color, direction: int) -> void:
	var bey := RigidBody3D.new()
	bey.name = label
	bey.position = spawn
	bey.mass = 0.12
	bey.linear_damp = 0.18
	bey.angular_damp = 0.12
	bey.can_sleep = false
	bey.set_meta("direction", direction)
	bey.set_meta("stamina", 100.0)
	bey.set_meta("launched", false)
	add_child(bey)

	var layer := MeshInstance3D.new()
	var layer_mesh := CylinderMesh.new()
	layer_mesh.top_radius = 0.95
	layer_mesh.bottom_radius = 0.72
	layer_mesh.height = 0.38
	layer.mesh = layer_mesh
	layer.material_override = _mat(color, 0.75, 0.22)
	bey.add_child(layer)

	var center := MeshInstance3D.new()
	var center_mesh := CylinderMesh.new()
	center_mesh.top_radius = 0.3
	center_mesh.bottom_radius = 0.3
	center_mesh.height = 0.46
	center.mesh = center_mesh
	center.position.y = 0.12
	center.material_override = _mat(Color(1.0, 0.78, 0.18), 0.8, 0.18)
	bey.add_child(center)

	var hit := CollisionShape3D.new()
	var hit_shape := CylinderShape3D.new()
	hit_shape.radius = 0.88
	hit_shape.height = 0.5
	hit.shape = hit_shape
	bey.add_child(hit)
	beys.append(bey)

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(320, 0)
	canvas.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	panel.add_child(box)

	var title := Label.new()
	title.text = "BEYBLADE BURST"
	title.add_theme_font_size_override("font_size", 26)
	box.add_child(title)
	var sub := Label.new()
	sub.text = "TAKARA TOMY EDITION • PROTÓTIPO"
	sub.add_theme_font_size_override("font_size", 12)
	box.add_child(sub)
	status_label = Label.new()
	box.add_child(status_label)
	timer_label = Label.new()
	timer_label.text = "00:00"
	box.add_child(timer_label)

	launch_button = Button.new()
	launch_button.text = "LET IT RIP!"
	launch_button.custom_minimum_size = Vector2(0, 52)
	launch_button.pressed.connect(_launch)
	box.add_child(launch_button)

	var reset := Button.new()
	reset.text = "REINICIAR"
	reset.custom_minimum_size = Vector2(0, 42)
	reset.pressed.connect(func(): get_tree().reload_current_scene())
	box.add_child(reset)

func _launch() -> void:
	if running:
		return
	running = true
	elapsed = 0.0
	launch_button.disabled = true
	status_label.text = "BATALHA EM ANDAMENTO!"
	for bey in beys:
		bey.set_meta("launched", true)
		var direction := int(bey.get_meta("direction"))
		bey.angular_velocity = Vector3(0, 90.0 * direction, 0)
		bey.linear_velocity = Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0))

func _physics_process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	timer_label.text = "%02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	var active := 0
	for bey in beys:
		var stamina := maxf(0.0, float(bey.get_meta("stamina")) - delta * 1.6)
		bey.set_meta("stamina", stamina)
		if Vector2(bey.position.x, bey.position.z).length() > ARENA_RADIUS + 0.4 or bey.position.y < -1.0:
			stamina = 0.0
			bey.set_meta("stamina", stamina)
		if stamina > 0.0:
			active += 1
			var target := 90.0 * float(bey.get_meta("direction")) * stamina / 100.0
			bey.angular_velocity.y = lerpf(bey.angular_velocity.y, target, 0.025)
		else:
			bey.angular_velocity = Vector3.ZERO
	if active <= 1:
		running = false
		launch_button.disabled = false
		status_label.text = "FIM DE BATALHA • SPIN FINISH"
