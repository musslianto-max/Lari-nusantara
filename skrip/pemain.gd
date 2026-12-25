extends Node3D
# Pelari dan wujud Gatotkaca: memilih model dan mengatur pose

const Dunia = preload("res://skrip/dunia.gd")
const Rambut = preload("res://skrip/rambut.gd")
const Gerak = preload("res://skrip/gerak.gd")
const SENDI = ["kakiL", "kakiR", "lututL", "lututR", "tanganL", "tanganR", "sikuL", "sikuR", "tapakL", "tapakR"]

var biasa: Node3D
var gatot: Node3D
var jet: Node3D
var rangka = []
var rambut: MeshInstance3D
var tk = 0.0
var lk = 0.0
var sk = 0.0
var gk = 0.0
var dk = 1.0
var hk = 0.0
var miring = 0.0
var miring_v = 0.0
var samping = 0.0
var tekan = 0.0
var tekan_v = 0.0
var depan = "L"
var napak_lama = true
var slide_lama = 0.0
var vy_lama = 0.0
var paha = 0.42
var betis = 0.42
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
	var r = rangka[0]
	paha = r["lututL"].asal.length()
	betis = r["tapakL"].asal.length()
	jet = load("res://model/jetpack.glb").instantiate()
	rangka[0]["badan"].add_child(jet)
	jet.position = Vector3(0, 1.2, 0.36)
	jet.scale = Vector3(0.62, 0.62, 0.62)
	jet.visible = false
	Dunia.poles(jet, false, true)
	rambut = Rambut.new()
	add_child(rambut)
	rambut.siapkan(rangka[0])


func ulang():
	tk = 0.0
	lk = 0.0
	sk = 0.0
	gk = 0.0
	miring = 0.0
	miring_v = 0.0
	samping = 0.0
	tekan = 0.0
	tekan_v = 0.0
	napak_lama = true
	slide_lama = 0.0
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


# Campur pose ke arah q: [kakiL, kakiR, lututL, lututR, tanganL, tanganR, sikuL, sikuR, tapakL, tapakR]
# Tiap isi boleh angka (putaran x) atau Vector3
func _pose(k, q):
	for i in range(q.size()):
		var t = q[i]
		var n = SENDI[i]
		if t is Vector3:
			sudut[n] = sudut[n].lerp(t, k)
		else:
			sudut[n] = sudut[n].lerp(Vector3(t, 0.0, 0.0), k)


# Pose yang ditulis untuk kaki kiri di depan; dicerminkan bila kaki kanan yang di depan
func _pose_sisi(k, q):
	if depan == "R":
		var c = []
		for i in range(0, q.size(), 2):
			c.append(_cermin(q[i + 1]))
			c.append(_cermin(q[i]))
		q = c
	_pose(k, q)


func _cermin(v):
	return Vector3(v.x, -v.y, -v.z)


func _halus(sekarang, tuju, cepat, dt):
	return lerpf(sekarang, tuju, 1.0 - exp(-cepat * dt))


