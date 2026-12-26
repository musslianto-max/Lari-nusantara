extends Node3D
# Kota dibangun dari peta asli Stasiun Surabaya Pasar Turi. Peta (c) OpenStreetMap contributors, ODbL

const PUTARAN = 90.0
const Sendi = preload("res://skrip/sendi.gd")
const Halang = preload("res://skrip/halang.gd")

# benda permainan diberi pijar tipis supaya tetap terbaca di malam hari
const PIJAR = {"koin": 0.55, "jetpack": 0.30, "finish": 0.8, "troli": 0.16, "barikade": 0.22, "portal": 0.22}

var jalur: Node3D
var kota: Node3D
var info = {}
var bahan_kota = {}
var orang = []
var pohon = []
var pejalan = []
var waktu = 0.0
var cache = {}
var celah: MeshInstance3D
var kamera_film: CanvasLayer
var film: ColorRect
var laju_film = 0.0
var surya: DirectionalLight3D
var lampu_jalan = [[], []]
var kolam = []
var sorot = []
var tinggi_mutu = true
var kisi: Image
var mata = 1.0
var lingkungan: Environment


func model(nama):
	if not cache.has(nama):
		cache[nama] = load("res://model/" + nama + ".glb")
		var contoh = cache[nama].instantiate()
		_pasang_bahan(contoh)
		poles(contoh, nama.begins_with("warga"), nama == "jalur", nama.begins_with("kereta") or nama == "koin", PIJAR.get(nama, 0.0))
		contoh.free()
	return cache[nama].instantiate()


func siapkan():
	kisi = load("res://tekstur/gi_semua.png").get_image()
	if kisi.is_compressed():
		kisi.decompress()
	_langit()
	_efek_layar()
	info = JSON.parse_string(FileAccess.get_file_as_string("res://model/kota.json"))
	jalur = model("jalur")
	add_child(jalur)
	_rapikan_jalur()
	kota = Node3D.new()
	add_child(kota)
	_kota()
	_cakrawala()
	_lampu()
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
		# bayangan rel dan bantalan sudah ditangani bayangan sentuh
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var k = m.mesh.get_aabb()
		var bahan = m.mesh.surface_get_material(0)
		if bahan != null and bahan.resource_name in ["m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8", "m9", "m10", "m11", "m15"]:
			m.visible = false
		elif k.size.x < 0.05 and k.size.y < 0.05:
			m.visible = false
		elif bahan != null and bahan.resource_name == "m0":
			m.material_override = bahan_nyata("kerikil", "nyata_kerikil", {"ukuran": 0.44, "kedalaman": 1.7, "terang": 0.60})
		elif bahan != null and bahan.resource_name == "m12":
			m.material_override = bahan_nyata("beton", "nyata_beton", {"ukuran": 0.7, "kedalaman": 1.2, "terang": 1.0})
		elif bahan != null and bahan.resource_name == "m13":
			bahan.set_shader_parameter("rona", Color(0.40, 0.29, 0.22))
			bahan.set_shader_parameter("logam", 0.1)
			bahan.set_shader_parameter("noda", 0.8)
		elif bahan != null and bahan.resource_name == "m14":
			bahan.set_shader_parameter("rona", Color(0.62, 0.62, 0.61))
			bahan.set_shader_parameter("logam", 0.8)
			bahan.set_shader_parameter("kasar", 0.27)
			bahan.set_shader_parameter("noda", 0.0)


func _papan_arah(n):
	for m in n.find_children("*", "MeshInstance3D", true, false):
		for i in range(m.mesh.get_surface_count()):
			var b = m.mesh.surface_get_material(i)
			var t = b.get_shader_parameter("warna") if b is ShaderMaterial else null
			if t != null and t.resource_path.ends_with("_4.png"):
				b.set_shader_parameter("warna", load("res://tekstur/kota_arah.png"))
				b.set_shader_parameter("pijar", 1.4)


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


