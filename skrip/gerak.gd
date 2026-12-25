extends RefCounted
# Siklus lari dan pegas, dipakai bersama oleh pelari dan petugas

# fase 0..1 satu kaki: menapak, tumpuan, tolakan, tarik tumit, ayun lutut (derajat)
const WAKTU = [0.0, 0.12, 0.30, 0.42, 0.55, 0.70, 0.82, 0.92]
const PAHA = [32.0, 12.0, -24.0, -19.0, 12.0, 46.0, 56.0, 45.0]
const LUTUT = [-18.0, -34.0, -14.0, -68.0, -108.0, -92.0, -58.0, -26.0]
const TAPAK = [-4.0, 20.0, -14.0, -26.0, -14.0, 2.0, 6.0, 0.0]


static func _kurva(nilai, f):
	f = fposmod(f, 1.0)
	var n = WAKTU.size()
	var i = n - 1
	for k in range(n - 1):
		if f < WAKTU[k + 1]:
			i = k
			break
	var t0 = WAKTU[i]
	var t1 = WAKTU[i + 1] if i < n - 1 else 1.0
	return deg_to_rad(cubic_interpolate(nilai[i], nilai[(i + 1) % n], nilai[(i - 1 + n) % n], nilai[(i + 2) % n], (f - t0) / (t1 - t0)))


# Paha, lutut, dan tapak untuk satu kaki
static func kaki(f):
	return Vector3(_kurva(PAHA, f), _kurva(LUTUT, f), _kurva(TAPAK, f))


# Pegas teredam: kembalikan [posisi, laju]. Dipecah supaya stabil saat bingkai lambat
static func pegas(p, v, tuju, kencang, redam, dt):
	var n = maxi(1, ceili(dt / 0.006))
	var h = dt / n
	for i in range(n):
		v += ((tuju - p) * kencang * kencang - 2.0 * redam * kencang * v) * h
		p += v * h
	return [p, v]
