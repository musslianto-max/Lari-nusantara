extends Node3D
# Petugas keamanan stasiun yang mengejar. Ia tidak meniru lompatan pelari

const Dunia = preload("res://skrip/dunia.gd")

var sisa = 0.0
var jauh = 6.0
var lantai = 0.0
var rangka = {}
var waktu = 0.0


func siapkan():
	var m = load("res://model/petugas.glb").instantiate()
	add_child(m)
	rangka = Dunia.sendi(m)
	Dunia.poles(m, true)
	scale = Vector3(1.06, 1.06, 1.06)
	visible = false


func ulang():
	sisa = 3.2
	jauh = 3.4
	lantai = 0.0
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
	position.x += (x + 0.62 * sisi - position.x) * minf(1.0, dt * 5.0)
	position.z = jauh
	position.y += (lantai - position.y) * minf(1.0, dt * 12.0)
	var diam = st["kalah"]
	var f = 0.0 if diam else waktu * 13.0
	var s = 0.0 if diam else sin(f)
	rangka["badan"].position.y = absf(s) * 0.05
	rangka["badan"].rotation.x = 0.0 if diam else -0.16
	rangka["kakiL"].rotation.x = s
	rangka["kakiR"].rotation.x = -s
	rangka["lututL"].rotation.x = -0.05 if diam else -0.2 - maxf(0.0, cos(f)) * 1.4
	rangka["lututR"].rotation.x = -0.05 if diam else -0.2 - maxf(0.0, -cos(f)) * 1.4
	rangka["tanganL"].rotation.x = -s * 0.8
	rangka["sikuL"].rotation.x = 0.3 if diam else 1.4
	rangka["tanganR"].rotation.x = 1.45 + sin(waktu * 9.0) * 0.18
	rangka["sikuR"].rotation.x = 0.45
	rangka["panggul"].rotation.y = -s * 0.12
	rangka["perut"].rotation.y = s * 0.12
	rangka["badanatas"].rotation = Vector3(-0.05, s * 0.18, 0.0)
	rangka["kepala"].rotation = Vector3(0.12, -s * 0.18, 0.0)
	for q in ["L", "R"]:
		rangka["tapak" + q].rotation.x = clampf(-(rangka["kaki" + q].rotation.x + rangka["lutut" + q].rotation.x) * 0.35, -0.7, 0.3)
