extends Node3D
# Pelari dan wujud Gatotkaca: memilih model dan mengatur pose

const Dunia = preload("res://skrip/dunia.gd")
const Rambut = preload("res://skrip/rambut.gd")

var biasa: Node3D
var gatot: Node3D
var jet: Node3D
var rangka = []
var rambut: MeshInstance3D
var tk = 0.0
var lk = 0.0
var sk = 0.0
var gk = 0.0
var miring = 0.0
var fase = 0.0
var waktu = 0.0
var dada_y = 0.0
var dada_v = 0.0
var tinggi_lama = 0.0
var naik_lama = 0.0

# keadaan yang dihitung lalu diterapkan ke kedua model
var sudut = {}
var badan_putar = Vector3.ZERO
var badan_letak = Vector3.ZERO


func siapkan():
	scale = Vector3(1.17, 1.17, 1.17)
	biasa = load("res://model/pelari.glb").instantiate()
	gatot = load("res://model/gatotkaca.glb").instantiate()
	add_child(biasa)
	add_child(gatot)
	Dunia.poles(biasa, true)
	Dunia.poles(gatot, true)
	gatot.visible = false
	rangka = [Dunia.sendi(biasa), Dunia.sendi(gatot)]
	jet = load("res://model/jetpack.glb").instantiate()
	rangka[0]["badan"].add_child(jet)
	jet.position = Vector3(0, 1.2, 0.36)
	jet.scale = Vector3(0.62, 0.62, 0.62)
	jet.visible = false
	rambut = Rambut.new()
	add_child(rambut)
	rambut.siapkan(rangka[0])


func ulang():
	tk = 0.0
	lk = 0.0
	sk = 0.0
	gk = 0.0
	miring = 0.0
	ganti_wujud(false)


func ganti_wujud(jadi):
	gatot.visible = jadi
	biasa.visible = not jadi
	rambut.rangka = rangka[1 if jadi else 0]


func pusat():
	var b = rangka[1 if gatot.visible else 0]["badan"]
	return b.global_transform * Vector3(0, 1.1, 0)


func mulut_jet():
	return jet.global_transform * Vector3(0, -1.4, 0)


func _pose(k, q):
	var nama = ["kakiL", "kakiR", "lututL", "lututR", "tanganL", "tanganR", "sikuL", "sikuR"]
	for i in range(8):
		sudut[nama[i]].x = lerpf(sudut[nama[i]].x, q[i], k)


func perbarui(dt, st):
	waktu += dt
	if st["lari"]:
		fase += dt * st["laju"] * 0.9
	var terbang = st["terbang"] > 0.0
	var turbo = st["turbo"] > 0.0
	var napak = st["napak"]
	var s = sin(fase) * 0.9
	var c = cos(fase)
	for n in ["kakiL", "kakiR", "lututL", "lututR", "tanganL", "tanganR", "sikuL", "sikuR"]:
		sudut[n] = Vector3.ZERO
	sudut["tanganL"].z = -0.12
	sudut["tanganR"].z = 0.12
	_pose(1.0, [s, -s, -0.2 - maxf(0.0, c) * 1.55, -0.2 - maxf(0.0, -c) * 1.55, -s, s, 1.45 - s * 0.35, 1.45 + s * 0.35])
	badan_putar = Vector3(-0.13, 0.0, 0.0)
	badan_letak = Vector3(0.0, absf(sin(fase)) * 0.06 if napak else 0.0, 0.0)
	tk += ((1.0 if terbang else 0.0) - tk) * minf(1.0, dt * (4.5 if terbang else 7.0))
	lk += ((1.0 if (not napak and not terbang) else 0.0) - lk) * minf(1.0, dt * 14.0)
	sk += ((1.0 if (st["slide"] > 0.0 and napak and not terbang and not turbo) else 0.0) - sk) * minf(1.0, dt * (20.0 if st["slide"] > 0.0 else 13.0))
	gk += ((1.0 if turbo else 0.0) - gk) * minf(1.0, dt * 8.0)
	miring += (st["geser"] * 0.42 - miring) * minf(1.0, dt * 9.0)
	if st["menang"]:
		sudut["tanganL"].x = 3.0
		sudut["tanganR"].x = 3.0
	elif st["mati"] > 0.0 or st["kalah"]:
		var p = 1.0 if st["kalah"] else clampf((1.4 - st["mati"]) * 2.6, 0.0, 1.0)
		badan_putar = Vector3(1.5 * p, 0.0, 0.0)
		badan_letak.y = 0.16 * p
		_pose(p, [0.1, 0.35, -0.2, -0.7, 0.6, -0.4, 0.6, 0.5])
	elif st["sakit"] > 0.0:
		var p = 1.0 - st["sakit"] / 0.8
		badan_putar.x = sin(p * PI) * 1.1
		badan_putar.z = sin(p * 14.0) * 0.35 * (1.0 - p)
	else:
		_pose_gerak(st)
	for r in rangka:
		for n in sudut:
			r[n].rotation = sudut[n]
		r["badan"].rotation = badan_putar
		r["badan"].position = badan_letak
	_tulang(s, st)
	jet.visible = tk > 0.02 and not turbo
	if rangka[1].has("kampuh"):
		rangka[1]["kampuh"].rotation.x = -0.55 - sin(waktu * 9.0) * 0.12
	_dada(dt)
	rambut.visible = visible
	rambut.perbarui(dt, waktu, st["angin"])


