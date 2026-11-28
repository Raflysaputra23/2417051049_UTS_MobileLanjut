# Product Requirements Document (PRD)
## Aplikasi Mobile Katalog & Manajemen Produk Berbasis Role (Flutter)

**Versi Dokumen:** 1.0  
**Platform:** Mobile (Android / iOS) — Flutter (Dart)  
**Arsitektur:** MVVM (*Model - View - ViewModel*)  
**Status:** Draft Siap Pengembangan (Tugas Proyek Kelompok)  

---

## 1. Ringkasan Proyek

### 1.1 Latar Belakang
Proyek ini merupakan pengembangan aplikasi mobile berbasis **Flutter** yang mengintegrasikan layanan **REST API eksternal** (menggunakan layanan website API kustom sebagai pengganti DummyJSON). Aplikasi dirancang untuk menerapkan pengolahan data berbasis JSON, pengelolaan siklus HTTP Request dan Response, autentikasi berbasis token, penyimpanan sesi lokal menggunakan `shared_preferences`, serta pemisahan hak akses berdasarkan peran pengguna (*Role-Based Access Control*).

### 1.2 Tujuan Utama
1. Menyediakan pengalaman menjelajah, mencari, dan melihat detail produk yang ringan dan responsif bagi pengguna umum (**User**) menggunakan mekanisme *pagination & infinite scroll*.
2. Menyediakan fitur pengelolaan katalog produk penuh (**CRUD**: Tambah, Lihat, Ubah, Hapus) khusus untuk pengelola (**Admin**).
3. Menerapkan mekanisme sesi yang aman dan mulus melalui **Smart Splash Screen** agar pengguna tidak perlu login ulang selama token masih valid.
4. Membangun basis kode yang rapi, terstruktur, dan mudah dikerjakan secara paralel oleh tim melalui arsitektur **MVVM** dan **Modular Design System**.

### 1.3 Ruang Lingkup (Scope)
* **In-Scope (Wajib):** Autentikasi (Register, Login, Logout), Manajemen Profil & Upload Avatar, Smart Splash Screen, Katalog Produk (List + Pagination/Infinite Scroll, Search, Detail), CRUD Produk (khusus Admin), penyimpanan token lokal (`shared_preferences`), animasi berbasis **LottieFiles**, arsitektur MVVM, dan Design System modular.
* **Optional Scope (Prioritas Kedua):** Katalog Kategori Public (List & Detail) dan Manajemen Kategori CRUD (khusus Admin).
* **Out-of-Scope:** Transaksi pembayaran (*checkout/payment gateway*), keranjang belanja (*cart*), dan notifikasi push *real-time*.

---

## 2. Pengguna & Matriks Hak Akses (RBAC)

Aplikasi memiliki dua peran utama dengan batasan akses yang jelas:

1. **User (Public):** Pengguna biasa yang hanya memiliki izin baca (*read-only*) terhadap data produk (dan kategori), serta dapat mengelola profil akunnya sendiri.
2. **Admin:** Pengelola aplikasi yang memiliki seluruh akses User ditambah izin penuh untuk membuat, memperbarui, dan menghapus data produk (serta kategori jika diimplementasikan).

### Matriks Hak Akses Fitur

| Modul | Fitur | Operasi API | User | Admin | Keterangan |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Auth** | Register | `POST` | Ya | Ya | Endpoint publik (tanpa token) |
| **Auth** | Login | `POST` | Ya | Ya | Menghasilkan *access token* |
| **Auth** | Logout | `POST` | Ya | Ya | Memerlukan token aktif |
| **Profile** | Lihat Profil | `GET` | Ya | Ya | Data milik akun yang login |
| **Profile** | Ubah Profil | `PUT` | Ya | Ya | Memperbarui data diri |
| **Profile** | Upload Avatar | `POST` | Ya | Ya | Mengunggah file gambar profil |
| **Product** | Daftar Produk (Pagination) | `GET` | Ya | Ya | Maksimal 10–20 item per muatan |
| **Product** | Pencarian Produk | `GET` | Ya | Ya | Menggunakan kata kunci + *debounce* |
| **Product** | Detail Produk | `GET` | Ya | Ya | Menampilkan informasi lengkap |
| **Product** | Tambah Produk | `POST` | Tidak | Ya | Khusus Admin |
| **Product** | Ubah Produk | `PUT` | Tidak | Ya | Khusus Admin |
| **Product** | Hapus Produk | `DELETE` | Tidak | Ya | Khusus Admin (dengan konfirmasi) |
| **Category** *(Opsional)* | Daftar & Detail Kategori | `GET` | Ya | Ya | Untuk filter katalog |
| **Category** *(Opsional)* | Tambah, Ubah, Hapus Kategori | `POST`, `PUT`, `DELETE` | Tidak | Ya | Khusus Admin |

