extends RefCounted
# Bentuk sederhana semua benda bergerak, dikirim ke shader tiap bingkai lewat gambar kecil:
# baris 0-15 ruas tubuh dua orang, 16-17 bola pembungkusnya, 18 jumlah kotak, 20-27 kotak kereta dan rintangan

const RUAS = [["panggul", "leher", 0.16], ["leher", "kepala", 0.105], ["kakiL", "lututL", 0.085], ["kakiR", "lututR", 0.085],
	["lututL", "tapakL", 0.06], ["lututR", "tapakR", 0.06], ["tanganL", "sikuL", 0.05], ["tanganR", "sikuR", 0.05]]
# tengah dan setengah ukuran, terhadap titik asal model
const KOTAK = {"kereta": [Vector3(0.0, 1.62, 0.1), Vector3(1.04, 1.26, 6.45)], "troli": [Vector3(0.0, 0.62, 0.0), Vector3(0.80, 0.42, 0.42)],
	"barikade": [Vector3(0.0, 0.50, 0.0), Vector3(0.90, 0.42, 0.20)], "portal": [Vector3(0.0, 1.65, 0.05), Vector3(1.0, 0.34, 0.07)]}

static var _isi: Image
static var _gambar: ImageTexture


static func gambar():
	if _gambar == null:
		_isi = Image.create_empty(2, 32, false, Image.FORMAT_RGBAF)
		_gambar = ImageTexture.create_from_image(_isi)
	return _gambar


static func _titik(x, y, v, w = 0.0):
	_isi.set_pixel(x, y, Color(v.x, v.y, v.z, w))


static func _orang(nomor, rangka, tampak, skala, geser):
	if not tampak:
		_titik(0, 16 + nomor, Vector3.ZERO, 0.0)
		return
	for i in range(RUAS.size()):
		var r = RUAS[i]
		var a = rangka[r[0]].letak().origin
		var b = rangka[r[1]].letak()
		var c = b.origin
		if r[1] == "kepala":
			c = b * Vector3(0.0, 0.10, 0.0)
		_titik(0, nomor * 8 + i, a - geser, r[2] * skala)
		_titik(1, nomor * 8 + i, c - geser)
	_titik(0, 16 + nomor, rangka["panggul"].letak().origin - geser, 5.5)


static func perbarui(pemain, petugas, benda, geser_z, nyala):
	gambar()
	var geser = Vector3(0.0, 0.0, geser_z)
	_orang(0, pemain.rangka[1 if pemain.gatot.visible else 0], nyala, 1.17, geser)
	_orang(1, petugas.rangka, nyala and petugas.visible, 1.06, geser)
	var calon = []
	if nyala:
		for b in benda:
			var jenis = b["jenis"]
			if b["hit"] != 0.0 or jenis == "koin" or jenis == "jetpack":
				continue
			calon.append([absf(b["n"].position.z + 8.0), b])
		calon.sort_custom(func(p, q): return p[0] < q[0])
	var n = mini(8, calon.size())
	for i in range(n):
		var b = calon[i][1]
		var k = KOTAK["kereta"] if b["jenis"] == "kereta" else KOTAK.get(b["nama"], KOTAK["troli"])
		_titik(0, 20 + i, b["n"].position + k[0] - geser)
		_titik(1, 20 + i, k[1])
	_titik(0, 18, Vector3(n, 0.0, 0.0))
	_gambar.update(_isi)
