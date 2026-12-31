# Rencana M2: Pemolesan UI Windows 11

## Sumber acuan

- Brief M2: `src/simulation-mikrotik/docs/task/m2-pemolesan-ui-windows11.md` (dibaca saja)
- `src/simulation-mikrotik/CLAUDE.md` — batas proyek, aturan UI, keamanan, dan larangan BOM/konten pribadi
- `src/simulation-mikrotik/docs/03_DESAIN_GAME.md` §7 — rancangan layar desktop, NetBox, dan aplikasi PC
- `src/simulation-mikrotik/docs/05_MATERI_DAN_KUNCI.md` — batas materi dan nilai jaringan M1 yang dipertahankan
- `src/simulation-mikrotik/docs/06_TASK_PROMPTS.md` — batas desktop dan NetBox (T12–T13) serta cek keamanan konten (T27)
- `src/simulation-mikrotik/docs/07_MODE_KELAS.md` §1–2 — alur nomor absen dan aturan nomor unik 1–50
- Aset acuan: `assets/Icon/` (ikon aplikasi dan submenu) dan `assets/Ui_Winbox/` (`Ui_1/ui_login.png`, `Ui_2/ui_dashboard.png`, `Ui_2/section/Sidebar_Quick_set/`)

## Hasil yang diharapkan

Setelah murid duduk di kursi, layar masuk bergaya Windows 11 muncul terlebih dahulu untuk meminta nomor absen (1–50) sebelum desktop dibuka. Setelah nomor absen diterima server, desktop tampil dengan susunan bergaya Windows 11 (ikon di sisi kiri, taskbar terpusat di bawah, ikon aset yang terbaca), seluruh jendela aplikasi memiliki gaya yang seragam, dan NetBox memiliki kerangka visual login serta workspace bergaya Winbox tanpa mengubah fungsi jaringan maupun alur aplikasi M1 yang sudah berjalan.

## Kriteria selesai keseluruhan

- Setelah duduk, desktop tidak tampil sebelum nomor absen diterima server; berdiri tetap menutup UI komputer dan memulihkan kamera seperti sebelumnya.
- Layar masuk hanya meminta nomor absen lewat keypad atau input angka (tanpa teks bebas/nama asli), menolak nomor di luar 1–50 atau yang sudah dipakai dengan pesan jelas, dan menampilkan keterangan bahwa simulasi ini independen serta bukan produk resmi MikroTik.
- Desktop memiliki wallpaper, jarak, ukuran, susunan ikon di sisi kiri, dan taskbar terpusat di bawah yang mudah dikenali sebagai Windows 11, memakai ikon yang sesuai dari aset yang tersedia dengan label terbaca.
- Seluruh jendela aplikasi (CMD, Pengaturan Jaringan, Browser, Terminal, dan NetBox) seragam pada judul, tombol tutup, panel, dan warna, sambil mempertahankan perilaku membuka/menutup serta fungsi M1 yang ada.
- NetBox mengganti placeholder dengan kerangka login (area koneksi dan Neighbors) dan workspace bergaya Winbox (sidebar menu dan area isi) sesuai acuan visual yang tersedia, tanpa memakai screenshot sebagai gambar UI game, tanpa logo resmi MikroTik, dan tanpa memperluas fungsi jaringan M1.
- Layar masuk, desktop, taskbar, NetBox, dan jendela aplikasi dapat dibaca serta digunakan di emulator PC maupun HP (teks minimal 14, tombol minimal 44×44).

## Issue kerja

### M2-STUDIO-1 — Layar masuk nomor absen bergaya Windows 11

**Pemilik:** `bot:studio`  
**Hasil:** pemain yang duduk melewati layar masuk nomor absen terlebih dahulu sebelum desktop muncul, dengan validasi server yang sudah tersedia.

**Kriteria selesai:**

- Setelah duduk di kursi, layar masuk bergaya Windows 11 tampil lebih dulu dan desktop tetap tertahan sampai nomor absen diterima.
- Layar masuk hanya menyediakan keypad atau input angka untuk nomor absen (tanpa permintaan nama asli atau teks bebas) serta menampilkan keterangan bahwa simulasi ini independen dan bukan produk resmi MikroTik.
- Nomor di luar rentang 1–50 atau yang sudah dipakai pemain lain menampilkan pesan penolakan yang jelas dari validasi server yang tersedia dan tidak membuka desktop.
- Nomor yang diterima server langsung membuka desktop; berdiri kapan saja (baik di layar masuk maupun di desktop) menutup UI komputer dan memulihkan pandangan normal.
- Tata letak layar masuk terbaca dan mudah ditekan di emulator PC maupun HP (teks minimal 14, tombol minimal 44×44).

### M2-STUDIO-2 — Desktop Windows 11, taskbar terpusat, dan jendela seragam

