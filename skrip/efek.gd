extends Node3D
# Semburan jet, debu, percikan, petir, dan aura Gatotkaca

var asap: CPUParticles3D
var bara: CPUParticles3D
var debu: CPUParticles3D
var ledak: CPUParticles3D
var emas: CPUParticles3D
var petir = []
var lampu: OmniLight3D
var api = []
var kejut: MeshInstance3D
var kepul = []
var cipratan = []
var giliran = 0
var gelombang = 0.0


func bahan(tekstur, warna, tambah, papan = true):
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = load("res://tekstur/" + tekstur + ".png")
	m.albedo_color = warna
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	if papan:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	if tambah:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


func _partikel(jumlah, umur, m, ukuran, sekali = false):
	var p = CPUParticles3D.new()
	var q = QuadMesh.new()
	q.size = Vector2(ukuran, ukuran)
	q.material = m
	p.mesh = q
	p.amount = jumlah
	p.lifetime = umur
	p.local_coords = false
	p.one_shot = sekali
	p.explosiveness = 0.95 if sekali else 0.0
	p.emitting = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.12
	var g = Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = g
	add_child(p)
	return p


func siapkan():
	asap = _partikel(70, 0.7, bahan("asap", Color(0.30, 0.27, 0.27, 0.30), false), 1.0)
	asap.direction = Vector3(0, -0.25, 1)
	asap.spread = 8.0
	asap.initial_velocity_min = 9.0
	asap.initial_velocity_max = 14.0
	asap.gravity = Vector3(0, 0.4, 0)
	asap.scale_amount_min = 0.5
	asap.scale_amount_max = 1.4
	bara = _partikel(40, 0.35, bahan("pendar", Color(1.6, 0.8, 0.25, 1.0), true), 0.06)
	bara.direction = Vector3(0, -0.2, 1)
	bara.spread = 14.0
	bara.initial_velocity_min = 8.0
	bara.initial_velocity_max = 16.0
	debu = _partikel(36, 0.5, bahan("asap", Color(0.17, 0.15, 0.13, 0.45), false), 0.7)
	debu.direction = Vector3(0, 0.3, 1)
	debu.spread = 40.0
	debu.initial_velocity_min = 2.0
	debu.initial_velocity_max = 6.0
	debu.gravity = Vector3(0, 0.6, 0)
	ledak = _partikel(46, 0.7, bahan("pendar", Color(1.6, 1.1, 0.4, 1.0), true), 0.1, true)
	ledak.direction = Vector3(0, 1, 0)
	ledak.spread = 180.0
	ledak.initial_velocity_min = 3.0
	ledak.initial_velocity_max = 9.0
	emas = _partikel(60, 0.6, bahan("pendar", Color(1.5, 1.05, 0.35, 1.0), true), 0.07)
	emas.emission_sphere_radius = 0.4
	emas.direction = Vector3(0, 0, 1)
	emas.spread = 12.0
	emas.initial_velocity_min = 5.0
	emas.initial_velocity_max = 12.0
	emas.gravity = Vector3.ZERO
	for i in range(4):
		var o = MeshInstance3D.new()
		var q = QuadMesh.new()
		q.size = Vector2(1, 1)
		var m = bahan("petir_%d" % i, Color(2.6, 2.2, 1.4, 1.0), true)
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		q.material = m
		o.mesh = q
		o.visible = false
		add_child(o)
		petir.append(o)
	lampu = OmniLight3D.new()
	lampu.omni_range = 9.0
	lampu.light_energy = 0.0
	lampu.light_color = Color(1.0, 0.72, 0.35)
	add_child(lampu)
	for i in range(3):
		var d = _partikel(7, 0.55, bahan("asap", Color(0.20, 0.17, 0.14, 0.34), false), 0.42, true)
		d.direction = Vector3(0.0, 0.5, 1.0)
		d.spread = 28.0
		d.gravity = Vector3(0.0, 0.5, 0.0)
		kepul.append(d)
		var a = _partikel(16, 0.38, bahan("pendar", Color(0.30, 0.34, 0.40, 0.8), true), 0.05, true)
		a.direction = Vector3(0.0, 1.0, 0.9)
		a.spread = 48.0
		a.gravity = Vector3(0.0, -9.0, 0.0)
		cipratan.append(a)
	kejut = MeshInstance3D.new()
	var k = PlaneMesh.new()
	k.size = Vector2(1, 1)
	k.material = bahan("kejut", Color(2.0, 1.5, 0.8, 1.0), true, false)
	kejut.mesh = k
	kejut.visible = false
	add_child(kejut)


