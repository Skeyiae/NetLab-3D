# 06 — KARTU TUGAS (tempel satu per satu)

**Cara pakai:** `00_MASTER_PROMPT.md` sudah aktif (sebagai `AGENTS.md`/`CLAUDE.md` atau ditempel di awal). Salin satu blok prompt di bawah, lampirkan bagian dokumen yang disebut, tunggu laporan, cek, `git commit`, baru lanjut. Untuk model kecil, gunakan sesi baru untuk setiap tugas.

## Urutan
| Fase | Tugas |
|---|---|
| Fondasi | T00 setup · T01 tipe · T02 utilitas |
| Mesin simulasi | T03 router/world · T04 network · T05 Wi-Fi/DHCP · T06 DNS/web · T07 terminal |
| Level dan server | T08 level L0–L3 · T09 remote/sesi · T10 progres |
| Tampilan murid | T11 kelas/kursi · T12 desktop PC · T13 NetBox · T14 meja · T15 buku · T16 debrief |
| **Gerbang MVP** | **T17** |
| Mode kelas | T18 guru/sesi · T19 tablet guru · T20 pantau layar · T21 rekap · **T22 gerbang kelas** |
| Konten lanjutan | T23 L4–L5 · T24 L6/L8 · T25 L10/LX · T26 troubleshooting |
| Rilis | T27 |

---

### T00 — Setup
Lampirkan: `02`
```
Tugas T00. Siapkan proyek sesuai 02 §6–7.
1) Buat struktur folder.
2) Buat Server/init.server.luau dan Client/init.local.luau dengan bootstrap dua fase: require semua ModuleScript di Services/ atau Controllers/, panggil init() semua, lalu start() semua; tetap jalan bila folder kosong. Cetak "[NetLab] server started" dan "[NetLab] client started".
3) Salin contoh_kode/ ke root dan buat .gitignore.
Selesai jika: luau tests/sim_test.luau lulus, dan Play menampilkan kedua pesan tanpa error.
```

### T01 — Tipe dan katalog
Lampirkan: `04` §4–5, `03` §5, `05` §4, `07` §8
```
Tugas T01. Buat:
- Sim/SimTypes.luau persis seperti 04 §4.
- Shared/Types.luau (ActionPayload, ActionResult, SessionView dari 04 §5; Mode, StudentStatus, ClassSession dari 07 §8) dan Shared/RemoteNames.luau (04 §5 + 07 §9).
- Shared/LevelCatalog.luau: 11 level (L0, L1, L2A, L2B, L3, L4, L5, L6, L8, L10, LX) berisi id, judul, modul, briefing, catatan IP, prasyarat. TANPA kunci jawaban.
- Shared/Glossary.luau dari 05 §4.
Selesai jika: luau-analyze bersih untuk SimTypes, dan Studio tanpa error saat katalog di-require.
```

### T02 — Utilitas dan internet virtual
Lampirkan: `contoh_kode/`, `05` §1
```
Tugas T02.
1) Tambahkan IPv4.parseRange("a.b.c.d-e.f.g.h") dan IPv4.isUsableHost(cidr, ip) beserta tes. Jangan ubah perilaku fungsi lama.
2) Buat Sim/Internet.luau: zone (domain → IP), pages (domain → path → judul/isi), dan daftar IP yang dilayani upstream (semua IP di zone + 8.8.8.8, 43.254.127.186, 43.254.127.234), persis dari 05 §1.
Selesai jika: luau tests/sim_test.luau lulus semua.
```

### T03 — Router dan World
Lampirkan: `04` §4, §6.7–6.8
```
Tugas T03. Buat Sim/Router.luau (new "blank"/"default", findInterface berdasarkan nama, nextId) dan Sim/World.luau (fromLevel, connect, disconnect; refresh boleh stub dulu). Port harus ada; satu kabel per port; switch punya banyak port.
Selesai jika: tests/world_test.luau lulus (preset blank/default benar, port terpakai ditolak).
```

### T04 — Network
Lampirkan: `04` §6.11, §10
```
Tugas T04. Buat Sim/Network.luau (segment, send, ping) sesuai 04 §6.11, termasuk pengembalian NAT lewat conntrack SEBELUM cek "dst milik node". Tulis tests/network_test.luau untuk vektor T01–T08 dan T11 dengan menyusun state langsung (tanpa CLI).
Selesai jika: semua vektor lulus, termasuk nilai TTL.
```

