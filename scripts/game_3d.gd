extends Node3D

# Lari Nusantara — realistic temple-run inspired 3D runner
const LANES := [-2.35, 0.0, 2.35]
const PLAYER_Z := 5.0
const ROAD_WIDTH := 9.0
const WORLD_SPEED := 18.0

var lane := 1
var distance := 0.0
var coins := 0
var speed := WORLD_SPEED
var spawn_clock := 0.8
var jump_time := 0.0
var slide_time := 0.0
var paused := false
var ended := false
var touch_origin := Vector2.ZERO
var obstacles: Array[Dictionary] = []
var scenery: Array[Node3D] = []
var player: Node3D
var torso: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var hud: Label
var status_label: Label
var restart_button: Button
var pause_button: Button
var world_root: Node3D
var road_segments: Array[Node3D] = []

func material(color: Color, roughness := 0.85, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func mesh_node(parent: Node, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = pos
	n.material_override = mat
	parent.add_child(n)
	return n

func box(parent: Node, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh_node(parent, mesh, pos, mat)

func capsule(parent: Node, radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh_node(parent, mesh, pos, mat)

func sphere(parent: Node, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh_node(parent, mesh, pos, mat)

func _ready() -> void:
	randomize()
	make_environment()
	make_road()
	make_player()
	make_ui()

func make_environment() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.28, 0.48)
	sky_mat.sky_horizon_color = Color(0.72, 0.79, 0.82)
	sky_mat.ground_bottom_color = Color(0.12, 0.16, 0.17)
	sky_mat.ground_horizon_color = Color(0.55, 0.61, 0.58)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.85
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.67, 0.59)
	env.fog_density = 0.008
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.35
	sun.directional_shadow_max_distance = 90.0
	sun.shadow_enabled = true
	add_child(sun)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 6.2, 13.8)
	camera.fov = 68.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0, 1.2, -10), Vector3.UP)

func make_road() -> void:
	world_root = Node3D.new()
	add_child(world_root)
	var asphalt := material(Color(0.34, 0.32, 0.27))
	var sidewalk := material(Color(0.22, 0.22, 0.19))
	var line_mat := material(Color(0.38, 0.34, 0.26), 0.9)
	var grass := material(Color(0.12, 0.20, 0.12))
	box(world_root, Vector3(ROAD_WIDTH, 0.25, 260), Vector3(0, -0.2, -105), asphalt)
	box(world_root, Vector3(2.0, 0.18, 260), Vector3(-5.5, -0.22, -105), sidewalk)
	box(world_root, Vector3(2.0, 0.18, 260), Vector3(5.5, -0.22, -105), sidewalk)
	box(world_root, Vector3(40, 0.15, 260), Vector3(0, -0.34, -105), grass)
	# Weathered stone paving overlays the old asphalt surface.
	var paving := material(Color(0.38, 0.35, 0.29))
	for tile in range(44):
		var tz := 8.0 - float(tile) * 6.0
		for tx in [-1.5, 0.0, 1.5]:
			var slab := box(world_root, Vector3(1.43, 0.10, 5.75), Vector3(tx, -0.045, tz), paving)
			slab.material_override = material(Color(randf_range(0.29, 0.40), randf_range(0.27, 0.37), randf_range(0.22, 0.32)))
	for i in range(42):
		var z := 8.0 - float(i) * 6.0
		box(world_root, Vector3(0.075, 0.025, 2.6), Vector3(-1.18, -0.055, z), line_mat)
		box(world_root, Vector3(0.075, 0.025, 2.6), Vector3(1.18, -0.055, z), line_mat)
	for side in [-1.0, 1.0]:
		for i in range(12):
			var segment := Node3D.new()
			segment.position = Vector3(side * 7.5, 0, -float(i) * 19.0 - 8.0)
			world_root.add_child(segment)
			make_building(segment, side)
			make_tree(segment, side)
			scenery.append(segment)

