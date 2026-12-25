extends Node3D
# Petugas keamanan stasiun yang mengejar. Ia tidak meniru lompatan pelari

const Dunia = preload("res://skrip/dunia.gd")
const Gerak = preload("res://skrip/gerak.gd")

var sisa = 0.0
var jauh = 6.0
var lantai = 0.0
var rangka = {}
var waktu = 0.0
var vx = 0.0
var condong = 0.0
var paha = 0.42
var betis = 0.42


func siapkan():
	var m = load("res://model/petugas.glb").instantiate()
	add_child(m)
	rangka = Dunia.sendi(m)
	Dunia.poles(m, true)
	paha = rangka["lututL"].asal.length()
	betis = rangka["tapakL"].asal.length()
	scale = Vector3(1.06, 1.06, 1.06)
	visible = false
	# senter petugas
	var l = SpotLight3D.new()
	add_child(l)
	l.position = Vector3(0.25, 1.35, -0.45)
	l.rotation.x = -0.24
	l.light_color = Color(0.86, 0.93, 1.0)
	l.light_energy = 3.2
	l.spot_range = 15.0
	l.spot_angle = 19.0
	l.shadow_enabled = true
	l.shadow_caster_mask = 2
	l.shadow_blur = 1.4
	l.shadow_bias = 0.08
	l.shadow_normal_bias = 2.0


func ulang():
	sisa = 3.2
	jauh = 3.4
	lantai = 0.0
	vx = 0.0
	condong = 0.0
	position = Vector3(0.62, 0.0, 3.4)


func perbarui(dt, st, x, y):
	waktu += dt
	var bebas = st["terbang"] > 0.0 or st["turbo"] > 0.0
	if st["napak"] and st["terbang"] <= 0.0:
		lantai = y
	if st["lari"]:
		sisa = maxf(0.0, sisa - dt)
	var kejar = sisa > 0.0 and not bebas
	var tuju = 7.0
	if st["mati"] > 0.0 or st["kalah"]:
		tuju = 0.8
	elif kejar:
		tuju = 0.95
	jauh += (tuju - jauh) * minf(1.0, dt * (3.2 if kejar else 1.1))
	visible = jauh < 4.0 and not st["menang"]
	if not visible:
		return
	var sisi = -1.0 if x > 1.5 else 1.0
	var geser = Gerak.pegas(position.x, vx, x + 0.62 * sisi, 9.0, 0.95, dt)
	position.x = geser[0]
	vx = geser[1]
	condong = lerpf(condong, clampf(vx / 7.0, -1.0, 1.0), 1.0 - exp(-12.0 * dt))
	position.z = jauh
	position.y += (lantai - position.y) * minf(1.0, dt * 12.0)
	var diam = st["kalah"]
	var f = waktu * 13.4
	var s = 0.0 if diam else cos(f - 0.2)
	var miring = 0.0 if diam else condong
	var condong_x = 0.0 if diam else -0.15
	var tinggi = 0.0
	for i in range(2):
		var q = "L" if i == 0 else "R"
		var k = Vector3(0.03, -0.06, 0.03) if diam else Gerak.kaki(f / TAU + 0.5 * i)
		rangka["kaki" + q].rotation = Vector3(k.x, 0.0, miring * (0.12 if i == 0 else 0.22))
		rangka["lutut" + q].rotation.x = k.y
		rangka["tapak" + q].rotation.x = k.z
		tinggi = maxf(tinggi, paha * cos(k.x + condong_x) + betis * cos(k.x + k.y + condong_x))
	# telapak selalu di tanah: petugas tidak ikut melompat
	rangka["badan"].position.y = tinggi - (paha + betis) * cos(condong_x)
	rangka["badan"].rotation = Vector3(condong_x, -miring * 0.35, -miring * 0.2)
	rangka["tanganL"].rotation = Vector3(-0.1 - s * 0.7, 0.0, -0.14)
	rangka["sikuL"].rotation.x = 0.3 if diam else 1.4 - s * 0.3
	rangka["tanganR"].rotation.x = 1.45 + sin(waktu * 9.0) * 0.18
	rangka["sikuR"].rotation.x = 0.45
	rangka["panggul"].rotation.y = s * 0.12
	rangka["perut"].rotation.y = -s * 0.12
	rangka["badanatas"].rotation = Vector3(-0.05, -s * 0.18 + miring * 0.12, 0.0)
	rangka["kepala"].rotation = Vector3(0.12, s * 0.18 + miring * 0.15, 0.0)
