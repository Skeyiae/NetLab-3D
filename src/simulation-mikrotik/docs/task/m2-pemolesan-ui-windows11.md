# Rencana M1: Pemolesan UI Windows 11

## Tujuan

Poles UI komputer M1 agar terasa dekat dengan desktop Windows 11. Sebelum desktop dibuka, tampilkan layar masuk yang hanya meminta nomor absen murid. Pertahankan alur duduk dan fungsi aplikasi M1 yang sudah ada.

## Kondisi M1 saat ini

- `DesktopController` sudah membuat desktop, ikon aplikasi, jendela aplikasi, dan taskbar. Ikon masih berupa singkatan teks, susunannya berupa kisi, dan tampilannya memakai warna gelap.
- `Theme` dan `UIKit` sudah menyediakan gaya dasar untuk panel, tombol, kolom input, serta teks.
- `NetBoxApp` masih berupa placeholder. Aplikasi CMD, Pengaturan Internet, Browser, dan Terminal sudah memiliki tampilan serta aksi dasar.
- `SeatController` langsung membuka desktop setelah pemain duduk. Server sudah menyediakan `SetRollNumber`; `SeatService` memeriksa nomor 1–50 dan menolak nomor yang sedang dipakai. UI masuk untuk mengirim nomor tersebut belum ada.

## Ruang lingkup pekerjaan

1. **Layar masuk** — Tampilkan layar masuk setelah pemain murid duduk dan sebelum desktop muncul. Sediakan keypad atau input angka untuk nomor absen saja. Kirim nomor ke validasi server yang tersedia, tampilkan pesan bila nomor ditolak, dan lanjut ke desktop setelah diterima. Sertakan keterangan bahwa simulasi ini independen dan bukan produk resmi MikroTik.
2. **Desktop** — Rapikan wallpaper, jarak, ukuran, dan posisi ikon aplikasi. Susun ikon desktop di sisi kiri dan pusatkan ikon taskbar di bawah agar susunannya mudah dikenali sebagai Windows 11. Gunakan ikon yang sesuai dari aset yang tersedia dan jaga nama aplikasi tetap terbaca.
3. **Jendela aplikasi** — Samakan tampilan judul, tombol tutup, panel, dan warna antar aplikasi. Pertahankan cara membuka dan menutup aplikasi serta perilaku aplikasinya saat ini.
4. **Tampilan NetBox** — Ganti placeholder dengan kerangka visual login dan workspace bergaya Winbox, termasuk area Neighbors, sidebar menu, dan area isi. Ikuti bagian UI yang sudah tersedia di aset; kemampuan konfigurasi router tetap mengikuti tahap fitur proyek.
5. **Ukuran layar** — Sesuaikan tata letak desktop, jendela, dan layar masuk agar tetap terbaca di PC serta layar kecil. Ikuti aturan proyek: teks minimal 14 dan tombol minimal 44×44.

## Acuan

- `assets/Icon/` — ikon aplikasi dan ikon menu Winbox yang tersedia. Pilih aset sesuai fungsi dan pedoman UI proyek.
- `assets/Ui_Winbox/Ui_1/ui_login.png` — susunan layar koneksi dan daftar Neighbors.
- `assets/Ui_Winbox/Ui_2/ui_dashboard.png` — susunan workspace dan sidebar Winbox.
- `assets/Ui_Winbox/Ui_2/section/Sidebar_Quick_set/` — contoh form Quick Set untuk acuan tampilan form.
- `docs/03_DESAIN_GAME.md` §7 — rancangan layar desktop, NetBox, dan aplikasi PC.
- `docs/06_TASK_PROMPTS.md` T12–T13 — batas desktop dan NetBox.
- `docs/07_MODE_KELAS.md` §1–2 — alur nomor absen dan aturan nomor unik.
- Titik awal implementasi: `client/Controllers/DesktopController.luau`, `client/UI/Theme.luau`, `client/UI/UIKit.luau`, dan `client/Controllers/Apps/NetBoxApp.luau`.

Gunakan screenshot Winbox sebagai acuan tata letak. Jangan memasukkan screenshot sebagai gambar UI game.

## Kriteria selesai

- Setelah duduk, desktop belum tampil sampai nomor absen diterima server.
- Layar masuk hanya meminta nomor absen; nomor di luar 1–50 atau nomor yang sudah dipakai mendapat pesan yang jelas.
- Login berhasil membuka desktop. Tombol aplikasi, taskbar, dan jendela tetap dapat dipakai, lalu berdiri menutup UI komputer seperti sebelumnya.
- Desktop memiliki susunan ikon kiri dan taskbar bawah terpusat dengan tampilan yang mudah dikenali sebagai Windows 11.
- Tampilan NetBox mengikuti acuan login dan workspace Winbox yang tersedia, tanpa memperluas fungsi jaringan M1.
- Layar masuk, desktop, dan jendela aplikasi dapat dibaca serta digunakan di emulator PC dan HP. Aplikasi M1 yang sudah ada tetap berjalan.
