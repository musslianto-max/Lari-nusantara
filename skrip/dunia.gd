extends Node3D
# Kota dibangun dari peta asli Stasiun Surabaya Pasar Turi. Peta (c) OpenStreetMap contributors, ODbL

const PUTARAN = 90.0
const Sendi = preload("res://skrip/sendi.gd")

var jalur: Node3D
var kota: Node3D
var info = {}
var bahan_kota = {}
var orang = []
var pohon = []
var pejalan = []
var waktu = 0.0
var cache = {}


func model(nama):
	if not cache.has(nama):
		cache[nama] = load("res://model/" + nama + ".glb")
		var contoh = cache[nama].instantiate()
		_pasang_bahan(contoh)
		poles(contoh, nama.begins_with("warga"), nama == "jalur", nama.begins_with("kereta") or nama == "stasiun" or nama == "koin")
		contoh.free()
	return cache[nama].instantiate()


func siapkan():
	_langit()
	info = JSON.parse_string(FileAccess.get_file_as_string("res://model/kota.json"))
	jalur = model("jalur")
	add_child(jalur)
	_rapikan_jalur()
	kota = Node3D.new()
	add_child(kota)
	_kota()
	_cakrawala()
	for n in range(2):
		var s = -1.0 if n == 0 else 1.0
		var batas = info["kiri"] if n == 0 else info["kanan"]
		var banyak = int((batas[1] - batas[0]) / 9.0)
		for i in range(banyak):
			var p = _pasang("peron_%d_%d" % [n, i % 3], 0.0, batas[0] + 4.5 + i * 9.0, 0.0, 0.0, 110.0)
			_papan_arah(p)
		for i in range(9):
			var o = model("warga_%d" % ((i * 5 + n * 2) % 6))
			add_child(o)
			o.position = Vector3(s * (5.0 if i % 4 == 0 else randf_range(5.1, 8.2)), 1.02, 3.0 - i * 6.0 + randf_range(-1.6, 1.6))
			o.rotation.y = s * PI / 2.0 + randf_range(-0.8, 0.8)
			var u = randf_range(1.0, 1.09)
			o.scale = Vector3(u, u, u)
			_berdiri(o)
			orang.append({"n": o, "s": s, "x": o.position.x})
	for p in info["pohon"]:
		var n = _pasang(p[2], p[0], p[1], randf() * TAU, -0.1, 150.0)
		var u = p[3] * (1.7 if p[2] == "nyiur" else 1.0)
		n.scale = Vector3(u, u, u)
		# dasar batang: nyiur 2,5 m di bawah pusat modelnya
		n.position.y = 2.5 * u - 0.15 if p[2] == "nyiur" else -0.1
		pohon.append([n, randf() * TAU])
	for p in info["parkir"]:
		_pasang("kereta_%d" % (randi() % 3), p[0], p[1], -p[2], 0.0, 170.0)
	for i in range(6):
		var s = 1.0 if i % 2 == 0 else -1.0
		var w = model("warga_%d" % i)
		add_child(w)
		w.position = Vector3(s * randf_range(5.2, 5.7), 1.02, 4.0 - i * 14.0)
		var arah = -1.0 if i % 3 == 0 else 1.0
		if arah > 0.0:
			w.rotation.y = PI
		pejalan.append({"n": w, "s_": s, "v": arah * randf_range(0.9, 1.5), "f": randf() * 6.0, "s": sendi(w)})


# Model buatan alat peta memakai nama bahan "kota_*"; isinya dipasang di sini
func _pasang_bahan(n):
	for m in n.find_children("*", "MeshInstance3D", true, false):
		for i in range(m.mesh.get_surface_count()):
			var b = m.mesh.surface_get_material(i)
			if b != null and b.resource_name.begins_with("kota_"):
				var nama = b.resource_name.substr(5)
				if not bahan_kota.has(nama):
					bahan_kota[nama] = _bahan_kota(nama)
				m.mesh.surface_set_material(i, bahan_kota[nama])


# Benda tetap di peta: x ke kanan rel, s meter sepanjang rel asli
func _pasang(nama, x, s, putar, y, jauh):
	var n = model(nama)
	kota.add_child(n)
	n.position = Vector3(x, y, -s)
	n.rotation.y = putar
	for m in n.find_children("*", "GeometryInstance3D", true, false):
		m.visibility_range_end = jauh
	return n


# Peron, tanah, dan kabel listrik bawaan diganti: lintas Pasar Turi memakai kereta diesel
func _rapikan_jalur():
	for m in jalur.find_children("*", "MeshInstance3D", true, false):
		var k = m.mesh.get_aabb()
		var bahan = m.mesh.surface_get_material(0)
		if bahan != null and bahan.resource_name in ["m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8", "m9", "m10", "m11", "m15"]:
			m.visible = false
		elif k.size.x < 0.05 and k.size.y < 0.05:
			m.visible = false