# Pendar semua lampu: satu gambar untuk seluruh lampu sejenis
func _halo(titik, ukuran, warna, kedip = 0.0):
	var q = QuadMesh.new()
	q.size = Vector2(2.0, 2.0)
	var b = ShaderMaterial.new()
	b.shader = load("res://shader/halo.gdshader")
	b.set_shader_parameter("kedip", kedip)
	q.material = b
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = q
	mm.instance_count = titik.size()
	for i in range(titik.size()):
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(ukuran, ukuran, ukuran)), titik[i]))
		mm.set_instance_color(i, warna)
	var m = MultiMeshInstance3D.new()
	m.multimesh = mm
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-60, -5, -1400), Vector3(120, 30, 1450)) if titik.size() > 4 else AABB(Vector3(-3, -3, -12), Vector3(6, 8, 24))
	return m


# Empat lampu jalan terdekat adalah lampu sungguhan dengan bayangan langsung
func _siapkan_kolam():
	for i in range(4):
		var l = SpotLight3D.new()
		l.rotation.x = -PI / 2.0
		l.spot_range = 24.0
		l.spot_angle = 71.0
		l.spot_angle_attenuation = 0.55
		l.spot_attenuation = 1.55
		l.shadow_enabled = true
		l.shadow_blur = 1.7
		l.shadow_bias = 0.10
		l.shadow_normal_bias = 2.4
		l.light_size = 0.12
		l.visible = false
		kota.add_child(l)
		kolam.append(l)


func _lampu_nyata(s):
	var pakai = [0.0, 0.0, 0.0, 0.0]
	if tinggi_mutu:
		for sisi in range(2):
			var daftar = lampu_jalan[sisi]
			for i in range(daftar.size()):
				var q = daftar[i]
				# rumus pudarnya sama dengan bagian_nyata() di shader, supaya terangnya bersambung
				var w = 1.0 - smoothstep(14.0, 24.0, absf(q[2] - s - 5.0))
				var n = sisi * 2 + i % 2
				if w <= pakai[n]:
					continue
				pakai[n] = w
				var l = kolam[n]
				l.position = Vector3(q[0], q[1] - 0.05, -q[2])
				l.light_color = Color(0.905, 0.955, 1.0) if q[3] == 1 else Color(1.0, 0.797, 0.529)
				l.light_energy = (52.0 if q[3] == 1 else 60.0) * w
	for i in range(4):
		kolam[i].visible = pakai[i] > 0.004


# Sorot lokomotif: hanya dua yang terdekat yang diberi bayangan, sisanya cahaya saja
func _atur_sorot():
	var hidup = []
	for l in sorot:
		if is_instance_valid(l) and not l.is_queued_for_deletion():
			hidup.append(l)
	sorot = hidup
	hidup = hidup.filter(func(l): return l.global_position.z < 4.0)
	hidup.sort_custom(func(a, b): return a.global_position.z > b.global_position.z)
	for i in range(hidup.size()):
		hidup[i].shadow_enabled = tinggi_mutu and i < 2


# Berkas cahaya di bawah lampu; semuanya satu perintah gambar per jenis
func _berkas(daftar, jari, tinggi, atas, kuat):
	var c = CylinderMesh.new()
	c.top_radius = atas
	c.bottom_radius = jari
	c.height = tinggi
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 20
	c.rings = 1
	c.material = _bahan_berkas(kuat)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = c
	mm.instance_count = daftar.size()
	for i in range(daftar.size()):
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, daftar[i][0] - Vector3(0.0, tinggi * 0.5, 0.0)))
		mm.set_instance_color(i, daftar[i][1])
	var m = MultiMeshInstance3D.new()
	m.multimesh = mm
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-60, -5, -1400), Vector3(120, 30, 1450))
	kota.add_child(m)


func _bahan_berkas(kuat):
	var b = ShaderMaterial.new()
	b.shader = load("res://shader/kerucut.gdshader")
	b.set_shader_parameter("derau", load("res://tekstur/nyata_derau.png"))
	b.set_shader_parameter("kuat", kuat)
	return b