### T05 — Wireless, DHCP, refresh
Lampirkan: `04` §6.8–6.10
```
Tugas T05. Buat Sim/Wireless.luau dan Sim/Dhcp.luau, lalu lengkapi World.refresh sesuai urutan 04 §6.8. Tes T12, T13, T19 di tests/dhcp_test.luau.
Selesai jika: semua lulus, dan mematikan tethering menghapus alamat serta route dinamis.
```

### T06 — DNS, web, CMD
Lampirkan: `04` §6.12–6.14
```
Tugas T06. Buat Sim/Dns.luau, Sim/Web.luau, Sim/HostShell.luau sesuai 04. Pakai Match.wildcard dan Match.layer7 (jangan buat ulang). Tes T09, T10, T14–T18, T20 di tests/services_test.luau.
Selesai jika: semua vektor lulus.
```

### T07 — Terminal dan konfigurasi
Lampirkan: `04` §6.5–6.6, `05` §3
```
Tugas T07. Buat Sim/CliParser.luau, Sim/Commands.luau (termasuk wizard dhcp/hotspot dan fromGui), Sim/CliPrint.luau. SEMUA perintah di 05 §3 harus diterima. Tes: tiap perintah berhasil; nama interface salah → error; "?" → bantuan; "ip address add address=192.168.1.1/24 interface=ether2" tidak rusak karena tanda "/".
Selesai jika: tests/cli_test.luau lulus.
```

### T08 — Level L0–L3 dan penilaian
Lampirkan: `03` §5, `04` §6.15, §9, `05` §3
```
Tugas T08. Buat Sim/Checks.luau, Content/LevelRegistry.luau, dan Content/Levels/{L0,L1,L2A,L2B,L3}.luau dengan format 04 §9, lengkap dengan hints 3 tingkat, faults, dan solution (termasuk aksi login). Tulis tests/levels_test.luau: (a) solution → semua objektif true, (b) dunia awal → belum selesai, (c) tiap fault → minimal satu objektif false.
Selesai jika: tes level lulus untuk kelima level.
```

### T09 — Remote dan sesi level
Lampirkan: `04` §5, §6.1–6.4, §7
```
Tugas T09. Buat Services/Net.luau dan Services/SessionService.luau, hubungkan di init.server (ProgressService dan ClassService boleh stub dulu). Wajib: rate limit, validasi tiap kind, pcall, tanpa InvokeClient, login wajib sebelum konfigurasi, waktu reset diukur os.clock() di server. View: IP berupa string, password "***".
Selesai jika: playtest lewat MCP memanggil StartLevel("L2A","practice") lalu solution L2A lewat Action menghasilkan semua objektif true; payload rusak ditolak tanpa error di Output.
```

### T10 — Simpan progres
Lampirkan: `04` §6.16
```
Tugas T10. Buat Services/ProgressService.luau sesuai 04 §6.16 (UpdateAsync gabung nilai terbaik, retry, PlayerRemoving, BindToClose). Fungsi merge dibuat murni dan dites.
Selesai jika: tes merge lulus dan progres tetap ada setelah Stop lalu Play lagi (API Services aktif).
```

### T11 — Kelas, kursi, kamera
Lampirkan: `03` §3, §6, `07` §2
```
Tugas T11. Buat kelas lab komputer dari Part (papan tulis, meja guru, 40 meja bernomor; tiap meja monitor, keyboard, Seat beratribut SeatNumber, router, switch). Buat SeatService (ProximityPrompt "Duduk", satu orang per kursi, berdiri), SeatController (kamera orang pertama menghadap monitor, kepala sendiri disembunyikan, tombol Berdiri), LobbyController (keypad nomor absen; server memvalidasi 1–50 dan unik), tanda "MURID" di atas kepala.
Selesai jika: dengan 2 klien di Studio, keduanya bisa duduk di kursi berbeda, kamera kembali normal saat berdiri, dan nomor absen ganda ditolak.
```