func perbarui(dt, st):
	waktu += dt
	var terbang = st["terbang"] > 0.0
	var turbo = st["turbo"] > 0.0
	var napak = st["napak"]
	var jatuh = st["mati"] > 0.0 or st["kalah"]
	var udara = not napak and not terbang and not turbo and not jatuh and st["lari"]
	var luncur = st["slide"] > 0.0 and napak and not terbang and not turbo
	# irama langkah manusia: 2,1 sampai 2,7 putaran per detik, langkahnya yang memanjang
	if st["lari"] and not udara:
		fase += dt * (10.4 + st["laju"] * 0.21)
	if udara and napak_lama:
		depan = "L" if fposmod(fase / TAU + 0.12, 1.0) > 0.5 else "R"
	if napak and not napak_lama and not terbang and not turbo:
		# kaki depan menapak dulu, lutut meredam sesuai kerasnya jatuh
		fase = 0.0 if depan == "L" else PI
		tekan_v += clampf(-vy_lama, 2.0, 14.0) * 0.95
	if slide_lama > 0.0 and st["slide"] <= 0.0 and napak:
		tekan_v += 6.0
	napak_lama = napak
	slide_lama = st["slide"]
	vy_lama = st["vy"]
	var p = Gerak.pegas(tekan, tekan_v, 0.0, 17.0, 0.62, dt)
	tekan = clampf(p[0], -0.06, 0.85)
	tekan_v = p[1]
	samping = clampf(st["vx"] / 15.0, -1.0, 1.0)
	p = Gerak.pegas(miring, miring_v, samping, 26.0, 0.5, dt)
	miring = p[0]
	miring_v = p[1]
	tk = _halus(tk, 1.0 if terbang else 0.0, 5.0 if terbang else 8.0, dt)
	lk = _halus(lk, 1.0 if udara else 0.0, 20.0 if udara else 17.0, dt)
	sk = _halus(sk, 1.0 if luncur else 0.0, 17.0 if luncur else 11.0, dt)
	gk = _halus(gk, 1.0 if turbo else 0.0, 8.0, dt)
	dk = _halus(dk, 0.0 if (st["lari"] or jatuh or st["menang"]) else 1.0, 9.0, dt)
	hk = _halus(hk, 1.0 if st["sakit"] > 0.0 and not jatuh else 0.0, 22.0 if st["sakit"] > 0.0 else 9.0, dt)

	badan_putar = Vector3.ZERO
	badan_letak = Vector3.ZERO
	_pose_lari(st)
	if dk > 0.01:
		_pose_diam()
	if hk > 0.01:
		_pose_oleng(st)
	_redam_lutut()
	_tapakkan()
	_pose_samping()
	if st["menang"]:
		_pose_menang()
	elif jatuh:
		_pose_jatuh(st)
	else:
		_pose_gerak(st)
	for r in rangka:
		for n in sudut:
			r[n].rotation = sudut[n]
		r["badan"].rotation = badan_putar
		r["badan"].position = badan_letak
	_tulang(st)
	jet.visible = tk > 0.02 and not turbo
	if rangka[1].has("kampuh"):
		rangka[1]["kampuh"].rotation.x = -0.55 - sin(waktu * 9.0) * 0.12
	_dada(dt)
	rambut.visible = visible
	rambut.perbarui(dt, waktu, st["angin"])


func _pose_lari(st):
	var f = fase / TAU
	var l = Gerak.kaki(f)
	var r = Gerak.kaki(f + 0.5)
	# langkah memanjang saat makin cepat
	var u = clampf((st["laju"] - 13.0) / 17.0, 0.0, 1.0)
	var w = 1.0 + 0.14 * u
	var a = cos(fase - 0.35)
	for n in SENDI:
		sudut[n] = Vector3.ZERO
	sudut["kakiL"] = Vector3(l.x * w, 0.0, 0.03)
	sudut["kakiR"] = Vector3(r.x * w, 0.0, -0.03)
	sudut["lututL"].x = minf(l.y * w, -0.12)
	sudut["lututR"].x = minf(r.y * w, -0.12)
	sudut["tapakL"].x = l.z
	sudut["tapakR"].x = r.z
	# lengan berlawanan dengan kaki; siku menutup di depan dan membuka di belakang
	sudut["tanganL"] = Vector3(-0.12 - a * 0.82 * w, a * 0.16, -0.15)
	sudut["tanganR"] = Vector3(-0.12 + a * 0.82 * w, a * 0.16, 0.15)
	sudut["sikuL"].x = 1.42 - a * 0.36
	sudut["sikuR"].x = 1.42 + a * 0.36
	badan_putar.x = -0.13 - 0.07 * u


# Berdiri santai di menu: bernapas dan memindahkan berat badan
func _pose_diam():
	var n = sin(waktu * 1.9)
	var g = sin(waktu * 0.8)
	_pose(dk, [Vector3(0.05, 0.0, -0.07 + g * 0.02), Vector3(0.02, 0.0, 0.07 + g * 0.02), -0.12 - g * 0.04, -0.1 + g * 0.04,
		Vector3(0.05 + n * 0.03, 0.0, -0.16), Vector3(0.02 - n * 0.03, 0.0, 0.16), 0.3 + n * 0.03, 0.34 - n * 0.03, 0.07, 0.08])
	badan_putar = badan_putar.lerp(Vector3(-0.01, 0.0, -g * 0.02), dk)


