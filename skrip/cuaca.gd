extends Node3D
# Cuaca: malam berdebu, angin naik, hujan dan petir, lalu reda berkabut. Bisa juga dikunci lewat tombol

const Dunia = preload("res://skrip/dunia.gd")
const NAMA = ["Otomatis", "Cerah", "Hujan", "Kabut"]

var pilihan = 0
var hujan = 0.0
var debu = 0.6
var kabut = 0.3
var angin = 0.2
var basah = 0.0
var mendung = 0.0
var kilat = 0.0
var waktu = 0.0
var tunggu_petir = 4.0
var umur_kilat = 9.0
var tunda_guntur = -1.0
var kuat_kilat = 1.0
var lapis = []
var suara: Node
var lingkungan: Environment
var surya: DirectionalLight3D


func siapkan(dunia, s):
	suara = s
	lingkungan = dunia.lingkungan
	surya = dunia.surya
	var p = Vector4(dunia.info["kiri"][0], dunia.info["kiri"][1], dunia.info["kanan"][0], dunia.info["kanan"][1])
	for d in [[0, 460, "tambah"], [1, 1500, "tambah"], [2, 260, "tambah"], [3, 18, "campur"], [4, 30, "campur"]]:
		var q = QuadMesh.new()
		q.size = Vector2(2.0, 2.0)
		var b = ShaderMaterial.new()
		b.shader = load("res://shader/udara_" + d[2] + ".gdshader")
		b.set_shader_parameter("jenis", d[0])
		b.set_shader_parameter("peron", p)
		b.set_shader_parameter("derau", load("res://tekstur/nyata_derau.png"))
		Dunia._pasang_gi(b)
		q.material = b
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = q
		mm.instance_count = d[1]
		for i in range(d[1]):
			mm.set_instance_transform(i, Transform3D.IDENTITY)
		var m = MultiMeshInstance3D.new()
		m.multimesh = mm
		m.custom_aabb = AABB(Vector3(-300, -600, -300), Vector3(600, 900, 600))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		lapis.append([m, b])


func ulang():
	if pilihan == 0:
		basah = 0.0
		hujan = 0.0
		mendung = 0.0
	tunggu_petir = 3.0


# Jumlah butir dikurangi pada mutu ringan
func atur_mutu(tinggi):
	var penuh = [460, 1500, 260, 18, 30]
	for i in range(lapis.size()):
		lapis[i][0].multimesh.visible_instance_count = penuh[i] if tinggi else penuh[i] / 3


func _tujuan(j):
	# [hujan, debu, kabut, angin, mendung]
	if pilihan == 1:
		return [0.0, 0.8, 0.25, 0.15, 0.0]
	if pilihan == 2:
		return [1.0, 0.0, 0.45, 0.7, 1.0]
	if pilihan == 3:
		return [0.0, 0.3, 1.0, 0.05, 0.45]
	var h = smoothstep(270.0, 420.0, j) * (1.0 - smoothstep(760.0, 880.0, j))
	var reda = smoothstep(780.0, 900.0, j)
	var badai = smoothstep(120.0, 270.0, j) * (1.0 - smoothstep(420.0, 560.0, j))
	return [h, (0.7 + 0.5 * badai) * (1.0 - h) * (1.0 - 0.7 * reda), 0.25 + 0.20 * h + 0.65 * reda, 0.15 + 0.75 * badai + 0.35 * h, smoothstep(110.0, 330.0, j) * (1.0 - 0.65 * reda)]


func perbarui(dt, jarak, laju, lari, tinggi):
	waktu += dt
	var t = _tujuan(jarak)
	var k = 1.0 - exp(-dt * 0.9)
	hujan = lerpf(hujan, t[0], k)
	debu = lerpf(debu, t[1], k)
	kabut = lerpf(kabut, t[2], k)
	angin = lerpf(angin, clampf(t[3] * (1.0 + 0.35 * sin(waktu * 0.9) + 0.2 * sin(waktu * 2.3)), 0.0, 1.2), k)
	mendung = lerpf(mendung, t[4], k)
	# tanah basah perlahan dan mengering lebih lambat lagi
	basah = move_toward(basah, 1.0 if hujan > 0.15 else 0.0, dt * (0.16 * hujan if hujan > 0.15 else 0.012))
	_petir(dt)
	var g = {"hujan": hujan, "debu_udara": debu, "kabut": kabut, "angin": angin, "basah": basah, "mendung": mendung, "kilat": kilat}
	for n in g:
		RenderingServer.global_shader_parameter_set(n, g[n])
	lapis[0][0].visible = debu > 0.03
	lapis[1][0].visible = hujan > 0.02
	lapis[2][0].visible = hujan > 0.05
	lapis[3][0].visible = kabut > 0.05
	lapis[4][0].visible = angin > 0.2
	lapis[1][1].set_shader_parameter("laju", laju if lari else 0.0)
	# kabut tetap cukup tipis supaya rintangan terlihat dari jauh
	lingkungan.fog_density = 0.0036 + 0.0088 * kabut * kabut + 0.0018 * hujan
	var w = Color(0.040, 0.036, 0.042).lerp(Color(0.340, 0.325, 0.350), clampf(kabut * kabut * 0.95 + hujan * 0.12, 0.0, 1.0))
	lingkungan.fog_light_color = w + Color(0.20, 0.23, 0.30) * kilat * 0.6
	surya.light_energy = 0.42 * (1.0 - 0.65 * mendung) + kilat * 1.3
	suara.cuaca(hujan, angin, tinggi)


# Kilat: satu nyala lembut dan satu susulan, jarang, lalu guntur menyusul sesuai jaraknya
func _petir(dt):
	umur_kilat += dt
	if hujan > 0.45:
		tunggu_petir -= dt
		if tunggu_petir <= 0.0:
			tunggu_petir = randf_range(8.0, 15.0)
			umur_kilat = 0.0
			kuat_kilat = randf_range(0.45, 0.9)
			tunda_guntur = lerpf(2.2, 0.5, kuat_kilat)
	var u = umur_kilat
	var naik = smoothstep(0.0, 0.06, u) * exp(-maxf(0.0, u - 0.06) * 7.0)
	var susul = 0.55 * smoothstep(0.34, 0.42, u) * exp(-maxf(0.0, u - 0.42) * 4.5)
	kilat = (naik + susul) * kuat_kilat if u < 2.0 else 0.0
	if tunda_guntur > 0.0:
		tunda_guntur -= dt
		if tunda_guntur <= 0.0:
			suara.main("guntur_0" if kuat_kilat > 0.68 else "guntur_1", randf_range(0.88, 1.08))