func _lampu():
	_siapkan_kolam()
	var berkas = []
	for l in info["jalan"]:
		berkas.append([Vector3(l[0], l[1], -l[2]), Color(0.62, 0.78, 1.0) if l[3] == 1 else Color(1.0, 0.56, 0.22)])
	_berkas(berkas, 3.6, 6.7, 0.14, 1.0)
	var kuning = []
	var putih = []
	for l in info["jalan"]:
		# lampu di balik peron tidak mencapai rel, cukup dari hasil hitungan
		if absf(l[0]) < 9.0:
			lampu_jalan[0 if l[0] < 0.0 else 1].append(l)
		(putih if l[3] == 1 else kuning).append(Vector3(l[0], l[1], -l[2]))
	kota.add_child(_halo(kuning, 1.9, Color(1.0, 0.52, 0.17)))
	if putih.size() > 0:
		kota.add_child(_halo(putih, 1.9, Color(0.62, 0.78, 1.0)))
	var teras = []
	for l in info["teras"]:
		teras.append(Vector3(l[0], l[1], -l[2]))
	kota.add_child(_halo(teras, 0.55, Color(0.9, 0.55, 0.25)))
	var peron = []
	for n in range(2):
		var batas = info["kiri"] if n == 0 else info["kanan"]
		for i in range(int((batas[1] - batas[0]) / 9.0)):
			for z in [-2.2, 2.0]:
				peron.append(Vector3(-5.0 if n == 0 else 5.0, 5.26, -(batas[0] + 4.5 + i * 9.0) + z))
	kota.add_child(_halo(peron, 0.75, Color(0.62, 0.70, 0.78)))
	var sinar = []
	for p in peron:
		sinar.append([p, Color(0.70, 0.80, 0.90)])
	_berkas(sinar, 1.7, 4.1, 0.30, 0.55)


# Tandai benda bergerak: sorot kereta dan senter hanya membayangi yang bertanda ini
static func bergerak(n):
	for m in n.find_children("*", "VisualInstance3D", true, false):
		m.layers |= 2


# Lampu untuk rintangan: sorot lokomotif dan lampu peringatan berkedip
func nyalakan(n, nama):
	if nama == "kereta_0":
		n.add_child(_halo([Vector3(-0.13, 2.52, 6.5), Vector3(0.13, 2.52, 6.5)], 0.9, Color(1.0, 0.86, 0.62)))
		n.add_child(_halo([Vector3(-0.83, 1.16, 6.75), Vector3(0.72, 1.16, 6.75)], 0.45, Color(1.0, 0.86, 0.62)))
		var c = CylinderMesh.new()
		c.top_radius = 0.16
		c.bottom_radius = 2.3
		c.height = 15.0
		c.cap_top = false
		c.cap_bottom = false
		c.radial_segments = 20
		c.rings = 1
		c.material = _bahan_berkas(1.5)
		var k = MeshInstance3D.new()
		k.mesh = c
		k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k.position = Vector3(0.0, 2.52 - 1.35, 6.55 + 7.4)
		k.rotation.x = -PI / 2.0 + 0.18
		n.add_child(k)
		var l = SpotLight3D.new()
		n.add_child(l)
		l.position = Vector3(0.0, 2.4, 6.9)
		l.rotation = Vector3(-0.22, PI, 0.0)
		l.light_color = Color(1.0, 0.88, 0.68)
		l.light_energy = 7.0
		l.spot_range = 24.0
		l.spot_angle = 27.0
		l.spot_attenuation = 1.1
		l.shadow_blur = 1.5
		l.shadow_bias = 0.09
		l.shadow_normal_bias = 2.0
		l.light_size = 0.1
		l.shadow_caster_mask = 2
		sorot.append(l)
	elif nama == "kereta_1" or nama == "kereta_2":
		# lampu ekor merah
		n.add_child(_halo([Vector3(-0.9, 1.02, 6.75), Vector3(0.9, 1.02, 6.75)], 0.6, Color(1.0, 0.06, 0.03)))
	elif nama == "barikade" or nama == "portal":
		var t = [Vector3(0.70, 1.08, 0.12)] if nama == "barikade" else [Vector3(-1.0, 2.06, 0.14), Vector3(1.0, 2.06, 0.14)]
		n.add_child(_halo(t, 0.62, Color(1.0, 0.42, 0.06), 1.0))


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