func make_building(parent: Node3D, side: float) -> void:
	var stone := material(Color(0.40, 0.37, 0.29))
	var dark_stone := material(Color(0.24, 0.23, 0.19))
	var moss := material(Color(0.18, 0.25, 0.15))
	var x := side * randf_range(2.8, 4.0)
	var h := randf_range(4.5, 8.0)
	for pillar_index in range(2):
		var px := x + side * float(pillar_index) * 1.8
		var shaft := CylinderMesh.new()
		shaft.top_radius = 0.34
		shaft.bottom_radius = 0.48
		shaft.height = h
		mesh_node(parent, shaft, Vector3(px, h * 0.5, -2.0), stone)
		var base := CylinderMesh.new()
		base.top_radius = 0.62
		base.bottom_radius = 0.66
		base.height = 0.32
		mesh_node(parent, base, Vector3(px, 0.16, -2.0), dark_stone)
		box(parent, Vector3(1.12, 0.28, 1.12), Vector3(px, h - 0.12, -2.0), dark_stone)
		for band in range(3):
			var ring := TorusMesh.new()
			ring.inner_radius = 0.34
			ring.outer_radius = 0.40
			mesh_node(parent, ring, Vector3(px, 0.7 + float(band) * 1.1, -2.0), moss if band == 1 else dark_stone)
	if randf() > 0.35:
		box(parent, Vector3(2.2, 0.42, 1.0), Vector3(x + side * 0.9, h, -2.0), stone)
	for rubble in range(3):
		var sz := Vector3(randf_range(0.5, 1.2), randf_range(0.25, 0.7), randf_range(0.5, 1.1))
		var block := box(parent, sz, Vector3(x + randf_range(-1.2, 1.2), sz.y * 0.5, randf_range(-5.0, 3.0)), dark_stone)
		block.rotation.y = randf_range(-0.5, 0.5)

func make_tree(parent: Node3D, side: float) -> void:
	var trunk := material(Color(0.28, 0.18, 0.12))
	var leaves := material([Color(0.08, 0.22, 0.11), Color(0.13, 0.29, 0.14), Color(0.20, 0.31, 0.12)][randi_range(0, 2)])
	var x := side * 3.7
	var z := randf_range(-5.0, 4.0)
	var stem := CylinderMesh.new()
	stem.top_radius = 0.16
	stem.bottom_radius = 0.23
	stem.height = 2.3
	mesh_node(parent, stem, Vector3(x, 1.15, z), trunk)
	var crown := SphereMesh.new()
	crown.radius = 1.15
	crown.height = 2.0
	mesh_node(parent, crown, Vector3(x, 3.0, z), leaves)

func make_player() -> void:
	player = Node3D.new()
	player.position = Vector3(0, 0, PLAYER_Z)
	add_child(player)
	var skin := material(Color(0.58, 0.37, 0.24))
	var shirt := material(Color(0.32, 0.25, 0.16))
	var pants := material(Color(0.12, 0.13, 0.12))
	var shoes := material(Color(0.34, 0.29, 0.21))
	var hair := material(Color(0.055, 0.045, 0.035))
	torso = Node3D.new()
	player.add_child(torso)
	capsule(torso, 0.34, 0.95, Vector3(0, 1.22, 0), shirt)
	sphere(torso, 0.27, Vector3(0, 1.98, 0), skin)
	sphere(torso, 0.28, Vector3(0, 2.15, -0.035), hair)
	box(torso, Vector3(0.36, 0.08, 0.36), Vector3(0, 1.94, -0.02), hair)
	left_leg = make_limb(player, Vector3(-0.19, 0.72, 0), pants, shoes, true)
	right_leg = make_limb(player, Vector3(0.19, 0.72, 0), pants, shoes, true)
	left_arm = make_arm(player, Vector3(-0.43, 1.48, 0), skin, shirt)
	right_arm = make_arm(player, Vector3(0.43, 1.48, 0), skin, shirt)

func make_limb(parent: Node3D, pos: Vector3, pants: Material, shoes: Material, leg: bool) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	capsule(pivot, 0.13, 0.72, Vector3(0, -0.23, 0), pants)
	box(pivot, Vector3(0.27, 0.13, 0.43), Vector3(0, -0.58, -0.1), shoes)
	return pivot

