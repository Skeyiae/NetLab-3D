# 01 — PRD: NetLab Quest

Versi 1.1 · 26 Desember 2026 · Status: draf untuk dibangun

## 1. Ringkasan
Game Roblox edukasi yang meniru praktikum MikroTik di kelas lab komputer (PC, router, kabel, konfigurasi, pengujian jaringan), dengan guru yang memantau, sebagai pengganti sementara ketika perangkat fisik tidak ada.

## 2. Masalah dan solusi
- **Masalah:** tidak ada perangkat MikroTik untuk latihan.
- **Solusi:** simulator dengan logika jaringan yang disederhanakan tetapi jujur. Salah konfigurasi membuat tes benar-benar gagal, dengan sebab yang bisa dipelajari.
- **Bukan tujuan:** menggantikan perangkat asli atau meniru RouterOS secara penuh.

## 3. Pengguna
- **Murid:** mahasiswa atau siswa TKJ yang mengikuti modul praktikum.
- **Guru:** dosen/guru yang mengatur sesi, memantau, dan merekap nilai.
- **Penting (kebijakan Roblox sejak 2026):** default proyek ini menargetkan usia 16+. Untuk pemain di bawah 16 tahun (mis. sebagian siswa SMK) ada syarat publikasi tambahan, lihat `02_SETUP.md` §9. Putuskan ini sebelum membangun terlalu jauh.

## 4. Tujuan dan ukuran sukses
| Tujuan | Ukuran | Target awal |
|---|---|---|
| Paham konsep | nilai post-test dikurangi pre-test (10 soal, skala 100) | naik ≥ 25 poin |
| Bisa mengonfigurasi | penguji yang menyelesaikan L1–L3 tanpa dibantu orang | ≥ 80% |
| Nyaman dipakai | skor SUS (kuesioner 10 butir) | ≥ 68 |
| Stabil | error merah di Output saat playtest L1–L3 | 0 |
| Sesuai alat asli | perintah non-wireless di `05` diuji pada MikroTik CHR | 100% |

## 5. Ruang lingkup
| Tahap | Isi |
|---|---|
| MVP | kelas + kursi, desktop PC, NetBox, tampilan Meja, buku panduan, L0–L3, progres tersimpan |
| v1.0 | mode kelas (guru, sesi, tablet, pantau, rekap), L4, L5, L6, L8, L10, LX, troubleshooting, pre/post-test |
| Nanti | kode kelas (reserved server), ekspor nilai, Bab 7 & 9, manajemen bandwidth (materinya belum ada) |

## 6. User story
- Sebagai pemain, saya mencoba konfigurasi, melihat tes gagal, tahu sebabnya, lalu memperbaikinya.
- Sebagai pemain, saya bisa memakai GUI atau Terminal, dan keduanya mengubah hal yang sama.
- Sebagai pemain HP, saya bisa menamatkan level tanpa mengetik panjang.
- Sebagai guru, saya bisa melihat di denah siapa sudah sampai mana, siapa tercepat, dan siapa paling banyak error.
- Sebagai guru, saya bisa melihat layar murid yang kesulitan dan membuka lagi nilai sesi lama.

## 7. Kebutuhan fungsional
| ID | Fitur | Kriteria terima |
|---|---|---|
| F-01 | Pilih level dan progres | mode mandiri membuka berurutan, sesi kelas dipilih guru; bintang tetap ada setelah rejoin |
| F-02 | Tampilan Meja | router, switch, HP; pasang/lepas kabel; LED link menyala bila kabel dan interface aktif |
| F-03 | Reset tombol | tahan → beri daya → lepas saat LED berkedip = berhasil; terlalu cepat/lambat = gagal dengan pesan |
| F-04 | NetBox | login lewat MAC/IP; menu Interfaces, Wireless, IP (Addresses, Routes, DNS, DHCP Client, DHCP Server, Firewall, Hotspot, Web Proxy), System (Identity, Users, Reset Configuration), Terminal |
| F-05 | Terminal | semua perintah di `05` diterima; `?` memberi bantuan; pesan salah jelas |
| F-06 | Desktop PC dan HP | CMD (ipconfig, ping, nslookup); Pengaturan Jaringan (IPv4 statis/otomatis); browser; Wi-Fi/tethering |
| F-07 | Simulasi jaringan | routing, NAT, DNS, DHCP, firewall + Layer7, web proxy, hotspot, wireless sesuai `04` |
| F-08 | Misi dan penilaian | checklist langsung berubah; objektif berbasis hasil; bintang 1–3 |
| F-09 | Petunjuk 3 tingkat | hanya mode Belajar: konsep → letak menu → perintah persis (mengurangi skor) |
| F-10 | Debrief | ringkasan yang dipelajari, kesalahan, 3 soal |
| F-11 | Glosarium | istilah dari modul |
| F-12 | Troubleshooting | level dimulai dengan 1–2 kerusakan acak |
| F-13 | Pre/post-test | 10 soal, nilai tersimpan |
| F-14 | Kelas dan kursi | duduk di kursi → kamera orang pertama → desktop PC; bisa berdiri |
| F-15 | Nomor absen | keypad angka, unik per server, tanpa nama asli |
| F-16 | Peran guru | klaim di meja guru (hanya yang berizin), lepas peran, tanda GURU/MURID |
| F-17 | Buku panduan tablet | hanya mode Belajar; ditolak server di mode lain |
| F-18 | Sesi kelas | Belajar, Latihan, Ulangan, Cepat; mulai/stop oleh guru |
| F-19 | Tablet guru | denah (kursi terisi hijau), progres %, task baru selesai, tercepat, error |
| F-20 | Pantau layar | guru melihat tiruan layar murid secara langsung |
| F-21 | Rekap nilai | tersimpan per sesi di akun guru dan bisa dibuka lagi |

## 8. Kebutuhan non-fungsional
- Jalan di HP, tablet, dan PC; teks terbaca di layar kecil.
- Server-authoritative dan anti-spam remote.
- Satu kelas (hingga 40 murid + 1 guru) dalam satu server; tablet guru berubah ≤ 2 detik.
- Hasil aksi pemain tampil < 0,5 detik.
- Data tersimpan hanya UserId, username, nomor absen, dan nilai; tidak ada nama asli.
- Konten aman: domain fiktif `.test`, tanpa konten dewasa/judi, tanpa materi peretasan.
- Layar masuk menampilkan: "Simulasi pembelajaran independen, bukan produk resmi MikroTik."

## 9. Risiko dan mitigasi
| Risiko | Mitigasi |
|---|---|
| Perilaku simulasi beda dengan router asli | nyatakan penyederhanaan; uji kunci di CHR |
| Kesalahan di modul ikut diajarkan | ikuti tabel ralat di `05` |
| Mengetik di HP melelahkan | tombol perintah cepat dan form GUI |
| AI berhalusinasi atau kode salah | satu tugas per sesi, tes otomatis, playtest lewat MCP |
| Aturan publikasi Roblox berubah | cek Creator Hub sebelum rilis |
| Murid mengambil peran guru atau membuka buku saat ulangan | izin dan mode dicek di server |
| Meminta nama asli melanggar aturan Roblox | pakai nomor absen |

## 10. Di luar lingkup
Routing dinamis (OSPF/BGP), VPN/PPTP, IPv6, queue/bandwidth (sampai ada materi), monetisasi.
