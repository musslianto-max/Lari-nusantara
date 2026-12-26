extends Node3D
# Aturan permainan: gerak, rintangan, tabrakan, jetpack, Gatotkaca, dan finish

const Dunia = preload("res://skrip/dunia.gd")
const Pemain = preload("res://skrip/pemain.gd")
const Petugas = preload("res://skrip/petugas.gd")
const Efek = preload("res://skrip/efek.gd")
const Suara = preload("res://skrip/suara.gd")
const Hud = preload("res://skrip/hud.gd")
const Cuaca = preload("res://skrip/cuaca.gd")
const Warna = preload("res://skrip/warna.gd")
const Gerak = preload("res://skrip/gerak.gd")
const Halang = preload("res://skrip/halang.gd")

const TUJUAN = 1000.0
const PENUH = 300.0
const LEBAR = 2.4
const LK = 6.5
const HK = 2.9
const BERKAS = "user://rekor.cfg"

var dunia: Node3D
var cuaca: Node3D
var warna = Warna.new()
var pemain: Node3D
var petugas: Node3D
var efek: Node3D
var suara: Node
var hud: CanvasLayer
var kamera: Camera3D
var gerbang: Node3D

var benda = []
var bebas = [-1, 0, 1]
var lari = false
var berhenti = false
var menang = false
var kalah = false
var jalur = 0
var jalur_lama = 0
var x = 0.0
var vx = 0.0
var pesan_loncat = 0.0
var kam_x = 0.0
var kam_y = 0.0
var y = 0.0
var vy = 0.0
var napak = true
var laju = 13.0
var jarak = 0.0
var baris = 0.0
var koin = 0
var nyawa = 3
var kebal = 0.0
var sakit = 0.0
var mati = 0.0
var slide = 0.0
var terbang = 0.0
var turbo = 0.0
var energi = 0.0
var guncang = 0.0
var waktu = 0.0
var kaki = 0
var runtut = 0
var koin_akhir = -9.0
var rekor = 0
var grafik = true
var sentuh = Vector2.ZERO
var terpakai = true


func _ready():
	randomize()
	dunia = Dunia.new()
	add_child(dunia)
	dunia.siapkan()
	pemain = Pemain.new()
	add_child(pemain)
	pemain.siapkan()
	petugas = Petugas.new()
	add_child(petugas)
	petugas.siapkan()
	efek = Efek.new()
	add_child(efek)
	efek.siapkan()
	efek.pasang_api(pemain.jet)
	suara = Suara.new()
	add_child(suara)
	suara.siapkan()
	cuaca = Cuaca.new()
	add_child(cuaca)
	cuaca.siapkan(dunia, suara)
	gerbang = dunia.model("finish")
	add_child(gerbang)
	gerbang.visible = false
	kamera = Camera3D.new()
	kamera.fov = 72.0
	kamera.near = 0.15
	kamera.far = 300.0
	add_child(kamera)
	kamera.make_current()
	Dunia.bergerak(pemain)
	hud = Hud.new()
	add_child(hud)
	hud.siapkan(self)
	var c = ConfigFile.new()
	if c.load(BERKAS) == OK:
		rekor = int(c.get_value("main", "rekor", 0))
		grafik = bool(c.get_value("main", "grafik", true))
		cuaca.pilihan = clampi(int(c.get_value("main", "cuaca", 0)), 0, 3)
		hud.t_cuaca.text = "Cuaca: " + Cuaca.NAMA[cuaca.pilihan]
		warna.pilihan = clampi(int(c.get_value("main", "warna", 0)), 0, Warna.NAMA.size() - 1)
		hud.t_warna.text = "Warna: " + Warna.NAMA[warna.pilihan]
	_pasang_grafik()


func mulai():
	for b in benda:
		b["n"].queue_free()
	benda.clear()
	bebas = [-1, 0, 1]
	jalur = 0
	jalur_lama = 0
	x = 0.0
	vx = 0.0
	pesan_loncat = 0.0
	y = 0.0
	vy = 0.0
	napak = true
	laju = 13.0
	jarak = 0.0
	baris = 0.0
	koin = 0
	nyawa = 3
	kebal = 0.0
	sakit = 0.0
	mati = 0.0
	slide = 0.0
	terbang = 0.0
	turbo = 0.0
	energi = 0.0
	menang = false
	kalah = false
	gerbang.visible = false
	pemain.ulang()
	petugas.ulang()
	cuaca.ulang()
	for i in range(5):
		_baris(-30.0 - i * 15.0)
	suara.mulai()
	suara.main("bel")
	suara.main("peluit")
	hud.sembunyi_menu()
	lari = true


