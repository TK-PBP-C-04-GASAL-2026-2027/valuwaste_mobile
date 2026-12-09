# ValuWaste

## Daftar Isi

1. [Anggota Kelompok](#anggota-kelompok)
2. [Deskripsi Proyek](#deskripsi-proyek)
3. [Value Proposition Questions](#value-proposition-questions)
4. [Perbandingan dengan Kompetitor](#perbandingan-dengan-kompetitor)
5. [Jenis & Peran Pengguna Aplikasi](#jenis--peran-pengguna-aplikasi)
6. [Modul yang Diimplementasikan](#modul-yang-diimplementasikan)
7. [Daftar Endpoint API](#daftar-endpoint-api)
8. [Sumber Data](#sumber-data)
9. [Cara Menjalankan](#cara-menjalankan)
10. [Struktur Folder](#struktur-folder)
11. [Tautan](#tautan)
12. [Deklarasi Penggunaan AI](#deklarasi-penggunaan-ai)

## Anggota Kelompok

Kelompok 4 - Kelas PBP C

| No | Nama | NPM |
|---|---|---|
| 1 | Enrico Oscar Harits Caloh | 2506539990 |
| 2 | Pearlita Anindya Prameswari | 2506547670 |
| 3 | Muhammad Faza Aqila | 2506613142 |
| 4 | Jeudi Augusto Asadullah | 2506656822 |
| 5 | Rania Aqila | 2506623282 |

## Deskripsi Proyek

ValuWaste adalah platform marketplace limbah bernilai ekonomis yang menghubungkan masyarakat dan pelaku usaha yang memiliki limbah dengan pembeli bisnis yang membutuhkan material tersebut.

ValuWaste ditujukan untuk mengatasi kesulitan penjual dalam menemukan pembeli, terutama bagi penjual yang memiliki limbah dalam jumlah kecil, serta kesulitan bisnis dalam memperoleh limbah dalam jumlah besar dari satu sumber. Melalui ValuWaste, pembeli dapat mencari limbah berdasarkan kategori dan memenuhi kebutuhannya dengan menggabungkan pasokan dari beberapa penjual. Sistem ini dapat memberikan peluang yang lebih merata bagi penjual baru untuk ditemukan oleh pembeli sehingga penjual yang mendominasi pasar tidak hanya penjual yang sudah populer.

Selain itu, ValuWaste juga bertujuan mendorong masyarakat untuk mendaur ulang dengan mengubah limbah yang mereka miliki menjadi sumber nilai ekonomi.

## Value Proposition Questions

**1. What does our product do?**

ValuWaste menghubungkan masyarakat serta pelaku usaha yang ingin membuat limbah yang mereka miliki menjadi sesuatu yang bernilai ekonomis dengan para pembeli bisnis yang membutuhkan.

**2. How does our product work?**

Masyarakat, yang berperan sebagai penjual, akan mengunggah jenis, jumlah, serta kondisi dari limbah yang ingin dijual. Pembeli bisnis kemudian memilih kategori limbah dan menentukan jumlah yang dibutuhkan. Apabila ketersediaan limbah yang dibutuhkan tidak memadai pada satu penjual, pembeli bisnis dapat menggabungkan ketersediaan dari beberapa penjual hingga kebutuhannya terpenuhi.

**3. What are the emotional drivers of purchasing?**

- Penjual dan pembeli di sini dapat merasa berkontribusi terhadap lingkungan dengan mendaur ulang limbah.
- Penjual (masyarakat) dapat merasa bahwa limbah yang awalnya tidak memiliki nilai, sekarang dapat memiliki nilai ekonomis.

**4. Risks of switching to our product?**

- Pengguna (khususnya pembeli bisnis) mungkin belum dapat percaya kualitas dan kondisi limbah yang dijual.
- Penjual (masyarakat) mungkin khawatir limbahnya tidak laku atau terjual dengan harga yang tidak sesuai.
- Pembeli bisnis mungkin khawatir adanya kualitas yang inkonsisten apabila limbah yang dibeli berasal dari beberapa penjual.
- Pengguna yang sebelumnya menggunakan sistem bank sampah mungkin sudah nyaman dengan cara lama.

**5. What are the rational drivers of purchasing?**

- Penjual (masyarakat) dapat menghasilkan uang dari menjual limbah.
- Penjual yang memiliki limbah dalam kuantitas kecil tetap dapat menjual limbahnya.
- Pembeli bisnis dapat memperoleh jumlah limbah yang lebih besar dengan menggabungkan pasokan dari beberapa penjual.
- Pembeli bisnis dapat mencari limbah berdasarkan kategori dan jumlah yang dibutuhkan.
- Transaksi jual-beli dan pencarian seller dapat terjadi secara terpusat dan praktis pada satu platform.

**6. What do people currently do instead?**

- **Penjual (masyarakat):** Menyimpan limbah dan memberikan ke pengepul, menjual ke bank sampah, mencari lewat media sosial, atau bahkan membuang limbah secara langsung.
- **Pembeli bisnis:** Membeli lewat pengepul secara langsung atau bekerja sama dengan bank sampah atau perusahaan pengelola limbah.

## Perbandingan dengan Kompetitor

ValuWaste memiliki konsep serupa dengan platform pengelolaan limbah lainnya, seperti Rekosistem, Waste4Change, dan Reresik Marketplace. Rekosistem berfokus pada platform pendauran ulang dan pengelolaan limbah berkelanjutan. Waste4Change berfokus pada solusi pengelolaan sampah secara menyeluruh. Reresik Marketplace berfokus pada aktivitas jual-beli limbah yang dihubungkan langsung dengan pengepul besar.

Perbedaan utama ValuWaste ada pada mekanisme penggabungan pasokan dari penjual yang berbeda. Kami ingin menekankan narasi bahwa penjual, dalam konteks ini masyarakat, yang memiliki limbah sedikit juga dapat menjual kepada pembeli bisnis, layaknya pengepul, tanpa melalui perantara lain. Dengan adanya hal ini, apabila pembeli bisnis membutuhkan limbah dalam jumlah yang besar, kebutuhan tidak harus dipenuhi oleh satu penjual. Selain itu, ValuWaste memiliki sistem pencarian berbasis kategori sehingga kesempatan visibilitas masing-masing penjual menjadi lebih merata. Hal ini memungkinkan penjual baru untuk tetap memiliki peluang menjangkau pembeli.

## Jenis & Peran Pengguna Aplikasi

### 1. Penyedia Limbah
- **Target user:** Masyarakat umum, bank sampah, serta pelaku UMKM yang menghasilkan limbah (contoh: sektor F&B, tekstil, dan percetakan).
- **Motivasi user:** Menjual limbah yang masih memiliki nilai ekonomis meskipun dalam jumlah/kuantitas terbatas, mendapatkan sumber penghasilan sampingan, memperoleh akses pasar yang setara tanpa terhalang oleh dominasi seller skala besar.
- **Peran user:** Mengelola profil penjual, mengunggah dan mengedit listing limbah, menerima notifikasi alokasi pesanan dari pembeli, memberikan limbah ke jasa pengirim, dan memantau pendapatan.

### 2. Pembeli Limbah
- **Target user:** Perusahaan daur ulang dan pabrik manufaktur pemanfaat bahan baku daur ulang.
- **Motivasi user:** Memotong waktu pencarian supplier dan memenuhi kebutuhan pasokan bahan baku limbah.
- **Peran user:** Melengkapi profil pembeli, mencari limbah yang diinginkan di katalog berbasis kategori material, menginput kebutuhan total volume limbah, membeli (check-out) limbah, melakukan konfirmasi penyelesaian proses pembayaran, melacak status pengiriman, dan melakukan konfirmasi penerimaan barang.

### 3. Admin
- **Target user:** Tim pengelola aplikasi.
- **Peran user:** Memastikan integritas data transaksi, verifikasi validitas akun bisnis/penjual, mengelola data kategori limbah, serta menangani penyelesaian kendala.

## Modul yang Diimplementasikan

| Modul | Penanggung jawab | Branch | Folder Flutter | API Django |
|---|---|---|---|---|
| 1. Autentikasi, RBAC & User Profile | Jeudi Augusto Asadullah | `modul_1_jeudi` | `lib/features/auth/` | DRF untuk login, logout, dan baca profil. Form Django untuk alur akun lainnya |
| 2. Waste Inventory & Listing | Pearlita Anindya Prameswari | `modul_2_pearl` | `lib/features/listings/` | `/api/inventory/listings/` dan `/api/inventory/categories/` |
| 3. Discovery & Category-First Search | Rania Aqila | `modul_3_nia` | `lib/features/discovery/` | `/api/v1/market/` |
| 4. Waste Request & Supply Aggregation | Muhammad Faza Aqila | `modul_4_faza` | `lib/features/aggregation/` | `/api/v1/aggregation/` |
| 5. Transaction, Tracking & Dashboards | Enrico Oscar Harits Caloh | `modul_5_rico` | `lib/features/transactions/` | `/api/v1/transactions/` |

Kode bersama (tema, navigasi, koneksi API) ada di `lib/core/`.

### Catatan Modul 1

Buka **Profile** untuk masuk atau mendaftar sebagai seller atau company buyer. Flutter menggunakan POST `/auth/api/login/`, GET `/auth/api/profile/`, dan POST `/auth/api/logout/`. Flutter merender formulir akun dari Django, mengirim token CSRF, dan menggunakan sesi yang sama dengan API inventory. Profil, foto, kata sandi, status verifikasi, dan pengelolaan akun admin tersimpan di server.

Untuk menguji bersama Modul 2 di Chrome, jalankan backend lokal dengan konfigurasi CORS tim pada port 8000, lalu jalankan:

```bash
flutter run -d chrome --web-port=3000 --dart-define=API_BASE_URL=http://localhost:8000
```

Masuk menggunakan akun seller aktif, lalu buka **My listings**. Gunakan host `localhost` untuk kedua aplikasi agar cookie sesi tersedia.

## Daftar Endpoint API

Semua endpoint adalah Django REST Framework di server web ValuWaste.

- **Base URL:** `https://enrico-oscar-valuwaste.pws.cs.ui.ac.id`
- **Login:** session Django lewat `CookieRequest` dari `pbp_django_auth`. Satu `CookieRequest` dibuat di `lib/app.dart` dan dipakai semua modul.
- **Header wajib:** `X-ValuWaste-Client: mobile` (sudah dipasang otomatis di `lib/core/network/api_client.dart`). Header ini membuat POST/PATCH/DELETE dari aplikasi tidak ditolak cek CSRF.
- **Format error:** `{"detail": "..."}` atau `{"<field>": ["..."]}` (format bawaan DRF).

### Modul 1 · Autentikasi dan profil (`/auth/`)

Formulir berikut menggunakan sesi Django. Flutter mengambil field, pilihan peran, nilai profil, dan token CSRF dari formulir server. Pesan validasi ditampilkan pada halaman akun.

| Method | Endpoint | Fungsi |
|---|---|---|
| GET, POST | `login/` | Masuk dengan akun Django |
| POST | `logout/` | Akhiri sesi untuk semua modul |
| GET, POST | `register/seller/`, `register/buyer/` | Daftar sesuai peran |
| GET, POST | `profile/` | Lihat dan ubah data profil serta foto |
| GET, POST | `profile/password/` | Ubah kata sandi |
| POST | `profile/deactivate/` | Nonaktifkan akun sendiri |
| GET | `manage-users/` | Lihat daftar pengguna sebagai admin |
| GET, POST | `manage-users/create/`, `manage-users/<id>/edit/` | Buat dan ubah akun |
| POST | `manage-users/<id>/status/`, `manage-users/<id>/delete/` | Verifikasi, blokir, atau hapus akun |

### Modul 2 · Waste Inventory & Listing Management (`/api/inventory/`)

Seller aktif dapat mengelola listing sampah miliknya sendiri. Admin dapat mengelola kategori sampah. Endpoint menggunakan Django REST Framework (DRF).

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `listings/[?search=<teks>&category=<id>&status=<status>]` | Daftar listing milik seller, dengan pencarian dan filter |
| POST | `listings/` | Tambah listing sampah baru |
| GET | `listings/<id>/` | Detail listing milik seller |
| PUT | `listings/<id>/` | Ubah seluruh data listing |
| PATCH | `listings/<id>/` | Ubah sebagian data listing |
| DELETE | `listings/<id>/` | Hapus listing |
| GET | `categories/` | Daftar kategori sampah |
| POST | `categories/` | Tambah kategori baru (admin) |
| GET | `categories/<id>/` | Detail kategori sampah |
| PUT | `categories/<id>/` | Ubah seluruh data kategori (admin) |
| PATCH | `categories/<id>/` | Ubah sebagian data kategori (admin) |
| DELETE | `categories/<id>/` | Hapus kategori (admin) |

**Ketentuan:**
- Seller hanya dapat melihat dan mengelola listing miliknya sendiri.
- Listing memiliki informasi kategori, judul, deskripsi, gambar, jumlah (kg), harga per kg, lokasi pengambilan, dan status.
- Status listing yang dapat diatur langsung oleh seller: `draft`, `available`, dan `deactivated`.
- Jumlah stok tidak boleh negatif dan harga per kg harus lebih dari 0.
- Kategori yang masih digunakan oleh listing tidak dapat dihapus.
- Endpoint kategori hanya dapat diubah oleh admin, sedangkan GET kategori dapat diakses oleh pengguna aktif yang sudah login.

### Modul 3 · Waste Discovery & Category-First Search (`/api/v1/market/`)

Semua pengguna (termasuk publik/belum login) dapat menjelajahi pasar material berdasarkan kategori, mencari listing sampah aktif, dan melihat profil seller. Fitur bookmark dan saved search khusus untuk Company Buyer yang aktif (sama dengan hak akses di web).

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `session/` | Status login dan role aktif (`BUYER`, `SELLER`, `ADMIN`, atau `null`) |
| GET | `markets/[?q=<teks>&location=<provinsi>&sort_price=&sort_stock=]` | Daftar pasar per kategori material beserta stok, jumlah seller, dan harga |
| GET | `markets/<id>/[?location=<provinsi>&qty=<kg>]` | Detail pasar kategori: statistik, price tiers, estimasi biaya, dan fair-rotated listings |
| GET | `listings/[?q=&category=&location=&min_price=&max_price=&min_stock=&max_stock=&sort_price=&sort_stock=]` | Pencarian multi-kriteria dan filter daftar listing aktif |
| GET | `listings/<id>/` | Detail listing, status kepemilikan, listing lain dari seller, dan listing serupa |
| GET | `sellers/<seller_id>/` | Profil publik seller beserta daftar inventaris aktif |
| GET | `bookmarks/` | Daftar bookmark milik buyer yang login |
| POST | `bookmarks/toggle/` | Tambah atau hapus bookmark untuk `listing_id` tertentu (khusus Buyer) |
| PATCH | `bookmarks/<id>/` | Ubah catatan (`note`, maks 200 karakter) pada bookmark (khusus Buyer pemilik) |
| DELETE | `bookmarks/<id>/` | Hapus bookmark (khusus Buyer pemilik) |
| GET | `saved-searches/` | Daftar pencarian tersimpan milik buyer beserta jumlah hasil cocok |
| POST | `saved-searches/` | Simpan filter pencarian baru (maks 20 per buyer) |
| PATCH | `saved-searches/<id>/` | Ubah nama/filter pencarian tersimpan (khusus Buyer pemilik) |
| DELETE | `saved-searches/<id>/` | Hapus pencarian tersimpan (khusus Buyer pemilik) |

**Ketentuan:**
- Endpoint katalog (`session/`, `markets/`, `listings/`, `sellers/`) dapat diakses publik (`GET`) tanpa wajib login. Listing berstatus `draft` atau `deactivated` mengembalikan `404` kecuali diakses oleh seller pemiliknya.
- Endpoint `bookmarks/` dan `saved-searches/` mewajibkan akun Company Buyer aktif dan tidak diblokir (Guest, Seller, dan akun diblokir menerima `403`).
- Autentikasi menggunakan session Django + header `X-ValuWaste-Client: mobile`.

### Modul 4 · Waste Request & Supply Aggregation (`/api/v1/aggregation/`)

Hanya untuk Company Buyer yang aktif. Angka kg dan rupiah dikirim sebagai string, misalnya `"30.00"`.

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `categories/` | Daftar kategori untuk form kebutuhan |
| GET | `preview/?category=<id>&quantity=<kg>[&max_price=<rp>][&strategy=CHEAPEST]` | Hitung pasokan yang tersedia tanpa menyimpan |
| GET | `requests/[?q=<teks>&status=OPEN]` | Daftar kebutuhan milik buyer |
| POST | `requests/` | Buat kebutuhan dan susun bundle pertama |
| GET | `requests/<id>/` | Detail kebutuhan, bundle, saran seller, dan masalah item |
| PATCH | `requests/<id>/` | Ubah judul, target, harga maksimal, atau catatan |
| DELETE | `requests/<id>/` | Batalkan kebutuhan (status jadi `CANCELLED`) |
| POST | `requests/<id>/bundle/` | Susun ulang bundle (`CHEAPEST` atau `FEWEST_SELLERS`) |
| POST | `requests/<id>/bundle/items/` | Tambah seller ke bundle |
| DELETE | `requests/<id>/bundle/items/` | Kosongkan bundle |
| PATCH | `requests/<id>/bundle/items/<item_id>/` | Ubah jumlah kg satu seller |
| DELETE | `requests/<id>/bundle/items/<item_id>/` | Hapus satu seller dari bundle |
| POST | `requests/<id>/bundle/confirm/` | Tandai bundle siap checkout (checkout di Modul 5) |

### Modul 5 · Transaction, Tracking & Dashboards (`/api/v1/transactions/`)

Butuh login (buyer, seller, atau admin). Buyer melihat pesanannya, seller melihat pesanan yang berisi listing-nya, admin melihat semua.

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `orders/[?q=<teks>&status=<STATUS>&periode=<periode>]` | Daftar pesanan |
| GET | `orders/<code>/` | Detail pesanan, langkah pelacakan, dan riwayat |
| DELETE | `orders/<code>/` | Buyer membatalkan pesanan yang belum dikonfirmasi seller |
| POST | `orders/<code>/receive/` | Buyer mengonfirmasi barang diterima |
| POST | `orders/<code>/pay/` | Simulasi pembayaran (tanpa transfer uang) |
| POST | `orders/<code>/items/<id>/advance/` | Seller memajukan bagiannya: konfirmasi, siap diambil, dikirim |
| POST | `orders/<code>/items/<id>/reject/` | Seller menolak bagiannya yang belum dikonfirmasi |
| GET | `checkout/bundles/` | Bundle Modul 4 milik buyer yang siap checkout |
| POST | `checkout/bundles/<id>/` | Checkout bundle menjadi pesanan |
| GET | `dashboard/[?periode=<periode>]` | Statistik dashboard sesuai role dan notifikasi |
| DELETE | `dashboard/notifications/` | Bersihkan notifikasi dashboard |
| GET | `report/[?q=<teks>&status=<STATUS>]` | Tabel laporan riwayat transaksi |

Nilai parameter query `periode` (dipakai pada `orders/` dan `dashboard/`, default `semua`): `bulan-ini`, `30-hari`, `3-bulan`, `tahun-ini`, `semua`.

## Sumber Data

Aplikasi mobile tidak menyimpan data sendiri. Semua data diambil dari API Django di atas:

- **Data awal:** 50 listing limbah, 8 kategori, 8 seller, dan 1 buyer dari seed Modul 3 (`python manage.py seed_market`). Di PWS, data ini dimasukkan otomatis oleh migrasi.
- **Data wilayah:** Konoha Land API, diambil server Django saat user mengisi alamat.
- **Ongkos kirim:** RajaOngkir API, dihitung server Django saat checkout.

## Cara Menjalankan

Butuh Flutter 3.47.9 (versi yang sama dengan CI).

```bash
git clone https://github.com/TK-PBP-C-04-GASAL-2026-2027/valuwaste_mobile.git
cd valuwaste_mobile
flutter pub get
flutter run
```

Jalankan di emulator Android atau HP Android. Versi web (Chrome) tidak bisa memanggil API PWS karena server tidak mengizinkan CORS; untuk Chrome, pakai backend lokal seperti di [Catatan Modul 1](#catatan-modul-1).

Secara default aplikasi memakai server PWS. Untuk server Django lokal:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

`10.0.2.2` adalah alamat laptop dari dalam emulator Android. Untuk HP asli, pakai IP laptop di jaringan Wi-Fi yang sama.

Sebelum push:

```bash
flutter analyze
flutter test
```

## Struktur Folder

```
lib/
  main.dart
  app.dart                 Provider CookieRequest, tema, dan navigasi
  core/
    config/                alamat server (ApiConfig)
    network/               CookieRequest + header mobile, helper getJson
    theme/                 warna dan tema aplikasi, font DM Sans
    navigation/            top bar dan menu navigasi antarmodul (AppShell)
    widgets/               tampilan loading, kosong, error, dan halaman sementara
  features/
    auth/                  Modul 1
    listings/              Modul 2
    discovery/             Modul 3
    aggregation/           Modul 4
    transactions/          Modul 5
assets/
  fonts/                   DM Sans (SIL Open Font License, lihat OFL.txt)
  images/                  logo ValuWaste
```

## Tautan

- **Aplikasi web dan API (PWS):** https://enrico-oscar-valuwaste.pws.cs.ui.ac.id/
- **Desain UI/UX web (Figma):** https://www.figma.com/design/MNTMRkR9XEjzxLZCYFUa9c/ValuWaste?node-id=0-1
- **APK:** https://github.com/TK-PBP-C-04-GASAL-2026-2027/valuwaste_mobile/releases/latest
- **Video promosi:** https://drive.google.com/drive/folders/1OkU9ETt77TSxsTtu0-gk022_wrSv9cFN

## Deklarasi Penggunaan AI

| Anggota | Alat AI | Dipakai untuk | Yang diperiksa atau diputuskan sendiri |
|---|---|---|---|
| Muhammad Faza Aqila | Claude | Membantu menyusun skenario pengujian, *end-to-end* Modul 4 di emulator, memverifikasi konfigurasi alur CI/CD rilis APK di GitHub Actions, mengevaluasi perilaku *rendering* UI di emulator, merapikan integrasi aset logo dan *launcher icon* aplikasi mobile, serta memandu untuk pengerjaan modul 4 | Menjalankan seluruh skenario pengujian manual secara langsung di emulator Android terhadap API PWS menggunakan akun *company buyer*, mengelola pemisahan *branch* (`modul_4_faza` dan `core`) sesuai aturan kontribusi tim, memutuskan konsistensi penamaan merek pada `vw_app_bar.dart`, serta memvalidasi kelulusan 28 *unit/widget test* Modul 4, `flutter analyze`, `flutter test`, dan hasil *build* APK di GitHub Releases |
| Enrico Oscar Harits Caloh | Claude (Anthropic) | Membantu menyusun panduan implementasi bertahap modul `features/transactions` (model data JSON, `transactions_api.dart`, *state controller*, halaman daftar/detail pesanan, *checkout bundle*, *dashboard* multi-role, dan laporan transaksi), menelusuri masalah *parsing* payload dan sinkronisasi sesi autentikasi dengan endpoint DRF `/api/v1/transactions/`, serta merancang kerangka *unit/widget test* pada `test/transactions/` | Menentukan kebutuhan layar dan alur navigasi Modul 5 sesuai kontrak API Django yang sudah dibuat, menerapkan implementasi secara bertahap dengan satu commit per komponen, menyesuaikan desain UI dengan komponen tema tim (`vw_app_bar.dart`, `page_header.dart`, `state_views.dart`). Menguji seluruh skenario *checkout*, perubahan status oleh *seller*, pembatalan/penerimaan oleh *buyer*, filter `periode`, serta pembersihan notifikasi secara manual di emulator serta memverifikasi kelulusan seluruh *test suite* dan `flutter analyze` sebelum PR |
| Pearlita Anindya Prameswari | ChatGPT (OpenAI) | Membantu penyesuaian fungsionalitas dan UI/UX, penyusunan skenario pengujian, analisis code coverage, serta debugging dan integrasi antarmodul. | Memeriksa dan menyesuaikan saran implementasi dengan struktur proyek, mempertahankan penggunaan **shared authentication**, menentukan solusi berdasarkan kebutuhan fitur dan dampaknya terhadap modul lain, serta memvalidasi perubahan melalui pengujian otomatis dan manual. |
| Jeudi Augusto Asadullah | OpenAI Codex | Evaluasi integrasi Flutter dengan Django, diagnosis CSRF di PWS, serta pelengkapan tampilan dan navigasi Profile. | Saya menyusun skema awal, menjalankan migrasi, menentukan path, serta mengimplementasikan logika autentikasi dan otorisasi. Saya juga memeriksa request login melalui Chrome DevTools dan mencoba kembali login setelah perbaikan. |
| Rania Aqila | Antigravity CLI (Gemini) | Membantu debugging error HTTP/CORS/403/404 saat integrasi DRF Modul 3 (`/api/v1/market/`) ke Flutter, penyelesaian konflik merge `settings.py`, penyesuaian hak akses role dan bottom navigation bar, serta pembaruan pengujian | Mengecek langsung URL endpoint API di browser dan DevTools untuk memastikan endpoint yang dipanggil sudah sesuai dan benar-benar mengembalikan data, mengidentifikasi error HTTP (`CORS`, `404`, `403`) saat pengujian mandiri, memastikan struktur DRF sesuai Tutorial 07 PBP (`api_views.py` dan `ModelSerializer`), serta memverifikasi kelulusan `manage.py test`, `flutter analyze`, dan `flutter test` |

### Strategi prompt

#### Modul 1

**1. Evaluasi login Flutter Web ke PWS**

**Prompt:**

> "ini kenapa ya, kok dicek gabisa tapi di local bisa"

Saya menyertakan hasil pemeriksaan request login dari tab Network di Chrome.

**Jawaban:** Codex membantu menelusuri respons Django dan atribut cookie yang dikirim PWS. Cookie CSRF memakai `SameSite=Lax`, sehingga Chrome tidak menyertakannya saat Flutter di localhost mengirim permintaan login lintas situs. Codex melengkapi konfigurasi preview dengan proxy pengembangan Flutter.

Saya mencoba kembali login dari laptop dan mengonfirmasi hasilnya.

**2. Evaluasi penempatan tombol dan navigasi profil**

**Prompt:**

> "ini benerin desainnya kids (placingnya aja ga rapih kek button gitu gitu), abis itu bagian profil rawan ke home screen beberapa tombolnya, dicek dah itu"

**Jawaban:** Codex meninjau susunan tombol akun dan cara tab Profile menyimpan halaman aktif. Form pendaftaran dan pengaturan akun dimuat di dalam tab yang sama. Codex membantu memberi jarak pada tombol dan menangani aksi kembali dari subhalaman agar pengguna dapat kembali ke halaman masuk atau profil sesuai status sesi.

**Keterbatasan:**

1. Pengujian login di Chrome mengungkap masalah cookie pada Flutter Web.
2. Di emulator, saat profil diedit, server mengembalikan HTTP 500. Penyebab error tersebut masih perlu dikonfirmasi melalui log Django saat kejadian.

#### Modul 2

**1. Evaluasi Fungsionalitas dan Konsistensi UI/UX**

**Prompt:**

> "coba bantu review lagi modul aku, sesuaiin sama figma dan website yang udah dibuat sebelumnya. aku mau cek bukan cuma tampilannya tapi functionality-nya juga. terutama dropdown category, upload foto, sama autofill pickup location. category yang belum punya listing harusnya tetep muncul kan? terus buat edit listing aku maunya alamat yang sebelumnya udah disimpen tetep ada, jangan malah ketimpa alamat profile."

**Jawaban:** ChatGPT membantu mengidentifikasi beberapa bagian yang perlu disesuaikan, baik dari sisi tampilan maupun perilaku fitur. Salah satunya adalah sumber data kategori yang digunakan pada *dropdown*. Apabila pilihan kategori hanya diambil dari listing yang sudah tersedia, kategori yang belum memiliki listing berpotensi tidak muncul sebagai pilihan.

Saya kemudian menyesuaikan sumber data *dropdown* agar menggunakan daftar kategori dari *backend*, bukan hanya mengandalkan kategori yang terdapat pada listing. Untuk fitur *pickup location*, saya tetap mempertahankan alamat seller sebagai nilai awal pada form penambahan listing yang dapat diubah sesuai kebutuhan. Pada form edit, saya mempertahankan alamat yang sebelumnya tersimpan pada listing agar perubahan alamat profil tidak secara otomatis mengubah informasi listing. Saya juga mengevaluasi perubahan tampilan secara langsung dan membatasi penyesuaian pada komponen modul saya. Sebagai contoh, penyesuaian penamaan status dilakukan pada tampilan modul saya tanpa mengubah model bersama yang berpotensi memengaruhi implementasi anggota kelompok lainnya.

**2. Unit Testing, Widget Testing, dan Code Coverage**

**Prompt:**

> "coba cek dari kode modul aku sama hasil coverage-nya, bagian mana aja yang masih belum ke-cover dan skenario apa yang perlu ditambahin. tapi aku gamau asal nambah test cuma buat ngejar persentase coverage yaa. kalo ada test yang fail, cek dulu itu emang ada bug di kode aku atau ekspektasi test-nya yang salah. kasih tau juga alasan kenapa masing-masing skenario perlu dites."

**Jawaban:** ChatGPT membantu mengidentifikasi skenario pengujian dan menyusun test case untuk berbagai kondisi, seperti keberhasilan dan kegagalan request API, validasi input, perubahan data, penggunaan filter, serta interaksi pengguna dengan komponen antarmuka. ChatGPT juga membantu menganalisis penyebab kegagalan test dan bagian kode yang belum tercakup dalam laporan coverage.

Saya kemudian memeriksa kembali skenario pengujian yang diberikan agar sesuai dengan perilaku aktual aplikasi. Ketika terdapat test yang gagal, saya tidak langsung mengubah kode utama agar test berhasil. Saya memeriksa terlebih dahulu apakah kegagalan tersebut berasal dari implementasi fitur atau ketidaksesuaian ekspektasi pada test. Saya juga menjalankan kembali pengujian setelah mengintegrasikan perubahan dari branch `main` untuk memastikan bahwa fitur modul saya tetap berjalan setelah digabungkan dengan modul anggota kelompok lainnya. Sebanyak 101 test pada modul ini yang berhasil dijalankan setelah integrasi tersebut. Selain pengujian otomatis, saya melakukan pengujian manual karena hasil *unit test* dan *widget test* belum tentu merepresentasikan seluruh kondisi aplikasi ketika terhubung dengan backend secara langsung.

**3. Debugging Authentication dan Integrasi Navigasi**

**Prompt:**

> "ini kenapa yaa pas aku coba connect flutter ke pws malah http 403, padahal pas ke local bisa semua. coba bantu cek apakah masalahnya di cors, csrf, authentication, atau emang dari modul aku. terus aku juga nemu bug setelah merge navbar terbaru. kalo sign out dari hamburger, pas buka profile ternyata masih belum ke-sign out. tapi kalo sign out langsung dari profile aman. bisa bantu cek dari zip terbaru aku ga? cari perubahan yang paling minimal aja soalnya fitur lainnya udah bisa semua."

**Jawaban:** ChatGPT membantu menganalisis kemungkinan penyebab `HTTP 403` dengan memeriksa konfigurasi `CORS`, `CSRF`, serta pengiriman *cookie* pada request antara Flutter Web dan Django. Dalam proses diskusi, terdapat alternatif untuk mengubah konfigurasi `SameSite` pada cookie di lingkungan *production* agar dapat digunakan pada request lintas situs.

Saya tidak langsung menerapkan seluruh perubahan konfigurasi yang disarankan karena pengaturan tersebut berkaitan dengan keamanan *authentication* pada keseluruhan aplikasi. Saya mempertahankan penyesuaian `CORS` yang diperlukan, tetapi tidak melanjutkan perubahan konfigurasi `SameSite` sebelum dampaknya terhadap keamanan dan integrasi sistem dapat dipastikan. Saya juga membedakan keberhasilan pengujian pada `localhost` dengan keberhasilan integrasi pada PWS. Untuk permasalahan *sign out* melalui hamburger menu, ChatGPT membantu menelusuri pengelolaan state pada `AppShell`. Permasalahan tersebut berkaitan dengan halaman Profile yang masih mempertahankan state akun sebelumnya setelah pengguna melakukan sign out melalui hamburger menu.

Saya kemudian memilih untuk menambahkan perubahan kecil pada method `_signOut()` di `app_shell.dart`, yaitu menghapus halaman Profile dari kumpulan halaman yang dipertahankan sehingga halaman tersebut dapat dibuat kembali dengan status authentication terbaru. Saya tidak mengubah keseluruhan mekanisme logout karena sign out melalui halaman Profile sudah berfungsi dengan baik. Setelah perubahan diterapkan, saya melakukan pengujian manual pada kedua jalur sign out dan memastikan bahwa permasalahan tersebut berhasil teratasi pada lingkungan lokal.

#### Modul 3

**1. Problem Solving Error CORS dan HTTP 404 saat Memuat Data Community Market**

**Prompt:**

> "ini yang page community market datanya ga keload Access to fetch at 'http://127.0.0.1:8000/api/v1/market/markets/' from origin 'http://localhost:52566' has been blocked by CORS policy..." dan mengirimkan log lanjutan `GET https://enrico-oscar-valuwaste.pws.cs.ui.ac.id/api/v1/market/markets/ 404 (Not Found)`.

**Jawaban:** AI menelusuri dua penyebab error tersebut: (1) Flutter Web membuka port acak (`localhost:52566`), sedangkan `settings.py` awalnya hanya mengizinkan port `3000`, sehingga preflight `OPTIONS` ditolak oleh CORS; AI lalu menambahkan `CORS_ALLOWED_ORIGIN_REGEXES` untuk `localhost` dan `127.0.0.1` pada mode `DEBUG`. (2) Error `404` muncul karena `ApiConfig.baseUrl` secara default masih mengarah ke server PWS yang belum memuat endpoint `/api/v1/market/`, bukan Django lokal (`--dart-define=API_BASE_URL=http://localhost:8000`).

Saya memeriksa langsung tab Network dan Console di Chrome untuk memastikan permintaan benar-benar menembak server yang dituju dan status HTTP-nya berubah menjadi `200 OK`. Saya juga mengetes endpoint secara manual di browser setelah perubahan DRF di-deploy ke PWS untuk memastikan data kategori dan listing benar-benar termuat.

**2. Problem Solving HTTP 403 saat Login dan Registrasi di Chrome serta Pengecekan Endpoint**

**Prompt:**

> "kenapa ya ini gw buat login ataupun create acc gabisa Failed to load resource: the server responded with a status of 403 () enrico-oscar-valuwaste.pws.cs.ui.ac.id/auth/register/seller/:1 Failed to load resource: the server responded with a status of 403 ()"

**Jawaban:** AI memeriksa konfigurasi `settings.py`, endpoint autentikasi, dan header `Set-Cookie` langsung dari server PWS, lalu menemukan bahwa cookie `csrftoken` di PWS memakai `SameSite=Lax; Secure`. Pada Chrome, request `POST` dari `http://localhost:3000` ke `https://enrico-oscar-valuwaste.pws.cs.ui.ac.id` dianggap lintas situs (*cross-site*) sehingga cookie CSRF tidak terkirim dan ditolak dengan `403`, sedangkan pengujian pada target native atau Django lokal (`localhost:8000`) tidak terkena pembatasan tersebut.

Saya mengecek sendiri alur login, registrasi, dan URL endpoint yang dipanggil dari aplikasi—ternyata memang ada konfigurasi endpoint yang belum sesuai—lalu setelah saya perbaiki dan uji ulang untuk setiap case user baik seller maupun buyer hingga alur tersebut dapat berjalan dengan benar tanpa error HTTP.

**3. Perbaikan Format Card dan Penggantian Data Hardcode Menjadi Integrasi API**

**Prompt:**

> Meminta AI membuat dan menyesuaikan tampilan card pada halaman Community Market serta menghubungkan datanya dengan backend agar sesuai dengan desain dan fitur di web.

**Jawaban:** AI menghasilkan susunan card dengan format tampilan yang tidak sesuai dengan desain aplikasi dan tetap mengisi datanya menggunakan daftar hardcode (`_dummyItems` serta nilai default statis pada model), alih-alih mengambil data dari backend melalui DRF sesuai pola Tutorial 07 PBP.

Saya mengecek ulang kode yang dihasilkan secara mandiri untuk menelusuri bagian mana yang membuat format card berantakan dan bagian mana yang masih memakai data hardcode. Saya kemudian memperbaiki sendiri struktur tampilan `MarketCard` dan `ListingCard`, lalu mengganti seluruh data hardcode tersebut menjadi integrasi API DRF (`api_views.py` dan `ModelSerializer`) mengikuti alur tutorial hingga data asli dari backend tampil dengan benar.

**Keterbatasan:**

1. AI tidak selalu memahami konteks proyek dan integrasi backend yang dibutuhkan: alih-alih menghubungkan fitur ke API DRF sesuai pola Tutorial 07 PBP (`api_views.py` dan `ModelSerializer`), AI justru sempat memberikan data hardcode (`_dummyItems`) dan struktur endpoint yang tidak konsisten sehingga harus diperbaiki sendiri.
2. AI tidak dapat melihat hasil render antarmuka secara langsung, sehingga komponen UI yang dibuatnya (seperti `MarketCard` dan `ListingCard`) sempat memiliki bentuk yang tidak sesuai desain serta ukuran yang menyebabkan *overflow* di layar mobile hingga harus ditelusuri dan disesuaikan ulang secara manual.
3. Konfigurasi awal CORS dan perilaku runtime lintas lingkungan (port acak Flutter Web, perbedaan endpoint lokal vs PWS yang memicu `404`, ketidaksesuaian endpoint, serta pemblokiran cookie lintas situs `403` karena `SameSite=Lax`) tidak otomatis terdeteksi oleh AI dan baru ketahuan setelah diuji langsung di browser, DevTools Network, serta test suite.

#### Modul 4

**1. Penyusunan Skenario Pengujian End-to-End dan Validasi Integrasi API Mobile**

**Prompt:**

> "coba bantu susun alur buat saya ngetes modul 4 dari ujung ke ujung di emulator supaya semua bagian CRUD dan edge case-nya kena, sekalian pastiin bagian saya udah beneran nyambung ke backend PWS dan bukan data dummy."

**Jawaban:** Claude membantu merinci urutan skenario pengujian fungsionalitas Modul 4 (`/api/v1/aggregation/`) pada aplikasi Flutter, mulai dari autentikasi sebagai *company buyer* terverifikasi, validasi form kosong, pratinjau pasokan dengan *debounce* saat mengetik kebutuhan `kg`, pengelolaan *bundle* (ubah kuantitas, tambah saran seller, susun ulang prioritas pasokan, hapus seller dengan *optimistic UI*), penandaan status siap *checkout*, pencarian dan filter daftar, hingga pembatalan *request*. Claude juga membantu memverifikasi bahwa 13 endpoint pada `aggregation_api.dart` telah memanggil API PWS menggunakan *shared session* `CookieRequest` dan header `X-ValuWaste-Client: mobile`, sementara data tiruan hanya digunakan di direktori `test/aggregation/` agar CI dapat berjalan tanpa ketergantungan server.

Saya kemudian menjalankan seluruh rangkaian pengujian tersebut secara langsung di emulator Android menggunakan akun *company buyer* yang telah diverifikasi admin, lalu mengecek sinkronisasi data *request* dan perubahan statusnya secara langsung pada server PWS. Selain itu, saya memastikan seluruh 28 *unit/widget test* pada modul ini berjalan hijau sebelum melakukan *merge* ke `main`.

**2. Penyiapan Alur CI/CD Rilis APK dan Isolasi Branch Repository Mobile**

**Prompt:**

> "untuk setup CI/CD yang otomatis build dan publish APK ke GitHub Releases setiap push ke main, sebaiknya pakai branch baru atau langsung pakai branch core yang sudah ada di repo?"

**Jawaban:** Claude membandingkan opsi penggunaan *branch* fitur (`modul_4_faza`), *branch* baru, dan *branch* `core` berdasarkan struktur repository mobile (`CONTRIBUTING`), lalu merekomendasikan penggunaan `core` khusus untuk perubahan infrastruktur bersama (`.github/workflows/flutter-ci.yml`) agar terpisah dari kode fitur modul dan tidak menghambat *code review*. Claude juga membantu mengecek kelengkapan *diff* konfigurasi workflow rilis APK serta langkah pemulihan apabila terjadi kendala izin *workflow* pada GitHub Actions.

Saya memeriksa sendiri riwayat *commit* dan status perubahan lokal menggunakan `git status` serta `git diff --stat` untuk memastikan hanya file workflow dan tautan APK di `README.md` yang ikut ter-commit. Setelah *pull request* dari `core` di-merge ke `main`, saya memantau langsung eksekusi *job* `release-apk` di tab GitHub Actions hingga file `valuwaste-<nomor>.apk` berhasil terbit pada halaman GitHub Releases.

**3. Pengecekan Perilaku Rendering Emulator dan Integrasi Logo Aplikasi Mobile**

**Prompt:**

> "pas saya scroll daftar request di emulator kayak agak patah-patah dan ada efek melebar stretch di ujung layar, itu bug di kode saya atau normal? sekalian mau pastiin penulisan nama ValuWaste di sebelah logo pada top bar mobile yang sesuai desain."

**Jawaban:** Claude menjelaskan bahwa efek melar (*stretch*) di ujung daftar merupakan perilaku *overscroll* bawaan Android 12+ pada Material 3, sedangkan ketidakmulusan *scroll* dipengaruhi oleh mode *debug* dan beban memori emulator. Untuk aset visual aplikasi mobile, Claude membantu menyiapkan versi vektor logo (`assets/images/logo.png`) beserta *launcher icon* Android (`android/app/src/main/res`), serta membandingkan variasi penulisan antara nama produk (`ValuWaste`) dan *wordmark* pada Figma Mobile.

Saya menguji langsung perbedaan performa antara mode *debug* dan `--release` (`flutter run --release`) di emulator untuk memastikan tidak ada masalah performa pada kode UI Modul 4. Untuk tampilan logo pada `vw_app_bar.dart`, saya memutuskan tetap mempertahankan penulisan `ValuWaste` agar konsisten dengan desain utama aplikasi, menghapus instalasi aplikasi lama di emulator untuk membersihkan *cache* ikon, serta menjalankan `flutter analyze` dan `flutter test` sebelum membuat *pull request*.

**Keterbatasan:**

1. **AI tidak memeriksa konvensi *branch* repository sejak awal sehingga menyarankan alur Git yang kurang tepat:** Saat menyiapkan konfigurasi CI/CD rilis APK (`.github/workflows/flutter-ci.yml`), Claude awalnya menyarankan pembuatan *branch* baru (`ci_release_apk`). Saran ini kurang sesuai dengan aturan kontribusi tim di `CONTRIBUTING` yang mengarahkan perubahan infrastruktur bersama ke *branch* `core`. Saya mengoreksi pendekatan tersebut dengan mengecek *branch* yang sudah ada (`core` dan `chore/core-git-flow`), menarik 48 *commit* terbaru dari `main` agar `core` sinkron, memeriksa rincian perubahan lewat `git diff --stat`, lalu mengajukan *pull request* dari `core` ke `main`.
2. **AI hanya mengevaluasi kesiapan modul dan performa UI secara statis tanpa menjalankan aplikasi maupun membaca rubrik asli:** Saat diminta memeriksa kesiapan seluruh modul di repository, Claude hanya membaca struktur kode dan respons endpoint secara statis tanpa menjalankan aplikasi per modul maupun merujuk pada rubrik penilaian asli. Begitu pula ketika muncul gejala *scroll* yang terasa berat dan efek *stretch* di emulator, AI hanya menganalisisnya secara teoretis. Saya menindaklanjuti hal tersebut dengan menguji langsung Modul 4 di emulator dalam mode `--release` (`flutter run --release`) untuk memverifikasi bahwa performa *scroll* dan efek *overscroll* berjalan normal, serta menyelaraskan kembali cakupan pengujian dan dokumentasi Modul 4 dengan rubrik penilaian tim.
3. **AI hanya memeriksa integrasi API secara statis dan melewatkan ketergantungan data uji lintas modul:** Saat memvalidasi koneksi Modul 4 ke server PWS, Claude hanya mengecek pemanggilan endpoint pada `aggregation_api.dart` tanpa menguji kondisi data riil di server (ketersediaan stok material dan status verifikasi akun *company buyer*), serta awalnya mengarahkan pembatalan (*cancel*) seluruh *request* uji coba padahal *bundle* tersebut masih dibutuhkan untuk menguji alur *checkout* pada Modul 5. Saya menjalankan pengujian *end-to-end* secara langsung di emulator menggunakan akun *company buyer* terverifikasi dan memisahkan data uji coba agar *bundle* berstatus *ready for checkout* tetap tersedia untuk pengujian integrasi dengan Modul 5.

#### Modul 5

**1. Evaluasi Sinkronisasi State Transaksi Multi-Seller dan Kontrak Payload Checkout**

**Prompt:**

> "Saya sudah menyusun struktur dasar `features/transactions/` dan membuat endpoint DRF `/api/v1/transactions/` di Django untuk Modul 5 (checkout bundle dari Modul 4, daftar serta detail pesanan multi-seller, pembayaran, pembatalan, penerimaan barang, dan aksi item oleh seller). Namun saat saya uji alur `POST checkout/bundles/<id>/` dan `POST orders/<code>/items/<id>/advance/` dari Flutter, status pesanan utama di `orders_page.dart` tidak langsung ter-update setelah kembali dari `order_detail_page.dart`, dan parsing item seller di `order_detail.dart` sempat gagal ketika satu pesanan berisi lebih dari satu seller. Bisa bantu review `order_detail.dart` dan alur pembaruan state antarhalaman saya tanpa mengubah struktur folder yang sudah saya buat?"

**Jawaban:** Claude menelusuri model parsing di `order_detail.dart` serta alur navigasi antara `orders_page.dart` dan `order_detail_page.dart`, lalu menemukan dua penyebab utama: (1) beberapa field opsional pada alokasi item per seller (seperti catatan penolakan dan timestamp tahapan pelacakan) belum ditangani secara null-safe ketika nilainya masih `null` dari backend, dan (2) kembalinya navigasi dari halaman detail belum memberi sinyal pembaruan state ke `OrdersController` sehingga daftar pesanan masih menampilkan status lama sebelum di-refresh manual.

Saya memeriksa kembali temuan tersebut dan memperbaiki sendiri logika deserialisasi nested JSON pada `order_detail.dart` agar sesuai dengan serializer yang sudah saya tulis di branch backend `modul_5_api_mobile`. Untuk sinkronisasi antarhalaman, saya memutuskan untuk mengembalikan nilai hasil perubahan aksi melalui `Navigator.pop` dan memicu pembaruan `OrdersController` secara selektif hanya ketika terjadi perubahan status transaksi, sehingga tidak terjadi pemanggilan ulang API yang tidak perlu. Saya juga menyesuaikan tampilan komponen dengan sistem tema bersama tim (`AppTheme`, `VwColors`, dan `vw_app_bar.dart`) serta menguji langsung seluruh transisi status menggunakan akun *buyer* dan *seller* secara bergantian.

**2. Penyesuaian Dashboard Multi-Role, Filter Periode, dan Laporan Riwayat Transaksi**

**Prompt:**

> "Coba bantu review implementasi dashboard dan halaman laporan di modul transaksi saya. Pada endpoint `dashboard/` dan `orders/`, terdapat parameter query `periode` (`bulan-ini`, `30-hari`, `3-bulan`, `tahun-ini`, `semua`), fitur pembersihan notifikasi (`DELETE dashboard/notifications/`), serta halaman `report_page.dart` yang menampilkan tabel riwayat transaksi berdasarkan filter pencarian dan status. Tolong cek apakah pemisahan controller-nya sudah tepat dan pastikan opsi filter `periode` tidak ambigu bagi pengguna."

**Jawaban:** Claude mengevaluasi pemisahan `DashboardController` dan `OrdersController` serta widget `dashboard_panel.dart` dan `order_filter_bar.dart`, lalu menyarankan agar pembaruan statistik ringkasan dan penghapusan notifikasi diisolasi di dalam `DashboardController` supaya tidak memicu pemuatan ulang daftar pesanan. Claude juga memberikan opsi label keterangan singkat untuk memperjelas rentang waktu pada setiap pilihan filter `periode`.

Saya memeriksa kembali saran tersebut dan menyesuaikan pengelolaan state pada `DashboardController` dan `OrdersController` agar perubahan filter waktu tidak menghapus kata kunci pencarian atau filter status yang sedang aktif. Saya juga menambahkan penjelasan label opsi filter `periode` pada antarmuka, lalu memverifikasi langsung keakuratan angka ringkasan dashboard, pembersihan notifikasi, dan hasil penyaringan laporan di emulator serta Chrome DevTools menggunakan akun *buyer*, *seller*, dan *admin* secara bergantian.

**3. Problem Solving Timeout Widget Test Asinkron dan Audit `flutter analyze`**

**Prompt:**

> "Saat saya menjalankan widget test di `test/transactions/pages_test.dart`, beberapa test mengalami timeout pada `pumpAndSettle` ketika menguji pemuatan halaman daftar dan detail pesanan, sementara `flutter analyze` menampilkan 11 pesan lint info pada folder `features/discovery`. Tolong bantu analisis penyebab timeout pada widget test saya tanpa mengubah logika fitur utama, dan pastikan pengujian unit serta widget pada `test/transactions/` mencakup kasus sukses maupun error."

**Jawaban:** Claude menelusuri penyebab timeout pada `pumpAndSettle` dan menemukan bahwa animasi indikator pemuatan (`CircularProgressIndicator`) terus berjalan selama siklus pemuatan data asinkron belum diselesaikan secara eksplisit di dalam skenario widget test. Claude juga membantu melengkapi daftar test case pada `models_test.dart`, `transactions_api_test.dart`, `controllers_test.dart`, dan `pages_test.dart` untuk menguji parsing JSON, simulasi pembayaran, pembatalan, penolakan item oleh seller, serta penanganan respons gagal dari API.

Saya memeriksa setiap test case agar memvalidasi perilaku aktual aplikasi, memperbaiki siklus simulasi data asinkron pada `fixtures.dart` dengan pemanggilan `pump()` yang terukur, serta memastikan seluruh test suite pada `test/transactions/` lulus tanpa timeout. Saya juga menjalankan `flutter analyze` secara spesifik pada `lib/features/transactions/` dan `test/transactions/` untuk memastikan tidak ada error maupun warning pada modul saya sebelum melakukan pull request.

**Keterbatasan:**

1. AI tidak otomatis mengetahui detail kontrak serializer backend dan komponen UI bersama milik tim: pada evaluasi awal, saran penyesuaian struktur parsing dan tampilan masih perlu disesuaikan sendiri dengan respons nested multi-seller pada endpoint `/api/v1/transactions/` di `modul_5_api_mobile` serta komponen tema di `lib/core/`.
2. AI tidak dapat melihat langsung hasil render visual maupun kepadatan informasi pada layar perangkat kecil, sehingga tata letak ringkasan statistik di `dashboard_panel.dart`, tabel di `report_page.dart`, dan kejelasan label opsi filter `periode` (`bulan-ini`, `30-hari`, `3-bulan`, `tahun-ini`, `semua`) harus diuji dan dirapikan sendiri di emulator.
3. Perilaku runtime lintas *role* (*buyer*, *seller*, dan *admin*) serta kendala teknis saat pengujian lokal (seperti timeout `pumpAndSettle` pada animasi loading di widget test dan pemisahan laporan `flutter analyze` antarmodul) tidak langsung terdeteksi tanpa pengecekan langsung pada test suite dan pengujian manual end-to-end terhadap server PWS.