# Tulang punggung, kepala, dan telapak kaki mengikuti gerakan supaya terasa hidup
func _tulang(s, st):
	var kuat = clampf(1.0 - tk - sk - gk - lk * 0.6, 0.0, 1.0)
	if st["mati"] > 0.0 or st["kalah"] or st["menang"]:
		kuat = 0.0
	var nafas = sin(waktu * 2.2) * 0.015
	for r in rangka:
		r["panggul"].rotation = Vector3(0.0, -s * 0.13 * kuat, s * 0.05 * kuat)
		r["perut"].rotation = Vector3(-0.04 * kuat + nafas, s * 0.13 * kuat, -s * 0.05 * kuat)
		r["badanatas"].rotation = Vector3(-0.05 * kuat - 0.12 * gk, s * 0.2 * kuat, 0.0)
		r["leher"].rotation = Vector3(0.35 * tk + 0.3 * gk - 0.35 * sk, -s * 0.1 * kuat, 0.0)
		r["kepala"].rotation = Vector3(0.12 * kuat + 0.45 * tk + 0.4 * gk - 0.35 * sk, -s * 0.09 * kuat, 0.0)
		for q in ["L", "R"]:
			var k = sudut["kaki" + q].x
			var l = sudut["lutut" + q].x
			r["tapak" + q].rotation = Vector3(clampf(-(k + l) * 0.35, -0.75, 0.35) - 0.5 * maxf(tk, gk), 0.0, 0.0)


func _pose_gerak(st):
	var g = waktu
	if lk > 0.01 and tk < 0.5:
		if st["vy"] > 0.0:
			_pose(lk * (1.0 - tk), [1.25, -0.35, -1.5, -0.75, -0.9, 1.5, 0.9, 1.1])
		else:
			_pose(lk * (1.0 - tk), [0.75, 0.2, -0.7, -0.35, 0.5, 0.7, 0.5, 0.6])
	if tk > 0.01:
		var a = sin(g * 3.1) * 0.07
		var b = sin(g * 2.3 + 1.0) * 0.06
		_pose(tk, [-0.1 + a, 0.04 - a, -0.16 + b, -0.42 - b, -0.3 + b, 2.95 + a * 0.6, 0.22, 0.08])
		sudut["tanganL"].z = lerpf(-0.12, -0.42 + b, tk)
		sudut["tanganR"].z = lerpf(0.12, 0.06, tk)
		sudut["kakiL"].z = -0.07 * tk
		sudut["kakiR"].z = 0.07 * tk
		var naik = maxf(0.0, (st["terbang"] - 6.3) / 0.7)
		badan_putar.x = lerpf(badan_putar.x, -0.98 + naik * 0.6 + a * 0.4, tk)
		badan_putar.y = lerpf(badan_putar.y, 0.0, tk)
		badan_putar.z = -miring * tk
		badan_letak = badan_letak.lerp(Vector3(0.0, 0.5, 0.9), tk)
	if sk > 0.01:
		var a = sin(g * 50.0) * 0.025
		_pose(sk, [0.12 + a, 1.05, -0.06, -1.75, -0.75, 1.0, 0.25, 0.7])
		sudut["tanganL"].z = lerpf(sudut["tanganL"].z, -0.55, sk)
		sudut["tanganR"].z = lerpf(sudut["tanganR"].z, 0.5, sk)
		sudut["kakiL"].z = -0.1 * sk
		sudut["kakiR"].z = 0.12 * sk
		badan_putar.x = lerpf(badan_putar.x, 1.12, sk)
		badan_putar.y = lerpf(badan_putar.y, -0.22, sk)
		badan_letak = badan_letak.lerp(Vector3(0.0, -0.1 + a * 0.4, -0.75), sk)
	if gk > 0.01:
		var a = sin(g * 7.0) * 0.05
		_pose(gk, [0.62 + a, -0.12 - a, -1.35 + a, -0.12, -0.55, 2.72 + a, 1.75, 0.04])
		sudut["tanganL"].z = lerpf(sudut["tanganL"].z, -0.5, gk)
		sudut["tanganR"].z = lerpf(sudut["tanganR"].z, 0.02, gk)
		var m = maxf(0.0, (st["turbo"] - 4.55) / 0.45)
		badan_putar.x = lerpf(badan_putar.x, -0.86 + m * 0.8, gk)
		badan_putar.y = lerpf(badan_putar.y, m * m * TAU, gk)
		badan_putar.z = lerpf(badan_putar.z, -miring * 1.1, gk)
		badan_letak = badan_letak.lerp(Vector3(0.0, 0.95 + sin(g * 4.3) * 0.07 + m * 0.25, 0.55), gk)


func _dada(dt):
	if dt <= 0.0:
		return
	var tinggi = position.y + badan_letak.y
	var naik = (tinggi - tinggi_lama) / dt
	var ay = clampf((naik - naik_lama) / dt, -60.0, 60.0)
	tinggi_lama = tinggi
	naik_lama = naik
	for k in range(3):
		dada_v += (-230.0 * dada_y - 15.0 * dada_v - ay * 0.42) * dt / 3.0
		dada_y += dada_v * dt / 3.0
	dada_y = clampf(dada_y, -0.017, 0.017)
	for r in rangka:
		if r.has("dadaL"):
			r["dadaL"].geser = Vector3(0.0, dada_y * 1.3, 0.0)
			r["dadaR"].geser = Vector3(0.0, dada_y * 1.3, 0.0)