# ---------- tombol
func tombol_utama():
	if berhenti:
		tombol_jeda()
	else:
		mulai()


func tombol_jeda():
	if not lari:
		return
	berhenti = not berhenti
	if berhenti:
		hud.tampil_menu("Istirahat dulu", "Lanjut lari")
	else:
		hud.sembunyi_menu()


func tombol_suara():
	suara.suara_nyala = not suara.suara_nyala
	hud.t_suara.text = "Suara: Nyala" if suara.suara_nyala else "Suara: Mati"


func tombol_musik():
	suara.musik_nyala = not suara.musik_nyala
	hud.t_musik.text = "Musik: Nyala" if suara.musik_nyala else "Musik: Mati"


func tombol_grafik():
	grafik = not grafik
	_pasang_grafik()
	_simpan()


func tombol_warna():
	warna.pilihan = (warna.pilihan + 1) % Warna.NAMA.size()
	hud.t_warna.text = "Warna: " + Warna.NAMA[warna.pilihan]
	_simpan()


func tombol_cuaca():
	cuaca.pilihan = (cuaca.pilihan + 1) % 4
	hud.t_cuaca.text = "Cuaca: " + Cuaca.NAMA[cuaca.pilihan]
	_simpan()


func _pasang_grafik():
	cuaca.atur_mutu(grafik)
	dunia.atur_mutu(grafik)
	hud.t_grafik.text = "Grafik: Tinggi" if grafik else "Grafik: Ringan"


func _simpan():
	var c = ConfigFile.new()
	c.set_value("main", "rekor", rekor)
	c.set_value("main", "grafik", grafik)
	c.set_value("main", "cuaca", cuaca.pilihan)
	c.set_value("main", "warna", warna.pilihan)
	c.save(BERKAS)


func pakai_turbo():
	if lari and not berhenti and mati <= 0.0 and energi >= PENUH and turbo <= 0.0:
		turbo = 5.0
		energi = 0.0
		pemain.ganti_wujud(true)
		efek.ledakan(pemain.pusat())
		efek.gelombang_kejut(Vector3(x, y, 0.0))
		hud.kilatkan(Color(1.0, 0.85, 0.5, 0.85))
		suara.main("turbo")


# ---------- masukan
func gerak(arah):
	if not lari or berhenti or mati > 0.0:
		return
	var dulu = jalur
	if arah == "kiri":
		jalur = maxi(-1, jalur - 1)
	elif arah == "kanan":
		jalur = mini(1, jalur + 1)
	elif arah == "atas":
		if napak:
			_loncat()
		elif terbang <= 0.0:
			# geseran sesaat sebelum mendarat tetap dihitung
			pesan_loncat = 0.16
	elif arah == "bawah":
		pesan_loncat = 0.0
		slide = 0.8
		if not napak:
			vy = -14.0
		suara.main("runduk")
	if jalur != dulu:
		jalur_lama = dulu
		suara.main("geser")


func _loncat():
	vy = 10.0
	napak = false
	slide = 0.0
	pesan_loncat = 0.0
	suara.main("loncat")


func _unhandled_input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			sentuh = e.position
			terpakai = false
		else:
			terpakai = true
	elif e is InputEventScreenDrag:
		if terpakai:
			return
		var d = e.position - sentuh
		if maxf(absf(d.x), absf(d.y)) < 46.0:
			return
		terpakai = true
		if absf(d.x) > absf(d.y):
			gerak("kanan" if d.x > 0.0 else "kiri")
		else:
			gerak("bawah" if d.y > 0.0 else "atas")
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_LEFT:
			gerak("kiri")
		elif e.keycode == KEY_RIGHT:
			gerak("kanan")
		elif e.keycode == KEY_UP:
			gerak("atas")
		elif e.keycode == KEY_DOWN:
			gerak("bawah")
		elif e.keycode == KEY_SPACE:
			pakai_turbo()


# ---------- rintangan
func _tambah(jenis, nama, l, z, tinggi = 0.0, tanjak = false):
	var n = dunia.model(nama)
	add_child(n)
	n.position = Vector3(l * LEBAR, tinggi, z)
	dunia.nyalakan(n, nama)
	Dunia.bergerak(n)
	benda.append({"n": n, "jenis": jenis, "tanjak": tanjak, "nama": nama, "hit": 0.0, "h": tinggi, "bunyi": false})