---

## 3. Spesifikasi Fungsional & Alur Layar

### 3.1 Splash Screen (Smart Gatekeeper) — *Halaman Wajib*
Splash Screen berfungsi sebagai gerbang inisialisasi aplikasi yang bekerja di latar belakang:
1. Menampilkan animasi **LottieFiles** (branding/logo) dari aset lokal.
2. Membaca `access_token` yang tersimpan di `shared_preferences`.
3. **Skenario Pengambilan Keputusan:**
   * **Token tidak ditemukan:** Arahkan langsung ke halaman **Login**.
   * **Token ditemukan:** Kirim request verifikasi ke endpoint profil (`GET`) dengan menyertakan *Bearer Token*.
     * **Valid (`200 OK`):** Baca properti `role` dari response server.
       * Jika `admin` → arahkan ke **Admin Dashboard**.
       * Jika `user` → arahkan ke **User Home (Katalog Produk)**.
     * **Tidak Valid / Kedaluwarsa (`401 Unauthorized`):** Hapus token dari `shared_preferences`, lalu arahkan ke halaman **Login** disertai pesan informasi bahwa sesi telah berakhir.
     * **Gagal Koneksi / Timeout:** Jangan menghapus token lokal. Tampilkan state *offline* (animasi Lottie) beserta tombol **"Coba Lagi"** agar pengguna tidak dipaksa login ulang saat jaringan bermasalah.

### 3.2 Halaman Login — *Halaman Wajib*
* **Komponen:** Input Email/Username, Input Password (dengan fitur *show/hide*), tombol Login, dan tautan menuju halaman Register.
* **Validasi:** Memastikan seluruh kolom terisi dan format email valid sebelum mengirim request.
* **Alur Sukses:** Menyimpan `access_token` (dan info role) ke `shared_preferences`, kemudian berpindah ke halaman utama sesuai role sambil menghapus riwayat navigasi sebelumnya (*clear navigation stack*) agar tombol kembali (*back*) tidak membawa user ke halaman Login.

### 3.3 Halaman Register — *Halaman Wajib*
* **Komponen:** Input Nama Lengkap, Email/Username, Password, Konfirmasi Password (disesuaikan dengan kontrak API target), tombol Daftar, dan tautan kembali ke Login.
* **Validasi:** Memastikan kecocokan password dan panjang minimal karakter.
* **Alur Sukses:** Menampilkan umpan balik sukses (animasi Lottie atau notifikasi singkat), lalu mengarahkan ke halaman Login (atau langsung masuk jika API mengembalikan token otomatis).

### 3.4 Halaman Profile & Logout — *Halaman Wajib*
* **Tampilan Profil (`GET`):** Menampilkan foto avatar (fallback inisial/placeholder jika kosong), nama lengkap, email/username, dan lencana (*badge*) peran (`Admin` atau `User`).
* **Edit Profil (`PUT`):** Menyediakan halaman/modal untuk mengubah informasi akun dengan indikator loading dan pesan status berhasil/gagal.
* **Update Avatar (`POST`):**
  * Pengguna memilih gambar dari galeri atau kamera perangkat.
  * Validasi sisi klien sebelum unggah: hanya menerima format gambar standar (`jpg`, `jpeg`, `png`) dengan batas ukuran wajar (mis. maksimal 2 MB).
  * Mengirim data sebagai `multipart/form-data` dan langsung memperbarui foto profil di tampilan setelah sukses.
