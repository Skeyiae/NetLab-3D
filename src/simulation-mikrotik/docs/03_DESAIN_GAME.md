# 03 — DESAIN GAME, LEVEL, DAN UI

## 1. Pilar
1. **Jujur:** konfigurasi salah membuat tes gagal dengan sebab yang masuk akal.
2. **Boleh coba-coba:** tanpa hukuman berat; selalu ada tombol "Ulang level".
3. **Bisa dipindahkan ke alat asli:** nama menu dan perintah mengikuti modul (RouterOS v6).

## 2. Core loop
```mermaid
flowchart LR
  A["Duduk di komputer"] --> B["Baca tiket tugas"]
  B --> C["Tampilan Meja: kabel / reset"]
  C --> D["Aplikasi: NetBox, Pengaturan, CMD"]
  D --> E["Uji: ping / browser"]
  E -->|gagal| F["Baca pesan error"]
  F --> D
  E -->|semua objektif lulus| G["Debrief dan kuis"]
  G --> H["Tugas berikutnya"]
```

## 3. Alur pemain
**Masuk game** (detail `07` §1–3)
1. Murid mengisi **nomor absen** (bukan nama asli). Akun guru terdaftar melewati langkah ini.
2. Spawn di kelas lab komputer.
3. Murid mendekati kursi → ProximityPrompt **Duduk** → animasi duduk → kamera pindah ke orang pertama menghadap monitor → desktop PC muncul (mirip simulator warnet). Satu-satunya interaksi ke komputer ada di kursi.
4. Guru mendekati meja guru → **Ambil peran Guru**.

**Di depan komputer**
- Desktop berisi **CMD**, **Pengaturan Jaringan** (Ethernet PC ini), **NetBox** (gaya Winbox), dan **Browser**.
- Tombol **Lihat Meja** (router, kabel, reset), **Buku** (hanya mode Belajar), **Berdiri**.
- **Pemilih komputer** di pojok atas untuk level dengan lebih dari satu komputer (PC-A, PC-B, Laptop Wi-Fi).

**Urutan level:** L0 → L1 → L2A → L2B → L3 → L4 → L5 → L6 → L8 → L10 → LX. Mode mandiri membuka berurutan; dalam sesi kelas guru bebas memilih.

**Mode sesi** (detail `07` §4): Belajar, Latihan, Ulangan, Cepat. Buku dan petunjuk hanya ada di mode Belajar. Troubleshooting adalah opsi tambahan (mulai dari solusi yang dirusak).

## 4. Skor
- Skor = 100 × objektif selesai − 10 × petunjuk − 2 × perintah error (minimal 0).
- ★ semua objektif selesai. ★★ juga tanpa petunjuk tingkat 3. ★★★ juga di bawah waktu par dan error ≤ 5.
- Mode Cepat diperingkat berdasarkan waktu (`07` §7).
- Waktu par awal dalam menit (sesuaikan setelah playtest): L1 8 · L2A 8 · L2B 12 · L3 12 · L4 6 · L5 10 · L6 8 · L8 12 · L10 12 · LX 25.

## 5. Level
Data level: `ServerScriptService/Server/Content/Levels/<ID>.luau`. Nilai lengkap dan perintah kunci ada di `05`; nama tipe check ada di `04` §6.15.

| ID | Judul | Modul | Perangkat | Kondisi awal |
|---|---|---|---|---|
| L0 | Hari Pertama Magang | – | PC, router | tutorial kontrol |
| L1 | Kenalan & Reset Router | Bab 1 | router, adaptor, PC | password tidak diketahui |
| L2A | Dua Jaringan, Satu Router | Bab 2 | r1, swA, swB, pcA, pcB | router kosong |
| L2B | Dua Router | Bab 2 | r1, r2, pc1, pc2 | router kosong |
| L3 | Sambung ke Internet | Bab 3 | LabGW, r1, sw1, pc1, pc2 | router kosong |
| L4 | IP Otomatis (DHCP) | Bab 4 | seperti L3 | solusi L3 |
| L5 | Wi-Fi + Halaman Login | Bab 5 | seperti L3 + laptop Wi-Fi | solusi L3, wlan1 mati |
| L6 | Blokir Layer7 | "Bab 6" | LabGW, r1, pc1 | internet sudah jalan (LAN 192.168.2.0/24) |
| L8 | Web Proxy | Bab 8 | seperti L3 | solusi L3 |
| L10 | Internet dari HP | Bab 10 | phone1, r1, pc1 | router kosong |
| LX | Ujian: Buka Warnet | gabungan | LabGW, r1, sw1, pc1, pc2 | router kosong |

Semua objektif berbentuk `objective = { id, text, latch, checks = { ... } }` (semua check harus lulus). NetBox selalu dibuka dari komputer aktif lewat daftar Neighbors, jadi komputer harus tersambung ke router (kabel atau Wi-Fi).