# nama bahan: [shader, kedalaman normal, logam, kusam, terang, lumut]
const RESEP = {
	"fasad": ["dinding", 1.0, 0.0, 1.0, 1.0, 0.0],
	"batako": ["dinding", 1.2, 0.0, 1.0, 0.9, 0.0],
	"toko": ["benda", 0.0, 0.0, 0.7, 1.0, 0.0],
	"papan": ["benda", 0.0, 0.0, 0.5, 1.0, 0.0],
	"genteng": ["benda", 1.2, 0.0, 1.0, 0.82, 0.8],
	"seng": ["benda", 1.0, 0.35, 1.0, 0.9, 0.15],
	"asbes": ["benda", 1.0, 0.0, 1.0, 0.85, 0.7],
	"dak": ["tanah", 1.0, 0.0, 1.0, 0.9, 0.5],
	"aspal": ["tanah", 1.0, 0.0, 1.0, 0.95, 0.0],
	"tanah": ["tanah", 1.3, 0.0, 1.0, 0.92, 0.0],
	"paving": ["tanah", 1.2, 0.0, 1.0, 0.9, 0.35],
	"rel": ["benda", 1.2, 0.0, 1.0, 0.66, 0.0],
	"ubin": ["benda", 0.7, 0.0, 1.0, 0.9, 0.0],
	"kereta": ["kereta", 0.8, 0.0, 1.0, 0.92, 0.0],
	"kulitkayu": ["benda", 1.4, 0.0, 1.0, 0.9, 0.3],
	"warna": ["warna", 0.0, 0.0, 0.62, 1.0, 0.0],
}


# Kisi cahaya pantul yang dihitung peta/alat/gi.c, dibaca semua shader
static func _pasang_gi(b):
	b.set_shader_parameter("gi_semua", load("res://tekstur/gi_semua.png"))
	b.set_shader_parameter("halang", Halang.gambar())
	b.set_shader_parameter("langit_pantul", load("res://tekstur/langit_pantul.png"))


# Ubah bahan baku Godot menjadi shader umum yang membaca cahaya pantul
static func ke_umum(b, noda = 0.0, serat = 0.0):
	var k = ShaderMaterial.new()
	k.resource_name = b.resource_name
	var jenis = "umum"
	if b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		jenis = "umum_potong"
	elif b.cull_mode == BaseMaterial3D.CULL_DISABLED:
		jenis = "umum_dua"
	k.shader = load("res://shader/" + jenis + ".gdshader")
	if b.albedo_texture != null:
		k.set_shader_parameter("warna", b.albedo_texture)
	if b.normal_enabled and b.normal_texture != null:
		k.set_shader_parameter("normal_peta", b.normal_texture)
		k.set_shader_parameter("kedalaman", b.normal_scale)
	k.set_shader_parameter("derau", load("res://tekstur/nyata_derau.png"))
	k.set_shader_parameter("rona", b.albedo_color)
	k.set_shader_parameter("ubin", b.uv1_scale)
	k.set_shader_parameter("kasar", b.roughness)
	k.set_shader_parameter("logam", b.metallic)
	k.set_shader_parameter("titik", 1.0 if b.vertex_color_use_as_albedo else 0.0)
	k.set_shader_parameter("noda", noda)
	k.set_shader_parameter("serat", serat)
	_pasang_gi(k)
	return k


static func bahan_nyata(jenis, gambar, isi = {}):
	var b = ShaderMaterial.new()
	b.shader = load("res://shader/" + jenis + ".gdshader")
	b.set_shader_parameter("derau", load("res://tekstur/nyata_derau.png"))
	b.set_shader_parameter("bahan", load("res://tekstur/nyata_polos.png"))
	_pasang_gi(b)
	for akhir in [["", "warna"], ["_n", "normal_peta"], ["_m", "bahan"]]:
		var t = "res://tekstur/" + gambar + akhir[0] + ".png"
		if ResourceLoader.exists(t):
			b.set_shader_parameter(akhir[1], load(t))
	for k in isi:
		b.set_shader_parameter(k, isi[k])
	return b