### T12 — Desktop PC
Lampirkan: `03` §7, `04` §5, §6.14
```
Tugas T12. Buat UI/Theme, UI/UIKit, DesktopController (ikon CMD, Pengaturan Jaringan, NetBox [kosong dulu], Browser; jendela; pemilih komputer; pilih level untuk mode mandiri; tombol Lihat Meja, Buku, Berdiri). Aplikasi CMD, Pengaturan, dan Browser berfungsi penuh lewat remote Action.
Selesai jika: di L2A, IP PC-A dan PC-B bisa diatur dan ping dijalankan dari desktop (kabel sementara lewat Action); rapi di emulator HP dan PC (lampirkan screenshot).
```

### T13 — NetBox (gaya Winbox)
Lampirkan: `03` §7, `04` §5, `05` §3 (L1–L3), folder `docs/referensi-winbox/`
```
Tugas T13. Buat NetBoxController: login (Neighbors dari komputer aktif), menu kiri, tabel + form untuk menu yang dipakai L1–L3, dan Terminal RouterOS dengan chip perintah. Ikuti urutan menu dan nama field pada screenshot di docs/referensi-winbox/, tetapi gambar ikonnya sendiri (tanpa logo MikroTik) dan jangan mengunggah screenshot sebagai aset game.
Selesai jika: semua objektif router di L3 bisa diselesaikan hanya lewat GUI, dan juga hanya lewat Terminal.
```

### T14 — Tampilan Meja
Lampirkan: `03` §6, `04` §6.4
```
Tugas T14. Buat DeskController: kamera turun ke meja, port router berlabel, LED, kabel Beam (pilih kabel → port A → port B; klik kabel untuk lepas), tombol Tahan Reset / Colok Adaptor / Lepas, pertanyaan port L1. Hanya untuk meja sendiri, dibuat di client.
Selesai jika: L1, L2A, dan L2B bisa dimainkan penuh; pindah level 3 kali tidak meninggalkan instance ganda.
```

### T15 — Buku panduan dan misi
Lampirkan: `05` §3, `07` §4, `03` §7
```
Tugas T15. Buat Content/GuideBook (halaman per level dari 05 §3: tujuan, materi, langkah GUI, perintah), GuideController (tablet, bisa digeser ke samping, tombol J atau ikon), dan HudController (misi, waktu, petunjuk). Buku, petunjuk, dan pesan diagnosa hanya di mode learn; server menolak GetGuidePage dan hint di mode lain.
Selesai jika: di mode practice, permintaan halaman buku lewat remote langsung ditolak.
```

### T16 — Debrief dan kuis
Lampirkan: `05` §2, §5, `03` §4
```
Tugas T16. Buat Content/QuizBank.luau (26 soal dari 05 §5, dinilai di server), DebriefController (bintang, ringkasan, ralat terkait, 3 soal), pre-test/post-test. Kunci jawaban tidak boleh ada di client.
Selesai jika: skor kuis dihitung server dan tersimpan.
```

### T17 — Gerbang MVP (murid)
Lampirkan: `01` §4, §7
```
Tugas T17. Playtest L0–L3 dari awal lewat MCP, mulai dari duduk di kursi, dengan dua cara (GUI dan Terminal). Buat daftar bug beserta tingkat keparahan, perbaiki yang tinggi, lalu ulangi.
Selesai jika: tidak ada error merah, semua tes lulus, dan tabel status F-01..F-11, F-14, F-15, dan F-17 dilaporkan.
```

### T18 — Peran guru dan sesi
Lampirkan: `07` §3–4, §9–10
```
Tugas T18. Buat Content/TeacherConfig, RoleService (allowlist, pemilik private server, PIN opsional, satu guru, klaim/lepas/ambil alih, tanda GURU/MURID), ClassService (sesi: level, mode, durasi, mulai/stop; murid yang duduk belakangan ikut; rejoin melanjutkan), TeacherController tab Sesi, dan layar tunggu di komputer murid.
Selesai jika: skenario K01, K02, K04, K07, K08, K10 lulus.
```

### T19 — Tablet guru
Lampirkan: `07` §5, §7
```
Tugas T19. TeacherController: Denah dari posisi kursi (terisi hijau, kosong default, nomor absen dan %), kartu murid (progres, baru selesai, error, petunjuk, waktu), Peringkat (tercepat, progres, error terbanyak), daftar "Baru selesai". Data dari ClassUpdate maksimal 1×/detik; definisi metrik 07 §7.
Selesai jika: K05 lulus dengan 1 guru dan 3 murid.
```