func _acak(daftar):
	return daftar[randi() % daftar.size()]


# Selalu ada jalur aman: jalur terbuka di baris ini juga terbuka di baris sebelumnya
func _baris(z):
	var aman = _acak(bebas)
	var lain = []
	for l in [-1, 0, 1]:
		if l != aman:
			lain.append(l)
	lain.shuffle()
	var banyak = 0
	if randf() > 0.2:
		banyak = 1 if randf() < 0.5 else 2
	var isi = lain.slice(0, banyak)
	var baru = []
	for l in [-1, 0, 1]:
		if not isi.has(l):
			baru.append(l)
	var atap = 9
	for l in isi:
		if bebas.has(l) and randf() < 0.45:
			_tambah("kereta", "kereta_%d" % (3 + randi() % 2), l, z, 0.0, true)
			atap = l
		else:
			_tambah("kereta", "kereta_%d" % (randi() % 3), l, z)
	if banyak < 2 or randf() < 0.6:
		for l in baru:
			if randf() < 0.55:
				if randf() < 0.5:
					_tambah("lompat", _acak(["troli", "barikade"]), l, z - 1.0)
				else:
					_tambah("luncur", "portal", l, z - 1.0)
	if terbang <= 0.0 and randf() < 0.07:
		_tambah("jetpack", "jetpack", aman, z - 5.0, 1.1)
	var naik = atap != 9 and randf() < 0.7
	for i in range(6):
		if naik:
			_tambah("koin", "koin", atap, z + 5.0 - i * 1.7, HK + 0.9)
		else:
			_tambah("koin", "koin", aman, z + 6.0 - i, 0.9)
	bebas = baru


func _lantai():
	var f = 0.0
	for b in benda:
		if b["jenis"] != "kereta" or b["hit"] != 0.0:
			continue
		var p = b["n"].position
		if absf(p.x - x) > 1.25:
			continue
		var z = -p.z
		var h = -1.0
		if absf(z) <= LK + 0.3:
			h = HK
		elif b["tanjak"] and z > LK and z < LK + 4.0:
			h = HK * (LK + 4.0 - z) / 4.0
		if h > f and (y >= h - 0.75 or (kebal > 0.0 and h == HK)):
			f = h
	return f


func _tabrak(b):
	if kebal > 0.0:
		return
	nyawa -= 1
	petugas.sisa = 3.4
	var p = b["n"].position
	if b["jenis"] == "kereta":
		if absf(p.z) < LK - 0.6 and jalur_lama != jalur:
			jalur = jalur_lama
		elif nyawa > 0:
			vy = 6.0
			napak = false
	else:
		b["hit"] = 1.0 if p.x > x else -1.0
	kebal = 2.2
	sakit = 0.8
	guncang = 0.45
	laju = maxf(11.0, laju * 0.7)
	hud.kilatkan(Color(0.88, 0.12, 0.1, 0.55))
	suara.main("nabrak")
	suara.main("peluit")
	Input.vibrate_handheld(150)
	if nyawa <= 0:
		mati = 1.4


func _selesai(berhasil):
	lari = false
	menang = berhasil
	kalah = not berhasil
	pemain.visible = true
	var d = int(minf(jarak, TUJUAN))
	if d > rekor:
		rekor = d
		_simpan()
	if berhasil:
		suara.main("menang")
		hud.tampil_menu("FINISH! Kamu menang!\n1.000 m, %d koin, sisa nyawa %d" % [koin, nyawa], "Main lagi")
	else:
		suara.main("kalah")
		hud.tampil_menu("Tertangkap petugas!\nJarak %d m, %d koin. Rekor %d m" % [d, koin, rekor], "Lari lagi")