* **Fitur Logout (`POST`):**
  * Memunculkan dialog konfirmasi sebelum keluar.
  * Memanggil endpoint Logout ke server.
  * Menghapus seluruh data sesi di `shared_preferences` (wajib tetap dibersihkan secara lokal meskipun request ke server gagal agar pengguna tidak terjebak).
  * Mengarahkan kembali ke halaman **Login** dan membersihkan *navigation stack*.

### 3.5 Katalog Produk (User & Admin)
* **Daftar Produk (`GET`):** Menampilkan kartu produk berisi gambar, nama, harga, dan kategori (jika ada) dalam format *List* atau *Grid 2 Kolom*.
* **Pencarian Produk (`GET` Search):**
  * Menggunakan kolom pencarian dengan teknik **debounce** (jeda 400–500 ms setelah pengguna berhenti mengetik) untuk mencegah pengiriman request berlebihan.
  * Menampilkan animasi Lottie *Empty State* apabila tidak ada produk yang cocok.
* **Detail Produk (`GET` Detail):** Menampilkan gambar ukuran penuh, nama produk, harga, deskripsi lengkap, stok/kategori, dan informasi tambahan dari API.

### 3.6 Manajemen Produk CRUD (Khusus Admin)
* **Admin Dashboard / List Produk:** Menampilkan daftar produk yang dilengkapi tombol aksi cepat: tombol **Tambah** (*Floating Action Button*), tombol **Edit**, dan tombol **Hapus** pada setiap item produk.
* **Form Tambah (`POST`) & Edit Produk (`PUT`):**
  * Menggunakan satu halaman form yang dapat dipakai ulang (*reusable*) untuk mode Tambah maupun Edit.
  * Pada mode Edit, seluruh kolom otomatis terisi data produk saat ini (*pre-filled*).
  * Validasi kolom wajib dan format numerik untuk harga/stok.
* **Hapus Produk (`DELETE`):**
  * Wajib menampilkan dialog konfirmasi sebelum mengeksekusi penghapusan.
  * Setelah berhasil, item langsung dihapus dari daftar tampilan tanpa perlu me-reload seluruh halaman dari awal.

### 3.7 Modul Kategori *(Opsional)*
* **User:** Daftar kategori (`GET`) ditampilkan sebagai *filter chips* di halaman katalog, serta dukungan melihat detail kategori (`GET` detail).
* **Admin:** Halaman khusus untuk menambah (`POST`), mengubah (`PUT`), dan menghapus (`DELETE`) kategori.

---

## 4. Spesifikasi Pagination & Infinite Scroll

Untuk menjaga performa aplikasi tetap ringan (hemat RAM, kuota, dan waktu *render*) ketika jumlah produk mencapai puluhan hingga ratusan data, daftar produk **wajib** menerapkan mekanisme *lazy loading* berbasis *pagination*.

### 4.1 Aturan Fungsional Pagination
* **Batas Data per Muatan (`limit`):** **10–20 item per halaman**. *(Rekomendasi: gunakan angka genap seperti **12** atau **20** jika tampilan memakai Grid 2 Kolom agar baris terakhir tidak pincang sebelum data berikutnya dimuat).*
* **Pemicu Muat Otomatis (*Infinite Scroll*):** Ketika pengguna menggulir daftar hingga mendekati batas paling bawah (*pre-fetch threshold* sekitar 200px sebelum ujung bawah), aplikasi otomatis meminta halaman berikutnya (`page + 1`) dan menggabungkannya ke bawah daftar yang sudah ada.
* **Pull-to-Refresh:** Menggeser layar ke bawah dari posisi teratas akan me-reset halaman kembali ke `page = 1`, menyegarkan data terbaru, dan mengaktifkan kembali status muat lanjutan.
* **Reset pada Pencarian & Filter:** Setiap kali kata kunci pencarian atau filter kategori berubah, indeks halaman wajib di-reset ke `page = 1` agar data tidak tercampur.