# Tertabrak: tersentak ke belakang, terhuyung ke depan, lalu menyeimbangkan diri
func _pose_oleng(st):
	var p = 1.0 - st["sakit"] / 0.8
	var sentak = exp(-p * 9.0)
	var huyung = sin(minf(1.0, p * 1.15) * PI)
	var g = sin(waktu * 19.0) * (1.0 - p)
	badan_putar.x = lerpf(badan_putar.x, 0.45 * sentak - 0.5 * huyung, hk)
	badan_putar.z += g * 0.16 * hk
	_pose(hk * 0.85, [sudut["kakiL"], sudut["kakiR"], sudut["lututL"], sudut["lututR"],
		Vector3(0.75 + g * 0.7, 0.0, -1.05 - g * 0.25), Vector3(0.75 - g * 0.7, 0.0, 1.05 - g * 0.25), 0.55, 0.55])
	tekan = maxf(tekan, 0.1 * huyung * hk)


# Lutut menekuk saat mendarat, badan ikut membungkuk
func _redam_lutut():
	if absf(tekan) < 0.002:
		return
	for q in ["L", "R"]:
		sudut["kaki" + q].x += tekan
		sudut["lutut" + q].x -= tekan * 1.9
		sudut["tapak" + q].x += tekan * 0.85
		sudut["tangan" + q].x -= tekan * 0.55
	sudut["tanganL"].z -= tekan * 0.7
	sudut["tanganR"].z += tekan * 0.7
	badan_putar.x -= tekan * 0.36


# Tinggi pinggul dihitung dari kaki yang menumpu, supaya telapak menempel di tanah
func _tapakkan():
	var tinggi = 0.0
	for q in ["L", "R"]:
		var a = sudut["kaki" + q].x + badan_putar.x
		tinggi = maxf(tinggi, paha * cos(a) + betis * cos(a + sudut["lutut" + q].x))
	badan_letak.y = tinggi - (paha + betis) * cos(badan_putar.x) + 0.012
	if dk < 0.5:
		# melayang sesaat di antara dua tumpuan
		var f = fposmod(fase / PI, 1.0)
		if f > 0.6:
			badan_letak.y += sin((f - 0.6) / 0.4 * PI) * 0.045


# Pindah jalur: badan rebah dan menoleh ke arah gerak, kaki luar menolak, kaki dalam membuka
func _pose_samping():
	var s = miring
	var k = minf(1.0, absf(s))
	badan_putar.z += -s * 0.30
	badan_putar.y += -s * 0.42
	badan_letak.y += k * k * 0.07
	var kiri = maxf(0.0, -s)
	var kanan = maxf(0.0, s)
	sudut["kakiL"].z += -0.42 * kiri + 0.20 * kanan
	sudut["kakiR"].z += 0.42 * kanan - 0.20 * kiri
	# lengan di sisi luar terangkat menjaga keseimbangan
	sudut["tanganL"].z -= 0.75 * kanan + 0.15 * kiri
	sudut["tanganR"].z += 0.75 * kiri + 0.15 * kanan
	sudut["sikuL"].x -= 0.5 * kanan
	sudut["sikuR"].x -= 0.5 * kiri


func _pose_menang():
	var h = absf(sin(waktu * 6.0))
	var g = sin(waktu * 12.0) * 0.12
	var t = 1.0 - h
	_pose(1.0, [Vector3(0.35 * t + 0.25 * h, 0.0, -0.08), Vector3(0.35 * t - 0.3 * h, 0.0, 0.08), -0.7 * t - 0.95 * h, -0.7 * t - 0.5 * h,
		Vector3(2.75 + g, 0.0, -0.28), Vector3(2.75 - g, 0.0, 0.28), 0.35 + 0.5 * t, 0.35 + 0.5 * t, 0.35 * t - 0.4 * h, 0.35 * t - 0.4 * h])
	badan_putar = Vector3(0.04, sin(waktu * 3.0) * 0.18, 0.0)
	badan_letak = Vector3(0.0, -0.07 * t, 0.0)