### L0 — Hari Pertama Magang
Ajarkan duduk, membuka aplikasi, membuka buku, pindah ke tampilan Meja, dan memasang kabel (dengan panah penunjuk). Router memakai preset `default`. Objektif: kabel PC ke ether2 (`linked`) · login NetBox (`event` loginMac).

### L1 — Kenalan & Reset Router
Tiket: "Router bekas dari gudang tidak bisa dimasuki. Reset, lalu beri identitas dan buat akun admin."
```
[PC]     --UTP-- (ether2) [Router] (ether1: kosong)     [Adaptor]
```
| # | Objektif | Check |
|---|---|---|
| 1 | Tunjuk port internet lalu port LAN | `event` portQuiz |
| 2 | Reset pakai tombol | `event` resetButton |
| 3 | Login NetBox lewat MAC | `event` loginMac |
| 4 | Remove Configuration | `noDefaultConfig` |
| 5 | Ganti identity | `identityChanged` |
| 6 | Buat user admin baru (group full) | `userExists` |
| 7 | Reset lewat System (No Default Configuration + Do Not Backup) | `event` resetSystem |

Kondisi awal: preset `default`, password `admin` diganti dengan yang tidak ditampilkan (`setup.actions`). Semua objektif L1 di-`latch`. Kesalahan umum: lepas reset terlalu cepat/lambat; login lewat IP setelah konfigurasi dihapus (IP-nya 0.0.0.0, pakai MAC); group `read` bukan admin.

### L2A — Dua Jaringan, Satu Router
Tiket: "Lab A (192.168.100.0/24) dan Lab B (180.100.0.0/16) harus bisa saling ping."
```
[pcA] -- [swA] -- (ether2) [r1] (ether3) -- [swB] -- [pcB]
```
Objektif: kabel benar (`linked`) · nama `ether2_NetworkA` dan `ether3_NetworkB` (`ifaceName`) · IP ether2 dan ether3 (`address`) · IP pcA dan pcB (`hostStatic`) · pcA ping pcB dan sebaliknya (`event` ping, dijalankan pemain).
Kerusakan (troubleshooting): gateway pcB salah · IP router tertukar port · ether3 dinonaktifkan · gateway pcA kosong.

### L2B — Dua Router
Tiket: "Gedung 1 dan Gedung 2 punya router sendiri. Hubungkan lewat jaringan tengah 172.16.1.0/24."
```
[pc1] --(ether2)[r1](ether3) ===== (ether3)[r2](ether2)-- [pc2]
192.168.1.0/24          172.16.1.0/24          10.1.100.0/24
```
r2 dikonfigurasi dari pc2 (pemilih komputer). Objektif: IP r1 dan r2 (`address`) · route di r1 dan r2 (`route`) · IP pc1 dan pc2 (`hostStatic`) · ping dua arah (`event`).
Kerusakan: hanya satu route · gateway route salah · prefix dst-address salah.

### L3 — Sambung ke Internet
Tiket: "Bagikan satu koneksi internet lab ke seluruh LAN. Catatan IP lab: 192.168.110.139/25, gateway 192.168.110.129, DNS 43.254.127.186 dan 43.254.127.234."
```
(Internet) -- [LabGW .129] --(ether1)[r1](ether2)-- [sw1] -- [pc1], [pc2]
```
Objektif: kabel · nama ether1_internet dan ether2_LAN · IP WAN (`address`) · IP LAN (`lanAddress`: 192.200.100.1/24 atau /24 privat lain) · DNS + Allow Remote Requests (`dns`) · default route (`route`) · router ping `cari.test` (`event`) · NAT (`masquerade`) · IP pc1 (`hostLan`) · pc1 ping `cari.test` (`event`).
Kerusakan: out-interface NAT salah · default route hilang · DNS kosong · pc1 beda subnet.

### L4 — IP Otomatis (DHCP)
Objektif: DHCP server di ether2_LAN (`dhcpServer`) · pc1 dan pc2 "obtain automatically" (`hostDhcp`) · pc2 ping `cari.test` (`event`).
Kerusakan: DHCP server di interface salah · server disabled · DNS di DHCP network kosong (IP bisa, nama gagal).

### L5 — Wi-Fi + Halaman Login
Objektif: wlan1 aktif (`wlanEnabled`) · mode ap bridge dan SSID (`wlanMode`) · IP di wlan1 (`hasAddress`) · Hotspot Setup (`hotspot`) · buat user (`hotspotUser`) · pindah ke Laptop Wi-Fi, konek, login (`event` hotspotLogin) · buka `cari.test` (`event` browse).
Kerusakan: mode station · wlan1 disabled · user hotspot disabled.