### 4.2 Perilaku UI Berdasarkan State Pagination

| Kondisi | Tampilan UI yang Diharapkan |
| :--- | :--- |
| **Muat Awal (Halaman 1)** | Menampilkan animasi **Lottie Loading** di tengah layar. |
| **Muat Lanjutan (Halaman 2, 3, dst.)** | Daftar produk yang sudah tampil **tidak boleh hilang**; munculkan indikator loading kecil di bagian paling bawah daftar. |
| **Data Habis (*End of List*)** | Hentikan permintaan ke API; tampilkan teks penutup halus di bagian bawah (contoh: *"Semua produk telah ditampilkan"*). |
| **Gagal saat Muat Lanjutan** | Pertahankan data yang sudah berhasil dimuat; tampilkan pesan singkat dan tombol **"Coba Lagi"** di bagian bawah daftar. |

### 4.3 Mitigasi Teknis Pagination
* **Pencegahan Duplicate Request:** Sistem wajib menolak pemicuan muat lanjutan apabila proses *fetch* halaman berikutnya masih berjalan atau data sudah dinyatakan habis.
* **Strategi Fallback (Client-Side Pagination):** Apabila API target nantinya belum mendukung parameter `page` & `limit` dan langsung mengirim seluruh data sekaligus, lapisan Repository akan menyimpan data sementara di memori dan hanya menyalurkan potongan 10–20 item per guliran ke UI agar *rendering* layar tetap ringan.
* **Sinkronisasi CRUD Admin:** Saat Admin menghapus atau mengedit produk di halaman ke-3, perubahan langsung diterapkan pada *state* lokal agar posisi guliran layar Admin tidak melompat kembali ke paling atas.

---

## 5. Draft Pemetaan Endpoint REST API

*Catatan: Path endpoint di bawah merupakan kerangka standar yang akan diselaraskan dengan dokumentasi API website target saat tersedia.*

| Modul | Fitur | Method | Contoh Path | Membutuhkan Token | Role | Format Data |
| :--- | :--- | :---: | :--- | :---: | :---: | :--- |
| Auth | Register | `POST` | `/auth/register` | Tidak | Semua | `application/json` |
| Auth | Login | `POST` | `/auth/login` | Tidak | Semua | `application/json` |
| Auth | Logout | `POST` | `/auth/logout` | Ya | Semua | - |
| Profile | Ambil Profil / Cek Sesi | `GET` | `/profile` | Ya | Semua | - |
| Profile | Ubah Profil | `PUT` | `/profile` | Ya | Semua | `application/json` |
| Profile | Upload Avatar | `POST` | `/profile/avatar` | Ya | Semua | `multipart/form-data` |
| Product | List Produk Public | `GET` | `/products?page=1&limit=12` | Opsional | Semua | Query Params |
| Product | Search Produk Public | `GET` | `/products/search?q=...&page=1&limit=12` | Opsional | Semua | Query Params |
| Product | Detail Produk | `GET` | `/products/{id}` | Opsional | Semua | - |
| Product | Tambah Produk | `POST` | `/products` | Ya | Admin | `json` / `multipart` |
| Product | Ubah Produk | `PUT` | `/products/{id}` | Ya | Admin | `json` / `multipart` |
| Product | Hapus Produk | `DELETE` | `/products/{id}` | Ya | Admin | - |
| Category *(Ops)* | List & Detail Kategori | `GET` | `/categories`, `/categories/{id}` | Opsional | Semua | - |
| Category *(Ops)* | Kelola Kategori | `POST`, `PUT`, `DELETE` | `/categories`, `/categories/{id}` | Ya | Admin | `application/json` |

---

## 6. Arsitektur Teknis & Modular Design System