# Tumbang ke belakang: makin cepat, lalu memantul kecil di tanah
func _pose_jatuh(st):
	var p = 1.0 if st["kalah"] else clampf((1.4 - st["mati"]) / 0.55, 0.0, 1.0)
	var q = p * p
	var lewat = 0.0 if st["kalah"] else maxf(0.0, (1.4 - st["mati"]) - 0.55)
	var pantul = absf(sin(lewat * 11.0)) * exp(-lewat * 7.0) if lewat > 0.0 else 0.0
	var ayun = sin(p * PI)
	_pose(minf(1.0, p * 2.5), [Vector3(0.12 + ayun * 0.75, 0.0, -0.12), Vector3(0.42 + ayun * 0.5, 0.0, 0.16), -0.2 - ayun * 0.4, -0.75,
		Vector3(0.5 + ayun * 1.3, 0.0, -1.0), Vector3(0.2 + ayun * 1.5, 0.0, 1.05), 0.5, 0.45, -0.3, -0.25])
	badan_putar = Vector3(lerpf(badan_putar.x, 1.5 - pantul * 0.16, q), 0.0, ayun * 0.12)
	badan_letak = Vector3(0.0, 0.16 * q + pantul * 0.12, 0.0)


# Tulang punggung, kepala, dan pinggul mengikuti gerakan supaya terasa hidup
func _tulang(st):
	var kuat = clampf(1.0 - tk - sk - gk - lk - dk, 0.0, 1.0)
	if st["mati"] > 0.0 or st["kalah"] or st["menang"]:
		kuat = 0.0
	var s = cos(fase - 0.2) * 0.9
	var nafas = sin(waktu * 2.2) * 0.015
	var u = clampf(st["vy"] / 10.0, -1.0, 1.0)
	var m = miring * (1.0 - 0.6 * sk)
	var bungkuk = tekan * 0.35
	for r in rangka:
		r["panggul"].rotation = Vector3(0.0, s * 0.13 * kuat, sin(fase * 1.0) * 0.05 * kuat + m * 0.10)
		r["perut"].rotation = Vector3(-0.04 * kuat + nafas - bungkuk * 0.5 - 0.10 * lk * (1.0 - absf(u)), -s * 0.13 * kuat + m * 0.10, -sin(fase) * 0.05 * kuat + m * 0.07)
		r["badanatas"].rotation = Vector3(-0.05 * kuat - 0.12 * gk - bungkuk * 0.5 + lk * (0.16 * maxf(0.0, u) - 0.12 * (1.0 - absf(u))), -s * 0.2 * kuat + m * 0.14, m * 0.07)
		r["leher"].rotation = Vector3(0.35 * tk + 0.3 * gk - 0.35 * sk + bungkuk * 0.6, s * 0.1 * kuat + m * 0.08, m * 0.06)
		r["kepala"].rotation = Vector3(0.12 * kuat + 0.45 * tk + 0.4 * gk - 0.35 * sk + bungkuk * 0.6 + lk * (0.10 - 0.14 * minf(0.0, u) * -1.0), s * 0.09 * kuat + m * 0.08, m * 0.06)