func make_arm(parent: Node3D, pos: Vector3, skin: Material, shirt: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	capsule(pivot, 0.105, 0.65, Vector3(0, -0.28, 0), shirt)
	sphere(pivot, 0.11, Vector3(0, -0.62, 0), skin)
	return pivot

func make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(24, 26)
	hud.add_theme_font_size_override("font_size", 25)
	hud.add_theme_color_override("font_color", Color.WHITE)
	hud.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud)
	pause_button = Button.new()
	pause_button.text = "Ⅱ"
	pause_button.position = Vector2(620, 24)
	pause_button.size = Vector2(72, 64)
	pause_button.pressed.connect(toggle_pause)
	layer.add_child(pause_button)
	status_label = Label.new()
	status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	status_label.position = Vector2(-260, -125)
	status_label.size = Vector2(520, 180)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 38)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(status_label)
	restart_button = Button.new()
	restart_button.text = "MAIN LAGI"
	restart_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	restart_button.position = Vector2(-110, 85)
	restart_button.size = Vector2(220, 68)
	restart_button.visible = false
	restart_button.pressed.connect(func(): get_tree().reload_current_scene())
	layer.add_child(restart_button)
	update_hud()

func spawn_object(kind: String, target_lane: int, z_pos: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(LANES[target_lane], 0, z_pos)
	add_child(root)
	var red := material(Color(0.82, 0.19, 0.13))
	var yellow := material(Color(1.0, 0.72, 0.08), 0.35, 0.25)
	var dark := material(Color(0.12, 0.16, 0.2), 0.3, 0.25)
	if kind == "coin":
		var torus := TorusMesh.new()
		torus.inner_radius = 0.22
		torus.outer_radius = 0.34
		var coin_mat := material(Color(1.0, 0.72, 0.05), 0.25, 0.55)
		mesh_node(root, torus, Vector3(0, 1.1, 0), coin_mat)
	elif kind == "barrier":
		box(root, Vector3(1.35, 0.82, 0.48), Vector3(0, 0.45, 0), red)
		box(root, Vector3(1.5, 0.12, 0.54), Vector3(0, 0.75, 0), yellow)
	elif kind == "overhead":
		box(root, Vector3(1.7, 0.22, 0.45), Vector3(0, 1.55, 0), yellow)
		box(root, Vector3(0.16, 1.45, 0.18), Vector3(-0.72, 0.78, 0), dark)
		box(root, Vector3(0.16, 1.45, 0.18), Vector3(0.72, 0.78, 0), dark)
	else:
		var car := Node3D.new()
		root.add_child(car)
		box(car, Vector3(1.65, 0.62, 2.45), Vector3(0, 0.72, 0), material(Color(0.12, 0.48, 0.72), 0.3, 0.25))
		box(car, Vector3(1.35, 0.55, 1.15), Vector3(0, 1.25, -0.15), material(Color(0.15, 0.25, 0.31), 0.22, 0.2))
		for sx in [-0.86, 0.86]:
			for sz in [-0.78, 0.78]:
				var wheel := CylinderMesh.new()
				wheel.top_radius = 0.24
				wheel.bottom_radius = 0.24
				wheel.height = 0.16
				var wh := mesh_node(car, wheel, Vector3(sx, 0.38, sz), dark)
				wh.rotation.z = PI / 2.0
	obstacles.append({"node": root, "kind": kind, "hit": false})

func spawn_pattern() -> void:
	var blocked_lane := randi_range(0, 2)
	var kinds := ["barrier", "overhead", "vehicle"]
	spawn_object(kinds[randi_range(0, kinds.size() - 1)], blocked_lane, -88.0)
	var coin_lane := (blocked_lane + randi_range(1, 2)) % 3
	for i in range(5):
		spawn_object("coin", coin_lane, -104.0 - float(i) * 2.8)

func _process(delta: float) -> void:
	if paused or ended:
		return
	distance += speed * delta
	speed = min(30.0, WORLD_SPEED + distance / 260.0)
	player.position.x = move_toward(player.position.x, LANES[lane], delta * 12.0)
	if jump_time > 0.0:
		jump_time = max(0.0, jump_time - delta)
		player.position.y = sin((1.0 - jump_time / 0.78) * PI) * 1.55
	else:
		player.position.y = 0.0
	if slide_time > 0.0:
		slide_time = max(0.0, slide_time - delta)
		torso.scale.y = 0.72
		torso.position.y = 0.82
	else:
		torso.scale.y = 1.0
		torso.position.y = 0.0
	var run_phase := distance * 0.55
	# Keep the stride animated during a slide; only shorten the body posture.
	if jump_time <= 0.0:
		left_leg.rotation.x = sin(run_phase) * (0.38 if slide_time > 0.0 else 0.62)
		right_leg.rotation.x = -sin(run_phase) * (0.38 if slide_time > 0.0 else 0.62)
		left_arm.rotation.x = -sin(run_phase) * 0.48
		right_arm.rotation.x = sin(run_phase) * 0.48
	else:
		left_leg.rotation.x = 0.0
		right_leg.rotation.x = 0.0
		left_arm.rotation.x = 0.0
		right_arm.rotation.x = 0.0
	spawn_clock -= delta
	if spawn_clock <= 0.0:
		spawn_pattern()
		spawn_clock = randf_range(1.15, 1.65)
	for item in obstacles:
		var obj: Node3D = item.node
		if not is_instance_valid(obj):
			continue
		obj.position.z += speed * delta
		if item.kind == "coin":
			obj.rotate_y(delta * 2.8)
		if not item.hit and abs(obj.position.z - PLAYER_Z) < 1.0 and abs(obj.position.x - player.position.x) < 0.92:
			item.hit = true
			match item.kind:
				"coin":
					coins += 1
					obj.queue_free()
				"barrier":
					if jump_time <= 0.0:
						game_over()
				"overhead":
					if slide_time <= 0.0:
						game_over()
				"vehicle":
					game_over()
		if obj.position.z > 13.0:
			obj.queue_free()
	obstacles = obstacles.filter(func(item): return is_instance_valid(item.node))
	for segment in scenery:
		if is_instance_valid(segment):
			segment.position.z += speed * delta
			if segment.position.z > 18.0:
				segment.position.z -= 228.0
	update_hud()

func update_hud() -> void:
	hud.text = "LARI NUSANTARA     %dm     ◉ %d" % [int(distance), coins]

func game_over() -> void:
	if ended:
		return
	ended = true
	status_label.text = "PERMAINAN SELESAI\nJarak: %d m   •   Koin: %d" % [int(distance), coins]
	restart_button.visible = true
	pause_button.visible = false

func toggle_pause() -> void:
	if ended:
		return
	paused = not paused
	status_label.text = "JEDA" if paused else ""
	pause_button.text = "▶" if paused else "Ⅱ"

func _input(event: InputEvent) -> void:
	if ended or paused:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_origin = event.position
		else:
			handle_swipe(event.position - touch_origin)
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_LEFT, KEY_A:
				lane = max(0, lane - 1)
			KEY_RIGHT, KEY_D:
				lane = min(2, lane + 1)
			KEY_UP, KEY_SPACE, KEY_W:
				if jump_time <= 0.0 and slide_time <= 0.0:
					jump_time = 0.78
			KEY_DOWN, KEY_S:
				if slide_time <= 0.0 and jump_time <= 0.0:
					slide_time = 0.72

func handle_swipe(delta: Vector2) -> void:
	if delta.length() < 32.0:
		return
	if abs(delta.x) > abs(delta.y):
		lane = clampi(lane + (1 if delta.x > 0.0 else -1), 0, 2)
	elif delta.y < 0.0 and jump_time <= 0.0 and slide_time <= 0.0:
		jump_time = 0.78
	elif delta.y > 0.0 and slide_time <= 0.0 and jump_time <= 0.0:
		slide_time = 0.72
