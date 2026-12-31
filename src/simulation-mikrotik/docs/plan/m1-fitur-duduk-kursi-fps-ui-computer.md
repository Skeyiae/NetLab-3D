# Rencana M1: Duduk, Kursi, FPS, dan UI Komputer

## Sumber acuan

- Brief M1: `C:/RobloxProjects/NetLab-3D/src/simulation-mikrotik/docs/task/m1-fitur-duduk-kursi-fps-ui-computer.md` (dibaca saja)
- `CLAUDE.md` — batas proyek, keamanan, dan UI
- `docs/05_MATERI_DAN_KUNCI.md` — nilai jaringan serta materi dan perintah yang sah
- `docs/06_TASK_PROMPTS.md` — T11, T12, T13, dan T15
- `docs/03_DESAIN_GAME.md` — alur duduk, tampilan meja, dan rancangan layar
- `docs/04_ARSITEKTUR_LOGIKA.md` dan `docs/07_MODE_KELAS.md` — aksi komputer dan batas mode buku

## Hasil yang diharapkan

Murid mendekati kursi, memilih Duduk, lalu terkunci pada kursi dengan animasi duduk dan transisi kamera yang halus ke pandangan orang pertama menghadap monitor. Desktop komputer bergaya familiar dengan taskbar memberi akses ke Terminal MikroTik dan Pengaturan Internet; murid juga dapat membuka buku panduan berupa tablet 3D sambil tetap duduk. Murid dapat berdiri untuk menutup tampilan komputer dan kembali ke pandangan normal.

## Kriteria selesai keseluruhan

- Kursi dapat dipilih melalui interaksi yang jelas, hanya dimiliki satu pemain pada satu waktu, dan melepas pemain saat ia berdiri atau keluar.
- Kamera bertransisi halus ke pandangan orang pertama yang menghadap monitor; tampilan pemain sendiri tidak menutupi layar; berdiri mengembalikan kamera ke keadaan normal.
- Desktop menampilkan taskbar dan ikon aplikasi yang terbaca. Terminal MikroTik menyediakan area input dan output. Pengaturan Internet menyediakan konfigurasi IP, DNS, dan gateway, termasuk pilihan DHCP atau statis.
- CMD, Pengaturan Jaringan, Browser, dan pemilih komputer memenuhi lingkup desktop T12; Terminal tersedia sesuai brief, sedangkan GUI NetBox lengkap tetap mengikuti urutan T13.
- Buku tampil sebagai tablet 3D, dapat dibuka dan ditutup dengan kontrol yang jelas serta transisi halus tanpa meninggalkan kursi. Isinya memakai materi jaringan yang tersedia di `05`; buku dan petunjuk hanya tersedia di mode Belajar serta permintaan di mode lain ditolak server.
- Nilai jaringan dan perintah yang ditampilkan mengikuti `05`; materi Bab 7 dan 9 tidak ditambahkan. Identitas murid menggunakan nomor absen, bukan nama asli.
- UI dapat digunakan di PC dan layar kecil; teks minimal 14 dan tombol minimal 44×44 sesuai panduan UI.

## Issue kerja

### M1-SIM — Kepemilikan kursi dan aksi komputer

**Pemilik:** `bot:sim`  
**Hasil:** status pemain di kursi dan hasil aksi pada komputernya konsisten serta berwenang di server.

**Kriteria selesai:**

- Nomor absen 1–50 divalidasi dan unik dalam server.
- Satu kursi dan komputer terkait hanya dapat dipakai pemain yang menempatinya; berdiri atau keluar membebaskannya.
- Terminal menerima input dan menampilkan respons yang selaras dengan keadaan simulasi serta materi `05`.
- Pengaturan IP, DNS, dan gateway, termasuk DHCP atau statis, menghasilkan keadaan PC yang dapat dibaca dan diuji lewat aplikasi desktop sesuai T12.
- Akses buku dan petunjuk mengikuti mode Belajar dan ditolak pada mode lain.

### M1-STUDIO — Interaksi kursi, kamera, desktop, dan tablet

**Pemilik:** `bot:studio`  
**Hasil:** alur visual lengkap dari memilih kursi sampai memakai komputer atau membaca buku.

**Kriteria selesai:**

- Ruang kelas menampilkan kursi, monitor, dan keyboard murid sesuai rancangan kelas.
- Interaksi Duduk memberi respons yang jelas, animasi duduk terlihat, dan pemain terkunci pada kursi selama menggunakan komputer.
- Pandangan beralih halus ke orang pertama yang menghadap monitor dan pulih saat berdiri.
- Desktop bergaya familiar menampilkan taskbar serta ikon yang jelas untuk aplikasi yang diperlukan; jendela Terminal dan Pengaturan Internet dapat dibuka dan ditutup.
- Tablet buku 3D dapat dibuka dan ditutup dengan animasi halus sambil pemain tetap duduk.
- Tata letak, teks, dan tombol tetap terbaca pada PC dan layar kecil.

### M1-QA — Verifikasi M1 lintas pemain dan perangkat

**Pemilik:** `bot:qa`  
**Ketergantungan:** M1-SIM dan M1-STUDIO  
**Hasil:** bukti playtest bahwa alur M1 memenuhi brief dan kriteria panduan.

**Kriteria selesai:**

- Playtest multi-klien membuktikan dua murid dapat memakai kursi berbeda, kursi terisi tidak bisa direbut, dan nomor absen duplikat ditolak.
- Duduk, tampilan FPS, desktop, pembukaan/penutupan buku, berdiri, pemulihan kamera, dan penggunaan ulang kursi berjalan dalam satu alur.
- Terminal menerima input dan memperlihatkan hasil; Pengaturan Internet mengubah konfigurasi PC; alur L2A T12 dapat mengatur IP PC-A dan PC-B serta menjalankan ping dari desktop.
- Buku dapat dibuka saat mode Belajar dan permintaan buku ditolak pada mode lain.
- Tampilan diperiksa di emulator PC dan HP; hasil playtest dan tangkapan layar dicatat, tanpa error merah terkait M1.

## Urutan dan batas

Satu issue dialokasikan untuk masing-masing `bot:sim`, `bot:studio`, dan `bot:qa`. M1-SIM dan M1-STUDIO menyepakati perilaku duduk/berdiri serta komputer aktif sebelum integrasi; M1-QA memeriksa hasil gabungan. Rencana mempertahankan Terminal sesuai brief, batas aplikasi desktop T12, dan penyelesaian GUI NetBox sesuai T13.