# Kerucut api yang dipasang di mulut jet
func pasang_api(induk):
	for x in [-0.21, 0.21]:
		for lapis in [["inti", 0.15, 0.02, 1.0, Color(1.5, 1.7, 2.2, 1.0)], ["api", 0.25, 0.03, 1.5, Color(1.3, 0.62, 0.2, 0.9)], ["api", 0.31, 0.05, 2.1, Color(0.7, 0.24, 0.06, 0.6)]]:
			var poros = Node3D.new()
			poros.position = Vector3(x, -0.5, 0)
			induk.add_child(poros)
			var o = MeshInstance3D.new()
			var c = CylinderMesh.new()
			c.top_radius = lapis[1] * 0.5
			c.bottom_radius = lapis[2]
			c.height = 1.0
			c.radial_segments = 16
			c.cap_top = false
			c.cap_bottom = false
			var m = bahan("pendar", lapis[4], true, false)
			m.albedo_texture = _gradasi()
			c.material = m
			o.mesh = c
			o.position = Vector3(0, -0.5, 0)
			o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			poros.add_child(o)
			api.append([poros, lapis[3]])


func _gradasi():
	var g = Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t = GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 0.5)
	return t


# Tiap tapak: kepulan debu saat kering, cipratan saat basah
func langkah(pos, laju, basah):
	giliran = (giliran + 1) % 3
	var p = cipratan[giliran] if basah > 0.35 else kepul[giliran]
	p.position = pos
	p.initial_velocity_min = laju * (0.35 if basah > 0.35 else 0.55)
	p.initial_velocity_max = laju * (0.65 if basah > 0.35 else 0.80)
	p.restart()
	p.emitting = true


func ledakan(pos):
	ledak.position = pos
	ledak.restart()
	ledak.emitting = true


func gelombang_kejut(pos):
	gelombang = 1.0
	kejut.position = Vector3(pos.x, pos.y + 0.12, 0.0)


func perbarui(dt, pusat, mulut, tenaga, gatot, meluncur):
	asap.position = mulut
	bara.position = mulut
	asap.emitting = tenaga > 0.2
	bara.emitting = tenaga > 0.2
	for a in api:
		a[0].visible = tenaga > 0.02
		var u = maxf(0.02, a[1] * tenaga * randf_range(0.85, 1.15))
		a[0].scale = Vector3(randf_range(0.9, 1.1), u, randf_range(0.9, 1.1))
	debu.position = Vector3(pusat.x, pusat.y - 0.9, 0.2)
	debu.emitting = meluncur
	emas.position = pusat
	emas.emitting = gatot
	for o in petir:
		if not gatot:
			o.visible = false
		elif randf() < 0.16:
			o.visible = randf() < 0.55
			var u = randf_range(0.7, 1.5)
			o.scale = Vector3(u, u, u)
			var sisi = 1.0 if randf() < 0.5 else -1.0
			o.position = pusat + Vector3(sisi * randf_range(0.5, 1.0), randf_range(-0.5, 0.8), randf_range(-0.8, 0.3))
	lampu.position = pusat + Vector3(0, 0.2, 0.7)
	var terang = 0.0
	if gatot:
		terang = randf_range(0.8, 1.6)
	elif tenaga > 0.02:
		terang = randf_range(1.0, 1.5) * tenaga
	lampu.light_energy = lerpf(lampu.light_energy, terang, 0.4)
	kejut.visible = gelombang > 0.0
	if gelombang > 0.0:
		gelombang -= dt * 2.0
		var u = 1.0 + (1.0 - gelombang) * 11.0
		kejut.scale = Vector3(u, 1.0, u)
		kejut.transparency = clampf(1.0 - gelombang, 0.0, 1.0)