func _bahan_kota(nama):
	if nama.begins_with("daun"):
		return bahan_nyata("daun", "kota_" + nama)
	if nama == "air":
		return bahan_nyata("air", "kota_air")
	if RESEP.has(nama):
		var r = RESEP[nama]
		return bahan_nyata(r[0], "kota_" + nama, {"kedalaman": r[1], "logam": r[2], "kusam": r[3], "terang": r[4], "lumut": r[5], "pijar": {"toko": 0.85, "papan": 0.9}.get(nama, 0.0), "terima": 1.0 if nama == "kereta" else 2.0})
	# kepala rel yang terpoles roda
	var b = StandardMaterial3D.new()
	b.vertex_color_use_as_albedo = true
	b.vertex_color_is_srgb = true
	b.metallic = 0.9
	b.roughness = 0.28
	return ke_umum(b)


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
	var bahan = ShaderMaterial.new()
	bahan.shader = load("res://shader/langit.gdshader")
	bahan.set_shader_parameter("panorama", load("res://tekstur/langit.png"))
	bahan.set_shader_parameter("derau", load("res://tekstur/nyata_derau.png"))
	var langit = Sky.new()
	langit.sky_material = bahan
	langit.process_mode = Sky.PROCESS_MODE_QUALITY
	langit.radiance_size = Sky.RADIANCE_SIZE_32
	var e = Environment.new()
	lingkungan = e
	e.background_mode = Environment.BG_SKY
	e.sky = langit
	e.background_energy_multiplier = 1.15
	# cahaya sekitar seluruhnya dari kisi cahaya pantul, bukan warna rata
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.BLACK
	e.ambient_light_energy = 0.0
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.0
	e.tonemap_white = 6.0
	e.glow_enabled = true
	e.glow_intensity = 0.75
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 1.0
	e.fog_enabled = true
	e.fog_light_color = Color(0.040, 0.036, 0.042)
	e.fog_density = 0.0050
	e.fog_sky_affect = 0.0
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.08
	e.adjustment_saturation = 1.10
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
	m.look_at_from_position(Vector3(12.0, 47.5, -50.0), Vector3.ZERO, Vector3.UP)
	m.light_color = Color(0.60, 0.76, 1.0)
	m.light_energy = 0.42
	m.shadow_enabled = true
	m.light_specular = 0.30
	m.directional_shadow_blend_splits = true
	m.directional_shadow_split_1 = 0.24
	m.directional_shadow_split_2 = 0.26
	m.directional_shadow_split_3 = 0.52
	m.shadow_opacity = 0.95
	surya = m
	m.light_angular_distance = 0.6
	m.shadow_blur = 1.6


# Bahan dilengkapi sekali: warna titik, lalu noda dan aus untuk benda selain orang
static func poles(n, orang, bersih = false, tipis = false, terang = 0.0):
	if n is MeshInstance3D and n.mesh is ArrayMesh:
		for i in range(n.mesh.get_surface_count()):
			var b = n.mesh.surface_get_material(i)
			if not b is BaseMaterial3D:
				continue
			if n.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR:
				b.vertex_color_use_as_albedo = true
			if orang:
				_poles_orang(n, i, b)
				continue
			if tipis and b.metallic < 0.5 and b.albedo_texture == null:
				b.roughness = minf(b.roughness, 0.32)
				b.metallic = maxf(b.metallic, 0.25)
			var kotor = 0.0 if bersih or b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED else (0.35 if tipis else 0.8)
			var k = ke_umum(b, kotor)
			var c = b.albedo_color
			if c.r > 0.95 and c.g > 0.95 and c.b > 0.88 and c.b < 0.97 and b.albedo_texture == null:
				k.set_shader_parameter("pijar", 4.5)
			elif terang > 0.0:
				k.set_shader_parameter("pijar", terang)
				k.set_shader_parameter("terima", 0.0)
			n.mesh.surface_set_material(i, k)
	for c in n.get_children():
		poles(c, orang, bersih, tipis, terang)