**Pemilik:** `bot:studio`  
**Ketergantungan:** M2-STUDIO-1 (agar alur masuk ke desktop tetap menyatu)  
**Hasil:** desktop terasa dekat dengan Windows 11 dengan ikon aset, taskbar terpusat, dan bingkai jendela aplikasi yang seragam tanpa merusak perilaku M1.

**Kriteria selesai:**

- Desktop menampilkan wallpaper yang rapi, ikon aplikasi tersusun di sisi kiri dengan label terbaca, dan taskbar terpusat di bagian bawah bergaya Windows 11.
- Ikon aplikasi dan tombol memakai aset yang sesuai dari `assets/Icon/` (tanpa logo resmi MikroTik) dan tetap jelas di layar kecil maupun PC.
- Bingkai jendela pada CMD, Pengaturan Jaringan, Browser, Terminal, dan jendela aplikasi lain seragam pada judul, tombol tutup, panel, dan palet warna.
- Cara membuka, memindah/fokus, dan menutup aplikasi dari desktop atau taskbar tetap berfungsi; fitur CMD, Pengaturan Jaringan, Browser, dan Terminal M1 tetap bekerja seperti sebelumnya.
- Seluruh tata letak desktop, taskbar, dan jendela aplikasi terbaca dan dapat dipakai di emulator PC maupun HP (teks minimal 14, tombol minimal 44×44).

### M2-STUDIO-3 — Kerangka visual NetBox bergaya Winbox

**Pemilik:** `bot:studio`  
**Ketergantungan:** M2-STUDIO-2 (memakai tema dan bingkai jendela seragam)  
**Hasil:** placeholder NetBox diganti dengan kerangka layar login dan workspace bergaya Winbox sesuai aset acuan, sebatas lingkup M1.

**Kriteria selesai:**

- Membuka NetBox menampilkan layar login bergaya Winbox (panel koneksi di kiri dan area daftar Neighbors) yang terhubung ke router aktif di meja tanpa menambah logika jaringan baru di luar M1.
- Masuk dari layar login menampilkan workspace bergaya Winbox dengan sidebar menu di kiri dan area isi di kanan, termasuk tampilan form/tabel yang selaras dengan acuan Quick Set dan menu yang tersedia.
- Ikon menu memakai aset yang sesuai dari `assets/Icon/` tanpa logo resmi MikroTik, dan screenshot di `assets/Ui_Winbox/` hanya dipakai sebagai acuan tata letak (tidak dimasukkan sebagai gambar UI game).
- Fungsi M1 yang sudah ada di aplikasi lain (termasuk Terminal) tetap berjalan, dan NetBox dapat dibuka, ditutup, serta dibaca di emulator PC maupun HP (menu tetap dapat diakses pada layar kecil, teks minimal 14, tombol minimal 44×44).

### M2-QA — Verifikasi M2 lintas klien dan perangkat

**Pemilik:** `bot:qa`  
**Ketergantungan:** M2-STUDIO-1, M2-STUDIO-2, dan M2-STUDIO-3  
**Hasil:** bukti playtest bahwa pemolesan UI M2 memenuhi seluruh kriteria selesai dan tidak merusak alur M1.

**Kriteria selesai:**

- Playtest multi-klien membuktikan setelah duduk layar masuk tampil sebelum desktop, nomor di luar 1–50 dan nomor duplikat ditolak dengan pesan jelas, nomor valid membuka desktop, dan berdiri menutup UI serta memulihkan kursi/kamera.
- Pemeriksaan visual memastikan keterangan independen non-MikroTik tampil di layar masuk, susunan desktop (ikon kiri, taskbar bawah terpusat), keseragaman jendela aplikasi, serta kerangka login dan workspace NetBox sesuai acuan tanpa screenshot dijadikan gambar UI dan tanpa logo resmi MikroTik.
- Aplikasi M1 yang sudah ada (CMD, Pengaturan Jaringan, Browser, Terminal) dan alur interaksi kursi lama tetap berfungsi tanpa regresi.
- Tampilan layar masuk, desktop, jendela aplikasi, dan NetBox diperiksa di emulator PC dan HP (teks minimal 14, tombol minimal 44×44, tidak ada elemen terpotong) beserta tangkapan layar dan Output bebas error merah terkait M2.

## Urutan dan batas

- **Tidak ada issue `bot:sim` pada M2:** validasi nomor absen 1–50 unik di server sudah tersedia dan milestone ini tidak memperluas logika jaringan maupun materi di `server/Sim/`.
- **Urutan kerja:** `M2-STUDIO-1` → `M2-STUDIO-2` → `M2-STUDIO-3` → `M2-QA`. Setiap issue ditugaskan satu per satu dalam satu chat agar perubahan UI tetap kecil, terarah, dan menjaga model kursi serta alur M1 yang sudah berjalan.
- **Batas keras:** tidak mengubah materi di `05`, tidak menambah fitur jaringan baru pada NetBox di luar M1, tidak memakai screenshot sebagai aset gambar game, dan tidak meminta nama asli atau data pribadi pada layar masuk.
