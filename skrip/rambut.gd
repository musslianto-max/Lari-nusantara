extends MeshInstance3D
# Rambut kuncir: rantai ruas berpegas, digambar ulang tiap bingkai

const RUAS = 10
const SISI = 8
const AKAR = Vector3(0.0, 0.1, 0.112)

var helai = [
	{"x": 0.0, "y": 0.0, "tebal": 0.05, "seg": 0.056, "ang": 1.0},
	{"x": -0.022, "y": -0.012, "tebal": 0.034, "seg": 0.052, "ang": 0.8},
	{"x": 0.024, "y": -0.008, "tebal": 0.032, "seg": 0.05, "ang": 1.2}]
var rangka = {}
var akar = Vector3.ZERO
var laju_akar = Vector3.ZERO
var seret = Vector3.ZERO
var siap = false


func siapkan(r):
	rangka = r
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = ArrayMesh.new()
	custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://tekstur/orang/rambut.png")
	m.albedo_color = Color(0.42, 0.27, 0.19)
	m.uv1_scale = Vector3(1.0, 0.35, 1.0)
	m.roughness = 0.45
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = load("res://skrip/dunia.gd").ke_umum(m, 0.0, 0.5)
	material_override.set_shader_parameter("terima", 0.0)
	for h in helai:
		h["d"] = []
		h["v"] = []
		h["p"] = []
		for i in range(RUAS):
			h["d"].append(Vector3(0.0, -1.0, 0.3).normalized())
			h["v"].append(Vector3.ZERO)
			h["p"].append(Vector3.ZERO)


func perbarui(dt, waktu, laju):
	if dt <= 0.0:
		return
	var t = rangka["kepala"].letak()
	var b0 = rangka["badanatas"].letak()
	var bola = [[t * Vector3(0, 0.072, 0.0), 0.122], [b0 * Vector3(0, 0.33, 0.0), 0.105], [b0 * Vector3(-0.1, 0.25, 0.03), 0.125], [b0 * Vector3(0.1, 0.25, 0.03), 0.125], [b0 * Vector3(0, 0.08, 0.18), 0.19]]
	var a0 = t * AKAR
	if not siap or akar.distance_to(a0) > 1.0:
		akar = a0
		laju_akar = Vector3.ZERO
		siap = true
	var v = (a0 - akar) / dt
	var ac = ((v - laju_akar) / dt).clamp(Vector3(-45, -45, -45), Vector3(45, 45, 45))
	akar = a0
	laju_akar = v
	seret = seret.lerp(ac, 0.35)
	var arah = (t.basis * Vector3(0.0, -0.03, 1.0)).normalized()
	var titik = PackedVector3Array()
	var normal = PackedVector3Array()
	var singgung = PackedFloat32Array()
	var uv = PackedVector2Array()
	var indeks = PackedInt32Array()
	for n in range(helai.size()):
		var h = helai[n]
		var p = h["p"]
		p[0] = t * (AKAR + Vector3(h["x"], h["y"], -0.012))
		for i in range(1, RUAS):
			var u = float(i) / float(RUAS - 1)
			var f = sin(waktu * (5.2 + n * 0.8) - i * 0.62 + n * 1.9)
			var g = sin(waktu * (8.3 + n) - i * 0.8)
			var kaku = maxf(0.0, 1.0 - i * 0.42) * 16.0
			var tuju = Vector3(-seret.x * 0.55 + f * (1.1 + laju * 0.09) * (0.3 + u), -9.8 - seret.y * 0.42 + g * laju * 0.11 * u, 1.6 + laju * 0.42 * h["ang"] + f * 0.8 - seret.z * 0.3)
			tuju = (tuju + arah * kaku).normalized()
			var d = h["d"][i]
			var w = h["v"][i]
			var hh = dt * 0.5
			for k in range(2):
				w += ((tuju - d) * (190.0 - 125.0 * u) - w * (17.0 - 8.0 * u)) * hh
				d += w * hh
			d = d.normalized()
			var c = p[i - 1] + d * h["seg"]
			if i > 1:
				var kena = false
				for b in bola:
					var q = c - b[0]
					if q.length() < b[1]:
						c = b[0] + q.normalized() * b[1]
						kena = true
				if kena:
					d = (c - p[i - 1]).normalized()
					c = p[i - 1] + d * h["seg"]
			h["d"][i] = d
			h["v"][i] = w
			p[i] = c
		var awal = titik.size()
		for i in range(RUAS):
			var u = float(i) / float(RUAS - 1)
			var arah_ruas = (p[mini(RUAS - 1, i + 1)] - p[maxi(0, i - 1)]).normalized()
			var ux = arah_ruas.cross(Vector3.RIGHT).normalized()
			var uy = arah_ruas.cross(ux).normalized()
			var r = h["tebal"] * (0.55 if i == 0 else pow(maxf(0.0, sin(minf(1.0, u * 0.78 + 0.22) * PI)), 0.6) * 0.95 + 0.02)
			for j in range(SISI + 1):
				var s = float(j) / float(SISI) * TAU
				var o = ux * cos(s) + uy * sin(s)
				titik.append(p[i] + o * r)
				normal.append(o)
				singgung.append_array(PackedFloat32Array([uy.x * cos(s) - ux.x * sin(s), uy.y * cos(s) - ux.y * sin(s), uy.z * cos(s) - ux.z * sin(s), 1.0]))
				uv.append(Vector2(float(j) / float(SISI), u))
		for i in range(RUAS - 1):
			for j in range(SISI):
				var a = awal + i * (SISI + 1) + j
				var b = a + SISI + 1
				indeks.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))
	var isi = []
	isi.resize(Mesh.ARRAY_MAX)
	isi[Mesh.ARRAY_VERTEX] = titik
	isi[Mesh.ARRAY_NORMAL] = normal
	isi[Mesh.ARRAY_TANGENT] = singgung
	isi[Mesh.ARRAY_TEX_UV] = uv
	isi[Mesh.ARRAY_INDEX] = indeks
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, isi)