# ---------- putaran utama
func _process(delta):
	if berhenti:
		return
	var dt = minf(delta, 0.05)
	waktu += dt
	var langkah = 0.0
	if lari and mati > 0.0:
		mati -= dt
		for b in benda:
			_lempar(b, dt)
		if mati <= 0.0:
			_selesai(false)
	elif lari:
		langkah = _lari(dt)
	var st = _keadaan()
	pemain.position = Vector3(x, y, 0.0)
	if menang:
		pemain.position.y = absf(sin(waktu * 6.0)) * 0.7
	pemain.visible = not lari or sakit > 0.0 or kebal <= 0.0 or int(kebal * 10.0) % 2 == 0
	pemain.perbarui(dt, st)
	petugas.perbarui(dt, st, x, y)
	_petugas_menabrak()
	dunia.perbarui(dt, langkah, jarak)
	cuaca.perbarui(dt, jarak, laju * (1.9 if turbo > 0.0 else 1.0), lari and mati <= 0.0, grafik)
	dunia.film.material.set_shader_parameter("tetes", cuaca.hujan if grafik else 0.0)
	warna.perbarui(dt, dunia.film.material, cuaca, turbo > 0.0, clampf(sakit / 0.8, 0.0, 1.0) if nyawa > 0 else 0.6)
	Halang.perbarui(pemain, petugas, benda, dunia.info["awal"] + jarak, grafik)
	var tenaga = 0.0
	if terbang > 0.0 and lari and mati <= 0.0:
		tenaga = clampf((7.05 - terbang) * 3.0 + 0.2, 0.0, 1.0)
		if terbang < 0.7:
			tenaga *= randf_range(0.5, 1.0)
	efek.perbarui(dt, pemain.pusat(), pemain.mulut_jet(), tenaga, turbo > 0.0 and lari, slide > 0.0 and napak and lari)
	suara.perbarui(dt, lari and mati <= 0.0, terbang > 0.0, turbo > 0.0, laju)
	hud.perbarui(dt, st)
	_kamera(dt)


func _keadaan():
	var angin = 0.0
	if lari and mati <= 0.0:
		angin = laju * (1.7 if turbo > 0.0 else 1.0) + (12.0 if terbang > 0.0 else 0.0)
	return {"lari": lari and mati <= 0.0, "laju": laju, "terbang": terbang, "turbo": turbo, "napak": napak, "slide": slide, "vx": vx if lari and mati <= 0.0 else 0.0, "menang": menang, "kalah": kalah, "mati": mati, "sakit": sakit, "vy": vy, "angin": angin, "jarak": jarak, "tujuan": TUJUAN, "koin": koin, "nyawa": maxi(0, nyawa), "energi": energi / PENUH}


func _lari(dt):
	laju = minf(30.0, laju + dt * 0.25)
	var mv = laju * (1.9 if turbo > 0.0 else 1.0) * dt
	if turbo > 0.0:
		turbo -= dt
		if turbo <= 0.0:
			turbo = 0.0
			kebal = 1.5
			efek.ledakan(pemain.pusat())
			pemain.ganti_wujud(false)
	else:
		energi = minf(PENUH, energi + mv)
	jarak += mv
	baris += mv
	if baris >= 15.0:
		baris -= 15.0
		if jarak < TUJUAN - 110.0:
			_baris(-90.0)
	gerbang.visible = jarak > TUJUAN - 90.0
	gerbang.position.z = jarak - TUJUAN
	# pindah jalur: menambah laju, meluncur, lalu mengerem halus (sekitar 0,2 detik)
	var geser = Gerak.pegas(x, vx, jalur * LEBAR, 21.0, 0.9, dt)
	x = geser[0]
	vx = geser[1]

	var tadi = napak
	vy -= 28.0 * dt
	y += vy * dt
	var f = _lantai()
	if y <= f and (vy <= 0.0 or y < f - 0.8):
		if f - y > 0.8:
			y += (f - y) * minf(1.0, dt * 13.0)
		else:
			y = f
		vy = 0.0
		napak = true
	else:
		napak = false
	if napak and not tadi and terbang <= 0.0:
		suara.main("mendarat")
		if pesan_loncat > 0.0:
			_loncat()
	pesan_loncat = maxf(0.0, pesan_loncat - dt)
	if terbang > 0.0:
		terbang -= dt
		napak = false
		slide = 0.0
		vy = 0.0
		y += (6.0 + sin(waktu * 2.1) * 0.22 - y) * minf(1.0, dt * (2.4 if terbang > 6.4 else 4.0))
		if terbang <= 0.0:
			terbang = 0.0
			kebal = 1.8
			suara.main("jetMati")
	slide = maxf(0.0, slide - dt)
	kebal = maxf(0.0, kebal - dt)
	sakit = maxf(0.0, sakit - dt)

	var k = 1 if sin(pemain.fase) > 0.0 else 0
	if k != kaki:
		kaki = k
		if napak and slide <= 0.0 and sakit <= 0.0 and turbo <= 0.0:
			suara.main("langkah", randf_range(0.9, 1.1))
			if y < 0.2:
				efek.langkah(Vector3(x + (0.1 if k == 0 else -0.1), 0.08, 0.15), laju, cuaca.basah)
	_periksa(dt, mv)
	if jarak >= TUJUAN and mati <= 0.0:
		_selesai(true)
	return mv


