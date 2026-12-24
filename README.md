# Lari Nusantara — Prototype Android 3D

Prototype endless runner 3D bertema jalanan Indonesia, dibuat dengan Godot 4.x.

## Fitur prototype
- Kamera third-person dan karakter stylized sederhana.
- Tiga jalur; swipe kiri/kanan untuk pindah jalur.
- Swipe atas untuk melompat dan bawah untuk sliding.
- Rintangan dan koin yang muncul secara prosedural.
- Skor jarak dan penghitung koin.
- Kecepatan meningkat seiring jarak.
- Kontrol keyboard untuk pengujian di editor.

## Menjalankan
1. Install Godot 4.3 atau versi 4.x yang kompatibel.
2. Buka `project.godot` melalui Project Manager.
3. Tekan F6/F5 untuk menjalankan.

## Export ke Android
File ini adalah **project source**, bukan APK yang sudah dikompilasi.
Untuk membuat APK:
1. Pasang Android SDK, OpenJDK, dan export templates Godot.
2. Di Godot buka Editor > Editor Settings > Export > Android, isi lokasi SDK/JDK.
3. Project > Export > Add... > Android.
4. Atur package name, orientasi portrait, lalu Export Project sebagai APK.

## Catatan
Ini adalah fondasi gameplay awal. Sebelum rilis, perlu dilakukan pengujian perangkat, penyempurnaan collision, animasi karakter, audio, menu, penyimpanan skor, optimasi, dan pengujian performa.