# Kulit memakai shader rembesan cahaya; kain diberi serat halus di tepi
static func _poles_orang(n, i, b):
	if b.resource_name == "kulit":
		var k = ShaderMaterial.new()
		k.resource_name = "kulit"
		k.shader = load("res://shader/kulit.gdshader")
		k.set_shader_parameter("warna", b.albedo_texture)
		k.set_shader_parameter("rona", b.albedo_color)
		k.set_shader_parameter("derau", load("res://tekstur/nyata_derau.png"))
		if b.normal_enabled and b.normal_texture != null:
			k.set_shader_parameter("normal_peta", b.normal_texture)
			k.set_shader_parameter("ada_normal", 1.0)
		_pasang_gi(k)
		k.set_shader_parameter("terima", 0.0)
		n.mesh.surface_set_material(i, k)
		return
	var serat = 0.0
	if b.resource_name in ["kaus", "celana", "kaus_kaki", "kerudung", "topi", "batik", "batik2", "pita", "tas", "rompi"]:
		serat = 1.0
	var k = ke_umum(b, 0.0, serat)
	k.set_shader_parameter("pijar", 0.13)
	k.set_shader_parameter("terima", 0.0)
	if b.resource_name == "rompi":
		# rompi pemantul cahaya
		k.set_shader_parameter("pijar", 0.30)
	n.mesh.surface_set_material(i, k)


# Mutu gambar: tinggi memakai bayangan celah dan rasa kamera, ringan mematikannya
func atur_mutu(tinggi):
	surya.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	surya.directional_shadow_max_distance = 46.0 if tinggi else 26.0
	celah.visible = tinggi
	tinggi_mutu = tinggi
	RenderingServer.global_shader_parameter_set("lampu_nyata", 1.0 if tinggi else 0.0)
	# warna tetap diolah pada mutu ringan; hanya ketajaman, kabur laju, dan tetes lensa yang mati
	film.material.set_shader_parameter("ringan", 0.0 if tinggi else 1.0)


func _efek_layar():
	celah = MeshInstance3D.new()
	var q = QuadMesh.new()
	q.size = Vector2(2.0, 2.0)
	celah.mesh = q
	var b = ShaderMaterial.new()
	b.shader = load("res://shader/celah.gdshader")
	b.render_priority = -128
	celah.material_override = b
	celah.extra_cull_margin = 16000.0
	celah.custom_aabb = AABB(Vector3(-5000, -5000, -5000), Vector3(10000, 10000, 10000))
	celah.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(celah)
	kamera_film = CanvasLayer.new()
	kamera_film.layer = 0
	add_child(kamera_film)
	film = ColorRect.new()
	film.set_anchors_preset(Control.PRESET_FULL_RECT)
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	film.material = ShaderMaterial.new()
	film.material.shader = load("res://shader/kamera.gdshader")
	kamera_film.add_child(film)


func perbarui(dt, langkah, jarak):
	waktu += dt
	RenderingServer.global_shader_parameter_set("geser_dunia", info["awal"] + jarak)
	var cepat = clampf((langkah / maxf(dt, 0.001) - 14.0) / 30.0, 0.0, 1.0)
	laju_film = lerpf(laju_film, cepat, 1.0 - exp(-5.0 * dt))
	film.material.set_shader_parameter("laju", laju_film)
	# mata menyesuaikan diri: di bawah atap peron sedikit lebih terang, di tempat terbuka turun lagi
	var px = clampi(int((info["awal"] + jarak + 14.0) / 1.25), 0, 1049)
	var titik = kisi.get_pixel(px, 49 * 2 + 24)
	var jalan = kisi.get_pixel(px, 490 * 2 + 49 * 2 + 24)
	var terang = (titik.g * titik.g + jalan.g * jalan.g) * 2.0
	_lampu_nyata(info["awal"] + jarak)
	mata = lerpf(mata, clampf(pow(0.30 / maxf(terang, 0.02), 0.22), 0.95, 1.35), 1.0 - exp(-1.6 * dt))
	lingkungan.tonemap_exposure = mata
	lingkungan.sky_rotation.y = -0.62 + waktu * 0.0004
	var di = info["awal"] + jarak
	jalur.position.z = fmod(jarak, 12.0)
	kota.position.z = di
	_atur_sorot()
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