func _lempar(b, dt):
	if b["hit"] == 0.0:
		return
	var n = b["n"]
	n.position.x += b["hit"] * dt * 9.0
	n.position.y += dt * 5.0
	n.rotation.z -= b["hit"] * dt * 4.0
	n.rotation.x += dt * 3.0


func _periksa(dt, mv):
	var sisa = []
	for b in benda:
		var n = b["n"]
		var jenis = b["jenis"]
		n.position.z += mv
		var dx = absf(n.position.x - x)
		var z = absf(n.position.z)
		var hilang = n.position.z > (16.0 if jenis == "kereta" else 9.0)
		if jenis == "koin":
			n.rotation.y += dt * 4.0
			var tuju = y + 0.9 if terbang > 0.0 else b["h"]
			n.position.y += (tuju - n.position.y) * minf(1.0, dt * 6.0)
			if z < 0.9 and dx < 0.9 and (terbang > 0.0 or turbo > 0.0 or absf(y + 0.9 - b["h"]) < 1.35):
				hilang = true
				koin += 1
				runtut = mini(runtut + 1, 8) if waktu - koin_akhir < 0.7 else 0
				koin_akhir = waktu
				suara.main("koin", pow(2.0, runtut / 12.0))
		elif jenis == "jetpack":
			n.rotation.y += dt * 3.0
			if z < 0.9 and dx < 1.0 and y < 1.9:
				hilang = true
				terbang = 7.0
				suara.main("jetpack")
		elif b["hit"] != 0.0:
			_lempar(b, dt)
		elif mati <= 0.0:
			_rintangan(b, dx, z)
		if hilang:
			n.queue_free()
		else:
			sisa.append(b)
	benda = sisa


func _rintangan(b, dx, z):
	var jenis = b["jenis"]
	var kereta = jenis == "kereta"
	if kereta and not b["bunyi"] and b["n"].position.z > -34.0:
		b["bunyi"] = true
		if randf() < 0.3:
			suara.main("klakson", randf_range(0.85, 1.0))
	if dx >= (1.45 if kereta else 1.2) or z >= (LK + 0.3 if kereta else 0.6) or y >= (HK - 0.75 if kereta else 1.95):
		return
	if turbo > 0.0:
		var sisi = 1.0 if randf() < 0.5 else -1.0
		if b["n"].position.x > x + 0.1:
			sisi = 1.0
		elif b["n"].position.x < x - 0.1:
			sisi = -1.0
		b["hit"] = sisi * 1.7
		guncang = 0.3
		efek.ledakan(Vector3(x, 1.2, -0.6))
		suara.main("pental")
	elif terbang <= 0.0:
		if kereta or (jenis == "lompat" and y < 0.95) or (jenis == "luncur" and slide <= 0.0):
			_tabrak(b)


func _petugas_menabrak():
	if not petugas.visible:
		return
	for b in benda:
		if (b["jenis"] == "lompat" or b["jenis"] == "luncur") and b["hit"] == 0.0:
			var p = b["n"].position
			if absf(p.z - petugas.position.z) < 0.6 and absf(p.x - petugas.position.x) < 1.35:
				b["hit"] = 1.0 if p.x > petugas.position.x else -1.0


func _kamera(dt):
	guncang = maxf(0.0, guncang - dt)
	var getar = guncang + pemain.tk * 0.035
	# kamera menyusul sedikit di belakang gerakan, tidak menempel kaku
	kam_x = lerpf(kam_x, x * 0.72, 1.0 - exp(-13.0 * dt))
	kam_y = lerpf(kam_y, y * 0.68, 1.0 - exp(-16.0 * dt))
	var kx = kam_x
	var turun = kam_y - pemain.tekan * 0.13
	kamera.position = Vector3(kx + randf_range(-0.5, 0.5) * getar, 3.15 + turun + randf_range(-0.5, 0.5) * getar, 4.1)
	kamera.look_at(Vector3(kx, 1.15 + turun, -6.0), Vector3.UP)
	kamera.rotate_object_local(Vector3.BACK, -pemain.miring * 0.018)
	var fov = 72.0 + pemain.tk * 9.0 + (7.0 if turbo > 0.0 else 0.0)
	kamera.fov += (fov - kamera.fov) * minf(1.0, dt * 4.0)