### L6 — Blokir Layer7
Tiket: "Saat praktikum, situs video diblokir. Situs lain tetap bisa dibuka."
Objektif: buktikan `videoku.test` terbuka sebelum diblokir (`event` browse, latch) · Layer7 + filter drop (`layer7Drop`) · `videoku.test` gagal (`browse` blocked) · `temanbook.test` tetap terbuka (`browse` ok).
Kerusakan: chain input · src-address salah · aturan accept di atas drop · typo regexp.

### L8 — Web Proxy
Objektif: proxy aktif 8080 (`proxyEnabled`) · belokkan port 80 (`transparentRedirect`) · blokir situs-terlarang (`browse` forbidden) · blokir `*.mp4` tanpa memblokir halaman film (`browse` forbidden + ok) · blokir e-learning latihan (`browse` forbidden) · bonus: buka `https://situs-terlarang.test` dan amati (`event` browse).
Kerusakan: proxy disabled · in-interface salah · aturan allow di atas deny · dst-host tanpa wildcard.

### L10 — Internet dari HP
```
(Internet) -- [HP: SSID HP-Praktik] ))) Wi-Fi ((( (wlan1)[r1](ether2) -- [pc1]
```
Objektif: wlan1 aktif · security profile berisi password HP (`securityKey`) · mode station dan connect (`wlanMode`, `wlanConnected`) · DHCP client di wlan1 bound (`dhcpClientBound`) · IP LAN 192.168.120.1/24 (`lanAddress`) · NAT out wlan1 (`masquerade`) · IP pc1 (`hostLan`) · pc1 ping `cari.test` (`event`) · bonus: pc1 pakai DHCP (`hostDhcp`).
Kerusakan: password salah (status searching) · security profile masih default · NAT ke ether1 · DHCP client di ether1.

### LX — Ujian: Buka Warnet (tanpa petunjuk)
Tiket: "Siapkan warnet kecil: identitas router, akun admin, internet lewat ether1 (catatan IP seperti L3), DHCP untuk LAN (DNS 192.168.110.129 dan 43.254.127.186), blokir videoku.test dengan Layer7, blokir unduhan .mp4 lewat proxy."
Objektif: `identityChanged` · `userExists` · `canPing` pc1→cari.test · `hostDhcp` pc1 dan pc2 · `layer7Drop` · `browse` videoku blocked · `browse` temanbook ok · `browse` film.mp4 forbidden · pc1 ping `cari.test` (`event`).

## 6. Dunia dan interaksi
- Satu kelas lab komputer: papan tulis dan meja guru di depan, lalu 40 meja murid bernomor.
```
+------------------------------------------------------------+
|                      [ Papan tulis ]                       |
|                    [ Meja + kursi guru ]                   |
|                                                            |
|   [01] [02] [03] [04]          [05] [06] [07] [08]         |
|   [09] [10] [11] [12]          [13] [14] [15] [16]         |
|   [17] [18] [19] [20]          [21] [22] [23] [24]         |
|   [25] [26] [27] [28]          [29] [30] [31] [32]         |
|   [33] [34] [35] [36]          [37] [38] [39] [40]         |
|                                            [Pintu / spawn] |
+------------------------------------------------------------+
```
- Tiap meja: monitor, keyboard, kursi (`Seat` beratribut `SeatNumber`), router, switch kecil, kabel, adaptor. HP ditambahkan di L10.
- Meja dan kursi dibuat sekali di server. Perangkat yang bisa diutak-atik (router, kabel, LED) digambar di client hanya untuk meja sendiri; logika tetap di server.
- Semua dari Part sederhana, tanpa aset pihak ketiga. Tanda **GURU/MURID** di atas kepala.

| Tampilan saat duduk | Isi | Cara |
|---|---|---|
| Layar | desktop PC | bawaan setelah duduk |
| Meja | router, switch, kabel, adaptor, HP | tombol **Lihat Meja** |
| Kelas | melihat sekitar dan papan tulis | tombol **Lihat Sekitar** (opsional) |

- Kamera: `CameraType = Scriptable`, tween 0,4 detik, kepala dan aksesori sendiri disembunyikan (`LocalTransparencyModifier`). Saat berdiri, kamera kembali `Custom`.
- Pasang kabel: pilih kabel → klik port A → klik port B → muncul Beam. Klik kabel untuk melepas.
- Reset (ramah HP): tombol **Tahan Reset** → **Colok Adaptor** → amati LED → **Lepas**.
- LED: port hijau bila tersambung dan aktif; USR mati / berkedip / menyala saat reset.

