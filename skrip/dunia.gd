extends Node3D
# Stasiun, peron, langit, dan cahaya. Pemandangan bergerak lalu diputar ulang tiap 90 m

const PUTARAN = 90.0
const Sendi = preload("res://skrip/sendi.gd")

var jalur: Node3D
var pemandangan = []
var pohon = []
var pejalan = []
var gedung: Node3D
var nomor_stasiun = 0
var waktu = 0.0
var cache = {}


func model(nama):
	if not cache.has(nama):
		cache[nama] = load("res://model/" + nama + ".glb")
		var contoh = cache[nama].instantiate()
		poles(contoh, nama.begins_with("warga"), nama == "jalur" or nama == "latar", nama.begins_with("kereta") or nama == "stasiun" or nama == "koin")
		contoh.free()
	return cache[nama].instantiate()


func taruh(nama, x, z, putar = 0.0, y = 0.0):
	var n = model(nama)
	add_child(n)
	n.position = Vector3(x, y, z)
	n.rotation.y = putar
	pemandangan.append(n)
	return n


func siapkan():
	_langit()
	jalur = model("jalur")
	add_child(jalur)
	var latar = model("latar")
	add_child(latar)
	for n in range(2):
		var s = -1.0 if n == 0 else 1.0
		for i in range(6):
			taruh("peron_%d_%d" % [n, i % 3], 0.0, 6.0 - i * 9.0)
			taruh("ruko_%d" % ((i + n * 2) % 4), s * 15.4, 6.0 - i * 9.0, -s * PI / 2.0)
		for i in range(4):
			taruh("kereta_%d" % (i % 3), s * 10.95, 3.0 - i * 13.6)
		for i in range(10):
			taruh("semak", s * 10.6, 4.0 - i * 9.0)
		for i in range(11, 18):
			var z = 6.0 - i * 5.0
			var k = i % 6
			if k == 0 or k == 3:
				taruh("rumah_%d" % (i % 3), s * 12.9, z, -s * PI / 2.0)
			elif k == 4:
				taruh("bendera", s * 10.9, z)
			else:
				var p = taruh("pohon" if k == 2 else "nyiur", s * 11.0, z, randf() * TAU)
				pohon.append([p, randf() * TAU])
		for i in range(10):
			var o = taruh("warga_%d" % ((i * 5 + n * 2) % 6), s * (5.0 if i % 4 == 0 else randf_range(5.1, 8.2)), 5.0 - i * 5.4 + randf_range(-1.6, 1.6), s * PI / 2.0 + randf_range(-0.8, 0.8), 1.02)
			var u = randf_range(1.0, 1.09)
			o.scale = Vector3(u, u, u)
			_berdiri(o)
	gedung = taruh("stasiun", 0.0, -62.0)
	_nama_stasiun()
	taruh("gawang", 0.0, -50.0)
	taruh("gawang", 0.0, -76.0)
	for i in range(6):
		var s = 1.0 if i % 2 == 0 else -1.0
		var w = model("warga_%d" % i)
		add_child(w)
		w.position = Vector3(s * randf_range(5.2, 5.7), 1.02, 4.0 - i * 14.0)
		var arah = -1.0 if i % 3 == 0 else 1.0
		if arah > 0.0:
			w.rotation.y = PI
		pejalan.append({"n": w, "v": arah * randf_range(0.9, 1.5), "f": randf() * 6.0, "s": sendi(w)})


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
	e.fog_density = 0.0022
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
			if orang or bersih or b.detail_enabled or b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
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


func _nama_stasiun():
	for i in range(5):
		var h = gedung.find_child("huruf%d" % i, true, false)
		if h != null:
			h.visible = i == nomor_stasiun


func perbarui(dt, langkah, jarak):
	waktu += dt
	jalur.position.z = fmod(jarak, 12.0)
	for n in pemandangan:
		n.position.z += langkah
		if n.position.z > 11.0:
			n.position.z -= PUTARAN
			if n == gedung:
				nomor_stasiun = (nomor_stasiun + 1) % 5
				_nama_stasiun()
	var angin = 1.0 + sin(waktu * 0.7) * 0.5 + sin(waktu * 2.3) * 0.3
	for p in pohon:
		p[0].rotation.z = sin(waktu * 1.8 + p[1]) * 0.03 * angin
		p[0].rotation.x = sin(waktu * 1.4 + p[1] * 2.0) * 0.02 * angin
	for w in pejalan:
		var n = w["n"]
		n.position.z += langkah + w["v"] * dt
		if n.position.z > 9.0:
			n.position.z -= PUTARAN
		elif n.position.z < -84.0:
			n.position.z += PUTARAN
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
