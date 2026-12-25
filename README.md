# Lari Indonesia (versi stasiun)

Game lari 3D di Stasiun Surabaya Pasar Turi dengan Godot 4.7.2: pindah jalur, lompat, meluncur, lari di atap kereta, jetpack, dan berubah menjadi Gatotkaca.

- Buka `project.godot` di Godot 4.7 lalu tekan Play.
- APK dibuat otomatis oleh GitHub Actions (`Bangun APK stasiun`) setiap ada perubahan di cabang ini. Unduh dari bagian **Artifacts** pada hasil yang berhasil.
- APK ditandatangani dengan kunci uji, jadi untuk dipasang sendiri, bukan untuk Play Store.

## Peta

Letak dan bentuk bangunan, jalan, rel, peron, sungai, dan makam berasal dari OpenStreetMap: © OpenStreetMap contributors, lisensi [ODbL 1.0](https://www.openstreetmap.org/copyright). File `peta/pasarturi.json` juga berlisensi ODbL.

- `peta/permintaan.json`: nama stasiun yang diambil. Mengubahnya di cabang ini menjalankan `Ambil peta`.
- `peta/alat/`: skrip yang mengubah peta menjadi model 3D.
