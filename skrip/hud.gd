extends CanvasLayer
# Panel layar dan menu

var permainan
var skor: Label
var koin: Label
var nyawa: Label
var bilah: ProgressBar
var kilat: ColorRect
var menu: VBoxContainer
var info: Label
var utama: Button
var turbo: Button
var jeda: Button
var t_suara: Button
var t_musik: Button
var t_grafik: Button
var t_cuaca: Button
var t_warna: Button


func _kotak(warna, sudut_r, tepi = Color(0, 0, 0, 0), lebar = 0):
	var k = StyleBoxFlat.new()
	k.bg_color = warna
	k.set_corner_radius_all(sudut_r)
	k.set_border_width_all(lebar)
	k.border_color = tepi
	k.content_margin_left = 22
	k.content_margin_right = 22
	k.content_margin_top = 10
	k.content_margin_bottom = 10
	return k


func _label(ukuran, warna = Color.WHITE):
	var l = Label.new()
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.16))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _tombol(teks, ukuran, warna, aksi):
	var b = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", ukuran)
	for gaya in ["normal", "hover", "pressed", "disabled"]:
		var w = warna
		if gaya == "pressed":
			w = warna.darkened(0.2)
		b.add_theme_stylebox_override(gaya, _kotak(w, 20, Color.WHITE, 4))
	b.pressed.connect(aksi)
	return b


func siapkan(p):
	permainan = p
	kilat = ColorRect.new()
	kilat.set_anchors_preset(Control.PRESET_FULL_RECT)
	kilat.color = Color(1, 0, 0, 0)
	kilat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kilat)

	var atas = MarginContainer.new()
	atas.set_anchors_preset(Control.PRESET_TOP_WIDE)
	atas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	atas.add_theme_constant_override("margin_left", 18)
	atas.add_theme_constant_override("margin_right", 18)
	atas.add_theme_constant_override("margin_top", 44)
	add_child(atas)
	var baris = HBoxContainer.new()
	baris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baris.add_theme_constant_override("separation", 16)
	atas.add_child(baris)
	jeda = _tombol("II", 28, Color(0.78, 0.13, 0.18), permainan.tombol_jeda)
	baris.add_child(jeda)
	var tengah = VBoxContainer.new()
	tengah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tengah.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	baris.add_child(tengah)
	skor = _label(30)
	skor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tengah.add_child(skor)
	bilah = ProgressBar.new()
	bilah.show_percentage = false
	bilah.custom_minimum_size = Vector2(0, 16)
	bilah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dasar = _kotak(Color(0.05, 0.07, 0.12, 0.6), 8)
	var isi = _kotak(Color(0.98, 0.76, 0.18), 8)
	for k in [dasar, isi]:
		k.content_margin_left = 0
		k.content_margin_right = 0
		k.content_margin_top = 0
		k.content_margin_bottom = 0
	bilah.add_theme_stylebox_override("background", dasar)
	bilah.add_theme_stylebox_override("fill", isi)
	tengah.add_child(bilah)
	var kanan = VBoxContainer.new()
	kanan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baris.add_child(kanan)
	koin = _label(28, Color(1.0, 0.84, 0.3))
	kanan.add_child(koin)
	nyawa = _label(24, Color(1.0, 0.45, 0.45))
	kanan.add_child(nyawa)

	turbo = _tombol("Gatotkaca 0%", 28, Color(0.78, 0.13, 0.18), permainan.pakai_turbo)
	turbo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 28)
	turbo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	turbo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	turbo.visible = false
	add_child(turbo)

	menu = VBoxContainer.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.offset_left = 40
	menu.offset_right = -40
	menu.offset_top = 190
	menu.offset_bottom = -70
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_theme_constant_override("separation", 22)
	add_child(menu)
	var judul = _label(92)
	judul.text = "LARI\nINDONESIA"
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(judul)
	var ruang = Control.new()
	ruang.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ruang.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(ruang)
	info = _label(28)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.text = "Geser kiri atau kanan untuk pindah jalur.\nGeser atas untuk lompat, bawah untuk meluncur.\nNaik papan miring untuk lari di atap kereta.\nTiap 300 m kamu bisa berubah jadi Gatotkaca!"
	menu.add_child(info)
	utama = _tombol("Mulai lari", 44, Color(0.78, 0.13, 0.18), permainan.tombol_utama)
	utama.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu.add_child(utama)
	var bawah = HBoxContainer.new()
	bawah.alignment = BoxContainer.ALIGNMENT_CENTER
	bawah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bawah.add_theme_constant_override("separation", 16)
	menu.add_child(bawah)
	t_suara = _tombol("Suara: Nyala", 24, Color(0.12, 0.17, 0.28), permainan.tombol_suara)
	t_musik = _tombol("Musik: Nyala", 24, Color(0.12, 0.17, 0.28), permainan.tombol_musik)
	bawah.add_child(t_suara)
	bawah.add_child(t_musik)
	t_grafik = _tombol("Grafik: Tinggi", 24, Color(0.12, 0.17, 0.28), permainan.tombol_grafik)
	bawah.add_child(t_grafik)
	t_cuaca = _tombol("Cuaca: Otomatis", 24, Color(0.12, 0.17, 0.28), permainan.tombol_cuaca)
	t_warna = _tombol("Warna: Sinema", 24, Color(0.12, 0.17, 0.28), permainan.tombol_warna)
	var tampilan = HBoxContainer.new()
	tampilan.alignment = BoxContainer.ALIGNMENT_CENTER
	tampilan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tampilan.add_theme_constant_override("separation", 16)
	tampilan.add_child(t_cuaca)
	tampilan.add_child(t_warna)
	menu.add_child(tampilan)
	var sumber = _label(18)
	sumber.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sumber.text = "Rute: Stasiun Surabaya Pasar Turi\nPeta © OpenStreetMap contributors (ODbL)"
	menu.add_child(sumber)


func kilatkan(warna):
	kilat.color = warna


func tampil_menu(teks, tombol):
	info.text = teks
	utama.text = tombol
	menu.visible = true
	turbo.visible = false


func sembunyi_menu():
	menu.visible = false
	turbo.visible = true


func perbarui(dt, st):
	kilat.color.a = maxf(0.0, kilat.color.a - dt * 1.8)
	skor.text = "%d / %d m" % [int(minf(st["jarak"], st["tujuan"])), int(st["tujuan"])]
	bilah.value = minf(100.0, st["jarak"] / st["tujuan"] * 100.0)
	koin.text = "Koin %d" % st["koin"]
	nyawa.text = "Nyawa %d" % st["nyawa"]
	if st["turbo"] > 0.0:
		turbo.text = "Gatotkaca!"
	elif st["energi"] >= 1.0:
		turbo.text = "GATOTKACA SIAP"
	else:
		turbo.text = "Gatotkaca %d%%" % int(st["energi"] * 100.0)
	turbo.modulate.a = 1.0 if (st["turbo"] > 0.0 or st["energi"] >= 1.0) else 0.55