func _papan_arah(n):
	for m in n.find_children("*", "MeshInstance3D", true, false):
		for i in range(m.mesh.get_surface_count()):
			var b = m.mesh.surface_get_material(i)
			if b is BaseMaterial3D and b.albedo_texture != null and b.albedo_texture.resource_path.ends_with("_4.png"):
				b.albedo_texture = load("res://tekstur/kota_arah.png")


func _kota():
	var n = load("res://model/kota.glb").instantiate()
	kota.add_child(n)
	var bahan = bahan_kota
	for m in n.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 290.0
		for i in range(m.mesh.get_surface_count()):
			var nama = m.mesh.surface_get_material(i).resource_name
			if not bahan.has(nama):
				bahan[nama] = _bahan_kota(nama)
			m.mesh.surface_set_material(i, bahan[nama])


# Kota jauh yang berkabut, supaya ujung peta tidak tampak kosong
func _cakrawala():
	var b = StandardMaterial3D.new()
	b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.albedo_texture = load("res://tekstur/kota_cakrawala.png")
	b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b.disable_fog = true
	b.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in range(3):
		var m = MeshInstance3D.new()
		var q = QuadMesh.new()
		q.size = Vector2(300.0, 34.0)
		m.mesh = q
		m.material_override = b
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		var a = (i - 1) * 0.95
		m.position = Vector3(sin(a) * 275.0, 9.0, -cos(a) * 275.0)
		m.rotation.y = -a


func _bahan_kota(nama):
	var b = StandardMaterial3D.new()
	b.vertex_color_use_as_albedo = true
	b.vertex_color_is_srgb = true
	b.roughness = 0.9
	b.metallic_specular = 0.35
	b.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var t = "res://tekstur/kota_" + nama + ".png"
	if ResourceLoader.exists(t):
		b.albedo_texture = load(t)
	t = "res://tekstur/kota_" + nama + "_n.png"
	if ResourceLoader.exists(t):
		b.normal_enabled = true
		b.normal_texture = load(t)
	if nama == "air":
		b.roughness = 0.08
		b.metallic_specular = 0.6
	elif nama == "baja":
		b.metallic = 0.85
		b.roughness = 0.35
	elif nama == "seng":
		b.metallic = 0.25
		b.roughness = 0.6
	elif nama == "warna":
		b.roughness = 0.65
	elif nama == "kereta":
		b.roughness = 0.38
		b.metallic = 0.12
	elif nama.begins_with("daun"):
		b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		b.alpha_scissor_threshold = 0.35
		b.cull_mode = BaseMaterial3D.CULL_DISABLED
		b.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		b.backlight_enabled = true
		b.backlight = Color(0.16, 0.22, 0.06)
	return b


# Apakah ada peron di sisi ini pada titik s
func _ada_peron(sisi, s):
	var b = info["kiri"] if sisi < 0.0 else info["kanan"]
	return s > b[0] + 1.0 and s < b[1] - 1.0


# Penumpang menunggu: tiap orang berdiri dengan sikap berbeda
func _berdiri(o):
	var a = sendi(o)
	var g = randi() % 4
	a["badanatas"].rotation = Vector3(-0.04, randf_range(-0.15, 0.15), 0.0)
	a["kepala"].rotation = Vector3(randf_range(-0.3, 0.05), randf_range(-0.5, 0.5), 0.0)
	a["kakiL"].rotation = Vector3(randf_range(0.0, 0.12), 0.0, -0.05)
	a["kakiR"].rotation = Vector3(randf_range(-0.1, 0.0), 0.0, 0.05)
	a["tanganL"].rotation = Vector3(0.05, 0.0, -0.06)
	a["tanganR"].rotation = Vector3(0.05, 0.0, 0.06)
	a["sikuL"].rotation = Vector3(0.2, 0.0, 0.0)
	a["sikuR"].rotation = Vector3(0.2, 0.0, 0.0)
	if g == 0:
		# melihat ponsel
		a["tanganR"].rotation = Vector3(0.55, 0.0, 0.05)
		a["sikuR"].rotation = Vector3(1.75, 0.0, -0.35)
		a["kepala"].rotation = Vector3(-0.42, 0.1, 0.0)
	elif g == 1:
		# memegang tali tas
		a["tanganL"].rotation = Vector3(0.35, 0.0, -0.12)
		a["sikuL"].rotation = Vector3(2.1, 0.0, 0.5)