### 6.1 Arsitektur MVVM (*Model - View - ViewModel*)
Aplikasi dibagi ke dalam lapisan terpisah agar mudah diuji dan dikerjakan bersama:
* **Model (`data/models`):** Representasi struktur data JSON (User, Product, Category) beserta proses konversi `fromJson` / `toJson` yang aman terhadap nilai `null`.
* **Repository / Service (`data/repositories` & `core/network`):** Bertanggung jawab penuh atas komunikasi HTTP, penyisipan otomatis header `Authorization: Bearer <token>`, penanganan error global (`401`, `403`, `500`, timeout), serta akses `shared_preferences`.
* **ViewModel (`viewmodels`):** Mengelola seluruh logika bisnis, *pagination state*, dan status UI (`loading`, `success`, `empty`, `error`). ViewModel tidak boleh bergantung pada widget UI.
* **View (`views`):** Murni menangani tampilan antarmuka dan interaksi pengguna. View dilarang melakukan HTTP Request atau mengakses `shared_preferences` secara langsung.

### 6.2 Struktur Direktori Proyek
```text
lib/
├── main.dart
├── core/
│   ├── constants/          # Base URL, Endpoint, Storage Keys, Asset Paths
│   ├── network/            # HTTP Client & Auth Interceptor (auto Bearer Token)
│   ├── services/           # Wrapper SharedPreferences
│   ├── theme/              # Modular Design System (Colors, Typography, Spacing, Radius, Theme)
│   └── widgets/            # Komponen UI Reusable (Button, TextField, ProductCard, LottieState)
├── data/
│   ├── models/             # Model JSON (User, Product, Category)
│   └── repositories/       # Abstraksi panggilan API per modul
├── viewmodels/             # Business Logic & State Management per modul
└── views/                  # Halaman UI (Splash, Auth, Profile, User, Admin)
```

### 6.3 Modular Design System
Seluruh gaya visual dipusatkan di folder `core/theme/` untuk menjamin konsistensi dan melarang penggunaan angka/warna *hardcode* di dalam View:
* **Warna (`app_colors`):** Menggunakan penamaan semantik (`primary`, `secondary`, `background`, `surface`, `textPrimary`, `textSecondary`, `success`, `warning`, `error`).
* **Tipografi (`app_typography`):** Skala teks terstandar (`heading1`, `heading2`, `subtitle`, `body`, `caption`, `button`) menggunakan satu keluarga font terpusat.
* **Ukuran & Spasi (`app_spacing` & `app_radius`):** Menggunakan sistem skala kelipatan 4px/8px (`xs`, `sm`, `md`, `lg`, `xl`) untuk padding, margin, jarak antar elemen, dan kelengkungan sudut (*border radius*).

### 6.4 Panduan Penggunaan Animasi LottieFiles
Seluruh aset animasi JSON dari **LottieFiles** disimpan secara lokal di folder `assets/lottie/` agar tidak bergantung pada koneksi internet dan menjaga ukuran file tetap ringan (disarankan < 100 KB per file):
1. **Splash Screen:** Animasi pembuka aplikasi.
2. **Loading State:** Indikator saat memuat data awal atau mengirim form.
3. **Empty State:** Ditampilkan saat katalog kosong atau pencarian tidak menemukan hasil.
4. **Error / Offline State:** Ditampilkan saat koneksi terputus atau server gagal merespons.
5. **Success Feedback:** Animasi singkat (sekali putar / non-loop) saat Register atau CRUD produk berhasil.

### 6.5 Rekomendasi Package Pendukung
* **State Management:** `provider` (ringan dan selaras dengan pola ViewModel).
* **Networking:** `dio` (mendukung *Interceptor* otomatis untuk token dan penanganan `401`).
* **Local Storage:** `shared_preferences` (wajib sesuai ketentuan tugas).
* **Animasi:** `lottie` (wajib sesuai ketentuan tugas).
* **Media:** `image_picker` (untuk memilih foto avatar/produk dari galeri atau kamera).

---

## 7. Kebutuhan Non-Fungsional

1. **Keamanan Sesi & Otorisasi:** Penyembunyian menu Admin di UI hanya berfungsi sebagai perlindungan antarmuka; jika server mengembalikan status `403 Forbidden`, aplikasi wajib menanganinya secara halus tanpa *crash*.
2. **Ketahanan Parsing Data:** Seluruh konversi JSON harus menerapkan *null-safety* dan nilai default agar perubahan minor dari server tidak menyebabkan layar merah (*red screen error*).
3. **Responsivitas:** Tata letak harus adaptif untuk berbagai ukuran layar ponsel (menggunakan *scrollable container*, `Expanded`/`Flexible`, dan menghindari dimensi piksel tetap yang berisiko *overflow*).

