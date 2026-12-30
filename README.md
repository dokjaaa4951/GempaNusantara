# GempaNusantara

Aplikasi Flutter untuk melihat gempa terbaru di Indonesia, mencari wilayah, dan mengelola catatan gempa dengan CRUD. Titik oranye menandai kejadian terbaru, sedangkan titik hijau menunjukkan kejadian lainnya.

**Data bersumber dari BMKG** melalui [API Indonesia](https://apiindonesia.id/produk/gempa/). Layanan menyinkronkan data setiap jam. Gunakan kanal resmi BMKG untuk peringatan darurat.

![GempaNusantara di Chrome dengan data contoh](lab/gempa-web.png)

## Menjalankan aplikasi

Pasang Flutter dengan Dart ≥ 3.14 dan Chrome. Dari folder utama repositori:

```sh
cd flutter_app
flutter pub get
flutter run -d chrome
```

Saat pertama dibuka, aplikasi menampilkan **Data contoh** dari berkas lokal. Enam kejadian ini adalah ilustrasi untuk mencoba pencarian, peta, dan detail tanpa akun. Data contoh bukan laporan terkini.

### Mengakses data API Indonesia

1. [Daftar atau masuk](https://dashboard.apiindonesia.id/) dan buat key pada menu **API Keys**.
2. Pilih **Hubungkan API** di aplikasi (ikon kunci pada layar kecil). Tempel key dan tekan **Hubungkan**.
3. Setelah permintaan berhasil, label **Data contoh** hilang. Tekan ikon muat ulang untuk meminta data terbaru. Pencarian dan detail memakai data yang sudah diambil.
4. Pilih **Pengaturan API → Gunakan contoh** untuk melepas key. Memuat ulang tab juga menghapus key dari sesi aplikasi.

Gunakan key masing-masing pengguna. Aplikasi mengirimnya langsung ke layanan melalui HTTPS, tidak menyimpannya di repositori atau penyimpanan browser. Permintaan berhasil menggunakan kredit akun.

### Demo CRUD Catatan Gempa

Pilih **Catatan gempa** dari halaman utama atau dari detail kejadian. Formulir memakai wilayah, magnitudo, dan waktu dari gempa yang dipilih. Catatan disimpan di **MockAPI.io** pada resource `/Agil`, terpisah dari data resmi BMKG. Catatan bersifat publik dan dapat diedit bersama. API key Indonesia tidak dikirim ke MockAPI.io.

| Operasi | Langkah presentasi | Permintaan HTTP |
| --- | --- | --- |
| Create | Pilih kejadian, tulis isi, klik **Tambah catatan**. | `POST /Agil` |
| Read | Klik ikon **Muat ulang catatan** untuk membaca kembali dari server. | `GET /Agil` |
| Update | Klik pensil, ubah isi, lalu **Simpan perubahan**. | `PUT /Agil/{id}` |
| Delete | Klik tempat sampah, konfirmasi **Hapus**, lalu muat ulang. | `DELETE /Agil/{id}` |

Metode, alamat resource, dan status HTTP terakhir ditampilkan di bawah formulir. Untuk melihat request dan respons JSON, buka **DevTools → Network** dan filter `Agil`. Operasi ini juga bisa dicoba dari mode contoh dengan koneksi internet.

![Catatan gempa setelah POST berhasil dengan status HTTP 201](lab/catatan.png)

Kode: [`CatatanScreen`](flutter_app/lib/screens/catatan_screen.dart) memanggil `createPost`, `fetchPosts`, `updatePost`, dan `deletePost` pada [`ApiService`](flutter_app/lib/services/api_service.dart). Kolom `title` berisi penanda `[GempaNusantara]` dan identitas kejadian, sedangkan `body` berisi catatan. Post praktikum tanpa penanda tidak ditampilkan di menu catatan.

## Cara kerja

```http
GET https://use.apiindonesia.id/api/v1/gempa/terkini
Accept: application/json
x-api-key: <key pengguna>
```

- [`GempaService`](flutter_app/lib/services/gempa_service.dart) meminta hingga 15 kejadian terbaru dan memeriksa status HTTP. Jika permintaan gagal, aplikasi menampilkan pesan dan tombol coba lagi.
- [`Gempa`](flutter_app/lib/models/gempa.dart) membaca setiap objek pada array `data`, termasuk magnitudo, lokasi, kedalaman, koordinat, waktu, potensi tsunami, dan wilayah yang merasakan gempa.
- [`GempaScreen`](flutter_app/lib/screens/gempa_screen.dart) menampilkan ringkasan dan memfilter daftar berdasarkan nama wilayah. [`PetaGempa`](flutter_app/lib/screens/peta_gempa.dart) menempatkan titik dari lintang dan bujur pada peta [Natural Earth](https://www.naturalearthdata.com/) 1:50m (domain publik).

## Pengujian dan build

Jalankan dari folder `flutter_app`:

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --optimization-level=1
```

Hasil build berada di `flutter_app/build/web`. Sajikan isi folder melalui server HTTP. Untuk mengecek integrasi di Chrome, buka **DevTools → Network**, pilih **Muat ulang** di aplikasi, dan periksa status `GET` untuk `gempa/terkini`. Status `200` berarti berhasil. Untuk `401` atau `403`, periksa key dan akses akun. Untuk `402` periksa saldo, dan untuk `429` tunggu sebelum mencoba lagi.

Proyek ini dikembangkan dari [RESTful API Flutter Lab](https://github.com/fathurdja/restful-api-flutter-lab). [Materi CRUD](README_LAB.md) tetap bisa dijalankan dengan `flutter run -d chrome -t lib/lab.dart`.