# Ambil sendi tubuh berdasarkan nama
static func sendi(n):
	var d = {}
	var badan = n.find_child("badan", true, false)
	badan.rotation_order = EULER_ORDER_XYZ
	d["badan"] = badan
	var k = n.find_children("*", "Skeleton3D", true, false)[0]
	for i in range(k.get_bone_count()):
		d[k.get_bone_name(i)] = Sendi.new().pasang(k, i)
	return d


func _langit():
	var bahan = PanoramaSkyMaterial.new()
	bahan.panorama = load("res://tekstur/langit.png")
	var langit = Sky.new()
	langit.sky_material = bahan
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = langit
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.55
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 0.72
	e.tonemap_white = 6.0
	e.glow_enabled = true
	e.glow_intensity = 0.5
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.4
	e.fog_enabled = true
	e.fog_light_color = Color(0.55, 0.66, 0.76)
	e.fog_density = 0.0036
	e.fog_sky_affect = 0.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.06
	e.adjustment_saturation = 1.05
	var kuat = RenderingServer.has_method("get_current_rendering_method") and RenderingServer.call("get_current_rendering_method") == "forward_plus"
	if kuat:
		e.ssao_enabled = true
		e.ssao_radius = 0.8
		e.ssao_intensity = 2.0
		e.ssr_enabled = true
	var we = WorldEnvironment.new()
	we.environment = e
	add_child(we)
	var m = DirectionalLight3D.new()
	add_child(m)
	m.look_at_from_position(Vector3(-34.0, 50.0, 26.0), Vector3.ZERO, Vector3.UP)
	m.light_color = Color(1.0, 0.94, 0.84)
	m.light_energy = 1.25
	m.shadow_enabled = true
	m.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if kuat else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	m.directional_shadow_max_distance = 70.0 if kuat else 48.0
	m.light_angular_distance = 0.6


# Bahan dilengkapi sekali: warna titik, lalu noda dan aus untuk benda selain orang
static func poles(n, orang, bersih = false, tipis = false):
	if n is MeshInstance3D and n.mesh is ArrayMesh:
		for i in range(n.mesh.get_surface_count()):
			var b = n.mesh.surface_get_material(i)
			if b == null:
				continue
			if n.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR:
				b.vertex_color_use_as_albedo = true
			if orang or bersih or b.resource_name == "" or b.detail_enabled or b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			b.detail_enabled = true
			b.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			b.detail_albedo = load("res://tekstur/noda_tipis.png" if tipis else "res://tekstur/noda.png")
			b.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
			b.uv2_triplanar = true
			b.uv2_scale = Vector3(0.45, 0.45, 0.45)
			if tipis and b.metallic < 0.5 and b.albedo_texture == null:
				b.roughness = minf(b.roughness, 0.32)
				b.metallic = maxf(b.metallic, 0.25)
	for c in n.get_children():
		poles(c, orang, bersih, tipis)


func perbarui(dt, langkah, jarak):
	waktu += dt
	var di = info["awal"] + jarak
	jalur.position.z = fmod(jarak, 12.0)
	kota.position.z = di
	for o in orang:
		var n = o["n"]
		n.position.z += langkah
		if n.position.z > 8.0:
			n.position.z -= 54.0
		n.visible = _ada_peron(o["s"], di - n.position.z)
	var angin = 1.0 + sin(waktu * 0.7) * 0.5 + sin(waktu * 2.3) * 0.3
	for p in pohon:
		if absf(p[0].position.z + di) > 70.0:
			continue
		p[0].rotation.z = sin(waktu * 1.8 + p[1]) * 0.03 * angin
		p[0].rotation.x = sin(waktu * 1.4 + p[1] * 2.0) * 0.02 * angin
	for w in pejalan:
		var n = w["n"]
		n.position.z += langkah + w["v"] * dt
		if n.position.z > 9.0:
			n.position.z -= PUTARAN
		elif n.position.z < -84.0:
			n.position.z += PUTARAN
		n.visible = _ada_peron(w["s_"], di - n.position.z)
		var f = w["f"] + waktu * absf(w["v"]) * 4.2
		var s = sin(f) * 0.48
		var a = w["s"]
		a["kakiL"].rotation.x = s
		a["kakiR"].rotation.x = -s
		a["tanganL"].rotation.x = -s * 0.8
		a["tanganR"].rotation.x = s * 0.8
		a["lututL"].rotation.x = -0.08 - maxf(0.0, cos(f)) * 0.8
		a["lututR"].rotation.x = -0.08 - maxf(0.0, -cos(f)) * 0.8
		a["sikuL"].rotation.x = 0.3
		a["sikuR"].rotation.x = 0.3
