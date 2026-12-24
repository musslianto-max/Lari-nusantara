# Build APK dari HP Android

Paket ini menyiapkan GitHub Actions untuk mencoba membuat APK tanpa laptop/PC.

## Langkah
1. Unduh ZIP ini dan ekstrak menggunakan ZArchiver atau aplikasi pengelola berkas.
2. Buka https://github.com di browser Android dan masuk/daftar akun.
3. Buat repository baru bernama `lari-nusantara`, pilih **Public** atau **Private**, lalu buat repository.
4. Pada halaman repository, pilih **Add file → Upload files**. Unggah seluruh isi folder hasil ekstrak (termasuk folder `.github`; aktifkan tampilkan file tersembunyi bila perlu). Cara termudah biasanya melalui browser dengan mode desktop.
5. Buka tab **Actions** pada repository.
6. Pilih workflow **Build Lari Nusantara Android APK**, tekan **Run workflow**, lalu konfirmasi.
7. Tunggu sampai proses selesai. Buka hasil run yang berstatus hijau, gulir ke **Artifacts**, lalu unduh `Lari-Nusantara-Android-APK`.
8. Ekstrak ZIP artifact, lalu ketuk `Lari_Nusantara.apk` untuk memasang. Jika diminta, izinkan browser/pengelola file memasang aplikasi dari sumber tersebut.

## Catatan penting
- Workflow ini memakai GitHub Actions untuk build cloud. Ia belum membuktikan APK berhasil dibuat; build pertama perlu dijalankan dan hasil log diperiksa.
- APK debug belum ditandatangani untuk distribusi Play Store.
- Proyek saat ini masih prototype awal. Periksa gameplay dan kompatibilitas di perangkat sebelum dibagikan.