### T20 — Pantau layar murid
Lampirkan: `07` §6, §9
```
Tugas T20. Implementasikan 07 §6: watch/unwatch, UiState, MirrorUpdate, FilterService untuk teks bebas, penanda di layar murid, opsi kamera di belakang kursi.
Selesai jika: K06 lulus, dan berhenti memantau menghentikan pengiriman UiState.
```

### T21 — Rekap nilai
Lampirkan: `07` §8
```
Tugas T21. Buat ReportService (07 §8): simpan saat sesi berakhir atau guru keluar, tab Riwayat di tablet, dan fungsi admin menghapus data satu UserId.
Selesai jika: K08 dan K09 lulus; riwayat tetap ada di server baru.
```

### T22 — Gerbang kelas
Lampirkan: `07` §12
```
Tugas T22. Uji semua skenario K01–K10 dengan Test → Clients and Servers (1 guru + 3 murid). Perbaiki yang gagal. Ukur jeda tablet guru.
Selesai jika: K01–K10 lulus dan jeda ≤ 2 detik.
```

### T23 — L4 dan L5
Lampirkan: `03` §5, `05` §3
```
Tugas T23. Tambah Content/Levels/L4 dan L5 (setup.replay="L3"), wizard DHCP dan Hotspot di NetBox, Laptop Wi-Fi di pemilih komputer, halaman login hotspot, halaman buku, dan tes level.
Selesai jika: tes level lulus dan bisa dimainkan lewat GUI.
```

### T24 — L6 dan L8
Lampirkan: `03` §5, `05` §2–3
```
Tugas T24. Tambah Content/Levels/L6 dan L8, menu Firewall (NAT, Filter, Layer7) dan Web Proxy di NetBox, halaman buku. Debrief memuat ralat R12 dan R15. Tambah tes level.
Selesai jika: tes level lulus; https pada L8 tetap terbuka (memang seharusnya).
```

### T25 — L10 dan LX
Lampirkan: `03` §5, `05` §3
```
Tugas T25. Tambah Content/Levels/L10 dan LX, HP tethering di tampilan Meja, menu Wireless (Security Profiles, Scan) dan DHCP Client, halaman buku. Catatan LX ada di 05 §3.
Selesai jika: tes level lulus dan kedua level bisa dimainkan.
```

### T26 — Mode troubleshooting
Lampirkan: `03` §5
```
Tugas T26. Implementasikan opsi troubleshoot: jalankan solution, terapkan 1–2 fault acak (Random bisa diberi seed untuk tes), tampilkan tiket gejala, bukan penyebabnya. Guru bisa mengaktifkannya di tab Sesi.
Selesai jika: untuk tiap level dan tiap fault, objektif gagal sebelum diperbaiki dan bisa diselesaikan lagi.
```

### T27 — Review dan rilis
Lampirkan: `01` §8–9, `02` §9, `07` §3
```
Tugas T27. Review keamanan (semua remote, terutama TeacherAction), kebocoran memori (koneksi event), tampilan HP, dan konten aman Roblox (hanya *.test, tanpa nama asli/data pribadi, disclaimer di layar masuk). Laporkan temuan per tingkat, perbaiki, lalu buat checklist publikasi.
```

---

## Template tambahan

**Melanjutkan sesi baru**
```
Baca AGENTS.md. Cek git log dan struktur file. Tugas terakhir yang selesai: T__. Kerjakan T__ dari docs/06_TASK_PROMPTS.md. Jangan mengubah hal di luar tugas itu.
```

**Perbaikan bug**
```
BUG: <apa yang terjadi>
HARAPAN: <seharusnya>
LANGKAH ULANG: <1, 2, 3>
OUTPUT/ERROR: <tempel>
Cari akar masalah. Tulis dulu tes yang gagal, perbaiki seperlunya, jalankan semua tes, jelaskan penyebab dalam 2 kalimat.
```

**Review**
```
Review perubahan sejak commit terakhir: benar tidaknya logika jaringan (bandingkan 05), keamanan remote, tipe --!strict, dan modul Sim tetap murni. Laporkan temuan dengan file:baris; jangan mengubah kode sebelum saya setuju.
```
