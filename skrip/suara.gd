extends Node
# Semua suara dan musik

const DAFTAR = ["loncat", "mendarat", "geser", "runduk", "jetpack", "jetMati", "turbo", "nabrak", "pental", "kalah", "menang", "klakson", "peluit", "bel", "langkah", "koin", "guntur_0", "guntur_1"]
const KERAS = {"langkah": -14.0, "koin": -7.0, "geser": -9.0, "klakson": -10.0, "pental": -5.0, "bel": -8.0, "peluit": -9.0, "mendarat": -6.0, "loncat": -6.0, "guntur_0": -5.0, "guntur_1": -9.0, "turbo": -3.0}

var klip = {}
var kolam = []
var nomor = 0
var jet: AudioStreamPlayer
var angin: AudioStreamPlayer
var musik: AudioStreamPlayer
var hujan: AudioStreamPlayer
var hujan_db = -70.0
var tiup = 0.0
var suara_nyala = true
var musik_nyala = true


func siapkan():
	for nama in DAFTAR:
		klip[nama] = load("res://suara/" + nama + ".wav")
	for i in range(14):
		var p = AudioStreamPlayer.new()
		add_child(p)
		kolam.append(p)
	jet = _putar("putar_jet")
	angin = _putar("putar_angin")
	musik = _putar("musik")
	hujan = _putar("putar_hujan")


func _putar(nama):
	var p = AudioStreamPlayer.new()
	p.stream = load("res://suara/" + nama + ".wav")
	p.volume_db = -70.0
	add_child(p)
	p.finished.connect(p.play)
	return p


func mulai():
	if not musik.playing:
		musik.play()
	if not jet.playing:
		jet.play()
	if not angin.playing:
		angin.play()
	if not hujan.playing:
		hujan.play()


func main(nama, nada = 1.0):
	if not suara_nyala:
		return
	var p = kolam[nomor]
	nomor = (nomor + 1) % kolam.size()
	p.stream = klip[nama]
	p.volume_db = KERAS.get(nama, -4.0)
	p.pitch_scale = nada
	p.play()


func cuaca(h, a, _tinggi):
	hujan_db = -70.0 if h < 0.02 else lerpf(-34.0, -13.0, sqrt(h))
	tiup = a


func _menuju(p, tujuan, dt):
	p.volume_db = lerpf(p.volume_db, tujuan, minf(1.0, dt * 6.0))


func perbarui(dt, lari, terbang, gatot, laju):
	var jet_db = -70.0
	var angin_db = -70.0
	var musik_db = -14.0
	if lari:
		musik_db = -11.0
		angin_db = -34.0 + laju * 0.4 + tiup * 9.0
		if terbang:
			jet_db = -7.0
			musik_db = -14.0
			angin_db = -18.0
		if gatot:
			angin_db = -14.0
			musik_db = -24.0
	if not suara_nyala:
		jet_db = -70.0
		angin_db = -70.0
		hujan_db = -70.0
	if not musik_nyala:
		musik_db = -70.0
	_menuju(jet, jet_db, dt * 2.0)
	_menuju(angin, angin_db, dt)
	_menuju(musik, musik_db, dt)
	_menuju(hujan, hujan_db, dt * 0.6)
