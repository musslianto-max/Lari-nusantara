extends RefCounted
# Gaya warna gambar. Tiap gaya adalah satu set nilai; cuaca dan kejadian menggesernya sedikit

const NAMA = ["Sinema", "Natural", "Hangat", "Dingin", "Tajam", "Hitam Putih"]
const NETRAL = {"angkat": Vector3.ZERO, "gama": Vector3.ONE, "puncak": Vector3.ONE, "rona_gelap": Vector3.ZERO, "rona_terang": Vector3.ZERO, "kontras": 1.0, "jenuh": 1.0, "hidup": 0.0}
const GAYA = [
	# bayangan kebiruan, sorotan keemasan
	{"angkat": Vector3(0.000, 0.006, 0.014), "gama": Vector3(1.03, 1.02, 1.03), "puncak": Vector3(1.05, 1.01, 0.96), "rona_gelap": Vector3(-0.022, 0.010, 0.034), "rona_terang": Vector3(0.040, 0.010, -0.040), "kontras": 1.12, "jenuh": 1.02, "hidup": 0.14},
	{},
	# film lama: hitam pudar, kuning lembut
	{"angkat": Vector3(0.030, 0.020, 0.010), "gama": Vector3(1.06, 1.02, 0.95), "puncak": Vector3(1.04, 0.99, 0.88), "rona_gelap": Vector3(0.012, 0.002, -0.004), "rona_terang": Vector3(0.020, 0.008, -0.030), "kontras": 0.98, "jenuh": 0.90},
	# malam dingin
	{"angkat": Vector3(0.000, 0.006, 0.018), "gama": Vector3(0.96, 1.01, 1.08), "puncak": Vector3(0.94, 1.00, 1.08), "rona_gelap": Vector3(-0.012, 0.004, 0.026), "rona_terang": Vector3(-0.012, 0.004, 0.020), "kontras": 1.08, "jenuh": 0.82},
	# warna kuat seperti layar toko
	{"gama": Vector3(1.05, 1.05, 1.05), "puncak": Vector3(1.03, 1.03, 1.03), "kontras": 1.12, "jenuh": 1.20, "hidup": 0.30},
	{"gama": Vector3(1.08, 1.08, 1.08), "puncak": Vector3(1.06, 1.06, 1.06), "kontras": 1.22, "jenuh": 0.0},
]

var pilihan = 0
var kini = {}


func _tujuan(cuaca, gatot, luka):
	var t = NETRAL.duplicate()
	for k in GAYA[pilihan]:
		t[k] = GAYA[pilihan][k]
	# hujan mendingin, kabut memudar, tapi hanya sedikit supaya gaya pilihan tetap terasa
	var h = cuaca.hujan
	var b = cuaca.kabut * cuaca.kabut
	t["puncak"] *= Vector3.ONE.lerp(Vector3(0.95, 1.0, 1.05), h)
	t["jenuh"] *= 1.0 - 0.10 * h - 0.14 * b
	t["kontras"] *= 1.0 + 0.04 * h - 0.05 * b
	t["angkat"] += Vector3(0.012, 0.013, 0.016) * b
	# Gatotkaca: keemasan. Terluka: pucat kemerahan
	t["rona_terang"] += Vector3(0.050, 0.022, -0.030) * gatot
	t["puncak"] *= Vector3.ONE.lerp(Vector3(1.06, 1.02, 0.94), gatot)
	t["jenuh"] *= 1.0 + 0.10 * gatot - 0.45 * luka
	t["puncak"] *= Vector3.ONE.lerp(Vector3(1.10, 0.92, 0.90), luka)
	return t


func perbarui(dt, bahan, cuaca, gatot, luka):
	var t = _tujuan(cuaca, 1.0 if gatot else 0.0, luka)
	var k = 1.0 - exp(-5.0 * dt)
	for n in t:
		kini[n] = lerp(kini[n], t[n], k) if kini.has(n) else t[n]
		bahan.set_shader_parameter(n, kini[n])