## 7. UI
### Token desain
| Token | Nilai |
|---|---|
| Latar / Panel / Garis | `#101826` / `#1B2536` / `#2E3B52` |
| Utama | `#2F80ED` |
| Sukses / Peringatan / Bahaya | `#27AE60` / `#F2C94C` / `#EB5757` |
| Teks / redup | `#E6EDF7` / `#9AA8BF` |
| Terminal | latar `#0B0F17`, teks `#7CFC9A` |
| Font | `BuilderSans` (UI), `RobotoMono` (terminal, IP) |

Teks ≥ 14, tombol ≥ 44×44, sudut 8 px, tween 0,2 detik. Ikon digambar sendiri (tanpa logo MikroTik).

### Layar
1 Nomor absen · 2 Desktop PC · 3 CMD · 4 Pengaturan Jaringan · 5 NetBox · 6 Browser · 7 Tampilan Meja · 8 Buku (tablet) · 9 Panel misi · 10 Tablet guru (`07` §5) · 11 Debrief · 12 Pre/post-test.

### Desktop PC
```
+------------------------------------------------------------------+
| PC: [PC-A ▼]    L2A · Latihan          Waktu 04:12     [Berdiri] |
|                                                +---------------+ |
|   [CMD]   [Pengaturan]   [NetBox]   [Browser]  | Misi          | |
|                                                | ✔ Kabel       | |
|                                                | ☐ IP ether2   | |
|                                                +---------------+ |
| [Lihat Meja]   [Buku]                                            |
+------------------------------------------------------------------+
```
`[Buku]` tidak tampil di luar mode Belajar.

### NetBox
Urutan menu dan nama field mengikuti screenshot Winbox di `docs/referensi-winbox/` (`02` §11).
```
+ NetBox Login -------------------------------------- [X] +
| Connect To [__________]   Login [admin]                 |
| Password   [__________]                     [Connect]   |
| Neighbors:                                              |
|   MAC Address          IP Address        Identity       |
|   6C:3B:6B:15:13:6D    0.0.0.0           MikroTik       |
+---------------------------------------------------------+

+ NetBox — admin@MikroTik --------------------------- [X] +
| Interfaces  | Address List                              |
| Wireless    | [+] [−] [✔] [✖]                           |
| IP        ▸ | #  Address             Network     Iface  |
| System    ▸ | 0  192.168.110.139/25  ..110.128   ether1 |
| Terminal    | 1  192.200.100.1/24    ..100.0     ether2 |
+-------------+-------------------------------------------+
  Form tambah:  Address [______]  Interface [▼]   [OK] [Apply] [Cancel]
```
Neighbors hanya menampilkan router yang tersambung ke komputer aktif.

### CMD, Pengaturan Jaringan, Browser
- **CMD:** prompt `C:\Users\murid>`; perintah `ipconfig`, `ping`, `nslookup`.
- **Pengaturan Jaringan:** status kabel, MAC, lalu IPv4 (◉ Otomatis ○ Manual: IP, Subnet, Gateway, DNS 1, DNS 2) dan tombol Simpan.
- **Browser:** address bar; halaman Berhasil / Diblokir proxy / Login hotspot / Tidak ditemukan / Timeout. Alamat tanpa skema dibuka sebagai `http://`.
- **HP (L10):** di tampilan Meja, sakelar Tethering, SSID, dan password.

### Buku panduan (tablet)
Muncul seperti jurnal di game berburu hantu, tetapi berbingkai tablet. Dibuka dengan tombol atau `J`; bisa digeser ke samping agar bisa dibaca sambil bekerja.
```
+--- Buku Panduan ------------------------------- [⇥] [X] +
| [Tugas]    | L3 Sambung ke Internet                     |
| [Materi]   | Langkah 3 dari 7: DNS                      |
| [Langkah]  | IP → DNS → Servers: 192.168.110.129 ...    |
| [Perintah] |                                            |
| [Istilah]  |            [< Sebelumnya] [Berikutnya >]   |
+------------+--------------------------------------------+
```

### Perangkat kecil (HP)
Aplikasi tampil penuh; menu NetBox menjadi dropdown; CMD dan Terminal punya chip perintah; buku tampil penuh.

### Pesan
Pesan "Semua mode" meniru alat asli. Kalimat diagnosa hanya muncul di mode Belajar.

| Kejadian | Semua mode | Tambahan di mode Belajar |
|---|---|---|
| Timeout | `Request timed out.` | Paket berangkat, balasannya tidak kembali. Cek route balik atau NAT. |
| Tanpa route | `Destination net unreachable.` | Router tidak tahu jalan ke jaringan itu. |
| DNS gagal | `could not find host` | Cek DNS server dan Allow Remote Requests. |
| Nama interface salah | `input does not match any value of interface` | Mungkin interface sudah kamu ganti namanya. |
| Reset terlalu cepat | (LED tidak berubah) | Kamu melepas sebelum LED berkedip. |
| Reset terlambat | LED menyala tetap (mode CAP) | Cabut daya lalu ulangi. |