func _pose_gerak(st):
	var g = waktu
	if lk > 0.01 and tk < 0.5:
		_pose_lompat(st, lk * (1.0 - tk))
	if tk > 0.01:
		var a = sin(g * 3.1) * 0.07
		var b = sin(g * 2.3 + 1.0) * 0.06
		_pose(tk, [Vector3(-0.1 + a, 0.0, -0.07 - miring * 0.22), Vector3(0.04 - a, 0.0, 0.07 - miring * 0.22), -0.16 + b, -0.42 - b,
			Vector3(-0.3 + b, 0.0, -0.42 + b - 0.35 * maxf(0.0, miring)), Vector3(2.95 + a * 0.6, 0.0, 0.06), 0.22, 0.08, -0.5, -0.5])
		var naik = maxf(0.0, (st["terbang"] - 6.3) / 0.7)
		badan_putar = badan_putar.lerp(Vector3(-0.98 + naik * 0.6 + a * 0.4, -miring * 0.18, -miring * 0.62), tk)
		badan_letak = badan_letak.lerp(Vector3(0.0, 0.5, 0.9), tk)
	if sk > 0.01:
		# meluncur: satu kaki lurus, satu ditekuk, tangan kiri menyapu tanah
		var a = sin(g * 46.0) * 0.018
		_pose(sk, [Vector3(0.14 + a, 0.0, -0.10 - miring * 0.15), Vector3(1.08, 0.0, 0.14), -0.08, -1.78,
			Vector3(-0.8 + a, 0.0, -0.6), Vector3(1.15, 0.0, 0.62), 0.22, 0.75, 0.15, -0.2])
		badan_putar = badan_putar.lerp(Vector3(1.12, -0.22 - miring * 0.35, -miring * 0.16), sk)
		# pinggul turun lebih dulu, baru badan rebah
		badan_letak = badan_letak.lerp(Vector3(0.0, -0.1 + a * 0.4 - sin(sk * PI) * 0.06, -0.75), sk)
	if gk > 0.01:
		var a = sin(g * 7.0) * 0.05
		_pose(gk, [Vector3(0.62 + a, 0.0, 0.0), Vector3(-0.12 - a, 0.0, 0.0), -1.35 + a, -0.12, Vector3(-0.55, 0.0, -0.5), Vector3(2.72 + a, 0.0, 0.02), 1.75, 0.04, -0.5, -0.5])
		var m = clampf((st["turbo"] - 4.55) / 0.45, 0.0, 1.0)
		badan_putar = badan_putar.lerp(Vector3(-0.86 + m * 0.8, m * m * TAU - miring * 0.15, -miring * 0.68), gk)
		badan_letak = badan_letak.lerp(Vector3(0.0, 0.95 + sin(g * 4.3) * 0.07 + m * 0.25, 0.55), gk)


# Lompat: menolak, menekuk di puncak, lalu membuka kaki untuk mendarat. Mengalir mengikuti laju naik turun
func _pose_lompat(st, k):
	var u = clampf(st["vy"] / 10.0, -1.0, 1.0)
	var tolak = smoothstep(0.15, 0.95, u)
	var turun = smoothstep(0.1, 0.9, -u)
	var puncak = 1.0 - tolak - turun
	var A = [Vector3(1.20, 0, -0.04), Vector3(-0.62, 0, 0.04), Vector3(-1.55, 0, 0), Vector3(-0.22, 0, 0), Vector3(-0.95, 0, -0.25), Vector3(1.95, 0, 0.18), Vector3(0.95, 0, 0), Vector3(0.85, 0, 0), Vector3(-0.1, 0, 0), Vector3(-0.75, 0, 0)]
	var B = [Vector3(1.30, 0, -0.10), Vector3(0.62, 0, 0.12), Vector3(-1.62, 0, 0), Vector3(-1.72, 0, 0), Vector3(0.15, 0, -0.85), Vector3(1.15, 0, 0.75), Vector3(0.75, 0, 0), Vector3(0.7, 0, 0), Vector3(-0.2, 0, 0), Vector3(-0.45, 0, 0)]
	var C = [Vector3(0.62, 0, -0.08), Vector3(0.12, 0, 0.10), Vector3(-0.42, 0, 0), Vector3(-0.55, 0, 0), Vector3(0.55, 0, -1.10), Vector3(0.85, 0, 1.05), Vector3(0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.05, 0, 0), Vector3(0.1, 0, 0)]
	var q = []
	for i in range(A.size()):
		q.append(A[i] * tolak + B[i] * puncak + C[i] * turun)
	_pose_sisi(k, q)
	sudut["kakiL"].z += -0.22 * maxf(0.0, -miring) * k
	sudut["kakiR"].z += 0.22 * maxf(0.0, miring) * k
	badan_putar = badan_putar.lerp(Vector3(-0.10 * tolak - 0.26 * puncak - 0.12 * turun, -miring * 0.42, -miring * 0.40), k)
	badan_letak = badan_letak.lerp(Vector3.ZERO, k)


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