---

## 8. Saran Pembagian Tugas Kelompok

Agar pengerjaan proyek lebih cepat dan minim konflik kode (*merge conflict*), tugas dapat dibagi sebagai berikut:

| Peran Tim | Fokus Tanggung Jawab |
| :--- | :--- |
| **Anggota 1 (Core & Auth)** | Setup folder MVVM, Modular Design System (`core/theme`), HTTP Client + Interceptor, `shared_preferences`, Splash Screen, Login, dan Register. |
| **Anggota 2 (Profile & Assets)** | Halaman Profile (`GET`, `PUT`), Upload Avatar (`POST` multipart), fitur Logout, kurasi & integrasi aset LottieFiles, serta komponen UI *reusable*. |
| **Anggota 3 (User Catalog)** | Halaman Home User, daftar produk dengan **Pagination & Infinite Scroll**, Search (*debounce*), Detail Produk, dan (opsional) filter Kategori. |
| **Anggota 4 (Admin CRUD)** | Admin Dashboard, Form Tambah & Edit Produk (`POST`, `PUT`), Hapus Produk (`DELETE`), sinkronisasi state lokal, dan (opsional) CRUD Kategori. |

*(Pembagian di atas dapat disesuaikan dengan jumlah anggota kelompok).*

---

## 9. Acceptance Criteria (Kriteria Selesai / Siap Demo)

Proyek dinyatakan selesai dan siap dipresentasikan apabila seluruh poin berikut terpenuhi:
- [ ] Pengguna dapat melakukan Register, Login, dan Logout tanpa error.
- [ ] Token tersimpan di `shared_preferences`; saat aplikasi ditutup paksa dan dibuka kembali, Splash Screen otomatis mengarahkan pengguna ke halaman sesuai role tanpa login ulang.
- [ ] Jika token dihapus atau tidak valid (`401`), pengguna otomatis diarahkan kembali ke halaman Login.
- [ ] Profil dapat dilihat, diubah, dan foto avatar berhasil diperbarui.
- [ ] User hanya melihat katalog produk (tidak ada tombol Tambah/Edit/Hapus).
- [ ] Admin dapat menambah, mengubah, dan menghapus produk, serta perubahan langsung tercermin di daftar produk.
- [ ] Daftar produk memuat 10–20 item per halaman dan otomatis memuat data berikutnya saat digulir ke bawah (*infinite scroll*).
- [ ] Seluruh animasi state (Splash, Loading, Empty, Error) menggunakan LottieFiles.
- [ ] Tidak ada warna, ukuran teks, atau spasi yang di-*hardcode* di dalam file View; seluruhnya mengacu pada Modular Design System.
- [ ] Struktur proyek mengikuti pola MVVM dengan pemisahan jelas antara Model, Repository, ViewModel, dan View.

---

## 10. Checklist Klarifikasi Sebelum Mulai Coding

Sebelum tim mulai mengimplementasikan endpoint, pastikan 4 hal berikut sudah dikonfirmasi dari dokumentasi API website target:
1. **Endpoint `DELETE` Produk:** Pastikan API target menyediakan endpoint hapus produk (`DELETE`) untuk memenuhi seluruh syarat 4 operasi CRUD.
2. **Akses Awal Public:** Pastikan apakah pengguna umum wajib login terlebih dahulu atau boleh melihat produk sebagai *guest*.
3. **Format Gambar Produk (Admin):** Pastikan apakah gambar produk saat `POST`/`PUT` dikirim sebagai file upload (`multipart/form-data`) atau berupa teks URL gambar.
4. **Struktur Response Login & Pagination:** Catat nama *key* JSON untuk token, role pengguna, serta format parameter pagination (`page/limit` atau `offset/limit`).