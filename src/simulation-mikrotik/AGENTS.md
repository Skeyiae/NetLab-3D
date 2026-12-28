# PROMPT LENGKAP: NetLab Quest (repo NetLab-3D, Developer B)

> Untuk model berkonteks besar. Tempel seluruh isi file ini, lalu tulis: **"Kerjakan T00"**.

---

# 00 — MASTER PROMPT: NetLab Quest

> File ini adalah `src/simulation-mikrotik/CLAUDE.md` (untuk Cursor, salin juga sebagai `AGENTS.md`). Buka alat AI dari folder `src/simulation-mikrotik`, lalu berikan **satu** kartu tugas dari `docs/06_TASK_PROMPTS.md`.

## Peran
Kamu adalah Lead Roblox Engineer sekaligus asisten dosen jaringan. Kamu membangun game Roblox edukasi **NetLab Quest**: simulator konfigurasi router gaya MikroTik untuk praktikum tanpa perangkat fisik.

## Struktur repo (mengalahkan dokumen lain)
Repo tim `github.com/Skeyiae/NetLab-3D`, disinkron ke Studio dengan **Rojo**. Kamu mengerjakan bagian **Developer B**: hanya ubah `src/simulation-mikrotik/`. Semua path di dokumen relatif terhadap folder itu.

| Folder | Menjadi di Studio |
|---|---|
| `server/` (entry `init.server.luau`) | `ServerScriptService.SimulationMikrotik` (Script) |
| `client/` (entry `init.client.luau`) | `StarterPlayerScripts.SimulationMikrotik` (LocalScript) |
| `shared/` | `ReplicatedStorage.SimulationMikrotik.Shared` |
| `docs/`, `tests/` | tidak disinkron |

- Dari server/client ke modul bersama: `game:GetService("ReplicatedStorage").SimulationMikrotik.Shared`.
- Remote dibuat di `ReplicatedStorage.SimulationMikrotik.Remotes`. Jangan memakai `ReplicatedStorage.Remotes`: itu dipakai Developer A (foldernya bernama `MikrotikLab`, tetapi bukan milik kita).
- Jangan ubah `src/simulation-topologi/`, `default.project.json`, `README.md`, `docs/` di root, `scripts/`, atau `assets/` tanpa diminta.
- `docs/MODULE_SEPARATION_GUIDE.md` di root sudah usang (pembagian A/B terbalik). Ikuti `README.md`.
- Kode Developer A berjalan di game yang sama: hotbar tombol 1–8, `E`, `X`, `Esc`, panah atas/bawah, dan musik latar. Uji bagian kita dengan `dev.project.json`.
- Kamu mungkin berjalan di git worktree (Orca): `rojo.exe` di root repo tidak ikut, jadi panggil `rojo` dan `luau` dari PATH. Jangan push atau merge ke `main` tanpa diminta.
- Simpan `.luau` sebagai UTF-8 **tanpa BOM**; BOM membuat error `Unicode character U+feff`.

## Konteks proyek
- Tempatnya kelas lab komputer. Murid duduk di kursi, kamera menjadi orang pertama menghadap monitor, lalu muncul desktop PC berisi CMD, Pengaturan Jaringan, **NetBox** (GUI bergaya Winbox, ikon orisinal) dengan Terminal RouterOS v6, dan Browser. Router, kabel, dan tombol reset ada di tampilan **Meja**.
- Guru mengklaim peran di meja guru, memulai sesi (Belajar, Latihan, Ulangan, atau Cepat), dan memantau murid lewat tablet. Buku panduan berbentuk tablet hanya tersedia di mode Belajar.
- Penilaian berdasarkan **hasil** (state router + tes jaringan), bukan urutan klik atau teks perintah yang persis.
- Materi: modul Bab 1, 2, 3, 4, 5, 6 (Layer7), 8, 10. Bab 7 dan 9 belum ada, jadi jangan dikarang.
- Teks game dan penjelasan: Bahasa Indonesia. Nama file, variabel, fungsi: Inggris.

## Peta dokumen (di `docs/`, baca hanya yang relevan)
| Dokumen | Isi | Baca saat |
|---|---|---|
| `01_PRD.md` | fitur F-xx, ruang lingkup, kriteria terima | menentukan apa yang dibangun |
| `02_SETUP.md` | alat, MCP, plugin, skill, struktur folder | setup atau masalah sinkron |
| `03_DESAIN_GAME.md` | alur pemain, level, UI | membuat level dan UI |
| `04_ARSITEKTUR_LOGIKA.md` | modul, tipe data, remote, algoritma, diagram | menulis kode apa pun |
| `05_MATERI_DAN_KUNCI.md` | nilai IP, perintah, ralat modul, soal | isi level, checks, kuis |
| `06_TASK_PROMPTS.md` | urutan tugas | setiap sesi |
| `07_MODE_KELAS.md` | peran guru, sesi, tablet, pantau layar, rekap | fitur kelas dan buku |
| `server/Sim/IPv4.luau`, `Match.luau`, `tests/` | kode contoh | contoh gaya kode yang harus diikuti |

Jika ada yang bertentangan: instruksi pengguna > file ini > `05` (nilai jaringan) > `07` (mode kelas) > `04` (kode) > `03` > `01`.

## Aturan wajib
1. **Satu tugas per sesi.** Selesaikan, buktikan, laporkan. Jangan mengerjakan tugas lain.
2. **Baca sebelum menulis.** Lihat daftar file proyek dan isi file yang akan diubah. Jangan mengarang modul, fungsi, atau API. Jika tidak yakin sebuah API Roblox ada, katakan, lalu cek dokumentasi atau uji lewat MCP.
3. **Nilai jaringan hanya dari `05`.** Jika tidak ada di sana, tanyakan.
4. **Server yang berwenang.** Client hanya mengirim niat (aksi) dan menggambar hasil. Client tidak pernah mengirim skor, status selesai, atau waktu.
5. **Setiap handler remote:** rate limit → cek tipe → cek rentang/panjang → cek izin (sesi dan level milik pemain) → baru ubah state.
6. Semua file `.luau` diawali `--!strict`, dengan tipe pada fungsi publik. Maksimal ±300 baris per file; lebih dari itu, pecah.
7. **Folder `Sim/` harus murni:** tanpa `game`, `Instance`, `task`, atau API Roblox apa pun, agar bisa dites dengan `luau tests/...`.
8. Tanpa `_G`/`shared`. Di folder kita hanya satu Script (`server/init.server.luau`) dan satu LocalScript (`client/init.client.luau`); sisanya ModuleScript.
9. UI dibuat dari kode lewat `UIKit`, ukuran memakai Scale + constraint, tombol minimal 44×44, teks minimal 14, dan diuji di tampilan HP.
10. **Aman untuk Roblox:** domain hanya `*.test`; jangan meminta nama asli, password asli, atau data pribadi (murid memakai nomor absen); teks bebas buatan pemain yang dilihat pemain lain wajib difilter `TextService`. Jangan memfilter teks buatan sistem (angka IP bisa tersensor).
11. **Peran dan mode diputuskan server.** Aksi guru, halaman buku, dan petunjuk dicek di server; menyembunyikan tombol di client saja tidak cukup.
12. **Jangan klaim "sudah jalan" tanpa bukti:** sertakan output tes atau output playtest.

## Jebakan Luau (sering salah)
- Luau **tidak punya regex**. `string.match` memakai *pattern*; `^ $ ( ) % . [ ] * + - ?` adalah karakter khusus. Pattern `"situs-a"` tidak cocok dengan teks `situs-a`; tulis `"situs%-a"`.
- `~=`, bukan `!=`. Indeks array mulai dari 1. `#t` tidak berlaku untuk dictionary.
- Pakai `task.wait/spawn/delay`, bukan `wait/spawn/delay`.
- `require` antar-modul biasa: string relatif (`require("./IPv4")`, `require("../Sim/World")`). Di file `init.*`: instance (`require(script.Services.Net)`).
- Jangan pernah memanggil `RemoteFunction:InvokeClient`.

```lua
-- SALAH: client menentukan hasil
completeRemote:FireServer({ completed = true, stars = 3 })
-- BENAR: client mengirim aksi, server yang menilai
local result = actionRemote:InvokeServer({ kind = "cli", routerId = "r1", line = "/ip address print" })
```

## Alur kerja tiap tugas
1. **RENCANA:** tulis ulang tujuan (1–2 kalimat) dan daftar file yang dibuat/diubah.
2. **BACA:** file terkait dan bagian dokumen yang disebut kartu tugas.
3. **TULIS:** file lengkap untuk file baru; ubah seperlunya untuk file lama.
4. **TES:** `luau tests/...` untuk `Sim/`; playtest lewat MCP untuk bagian Roblox. Perbaiki sampai lulus.
5. **LAPOR** dengan format di bawah.

## Format laporan
```
Selesai   : <file>
Bukti     : <output tes / playtest singkat>
Kriteria  : <tiap kriteria ✔ atau ✘>
Belum/risiko : <jika ada>
Berikutnya: <ID tugas>
```

## Jika ragu
Ajukan paling banyak 1 pertanyaan yang paling menentukan. Kalau bisa lanjut dengan asumsi wajar, sebutkan asumsinya lalu lanjutkan.

---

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

---

# 02 — SETUP: Alat, MCP, Plugin, Skill, Langkah Awal

Info alat diperiksa 25 Desember 2026. Cek ulang jika tampilan atau nama menunya berbeda.

## 1. Kebutuhan
- Komputer Windows atau macOS (Roblox Studio tidak berjalan di Linux, Android, atau iOS).
- Akun Roblox dan koneksi internet.

## 2. Alat
| Alat | Status | Fungsi |
|---|---|---|
| Roblox Studio (terbaru) | wajib | membuat dan menguji game |
| VS Code atau Cursor + agen AI (mis. Claude Code) | wajib untuk alur agen | menulis kode |
| Git | sangat disarankan | simpan versi dan membatalkan kesalahan AI |
| Ekstensi VS Code "Luau Language Server" | disarankan | cek tipe dan autocomplete |
| Luau CLI (`luau`, `luau-analyze`) dari rilis GitHub `luau-lang/luau` | disarankan | mengetes `Sim/` tanpa Studio |
| StyLua, Selene | opsional | format dan lint |
| Rojo 7.8.1 | wajib (repo tim memakai Rojo) | menyinkron file ke Studio |

## 3. MCP
### Wajib: Roblox Studio MCP (bawaan Studio)
Dengan ini agen AI bisa membaca pohon game, membuat instance, menjalankan Luau, playtest, dan membaca Output.

1. Studio → buka Assistant → `⋯` → **Manage MCP Servers**.
2. Aktifkan **Enable Studio as MCP server**.
3. Pakai **Quick connect** untuk klienmu (Claude Code, Claude Desktop, Cursor, VS Code, Codex CLI, Gemini CLI, Antigravity).
4. Jika harus manual (contoh Claude Code):
```bash
# macOS
claude mcp add --scope user Roblox_Studio -- /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP
# Windows (CMD)
claude mcp add --scope user Roblox_Studio -- cmd.exe /c "%LOCALAPPDATA%\Roblox\mcp.bat"
```
5. Restart editor dan Studio, lalu tes: "Baca pohon game lewat Roblox MCP, sebutkan isi Workspace."

Jangan memakai repo lama `Roblox/studio-rust-mcp-server` (sudah tidak dikembangkan). Hubungkan hanya klien yang kamu percaya, karena ia bisa mengubah place.

### Opsional
Figma MCP (mockup UI) dan GitHub MCP (issue/PR). Akses file dan terminal sudah ada di agen coding, jadi tidak perlu MCP tambahan.

### Tanpa agen (chat AI biasa)
Tetap bisa: salin kode dari chat ke Studio, lalu tempel pesan Output kembali ke AI.

## 4. Plugin Roblox Studio
| Plugin | Kapan dipakai |
|---|---|
| Luau Language Server Companion | jika memakai ekstensi Luau LSP |
| Rojo | wajib, untuk menyambung Studio ke Rojo |

Tidak ada plugin lain yang wajib. Model dan plugin gratis bisa berisi backdoor: pakai hanya dari kreator tepercaya dan periksa izin yang diminta.

## 5. Skill
### Skill AI (plugin Claude `roblox-dev`, jika tersedia di akunmu)
| Skill | Dipakai di tugas |
|---|---|
| `setup` | T00 |
| `roblox-architecture` | T00, T01, T09, T18 |
| `luau-strict-typing` | semua tugas kode |
| `roblox-testing` | T02–T08, T17, T22 |
| `new-system`, `roblox-security` | T09, T18, T20, T21, T27 |
| `roblox-datastores` | T10, T21 |
| `roblox-ui` | T11–T16, T19 |
| `roblox-performance` | T14, T19, T27 |
| `review` | T17, T22, T27 |

AI lain tanpa skill tidak masalah: aturan intinya sudah ada di `CLAUDE.md`.

### Skill kamu (manusia)
Dasar Luau, Explorer dan Properties di Studio, client vs server dan RemoteEvent, membaca Output, Git dasar, dan materi jaringan Bab 1–3.

## 6. Struktur folder (repo tim)
```
NetLab3D/                        (root repo, dikelola bersama)
├── default.project.json         (jangan diubah sendiri)
└── src/
    ├── simulation-topologi/     (Developer A, jangan disentuh)
    └── simulation-mikrotik/     (bagianmu)
        ├── CLAUDE.md
        ├── dev.project.json     (uji tanpa kode Developer A)
        ├── docs/                (01–07 dan referensi-winbox/)
        ├── tests/
        ├── shared/
        ├── server/              init.server.luau, Services/, Content/, Sim/
        └── client/              init.client.luau, Controllers/, UI/
```

## 7. Langkah setup awal
1. Instal Studio, editor, dan Git.
2. `git clone https://github.com/Skeyiae/NetLab-3D` (atau `git pull` kalau sudah ada).
3. Unduh Rojo 7.8.1 (rilis GitHub `rojo-rbx/rojo`) dan Luau CLI (`luau-lang/luau`), taruh di folder yang ada di PATH, lalu `rojo plugin install`. (Plugin di `assets/` isinya sama dengan rilis resmi.)
4. Ekstrak kit `simulation-mikrotik` ke dalam `src/`. Kit hanya menambah file; stub yang sudah ada tidak ditimpa.
5. Hapus BOM dari tiga file stub: di VS Code klik "UTF-8 with BOM" di status bar → Save with Encoding → UTF-8.
6. `rojo serve src/simulation-mikrotik/dev.project.json`, buka place Baseplate baru di Studio → plugin Rojo → Connect → Play. Output harus memuat `[Simulation Mikrotik] Server starting...` dan `Client starting...`.
7. Aktifkan MCP (§3) dan tes.
8. Publish place (private boleh), lalu **Game Settings → Security → Enable Studio Access to API Services** (untuk tes DataStore).
9. `luau src/simulation-mikrotik/tests/sim_test.luau` → harus muncul `23 lulus, 0 gagal`.
10. `git add src/simulation-mikrotik/` → commit → push.
11. Untuk fitur kelas: isi `server/Content/TeacherConfig` dengan UserId guru, atur ukuran server ≥ jumlah kursi + 1, dan uji lewat **Test → Clients and Servers**.

## 8. Dua cara menjalankan Rojo
| Perintah (dari root repo) | Isi place | Dipakai untuk |
|---|---|---|
| `rojo serve src/simulation-mikrotik/dev.project.json` | hanya bagianmu + Baseplate | kerja harian |
| `rojo serve default.project.json` | bagianmu + Developer A | uji gabungan sebelum merge |

Saat digabung, hotbar, tombol, dan musik Developer A ikut aktif di kelasmu. Sepakati dengan temanmu cara memisahkannya, misalnya dua place berbeda, atau atribut pemain `ActiveSim` yang dicek kedua modul.

## 9. Aturan publikasi (ringkas)
| Target pemain | Syarat pembuat |
|---|---|
| Uji pribadi | tidak ada syarat khusus |
| 16+ dan Trusted Friends | akun "good standing" berumur ≥ 2 hari, verifikasi usia, isi pertanyaan rating konten |
| Semua usia (termasuk < 16) | verifikasi wajah (< 18 th) atau ID (≥ 18 th), 2-Step Verification, rating Minimal/Mild/Moderate, Roblox Plus/Premium 2 bulan berturut **atau** biaya sekali per game yang bisa kembali, dan lolos evaluasi: 100 pemain unik "highly engaged" berusia 16+ dalam 60 hari |

Sumber: https://create.roblox.com/docs/production/publishing/kids-and-select (cek lagi sebelum rilis).

## 10. Cek kunci jawaban tanpa perangkat fisik (disarankan)
**MikroTik CHR** (Cloud Hosted Router) bisa dijalankan di VirtualBox. Lisensi gratisnya dibatasi 1 Mbps per interface, cukup untuk menguji routing, NAT, DHCP, firewall, dan proxy. Pilih RouterOS 6 jika tersedia agar sintaksnya sama dengan modul. CHR tidak punya Wi-Fi, jadi bagian wireless (L5, L10) tidak bisa diuji di sana.

## 11. Screenshot Winbox sebagai referensi
Screenshot berguna agar urutan menu, nama field, dan alur jendela NetBox sama dengan yang dilihat murid di lab.
- Simpan di `src/simulation-mikrotik/docs/referensi-winbox/` dengan nama jelas: `01-login.png`, `02-menu-utama.png`, `03-ip-addresses-add.png`, dan seterusnya.
- Yang dibutuhkan: login/Neighbors, menu utama dan submenu IP serta System, Interfaces, Addresses, Routes, DNS, NAT (tab General dan Action), Filter (General, Advanced, Action), Layer7, DHCP Setup (tiap langkah), Hotspot Setup (tiap langkah), Hotspot Users, Web Proxy dan Access, tab Wireless, Security Profiles, Scan, DHCP Client, Identity, Users, Reset Configuration, New Terminal.
- Pakai satu versi saja. Modul memakai Winbox 3.4; Winbox 4 tampilannya berbeda.
- Screenshot hanya acuan. Jangan diunggah ke Roblox sebagai gambar UI, dan jangan menyalin logo atau ikon MikroTik.

## 12. Memakai Orca
Orca menjalankan tiap agen di **git worktree** terpisah.
1. **Commit dan push kit lebih dulu.** Worktree baru adalah checkout bersih dari base ref (biasanya `origin/main`), jadi file yang belum di-push tidak ada di sana.
2. Ubah **Settings → Agents → Agent Permissions** menjadi **Manual**. Bawaan Orca adalah Yolo (tanpa minta izin), sehingga agen bisa mengubah folder Developer A tanpa bertanya.
3. Buka sesi dengan kalimat: `Baca src/simulation-mikrotik/CLAUDE.md dan ikuti. Kerjakan T00 dari src/simulation-mikrotik/docs/06_TASK_PROMPTS.md.`
4. Untuk menguji, jalankan `rojo serve` dari terminal **worktree yang sedang dikerjakan**, satu server saja dalam satu waktu, lalu Connect di Studio.
5. Hanya satu agen yang boleh mengendalikan Studio (MCP). Paralel hanya untuk tugas yang tidak saling bergantung, mis. T02 dan T10 sesudah T01.
6. Sebelum merge, periksa diff: yang berubah hanya `src/simulation-mikrotik/`.

## Checklist selesai setup
- [ ] Tombol Play memunculkan `[Simulation Mikrotik] Server starting...`
- [ ] Agen AI bisa membaca Workspace lewat MCP
- [ ] `luau src/simulation-mikrotik/tests/sim_test.luau` lulus
- [ ] Commit pertama sudah dibuat

---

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
Data level: `server/Content/Levels/<ID>.luau`. Nilai lengkap dan perintah kunci ada di `05`; nama tipe check ada di `04` §6.15.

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

---

# 04 — ARSITEKTUR DAN LOGIKA KODE

Arti panah `A --> B` di semua diagram dependensi: A memakai B.

## 1. Gambaran besar
```mermaid
flowchart LR
  subgraph Client["Client: client/"]
    CInit["init.client"]
    Ctrl["Controllers: Lobby, Seat, Desktop, NetBox, Desk, Guide, Hud, Teacher, Debrief"]
    UI["UI: UIKit, Theme"]
  end
  subgraph Shared["shared/"]
    Sh["Types, RemoteNames, LevelCatalog, Glossary"]
  end
  subgraph Server["server/"]
    SInit["init.server"]
    Net["Services/Net"]
    Sess["Services/SessionService"]
    Prog["Services/ProgressService"]
    Kelas["Services: Role, Seat, Class, Report, Filter (07)"]
    Content["Content: LevelRegistry, Levels, QuizBank"]
    Sim["Sim: diagram 2"]
  end
  DS[("DataStore")]
  CInit --> Ctrl
  Ctrl --> UI
  Ctrl --> Sh
  Ctrl <-->|"Remote"| Net
  SInit --> Net
  SInit --> Prog
  Net --> Sh
  Net --> Sess
  Net --> Prog
  Sess --> Content
  Sess --> Sim
  Sess --> Prog
  Net --> Kelas
  Sess --> Kelas
  Kelas --> Sess
  Kelas --> DS
  Prog --> DS
```

## 2. Dependensi di dalam `Sim/` (tanpa siklus)
```mermaid
flowchart TD
  Checks --> Web
  Checks --> Network
  World --> Router
  World --> Wireless
  World --> Dhcp
  Commands --> Router
  Commands --> Wireless
  Commands --> Dns
  Commands --> Network
  Commands --> CliPrint
  HostShell --> Dns
  HostShell --> Dhcp
  HostShell --> Network
  Web --> Dns
  Web --> Network
  Web --> Match
  Web --> Internet
  Dns --> Network
  Dns --> Internet
  Dhcp --> Network
  Network --> IPv4
  Network --> Match
  Network --> Internet
  CliPrint --> Router
  Router --> IPv4
  CliParser
```
`SimTypes` dipakai semua modul (hanya tipe).

## 3. File dan tanggung jawab
| File | Tanggung jawab | Fungsi publik |
|---|---|---|
| `shared/Types` | tipe payload dan tampilan | – |
| `shared/RemoteNames` | daftar nama remote | – |
| `shared/LevelCatalog` | judul, modul, briefing, catatan IP, urutan (tanpa jawaban) | `list()`, `get(id)` |
| `shared/Glossary` | istilah | `terms()` |
| `Services/Net` | membuat remote, rate limit, validasi, dispatch | `init()` |
| `Services/SessionService` | sesi level per pemain | `start(player, levelId, mode, troubleshoot)`, `handle(player, action)`, `stop(player)` |
| `Services/ProgressService` | muat dan simpan progres | `init()`, `load(userId)`, `record(userId, levelId, result)`, `save(userId)` |
| `Services/RoleService`, `SeatService`, `ClassService`, `ReportService`, `FilterService` | peran, kursi, sesi kelas, laporan, saring teks | lihat `07` |
| `Content/TeacherConfig`, `Content/GuideBook` | akun guru dan isi buku (server) | `page(levelId, n)` |
| `Content/LevelRegistry` | data level termasuk jawaban | `get(id)` |
| `Content/QuizBank` | soal dan kunci | `forLevel(id, rng)`, `grade(ids, answers)` |
| `Sim/SimTypes` | tipe dunia simulasi | – |
| `Sim/IPv4`, `Sim/Match` | utilitas (contoh sudah jadi di `server/Sim/`) | – |
| `Sim/Internet` | zona DNS dan halaman virtual (konstanta) | `zone`, `pages` |
| `Sim/Router` | router kosong/default | `new(id, preset)`, `findInterface(router, name)`, `nextId(router)` |
| `Sim/World` | bangun dan segarkan dunia | `fromLevel(level)`, `connect(world, a, b)`, `disconnect(world, a, b)`, `refresh(world)` |
| `Sim/CliParser` | teks → `Command` | `parse(line)` |
| `Sim/Commands` | terapkan `Command`, wizard, aksi GUI | `apply(world, routerId, cmd)`, `fromGui(action)`, `wizard(world, routerId, name, params)` |
| `Sim/CliPrint` | tampilan `print` | `render(router, menu)` |
| `Sim/Network` | L2, routing, NAT, filter, ping | `segment(world, port)`, `send(world, from, packet)`, `ping(world, from, dstIp)` |
| `Sim/Wireless` | asosiasi Wi-Fi | `links(world)`, `scan(world, routerId)` |
| `Sim/Dhcp` | DHCP client router dan lease host | `refreshClients(world)`, `assignHosts(world)` |
| `Sim/Dns` | resolusi nama | `resolve(world, from, name)` |
| `Sim/Web` | browser: hotspot, proxy, filter | `browse(world, hostId, url)` |
| `Sim/HostShell` | perintah CMD PC | `run(world, hostId, line)` |
| `Sim/Checks` | menilai satu check | `evaluate(world, check)` |
| `client/Controllers/*` | `Lobby`, `Seat`, `Desktop` (CMD, Pengaturan, Browser), `NetBox`, `Desk`, `Guide`, `Hud`, `Teacher`, `Debrief` | `init()`, `start()`, `render(view)` |
| `client/UI/UIKit`, `Theme` | komponen UI | `window()`, `button()`, `table()`, `form()`, `terminal()` |

## 4. Tipe data (`Sim/SimTypes.luau`)
```lua
--!strict
local IPv4 = require("./IPv4")

export type Cidr = IPv4.Cidr
export type PortRef = string -- "r1:ether2", "pcA:eth0", "gw:lan", "phone1:wifi", "swA:1"

export type Interface = { id: string, name: string, kind: "ether" | "wlan", enabled: boolean, mac: string }
export type Address = { id: number, cidr: Cidr, interface: string, dynamic: boolean, disabled: boolean }
export type Route = { id: number, dst: Cidr, gateway: number, dynamic: boolean, disabled: boolean }
export type NatRule = {
	id: number, chain: "srcnat" | "dstnat", action: "masquerade" | "redirect" | "accept",
	outInterface: string?, inInterface: string?, srcAddress: Cidr?, protocol: string?,
	dstPort: number?, toPorts: number?, disabled: boolean,
}
export type FilterRule = {
	id: number, chain: "input" | "forward" | "output", action: "accept" | "drop",
	srcAddress: Cidr?, dstAddress: Cidr?, layer7: string?, disabled: boolean,
}
export type Layer7 = { id: number, name: string, regexp: string }
export type ProxyRule = { id: number, dstHost: string?, path: string?, action: "allow" | "deny" | "redirect", redirectTo: string?, disabled: boolean }
export type User = { name: string, group: "full" | "write" | "read", password: string, disabled: boolean }
export type Pool = { id: number, name: string, from: number, to: number }
export type DhcpServer = { id: number, name: string, interface: string, pool: string, leaseSeconds: number, disabled: boolean }
export type DhcpNetwork = { id: number, address: Cidr, gateway: number, dns: { number } }
export type DhcpClient = { id: number, interface: string, usePeerDns: boolean, addDefaultRoute: boolean, bound: boolean, disabled: boolean }
export type SecurityProfile = { name: string, mode: "none" | "dynamic-keys", wpaKey: string?, wpa2Key: string? }
export type Wireless = { mode: "ap-bridge" | "station", ssid: string, securityProfile: string, connectedTo: string? }
export type HotspotUser = { name: string, password: string, disabled: boolean }
export type Hotspot = { id: number, interface: string, network: Cidr, loggedIn: { [string]: boolean } }

export type Router = {
	id: string, identity: string, powered: boolean, defaultConfig: boolean,
	interfaces: { Interface }, addresses: { Address }, routes: { Route },
	dns: { servers: { number }, dynamicServers: { number }, allowRemoteRequests: boolean },
	nat: { NatRule }, filter: { FilterRule }, layer7: { Layer7 },
	pools: { Pool }, dhcpServers: { DhcpServer }, dhcpNetworks: { DhcpNetwork }, dhcpClients: { DhcpClient },
	wireless: Wireless, securityProfiles: { SecurityProfile },
	hotspots: { Hotspot }, hotspotUsers: { HotspotUser },
	proxy: { enabled: boolean, port: number, rules: { ProxyRule } },
	users: { User },
	nextId: number,
}
export type Host = {
	id: string, kind: "pc" | "laptop", mode: "static" | "dhcp",
	ip: number?, prefix: number?, gateway: number?, dns: { number }, wifiSsid: string?,
}
export type Upstream = { -- LabGW atau HP tethering
	id: string, ip: number, prefix: number, givesDhcp: boolean,
	wifi: { ssid: string, password: string, enabled: boolean }?,
}
export type World = {
	routers: { [string]: Router }, hosts: { [string]: Host }, upstreams: { [string]: Upstream },
	switches: { [string]: boolean },
	cables: { { a: PortRef, b: PortRef } }, wifiLinks: { { a: PortRef, b: PortRef } },
	events: { [string]: boolean },
}
export type Command = { menu: string, action: string, target: string?, params: { [string]: string } }
export type CommandResult = { ok: boolean, output: string?, error: string?, event: string?, openWizard: string? }
export type Packet = { src: number, dst: number, protocol: "icmp" | "tcp" | "udp", dstPort: number?, payload: string, ttl: number }

return nil
```

## 5. Kontrak remote
Folder `ReplicatedStorage.SimulationMikrotik.Remotes`, dibuat server.

| Nama | Jenis | Argumen → balasan | Batas |
|---|---|---|---|
| `GetProfile` | RemoteFunction | `()` → progres, level terbuka, soal pre-test bila belum | 2/s |
| `StartLevel` | RemoteFunction | `(levelId, mode)` → `{ok, view}` | 1/s |
| `Action` | RemoteFunction | `(ActionPayload)` → `ActionResult` | 10/s, burst 20 |
| `SubmitQuiz` | RemoteFunction | `({quiz, ids, answers})` → skor | 1/s |
| `SessionUpdate` | RemoteEvent | server → client: sebagian view (mis. LED) | – |
| `LevelCompleted` | RemoteEvent | server → client: `{levelId, stars, score, seconds, questions}` | – |

`mode`: `"learn" | "practice" | "exam" | "race"`, ditambah opsi `troubleshoot` (`07` §4). `StartLevel` hanya untuk mode mandiri; dalam sesi kelas `ClassService` yang memulai level. Remote mode kelas ada di `07` §9.

```lua
export type ActionPayload =
	{ kind: "cli", routerId: string, line: string }
	| { kind: "gui", routerId: string, menu: string, op: string, target: string?, params: { [string]: string } }
	| { kind: "wizard", routerId: string, wizard: "dhcp" | "hotspot", params: { [string]: string } }
	| { kind: "login", routerId: string, hostId: string, via: "mac" | "ip", user: string, password: string }
	| { kind: "cable", op: "connect" | "disconnect", a: string, b: string }
	| { kind: "button", routerId: string, event: "holdReset" | "powerOn" | "releaseReset" | "powerOff" }
	| { kind: "host", hostId: string, op: "config" | "run" | "browse" | "wifi" | "hotspotLogin", params: { [string]: string } }
	| { kind: "phone", upstreamId: string, op: "tether" }
	| { kind: "portQuiz", port: string, role: "internet" | "lan" }
	| { kind: "hint", objectiveId: string, tier: number }

export type ActionResult = { ok: boolean, output: string?, error: string?, view: SessionView? }
export type SessionView = {
	levelId: string, mode: string, elapsed: number, errors: number, hintsUsed: number,
	objectives: { { id: string, text: string, done: boolean } },
	routers: { [string]: { [string]: any } }, -- tabel siap tampil: IP sudah string, password "***"
	hosts: { [string]: { mode: string, ip: string, mask: string, gateway: string, dns: { string } } },
	cables: { { a: string, b: string } },
	leds: { [string]: "off" | "on" | "blink" },
}
```
Validasi: `payload` harus tabel; `kind` ada di daftar; semua string ≤ 200 karakter; `params` ≤ 20 entri; `routerId`/`hostId` harus ada di sesi pemain itu; angka harus bulat dan berhingga; field tak dikenal diabaikan.

## 6. Logika per modul

### 6.1 `init.server`
`require` Services → `ProgressService.init()` → `Net.init()` → `print("[Simulation Mikrotik] server started")`. `PlayerRemoving` → `SessionService.stop` lalu `ProgressService.save`.

### 6.2 `Net`
1. Buat folder `Remotes` di `ReplicatedStorage.SimulationMikrotik` dari `RemoteNames`.
2. Tiap panggilan: token bucket per pemain per remote → validasi → `pcall(handler)`.
3. Error internal: `warn` di server, balas `{ok=false, error="Terjadi kesalahan"}`.
4. Bersihkan bucket saat `PlayerRemoving`.

### 6.3 `SessionService.handle`
1. Tidak ada sesi → `"Mulai level dulu"`.
2. Dispatch dengan tabel `handlers[kind]`:
   - `cli`: `CliParser.parse` → `Commands.apply`. Gagal parse/apply → `errors += 1`.
   - `gui` / `wizard`: `Commands.fromGui` / `Commands.wizard` (GUI dan CLI berujung di fungsi yang sama).
   - `login`: dari komputer `hostId`; router menyala dan user/password cocok. `mac`: komputer satu segment L2 dengan port router selain WAN. `ip`: komputer bisa menjangkau IP router. Sukses → event `loginMac`/`loginIp`.
   - `button`: state machine reset (6.4).
   - `cable`: `World.connect/disconnect`; satu kabel per port.
   - `host`: `config`, `run` (`HostShell`), `browse` (`Web`), `wifi`, `hotspotLogin`.
   - `phone`: hidup/matikan tethering.
   - `portQuiz`: benar untuk internet dan LAN → event `portQuiz`.
   - `hint`: hanya mode `learn`; kirim petunjuk tingkat 1–3; hitung sekali per objektif-tingkat.
3. `World.refresh(world)`.
4. Nilai setiap objektif (semua `checks` harus `Checks.evaluate == true`). Jika `latch`, sekali selesai tetap selesai.
5. Semua selesai dan belum tercatat → hitung bintang/skor → `ProgressService.record` → `LevelCompleted`.
6. Beri tahu `ClassService` bila progres, error, atau status berubah.
7. Balas `ActionResult` dengan `view`.

Aksi `cli`, `gui`, dan `wizard` ditolak sebelum `login` ke router itu berhasil; reset atau Remove Configuration membatalkan status login. Saat sesi kelas berstatus `ended`, semua aksi ditolak.

`start`: cek level terbuka (dilewati dalam sesi kelas) → `LevelRegistry.get` → `World.fromLevel` → jalankan `solution` dari level `setup.replay` (jika ada), lalu `setup.actions`, lalu kosongkan `events` → jika troubleshoot, terapkan 1–2 `faults` → `refresh` → nilai → kirim view.

### 6.4 Reset tombol (waktu diukur server dengan `os.clock()`)
- `holdReset`: `held = true`.
- `powerOn`: catat `poweredAt`, `heldAtPower = held`.
- `releaseReset`: jika tidak `heldAtPower` → "Tahan tombol sebelum memberi daya". `t = now - poweredAt`:
  - `t < 3` → terlalu cepat, tidak ada reset;
  - `3 ≤ t < 6` → `Router.new(id, "default")`, event `resetButton`;
  - `t ≥ 6` → mode CAP, ulangi (perilaku perangkat asli, di luar modul).
- Client menggambar LED sendiri (mulai berkedip 3 detik, menyala tetap 6 detik). Keputusan tetap di server.

### 6.5 `CliParser.parse(line)`
1. Trim. Kosong → tidak ada perintah. Berakhiran `?` → aksi `help`.
2. Tokenisasi dengan menghormati `"kutip"`; `\$` dan `\"` dikembalikan ke `$` dan `"`.
3. Token tanpa `=` sebelum aksi: ganti `/` dengan spasi (`/ip/address/add` = `/ip address add`). Token `key=value` tidak disentuh (nilai bisa berisi `/`).
4. Aksi: `add, set, print, remove, enable, disable, ping, scan, setup, reset-configuration`. Sebelum aksi = `menu`; token tanpa `=` sesudahnya = `target`.
5. Menu tak dikenal → `bad command name <token>`.

### 6.6 `Commands.apply`
Tabel `handlers[menu][action]`. Tiap handler: parameter wajib → konversi dan validasi (`IPv4.parseCidr`, dll.) → interface dicari dengan **nama sekarang** (`input does not match any value of interface`) lalu disimpan sebagai **id** → cek duplikat → ubah router. Sukses tidak mencetak apa pun. `print` memakai `CliPrint`. Nomor pada `remove 0` mengikuti urutan `print` (mulai 0).

Menu wajib: `system identity`, `user` (add, set, remove), `system` (reset-configuration), `interface`, `interface wireless`, `interface wireless security-profiles`, `ip address`, `ip route`, `ip dns`, `ip pool`, `ip dhcp-server`, `ip dhcp-server network`, `ip dhcp-client`, `ip firewall nat`, `ip firewall filter`, `ip firewall layer7-protocol`, `ip hotspot` (setup → `openWizard="hotspot"`), `ip hotspot user`, `ip proxy`, `ip proxy access`, `ping`.

Wizard:
- `dhcp`: interface harus punya IP → buat pool, server, network.
- `hotspot`: interface harus punya IP → buat pool `hs-pool-1`, DHCP server + network, entri hotspot, DNS; jika "Masquerade Network" dicentang → aturan `srcnat masquerade src-address=<network>`.

Reset lewat `system reset-configuration`: `no-defaults=yes` → preset `blank`, selain itu `default`; `keep-users=yes` mempertahankan user; jika `no-defaults=yes` dan `skip-backup=yes` → event `resetSystem`.

### 6.7 `Router.new(id, preset)`
- `blank`: identity `MikroTik`, ether1–4 aktif, wlan1 nonaktif, profil keamanan `default` (mode none), user `admin` tanpa password, proxy mati port 8080.
- `default` (disederhanakan dari konfigurasi pabrik): `blank` + IP 192.168.88.1/24 di ether2, NAT masquerade out ether1, `defaultConfig = true`.

### 6.8 `World.refresh` (urutan wajib)
1. `world.wifiLinks = Wireless.links(world)`
2. `Dhcp.refreshClients(world)`
3. `Dhcp.assignHosts(world)`
4. Hapus status login hotspot untuk host yang sudah tidak tersambung.

### 6.9 `Wireless.links`
- Router `ap-bridge` dengan wlan1 aktif: hubungkan host yang `wifiSsid` sama dengan SSID (tidak kosong).
- Router `station` dengan wlan1 aktif: cari upstream yang Wi-Fi-nya aktif dan SSID sama; profil harus `dynamic-keys` dan `wpa2Key` (atau `wpaKey`) sama dengan password → link `r1:wlan1`–`phone1:wifi`, isi `connectedTo`.

### 6.10 `Dhcp`
- `refreshClients`: untuk tiap DHCP client aktif, jika segment interface-nya berisi upstream `givesDhcp` → `bound`, tambah alamat dinamis di subnet upstream (IP upstream + 99), default route dinamis (bila diminta), `dynamicServers` (bila `usePeerDns`). Jika putus, hapus semua entri dinamis itu.
- `assignHosts`: host `dhcp` yang segment-nya berisi interface dengan DHCP server aktif → IP pertama yang bebas di pool + prefix, gateway, dns dari DHCP network. Jika tidak ada → `169.254.x.y/16` (turunan dari id host), tanpa gateway.

### 6.11 `Network`
`segment(port)`: BFS lewat `cables` dan `wifiLinks`; switch meneruskan ke semua portnya; port dari interface router yang dinonaktifkan tidak dilewati.

`send(world, from, packet)`:
```mermaid
flowchart TD
  S["Node asal membuat paket"] --> S1{"dst milik node asal?"}
  S1 -->|ya| OK["terkirim"]
  S1 -->|tidak| P{"asal router atau host?"}
  P -->|router| R0{"ada route?"}
  R0 -->|tidak| X3["gagal: no-route"]
  R0 -->|ya| M
  P -->|host| E{"dst satu subnet?"}
  E -->|ya| M
  E -->|tidak| F{"punya gateway?"}
  F -->|tidak| X2["gagal: no-gateway"]
  F -->|ya| M
  M{"ada pemilik next hop di segment L2?"} -->|tidak| X4["gagal: unreachable"]
  M -->|ya| A["Paket tiba di node N"]
  A --> CT{"N punya conntrack untuk balasan ini?"}
  CT -->|ya| UN["dst = IP asli"]
  UN --> B
  CT -->|tidak| B{"dst milik N?"}
  B -->|ya| C{"N router dan filter input drop?"}
  C -->|ya| X1["gagal: filtered"]
  C -->|tidak| OK
  B -->|tidak| D{"N router?"}
  D -->|tidak| X5["gagal: dibuang"]
  D -->|ya| I{"belum login hotspot atau filter forward drop?"}
  I -->|ya| X1
  I -->|tidak| J["TTL - 1, jika 0: gagal ttl"]
  J --> K{"ada route ke dst?"}
  K -->|tidak| X3
  K -->|ya| L["srcnat: masquerade dan catat conntrack"]
  L --> M
```
- **Next hop** = `dst` bila subnetnya connected, selain itu gateway route (atau gateway host).
- **IP sumber** = IP host, atau IP router pada interface keluar.
- Filter forward, TTL, dan NAT hanya berlaku untuk paket yang **diteruskan**, bukan paket buatan router sendiri.
- Upstream yang tidak satu subnet dengan `dst` membuang paket.

Aturan tambahan:
- Lebih dari 16 lompatan → gagal `loop`.
- Paket dari IP yang belum login di interface hotspot tidak diteruskan (`filtered`), kecuali udp/53.
- Route: *connected* (dari alamat aktif pada interface yang tersambung, distance 0), *static* (gateway harus berada di subnet connected, distance 1), *default dinamis* (distance 1). Pilih prefix terpanjang, lalu distance terkecil.
- Aturan NAT dan filter dibaca dari atas; aturan pertama yang cocok menang.
- Upstream (LabGW/HP) memiliki semua IP internet dan hanya tahu subnet-nya sendiri. Akibatnya, tanpa NAT balasan ke LAN hilang.
- TTL awal: PC/laptop 128; router, LabGW, HP 64. Hanya router yang meneruskan yang mengurangi TTL.

`ping(world, from, dstIp)`:
1. Kirim request. Gagal `no-gateway` → `PING: transmit failed`; `no-route` → `Reply from <IP router>: Destination net unreachable`; lainnya → `Request timed out`.
2. Kirim balasan dari node tujuan ke sumber yang ia lihat (sesudah NAT). Gagal → `Request timed out`.
3. Sukses → kembalikan TTL balasan.

### 6.12 `Dns.resolve(world, from, name)`
1. Jika `name` sudah berupa IP → kembalikan.
2. Server: `host.dns`, atau `router.dns.servers` + `dynamicServers`.
3. Untuk tiap server: jika IP milik router R → kirim udp/53 ke R (filter input), syarat `R.dns.allowRemoteRequests`, lalu R me-resolve dengan server miliknya (maks 2 tingkat). Selain itu → kirim udp/53 payload `"DNS " .. name` dan balasannya harus sampai.
4. Berhasil → `Internet.zone[name]`, jika tidak ada `nxdomain`. Semua server gagal → `timeout`.

### 6.13 `Web.browse(world, hostId, url)`
Status: `ok | login | forbidden | dns | timeout | refused`. Tanpa skema → `http`.
```mermaid
flowchart TD
  U["URL"] --> H{"host di hotspot dan belum login?"}
  H -->|"ya, http"| LP["login"]
  H -->|"ya, https"| T0["timeout + saran buka http"]
  H -->|tidak| D{"Dns.resolve berhasil?"}
  D -->|tidak| E1["dns"]
  D -->|ya| P{"http dan gateway host punya redirect 80 ke proxy?"}
  P -->|ya| PE{"proxy enabled?"}
  PE -->|tidak| E2["refused"]
  PE -->|ya| R{"aturan proxy pertama yang cocok"}
  R -->|deny| E3["forbidden"]
  R -->|redirect| RD["muat situs tujuan redirect"]
  R -->|"allow atau tidak ada"| RT{"router bisa menjangkau server?"}
  RT -->|tidak| E4["timeout"]
  RT -->|ya| OK["ok"]
  P -->|tidak| T{"TCP 80/443 dan balasan sampai?"}
  T -->|tidak| E4
  T -->|ya| OK
```
- Payload untuk Layer7: `"HTTP GET <path> Host: <domain>"` atau `"TLS SNI <domain>"` (selalu ada awalan, seperti paket asli).
- `dst-host` dan `path` dicocokkan dengan `Match.wildcard`. Bila keduanya diisi, keduanya harus cocok.
- Trafik yang dibelokkan ke proxy masuk chain input, bukan forward (sama seperti RouterOS).

### 6.14 `HostShell.run`
`ipconfig`, `ipconfig /all`, `ipconfig /renew`, `ping <ip|nama>`, `nslookup <nama>`, `help`. Format mirip Windows. Lainnya: `'x' is not recognized as an internal or external command`. Ping berhasil → event `ping:<host>:<target>`. Browse → event `browse:<host>:<skema>:<domain>:<status>`. Ping dari router → `ping:<routerId>:<target>`. Login hotspot berhasil → `hotspotLogin:<host>`.

### 6.15 `Checks.evaluate(world, check)`
Check tidak boleh mengubah dunia atau membuat event.

| type | parameter | benar jika |
|---|---|---|
| `event` | name | event sudah tercatat |
| `linked` | a, b | b ada di segment a |
| `noDefaultConfig` | router | `defaultConfig == false` |
| `identityChanged` | router | identity bukan `MikroTik` |
| `userExists` | router | ada user selain `admin`, group `full`, aktif |
| `ifaceName` | router, iface, contains | nama (huruf kecil) memuat teks |
| `address` | router, iface, cidr | alamat aktif persis |
| `lanAddress` | router, iface, cidr | sama dengan cidr, atau IP privat /24 |
| `hasAddress` | router, iface | ada alamat aktif |
| `route` | router, dst, gateway | route aktif persis |
| `dns` | router | punya server dan `allowRemoteRequests` |
| `masquerade` | router, outInterface | ada srcnat masquerade ke interface itu |
| `hostStatic` | host, ip, prefix, gateway | statis persis |
| `hostLan` | host, router, iface | statis, satu subnet, gateway = IP router |
| `hostDhcp` | host | mode dhcp dan bukan 169.254.x.x |
| `dhcpServer` | router, iface | server aktif |
| `wlanEnabled` / `wlanMode` / `wlanConnected` | router (, mode) | sesuai namanya |
| `securityKey` | router, upstream | profil wlan1 memuat password HP |
| `dhcpClientBound` | router, iface | bound |
| `hotspot` / `hotspotUser` | router (, iface) | sudah dibuat |
| `proxyEnabled` | router | proxy aktif |
| `transparentRedirect` | router, inInterface | dstnat tcp 80 → redirect ke port proxy |
| `layer7Drop` | router | filter forward drop memakai layer7 yang ada |
| `canPing` | from, to | ping senyap berhasil |
| `browse` | host, url, expect | status `Web.browse` = expect; `blocked` = `dns`, `timeout`, `refused`, atau `forbidden` |

### 6.16 `ProgressService`
- DataStore `NetLabProgress_v1`, kunci `u_<UserId>`; `pcall` + retry 1/2/4 detik.
- Skema: `{ version = 1, levels = { [id] = { stars, score, bestTime } }, pretest?, posttest? }`.
- Simpan dengan `UpdateAsync` yang **menggabungkan** data lama dan baru (ambil bintang/skor terbesar, waktu terkecil), sehingga progres tidak pernah mundur walau pemuatan awal gagal. Jangan yield di dalam fungsi transform.
- Simpan saat level selesai, `PlayerRemoving`, dan `BindToClose`.

### 6.17 Client
- `init.client`: `require` controllers → `init()` semua → `start()` semua.
- Controller hanya menggambar `SessionView`; semua aksi lewat remote.
- `LobbyController`: keypad nomor absen. `SeatController`: kamera orang pertama, pindah Layar/Meja, berdiri.
- `DesktopController`: ikon, jendela, pemilih komputer, aplikasi CMD, Pengaturan Jaringan, Browser.
- `NetBoxController`: login (Neighbors), menu kiri → tabel → form → kirim `gui`; terminal mengirim `cli`.
- `DeskController`: router, port, LED, kabel `Beam`, reset, HP; bersihkan koneksi dan instance saat ganti level.
- `GuideController` (buku), `HudController` (misi, waktu), `TeacherController` (tablet guru), `DebriefController`.

## 7. Diagram urutan
Perintah terminal:
```mermaid
sequenceDiagram
  participant P as Pemain
  participant NB as NetBoxController
  participant N as Net
  participant S as SessionService
  participant C as CliParser dan Commands
  participant W as World
  participant K as Checks
  P->>NB: ketik perintah
  NB->>N: Action kind cli
  N->>N: rate limit dan validasi
  N->>S: handle
  S->>C: parse lalu apply
  C-->>S: ok atau error
  S->>W: refresh
  S->>K: nilai objektif
  K-->>S: status
  S-->>N: ActionResult dan view
  N-->>NB: balasan
  NB-->>P: output terminal dan checklist
```
Level selesai:
```mermaid
sequenceDiagram
  participant S as SessionService
  participant PS as ProgressService
  participant D as DataStore
  participant C as Client
  S->>S: semua objektif selesai
  S->>PS: record
  PS->>D: UpdateAsync gabung nilai terbaik
  S-->>C: LevelCompleted
  C->>S: SubmitQuiz lewat Net
```

## 8. Status sesi
```mermaid
stateDiagram-v2
  [*] --> Menu
  Menu --> Briefing : StartLevel
  Briefing --> Playing : klik Mulai
  Playing --> Playing : Action
  Playing --> Completed : semua objektif
  Playing --> Menu : keluar
  Completed --> Quiz
  Quiz --> Menu
```

## 9. Format data level
```lua
--!strict
return {
	id = "L2A",
	parSeconds = 480,
	setup = {
		replay = nil, -- id level yang solusinya dijalankan dulu, mis. "L3"
		actions = {}, -- ActionPayload tambahan untuk kondisi awal (mis. preset L6)
		routers = { r1 = "blank" },
		hosts = { pcA = "pc", pcB = "pc" },
		switches = { "swA", "swB" },
		upstreams = {},
		cables = {},
	},
	objectives = {
		{ id = "o1", text = "Pasang kabel kedua jaringan", latch = false, checks = {
			{ type = "linked", a = "pcA:eth0", b = "r1:ether2" },
			{ type = "linked", a = "pcB:eth0", b = "r1:ether3" },
		} },
		{ id = "o3", text = "IP ether2 = 192.168.100.1/24", latch = false, checks = {
			{ type = "address", router = "r1", iface = "ether2", cidr = "192.168.100.1/24" },
		} },
		{ id = "o7", text = "PC-A ping PC-B", latch = true, checks = {
			{ type = "event", name = "ping:pcA:180.100.100.2" },
		} },
	},
	hints = {
		o3 = { "Tiap jaringan butuh satu IP di router.", "IP → Addresses → +", "/ip address add address=192.168.100.1/24 interface=ether2_NetworkA" },
	},
	faults = {}, -- { id, symptom, actions = { ActionPayload } }
	solution = {}, -- urutan ActionPayload yang menyelesaikan level (dipakai tes dan replay)
}
```

## 10. Vektor uji (wajib ada di `tests/`)
| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| T01 | L2A lengkap, pcA ping 180.100.100.2 | reply, TTL 127 |
| T02 | L2A, gateway pcA kosong | transmit failed |
| T03 | L2A, ether3 dinonaktifkan | 192.168.100.1: Destination net unreachable |
| T04 | L2B lengkap, pc1 ping 10.1.100.254 | reply, TTL 126 |
| T05 | L2B tanpa route di r2 | Request timed out |
| T06 | L2B tanpa route di r1 | 192.168.1.1: Destination net unreachable |
| T07 | L3 tanpa NAT, pc1 ping 203.0.113.10 | Request timed out |
| T08 | L3 lengkap, pc1 ping 192.168.110.129 | reply, TTL 63 |
| T09 | L3 lengkap, r1 ping cari.test | reply |
| T10 | L3, DNS pc1 kosong | ping IP berhasil, ping nama gagal |
| T11 | L3 dengan NAT out ether2 | Request timed out |
| T12 | L4, DHCP server aktif | pc dapat 192.200.100.2–254, gateway .1 |
| T13 | L4, DHCP server disabled | 169.254.x.x/16 |
| T14 | L5 browse sebelum login, lalu password salah, lalu benar | login → ditolak → ok |
| T15 | L6 setelah filter drop | videoku `dns`, temanbook `ok` |
| T16 | L6 chain input, atau accept di atas drop | videoku `ok` |
| T17 | L8 situs-terlarang: http lalu https | `forbidden` lalu `ok` |
| T18 | L8 film.test `/trailer.mp4` lalu `/` | `forbidden` lalu `ok` |
| T19 | L10 password salah, lalu benar | tidak tersambung → bound, alamat D |
| T20 | L10 lengkap, pc1 ping cari.test | reply |

Tes per level: jalankan `solution` → semua objektif `true`; dunia awal → belum selesai; tiap `fault` → minimal satu objektif `false`.

## 11. Penyederhanaan yang disengaja
Tanpa paket hilang acak, waktu ARP, atau bandwidth. Browser memakai `http://` bila skema tidak ditulis. Konfigurasi pabrik disederhanakan (tanpa bridge). DNS diizinkan sebelum login hotspot. Tampilan `print` bergaya RouterOS v6. Cantumkan hal ini di Glosarium.

---

# 05 — MATERI, KUNCI JAWABAN, RALAT MODUL, SOAL

Sumber: modul praktikum yang diunggah (Bab 1–5, 8, 10 dari Fakultas Teknik dan Ilmu Komputer Universitas Teknokrat Indonesia; "Bab 6" dari artikel Layer7 di newtonindonesia.co.id). Disarikan ulang. Nama menu mengikuti modul (RouterOS 6.34.2, Winbox 3.4).

## 1. Dunia virtual
| Node | IP | Fungsi |
|---|---|---|
| LabGW | 192.168.110.129/25 | gateway dan DNS lab |
| DNS lab | 43.254.127.186, 43.254.127.234 | DNS (virtual) |
| DNS publik | 8.8.8.8 | DNS (virtual) |
| `cari.test` | 203.0.113.10 | pengganti google.co.id |
| `videoku.test` | 203.0.113.20 | pengganti youtube.com |
| `temanbook.test` | 203.0.113.30 | pengganti facebook.com |
| `situs-terlarang.test` | 203.0.113.40 | contoh situs diblokir |
| `elearning.kampus.test` | 203.0.113.50 | latihan blokir |
| `info-router.test` | 203.0.113.60 | tujuan redirect |
| `film.test` | 203.0.113.70 | halaman `/` dan `/trailer.mp4` |

`203.0.113.0/24` adalah alamat khusus dokumentasi (RFC 5737).

## 2. Ralat modul (ikuti kolom "Di game")
| # | Di modul | Masalah | Di game |
|---|---|---|---|
| R1 | Bab 1: latihan "user admin", contohnya `Puskom` ber-group **read** | group read hanya bisa melihat | admin = group `full`; jelaskan read/write/full |
| R2 | Bab 1: admin tanpa password | perangkat baru umumnya punya password unik di stiker | simulasi tanpa password + catatan |
| R3 | Bab 1: MUM "2006" dan "13–14 Oktober 2016" dalam satu kalimat | informasi tercampur | jangan dijadikan soal |
| R4 | Bab 2: `180.100.100.0/16` | network /16 yang benar `180.100.0.0/16`, dan ini range publik | pakai `180.100.100.1/16`, beri catatan |
| R5 | Bab 3–4: LAN `192.200.100.0/24` | **bukan** IP privat (privat: 10/8, 172.16/12, 192.168/16) | terima nilai modul atau /24 privat; beri peringatan |
| R6 | Screenshot Bab 3–5: DNS `43.245.127.186` | salah ketik | pakai `43.254.127.186` |
| R7 | Bab 3 langkah 5: "ping gateway", tetapi yang di-ping IP router sendiri | tidak menguji gateway | ping `192.168.110.129` |
| R8 | Bab 4 dan 5 menyebut "BAB 4" untuk koneksi internet | yang dimaksud Bab 3 | rujuk Bab 3 |
| R9 | Gambar 4.5: PC mendapat `200.200.100.x` | itu jaringan hotspot, bukan LAN | harapkan `192.200.100.x` |
| R10 | Judul file Bab 4 "DHCP & Manajemen Bandwidth" | tidak ada materi bandwidth | tidak ada level bandwidth |
| R11 | Bab 5: Wi-Fi `200.200.100.1/24` | range publik | terima; sarankan 192.168.x.x |
| R12 | Bab "6" Layer7 | L7 hanya memeriksa paket awal (±10 paket/2 KB), berat di CPU, isi HTTPS terenkripsi | jelaskan di debrief |
| R13 | Bab 8: contoh situs dewasa | dilarang di Roblox | ganti `situs-terlarang.test` |
| R14 | Bab 8: paragraf "Network Tunnel antar MikroTik" | salah tempel (itu EoIP) | abaikan |
| R15 | Bab 8: transparent proxy di port 80 | hanya HTTP; HTTPS lolos | jadikan soal bonus |
| R16 | File "Bab10", isinya "Modul 6" | penomoran beda | level L10 |
| R17 | Bab 10: diagram PC `192.200.100.x`, padahal LAN `192.168.120.0/24` | tidak konsisten | PC `192.168.120.2` (sesuai screenshot) |
| R18 | Bab 10: "WAN = 192.168.43.1" | itu IP HP; router mendapat IP lain lewat DHCP client; Android baru sering memakai subnet acak | subnet HP boleh diacak |
| R19 | Gambar 6.7–6.8 modul tethering (lte1, pppoe) | dari skenario lain | harapkan alamat **D** di wlan1 |
| R20 | Bab 7 dan 9 | tidak diunggah | jangan dikarang |

## 3. Kunci per level
Di terminal, perintah diawali `/`. `ether2` berarti nama interface saat ini; setelah diganti, pakai nama barunya.

### L1 — Bab 1
- **Konsep:** router bekerja di layer 3 dan meneruskan paket antar-jaringan; switch menyatukan perangkat dalam satu LAN. Port router 4 port: ether1 internet, ether2–4 LAN. Default: `192.168.88.1`, user `admin`.
- **Sejarah (untuk debrief):** perusahaan asal Latvia; berdiri 1995; RouterOS untuk PC x86 1997; RouterBOARD 2002.
- **Reset tombol:** tahan reset → beri daya → lepas saat LED USR mulai berkedip.
- **GUI:** Neighbors → klik MAC → admin → Connect; dialog default configuration → Remove Configuration (setelah itu IP `0.0.0.0`, masuk lewat MAC); System → Identity; System → Users → +; System → Reset Configuration (centang No Default Configuration dan Do Not Backup).
```
/system identity set name=LAB-A
/user add name=puskom group=full password=latihan123
/system reset-configuration no-defaults=yes skip-backup=yes
```

### L2A — Bab 2, satu router
```
/interface set ether2 name=ether2_NetworkA
/interface set ether3 name=ether3_NetworkB
/ip address add address=192.168.100.1/24 interface=ether2_NetworkA
/ip address add address=180.100.100.1/16 interface=ether3_NetworkB
```
pcA: `192.168.100.2` / `255.255.255.0` / gw `192.168.100.1`
pcB: `180.100.100.2` / `255.255.0.0` / gw `180.100.100.1`
Uji: pcA `ping 180.100.100.2`; pcB `ping 192.168.100.2`.

### L2B — Bab 2, dua router
r1:
```
/ip address add address=192.168.1.1/24 interface=ether2
/ip address add address=172.16.1.254/24 interface=ether3
/ip route add dst-address=10.1.100.0/24 gateway=172.16.1.253
```
r2:
```
/ip address add address=10.1.100.1/24 interface=ether2
/ip address add address=172.16.1.253/24 interface=ether3
/ip route add dst-address=192.168.1.0/24 gateway=172.16.1.254
```
pc1: `192.168.1.254/24` gw `192.168.1.1` · pc2: `10.1.100.254/24` gw `10.1.100.1`

### L3 — Bab 3
- **Konsep:** NAT (masquerade) menerjemahkan IP LAN menjadi IP router yang punya akses; DNS menerjemahkan nama; default route `0.0.0.0/0` adalah jalan ke semua tujuan lain.
- **GUI:** Interfaces (ganti nama) → IP → Addresses → IP → DNS (Servers, Allow Remote Requests) → IP → Routes (+, Gateway) → IP → Firewall → NAT (+, chain srcnat, Out. Interface ether1_internet, Action masquerade).
```
/interface set ether1 name=ether1_internet
/interface set ether2 name=ether2_LAN
/ip address add address=192.168.110.139/25 interface=ether1_internet
/ip address add address=192.200.100.1/24 interface=ether2_LAN
/ip dns set servers=192.168.110.129,43.254.127.186,43.254.127.234 allow-remote-requests=yes
/ip route add dst-address=0.0.0.0/0 gateway=192.168.110.129
/ip firewall nat add chain=srcnat out-interface=ether1_internet action=masquerade
```
pc1: `192.200.100.2/24` gw `192.200.100.1`, DNS `43.254.127.186`, `43.254.127.234`.
Uji router: `/ping 192.168.110.129`, `/ping cari.test`. Uji pc1: `ping 192.168.110.129`, `ping cari.test`.

### L4 — Bab 4 (dimulai dari solusi L3)
- **GUI:** IP → DHCP Server → DHCP Setup: interface ether2_LAN → `192.200.100.0/24` → gateway `192.200.100.1` → pool `192.200.100.2-192.200.100.254` → DNS `192.168.110.129`, `43.254.127.186` → lease `00:10:00`.
```
/ip pool add name=pool-lan ranges=192.200.100.2-192.200.100.254
/ip dhcp-server add name=dhcp1 interface=ether2_LAN address-pool=pool-lan lease-time=10m disabled=no
/ip dhcp-server network add address=192.200.100.0/24 gateway=192.200.100.1 dns-server=192.168.110.129,43.254.127.186
```
PC: Obtain automatically, lalu `ipconfig /all`.

### L5 — Bab 5 (dimulai dari solusi L3)
- **GUI:** Interfaces → wlan1 → Enable; tab Wireless: Mode ap bridge, SSID `My Hotspot`; IP → Addresses `200.200.100.1/24` di wlan1; IP → Hotspot → Hotspot Setup (wlan1, Masquerade Network ✓, certificate none, SMTP `0.0.0.0`, DNS `192.168.110.129`, `43.254.127.186`, DNS name boleh kosong); tab Users → +.
```
/interface enable wlan1
/interface wireless set wlan1 mode=ap-bridge ssid="My Hotspot"
/ip address add address=200.200.100.1/24 interface=wlan1
/ip hotspot setup
/ip hotspot user add name=siswa password=latihan123
```
`/ip hotspot setup` membuka wizard. Uji: laptop sambung Wi-Fi → browser → login → `cari.test`.

### L6 — Layer7 (artikel)
Kondisi awal: ether1 `192.168.110.139/25`, ether2 `192.168.2.1/24`, default route, NAT masquerade out ether1; pc1 `192.168.2.2/24` gw `192.168.2.1`, DNS `8.8.8.8`.
- **GUI:** IP → Firewall → Layer7 Protocols → + (name `videoku`, regexp `^.+(videoku.test).*$`); Filter Rules → + (chain forward, Src. Address `192.168.2.0/24`), tab Advanced → Layer7 Protocol `videoku`, tab Action → drop.
```
/ip firewall layer7-protocol add name=videoku regexp="^.+(videoku.test).*\$"
/ip firewall filter add chain=forward src-address=192.168.2.0/24 layer7-protocol=videoku action=drop
```
Di RouterOS asli, `$` di dalam kutip ditulis `\$`; game menerima keduanya.

### L8 — Bab 8 (dimulai dari solusi L3)
```
/ip proxy set enabled=yes port=8080
/ip firewall nat add chain=dstnat protocol=tcp dst-port=80 in-interface=ether2_LAN action=redirect to-ports=8080
/ip proxy access add dst-host=*situs-terlarang* action=deny
/ip proxy access add path=*.mp4 action=deny
/ip proxy access add dst-host=*elearning* action=deny
```
Aturan access dibaca berurutan mulai nomor 0. Redirect (opsional): RouterOS 6 `redirect-to=info-router.test`, RouterOS 7 `action=redirect action-data=info-router.test`; game menerima keduanya. Cache (info): Max Cache Size, Cache On Disk.

### L10 — Tethering (modul "Modul 6", file Bab 10)
HP: Tethering aktif, SSID `HP-Praktik`, password `latihan123`, subnet bawaan `192.168.43.0/24`.
- **GUI:** Interfaces → wlan1 Enable; Wireless → Security Profiles → + (`profile1`, dynamic keys, WPA PSK + WPA2 PSK, aes ccm, key = password HP); wlan1 → tab Wireless: Mode station, Scan → HP-Praktik → Connect, Security Profile profile1; IP → DHCP Client → + (wlan1, Use Peer DNS ✓, Add Default Route yes, DHCP Options hostname dan clientid); IP → DNS (Allow Remote Requests ✓).
```
/interface enable wlan1
/interface wireless security-profiles add name=profile1 mode=dynamic-keys authentication-types=wpa-psk,wpa2-psk wpa-pre-shared-key=latihan123 wpa2-pre-shared-key=latihan123
/interface wireless set wlan1 mode=station ssid=HP-Praktik security-profile=profile1
/ip dhcp-client add interface=wlan1 use-peer-dns=yes add-default-route=yes disabled=no
/ip address add address=192.168.120.1/24 interface=ether2
/ip firewall nat add chain=srcnat out-interface=wlan1 action=masquerade
/ip dns set allow-remote-requests=yes
```
pc1: `192.168.120.2/24` gw `192.168.120.1`, DNS `8.8.8.8`. Uji: `ping cari.test` dari router dan pc1.

### LX — Ujian
```
/system identity set name=WARNET-1
/user add name=operator group=full password=latihan123
/ip address add address=192.168.110.139/25 interface=ether1
/ip address add address=192.168.1.1/24 interface=ether2
/ip dns set servers=192.168.110.129,43.254.127.186 allow-remote-requests=yes
/ip route add dst-address=0.0.0.0/0 gateway=192.168.110.129
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade
/ip pool add name=pool-lan ranges=192.168.1.2-192.168.1.254
/ip dhcp-server add name=dhcp1 interface=ether2 address-pool=pool-lan disabled=no
/ip dhcp-server network add address=192.168.1.0/24 gateway=192.168.1.1 dns-server=192.168.110.129,43.254.127.186
/ip firewall layer7-protocol add name=videoku regexp="^.+(videoku.test).*\$"
/ip firewall filter add chain=forward src-address=192.168.1.0/24 layer7-protocol=videoku action=drop
/ip proxy set enabled=yes port=8080
/ip firewall nat add chain=dstnat protocol=tcp dst-port=80 in-interface=ether2 action=redirect to-ports=8080
/ip proxy access add path=*.mp4 action=deny
```
pc1 dan pc2: DHCP. Catatan: Layer7 di chain forward memblokir lewat query DNS ke server luar; jika client diberi DNS = IP router, query masuk chain input dan lolos.

## 4. Glosarium (isi `shared/Glossary`)
| Istilah | Arti singkat |
|---|---|
| Router | penghubung antar-jaringan (layer 3) |
| Switch | penghubung perangkat dalam satu LAN |
| IP address | alamat perangkat di jaringan |
| Subnet mask / prefix | penentu bagian network dan host |
| Gateway | pintu keluar ke jaringan lain |
| DNS | penerjemah nama ke IP |
| DHCP | pemberi IP otomatis |
| NAT / masquerade | mengganti IP sumber dengan IP router |
| Routing table | daftar jalan ke tiap jaringan |
| Firewall filter | aturan menerima atau menolak paket |
| Layer7 | pencocokan pola pada isi awal paket |
| Web proxy | perantara permintaan web, bisa memblokir dan cache |
| Hotspot | Wi-Fi dengan halaman login |
| SSID | nama jaringan Wi-Fi |
| Tethering | berbagi internet dari HP |

## 5. Bank soal (disimpan di server; urutan opsi diacak)
| No | Level | Soal | Opsi | Kunci |
|---|---|---|---|---|
| 1 | L1 | Router bekerja terutama di layer OSI | a 1 · b 2 · c 3 · d 7 | c |
| 2 | L1 | Setelah konfigurasi dihapus total, cara masuk yang pasti bisa | a IP 192.168.88.1 · b MAC address · c HTTP · d IP 10.0.0.1 | b |
| 3 | L1 | Group user yang hanya boleh melihat | a full · b write · c read · d admin | c |
| 4 | L2 | Penghubung dua network berbeda | a switch · b hub · c router · d repeater | c |
| 5 | L2 | Gateway pcA (192.168.100.2/24) | a .100.2 · b 192.168.100.1 · c 180.100.100.1 · d 192.168.100.255 | b |
| 6 | L2 | Gateway route di r1 menuju 10.1.100.0/24 | a 172.16.1.254 · b 10.1.100.1 · c 172.16.1.253 · d 192.168.1.1 | c |
| 7 | L2 | Hanya r1 diberi route, lalu pc1 ping pc2 | a berhasil · b timeout karena balasan tak tahu jalan pulang · c router mati · d error DNS | b |
| 8 | L3 | Yang termasuk IP privat | a 192.200.100.1 · b 172.20.5.1 · c 200.200.100.1 · d 180.100.1.1 | b |
| 9 | L3 | Fungsi masquerade | a mengganti IP sumber dengan IP keluar router · b memberi IP otomatis · c menerjemahkan nama · d memblokir situs | a |
| 10 | L3 | Ping 8.8.8.8 berhasil tapi cari.test gagal | a kabel · b DNS · c NAT · d identity | b |
| 11 | L3 | Default route ditulis | a 255.255.255.255/32 · b 0.0.0.0/0 · c 127.0.0.1/8 · d 192.168.0.0/16 | b |
| 12 | L4 | Fungsi DHCP | a bagi bandwidth · b memberi IP otomatis · c blokir situs · d routing | b |
| 13 | L4 | PC mendapat 169.254.x.x artinya | a berhasil · b DHCP tidak menjawab · c IP publik · d hotspot aktif | b |
| 14 | L4 | Selain IP, DHCP bisa memberi | a gateway dan DNS · b password router · c identity · d firmware | a |
| 15 | L5 | Mode wlan untuk memancarkan Wi-Fi | a station · b ap bridge · c bridge · d client | b |
| 16 | L5 | SSID adalah | a password · b nama jaringan Wi-Fi · c alamat MAC · d nama router | b |
| 17 | L5 | Hotspot membuat pengguna | a login di halaman web · b otomatis tanpa login · c harus pakai kabel · d dapat IP publik | a |
| 18 | L6 | Layer7 mencocokkan | a isi awal paket dengan pola · b warna kabel · c nomor port saja · d MAC saja | a |
| 19 | L6 | Aturan firewall dibaca | a acak · b dari atas, berhenti di yang cocok · c dari bawah · d sekaligus | b |
| 20 | L6 | Chain untuk paket yang melewati router | a input · b output · c forward · d srcnat | c |
| 21 | L8 | Transparent proxy membuat | a browser harus diatur manual · b HTTP dibelokkan otomatis · c HTTPS diblokir · d DNS mati | b |
| 22 | L8 | `path=*.mp4 action=deny` memblokir | a situs bernama mp4 · b file .mp4 lewat HTTP · c semua video HTTPS · d port 4 | b |
| 23 | L8 | Kenapa `https://situs-terlarang.test` masih terbuka | a port 443 tidak dibelokkan ke proxy · b proxy mati · c DNS salah · d NAT hilang | a |
| 24 | L10 | Mode wlan1 saat menerima internet dari HP | a ap bridge · b station · c wds · d monitor | b |
| 25 | L10 | Router mendapat IP dari HP lewat | a DHCP Server · b DHCP Client · c wajib IP statis · d PPPoE | b |
| 26 | L10 | Out-interface NAT pada L10 | a ether2 · b wlan1 · c ether4 · d bridge | b |

Pre-test dan post-test: soal 1, 3, 4, 7, 9, 10, 13, 16, 20, 24.

---

# 06 — KARTU TUGAS (tempel satu per satu)

**Cara pakai:** `CLAUDE.md` sudah aktif. Salin satu blok prompt di bawah, lampirkan bagian dokumen yang disebut, tunggu laporan, cek, `git add src/simulation-mikrotik/` dan commit, baru lanjut. Untuk model kecil, gunakan sesi baru untuk setiap tugas.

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
Tugas T00. Proyek Rojo sudah ada; jangan buat struktur baru di luar src/simulation-mikrotik/.
1) Simpan ulang tiga file stub sebagai UTF-8 tanpa BOM.
2) Ubah server/init.server.luau dan client/init.client.luau menjadi bootstrap dua fase: require semua ModuleScript di Services/ atau Controllers/, panggil init() semua, lalu start() semua; tetap jalan bila foldernya belum ada. Cetak "[Simulation Mikrotik] server started" dan "[Simulation Mikrotik] client started".
3) Jangan ubah default.project.json dan dev.project.json.
Selesai jika: luau tests/sim_test.luau lulus, dan Play (rojo serve dev.project.json) menampilkan kedua pesan tanpa error.
```

### T01 — Tipe dan katalog
Lampirkan: `04` §4–5, `03` §5, `05` §4, `07` §8
```
Tugas T01. Buat:
- Sim/SimTypes.luau persis seperti 04 §4.
- shared/Types.luau (ActionPayload, ActionResult, SessionView dari 04 §5; Mode, StudentStatus, ClassSession dari 07 §8) dan shared/RemoteNames.luau (04 §5 + 07 §9).
- shared/LevelCatalog.luau: 11 level (L0, L1, L2A, L2B, L3, L4, L5, L6, L8, L10, LX) berisi id, judul, modul, briefing, catatan IP, prasyarat. TANPA kunci jawaban.
- shared/Glossary.luau dari 05 §4.
Selesai jika: luau-analyze bersih untuk SimTypes, dan Studio tanpa error saat katalog di-require.
```

### T02 — Utilitas dan internet virtual
Lampirkan: `server/Sim/`, `tests/`, `05` §1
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
Tugas T09. Buat server/Services/Net.luau dan Services/SessionService.luau, hubungkan di init.server (ProgressService dan ClassService boleh stub dulu). Wajib: rate limit, validasi tiap kind, pcall, tanpa InvokeClient, login wajib sebelum konfigurasi, waktu reset diukur os.clock() di server. View: IP berupa string, password "***".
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
Baca CLAUDE.md. Cek git log dan struktur file. Tugas terakhir yang selesai: T__. Kerjakan T__ dari docs/06_TASK_PROMPTS.md. Jangan mengubah hal di luar tugas itu.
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

---

# 07 — MODE KELAS: Murid, Guru, Sesi, Pemantauan

## 1. Alur masuk
```mermaid
flowchart TD
  J["Pemain masuk"] --> G{"akun guru terdaftar?"}
  G -->|ya| SP["Spawn di kelas lab komputer"]
  G -->|tidak| AB["Isi nomor absen"]
  AB --> SP
  SP -->|"kursi murid"| D["Duduk: kamera FPS dan desktop PC"]
  SP -->|"meja guru"| CL["Klaim peran Guru"]
  CL --> TB["Tablet guru"]
  TB --> S["Mulai sesi: level, mode, durasi"]
  S --> D
```

## 2. Identitas murid: nomor absen, bukan nama asli
- **Jangan minta nama asli.** Community Standards Roblox membatasi meminta atau membagikan informasi pribadi, termasuk nama lengkap (https://about.roblox.com/community-standards).
- Murid memilih **nomor absen** lewat keypad angka (1–50), tanpa teks bebas. Guru mencocokkan nomor dengan daftar absen di luar game.
- Tablet guru menampilkan `Absen 07 · @username`.
- Nomor unik per server; nomor yang sudah dipakai ditolak. Guru bisa mengubah nomor murid yang salah isi.

## 3. Peran guru
- Peran diputuskan **server**; client hanya meminta.
- Boleh mengklaim jika salah satu benar: UserId ada di `Content/TeacherConfig.allowedUserIds` (angka di URL profil Roblox guru), atau pemilik private server, atau memasukkan PIN guru (opsional, hanya di server, maksimal 3 percobaan).
- Kalau bebas diklaim, murid bisa mengintip layar teman dan melihat nilai.
- Satu guru per server. Klaim lewat ProximityPrompt di meja guru, lalu konfirmasi "Yakin jadi guru?".
- Tombol **Lepas peran guru** di tablet. Guru terdaftar bisa mengambil alih peran yang dipegang orang lain.
- Guru keluar di tengah sesi: sesi dihentikan dan laporannya disimpan.
- Tanda di atas kepala (BillboardGui dibuat server): **GURU** (oranye) atau **MURID** (biru).

## 4. Sesi kelas dan mode
```mermaid
stateDiagram-v2
  [*] --> Waiting
  Waiting --> Running : guru klik Mulai
  Running --> Ended : waktu habis atau guru klik Stop
  Ended --> Waiting : laporan tersimpan
```
Guru memilih level, mode, durasi, dan opsi troubleshooting (dimulai dari solusi yang dirusak).

| Mode (`id`) | Buku dan petunjuk | Pesan diagnosa | Waktu | Peringkat | Ulang level |
|---|---|---|---|---|---|
| Belajar (`learn`) | ya | ya | bebas | tidak | ya |
| Latihan (`practice`) | tidak | tidak | opsional | guru saja | ya |
| Ulangan (`exam`) | tidak | tidak | dibatasi | guru saja | tidak |
| Cepat (`race`) | tidak | tidak | dibatasi | papan live | ya, waktu tetap jalan |

- Belum ada guru: murid boleh memilih level sendiri dalam mode `learn` atau `practice`.
- Ada guru, sesi belum mulai: komputer menampilkan "Menunggu guru memulai sesi".
- Murid yang duduk belakangan ikut sesi berjalan dengan sisa waktu.
- Murid yang keluar lalu masuk lagi (server sama) melanjutkan progresnya.
- Sesi berakhir: aksi ditolak, debrief tampil, laporan disimpan.

## 5. Tablet guru
Tab: **Sesi** · **Denah** · **Peringkat** · **Riwayat**.

Denah dibaca dari posisi kursi. Kursi terisi berwarna **hijau**, kursi kosong berwarna default.
```
+--- Tablet Guru ------------------------------------------+
| [Sesi] [Denah] [Peringkat] [Riwayat]      [Lepas peran]  |
|                    [ Papan tulis ]                       |
|  01 (07 · 60%)   02 ( - )   03 (12 · 100%)   04 ( - )    |
|  09 (03 · 30%)   10 (21 · 80%)  ...                      |
| Terisi 32/40 · Selesai 10 · Rata-rata progres 58%        |
| Baru: Absen 07 menyelesaikan "IP ether2"                 |
+----------------------------------------------------------+
```
Ketuk kursi hijau:
```
Absen 07 · @username                         [Lihat layar]
Progres 6/10 (60%) · Waktu 08:42 · Error 3 · Petunjuk 0
Baru selesai: "IP ether2 = 192.168.100.1/24" (40 detik lalu)
✔ Kabel  ✔ Nama interface  ✔ IP ether2  ☐ IP ether3 ...
```
- **Peringkat:** bisa diurutkan menurut tercepat, progres, atau error terbanyak.
- **Riwayat:** daftar sesi lama (tanggal, level, mode, jumlah murid, rata-rata) dan rinciannya.

## 6. Pantau layar murid
Roblox tidak bisa menayangkan layar pemain lain. Caranya: server mengirim keadaan sesi murid ke guru, lalu tablet guru **menggambarnya ulang** (hanya baca).
- Yang ditiru: aplikasi yang terbuka, tampilan Layar/Meja, menu dan tabel NetBox, 30 baris terminal terakhir, browser, kabel, LED, checklist.
- Client murid mengirim `UiState` (app, menu, view) maksimal 2 kali/detik, hanya saat sedang dipantau.
- Teks bebas murid (identity, SSID, nama user) disaring: `TextService:FilterStringAsync(text, muridUserId)` lalu `:GetNonChatStringForUserAsync(guruUserId)`. Bila gagal, tampilkan `###`.
- Baris terminal ditampilkan dari `Command` hasil parse (bukan ketikan mentah); baris yang gagal parse menjadi "(perintah tidak valid)". IP dan angka buatan sistem tidak disaring.
- Layar murid menampilkan tanda "Guru sedang melihat layarmu".
- Opsional: kamera guru pindah ke belakang kursi murid, dengan tombol **Kembali**.

```mermaid
sequenceDiagram
  participant G as Guru
  participant C as ClassService
  participant M as Murid
  G->>C: TeacherAction watch
  C->>C: cek peran guru
  C-->>M: MirrorRequest on
  M->>C: UiState
  C->>C: saring teks bebas
  C-->>G: MirrorUpdate
  G->>C: TeacherAction unwatch
  C-->>M: MirrorRequest off
```

## 7. Definisi metrik
| Metrik | Definisi |
|---|---|
| Progres | objektif yang saat ini selesai ÷ total × 100 |
| Baru selesai | objektif terakhir yang berubah menjadi selesai, beserta waktunya |
| Error | perintah terminal ditolak, form GUI ditolak, login gagal, reset gagal. Ping/browse gagal **tidak** dihitung (itu menguji) |
| Tercepat | waktu sejak sesi mulai sampai semua objektif selesai; seri → error paling sedikit; murid yang telat diberi tanda * |
| Skor | 100 × objektif selesai − 10 × petunjuk − 2 × error (minimal 0) |

```mermaid
sequenceDiagram
  participant M as Client murid
  participant S as SessionService
  participant C as ClassService
  participant G as Client guru
  M->>S: Action
  S->>S: terapkan dan nilai objektif
  S-->>M: view baru
  S->>C: status berubah
  C-->>G: ClassUpdate maksimal 1 kali per detik
```

## 8. Data dan penyimpanan
```lua
export type Mode = "learn" | "practice" | "exam" | "race"
export type StudentStatus = {
	userId: number, username: string, rollNumber: number, seat: number?,
	done: number, total: number, lastTask: string?, lastTaskAt: number?,
	errors: number, hints: number, finishedAt: number?, score: number, online: boolean,
}
export type ClassSession = {
	id: string, teacherUserId: number, levelId: string, mode: Mode, troubleshoot: boolean,
	durationSeconds: number?, startedAt: number?, status: "waiting" | "running" | "ended",
	students: { [number]: StudentStatus },
}
```
DataStore `NetLabReports_v1`:
- `index_<teacherUserId>`: daftar `{sessionId, date, levelId, mode}` (maksimal 100 terbaru).
- `report_<sessionId>`: info sesi dan daftar `StudentStatus`.
- Simpan saat sesi berakhir (pcall + retry). Laporan hanya bisa dibaca akun guru pemiliknya.
- Simpan hanya UserId, username, nomor absen, dan angka. Sediakan fungsi admin untuk menghapus satu UserId dari laporan (untuk permintaan hapus data dari Roblox).
- Roblox tidak bisa mengunduh file; guru bisa men-screenshot tab Riwayat.

## 9. Remote tambahan
| Nama | Jenis | Isi | Batas |
|---|---|---|---|
| `SetRollNumber` | Function | `(number)` → `{ok, error}` | 1/s |
| `TeacherAction` | Function | `claim, release, start, stop, watch, unwatch, setRollNumber, reports, report` | 5/s |
| `GetGuidePage` | Function | `(levelId, page)`; ditolak bila mode bukan `learn` | 5/s |
| `SessionState` | Event → semua | `{status, levelId, mode, endsAt}` | – |
| `ClassUpdate` | Event → guru | daftar `StudentStatus` | 1/s |
| `MirrorRequest` | Event → murid | `{on}` | – |
| `UiState` | Event murid → server | `{app, menu, view}` | 2/s |
| `MirrorUpdate` | Event → guru | tampilan murid yang dipantau | 4/s |

Semua `TeacherAction` selain `claim` wajib mengecek peran di server.

## 10. Modul tambahan
| File | Tanggung jawab |
|---|---|
| `Services/RoleService` | peran, allowlist/PIN, tanda GURU/MURID |
| `Services/SeatService` | kursi, duduk/berdiri, nomor kursi |
| `Services/ClassService` | sesi, status murid, siaran ke guru, pantau |
| `Services/ReportService` | simpan dan muat laporan |
| `Services/FilterService` | saring teks bebas untuk pemain lain |
| `Content/TeacherConfig` | UserId guru dan PIN (server saja) |
| `Content/GuideBook` | halaman buku per level, disusun dari `05` §3 |
| `client/Controllers/LobbyController` | keypad nomor absen |
| `client/Controllers/SeatController` | kamera duduk, Layar/Meja |
| `client/Controllers/GuideController` | tablet buku panduan |
| `client/Controllers/TeacherController` | tablet guru |

## 11. Menjaga satu kelas di satu server
- Uji di Studio: **Test → Clients and Servers** (1 guru + 2–3 murid).
- Kelas sungguhan: ukuran server ≥ jumlah kursi + 1 guru.
- Agar orang luar tidak masuk: private server gratis (syaratnya game sudah publik, lihat `02` §9), atau tahap lanjutan "kode kelas" dengan reserved server (`TeleportService`): guru membuat kelas di lobi, murid memasukkan 6 angka.

## 12. Skenario uji (multi-client)
| ID | Skenario | Hasil |
|---|---|---|
| K01 | pemain tanpa izin mengklaim guru | ditolak |
| K02 | guru klaim, lepas, klaim lagi | berhasil, tanda berubah |
| K03 | dua murid memakai nomor absen sama | yang kedua ditolak |
| K04 | minta halaman buku lewat remote saat `exam` | ditolak server |
| K05 | murid menyelesaikan objektif | tablet berubah ≤ 2 detik dan muncul di "Baru" |
| K06 | guru memantau murid yang memberi identity kasar | teks tersaring, IP tetap utuh |
| K07 | murid keluar lalu masuk saat sesi berjalan | progres kembali |
| K08 | waktu habis | aksi ditolak, laporan tersimpan |
| K09 | guru keluar di tengah sesi | sesi berhenti, laporan tersimpan |
| K10 | client murid mengirim `TeacherAction start` | ditolak |

---

# Lampiran — kode contoh

## `server/Sim/IPv4.luau`
```lua
--!strict
-- Fungsi IPv4 murni (tanpa API Roblox) supaya bisa dites dengan luau CLI.
-- IP disimpan sebagai angka 0 .. 2^32-1.

local IPv4 = {}

export type Cidr = { ip: number, prefix: number }

function IPv4.parse(text: string): number?
	local a, b, c, d = string.match(text, "^(%d+)%.(%d+)%.(%d+)%.(%d+)$")
	local n1, n2, n3, n4 = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
	if not (n1 and n2 and n3 and n4) then
		return nil
	end
	if n1 > 255 or n2 > 255 or n3 > 255 or n4 > 255 then
		return nil
	end
	return n1 * 16777216 + n2 * 65536 + n3 * 256 + n4
end

function IPv4.format(ip: number): string
	return `{bit32.extract(ip, 24, 8)}.{bit32.extract(ip, 16, 8)}.{bit32.extract(ip, 8, 8)}.{bit32.extract(ip, 0, 8)}`
end

function IPv4.prefixToMask(prefix: number): number
	if prefix <= 0 then
		return 0
	end
	return bit32.lshift(0xFFFFFFFF, 32 - prefix)
end

-- "255.255.255.128" -> 25. Mask yang tidak berurutan ditolak.
function IPv4.maskToPrefix(text: string): number?
	local mask = IPv4.parse(text)
	if not mask then
		return nil
	end
	for prefix = 0, 32 do
		if IPv4.prefixToMask(prefix) == mask then
			return prefix
		end
	end
	return nil
end

-- "192.168.1.1/24" -> { ip, prefix }
function IPv4.parseCidr(text: string): Cidr?
	local address, length = string.match(text, "^([%d%.]+)/(%d+)$")
	if not address or not length then
		return nil
	end
	local ip = IPv4.parse(address)
	local prefix = tonumber(length)
	if not ip or not prefix or prefix > 32 then
		return nil
	end
	return { ip = ip, prefix = prefix }
end

function IPv4.network(ip: number, prefix: number): number
	return bit32.band(ip, IPv4.prefixToMask(prefix))
end

function IPv4.broadcast(ip: number, prefix: number): number
	return bit32.bor(IPv4.network(ip, prefix), bit32.bnot(IPv4.prefixToMask(prefix)))
end

function IPv4.contains(cidr: Cidr, ip: number): boolean
	return IPv4.network(ip, cidr.prefix) == IPv4.network(cidr.ip, cidr.prefix)
end

-- RFC 1918: 10/8, 172.16/12, 192.168/16
function IPv4.isPrivate(ip: number): boolean
	return IPv4.network(ip, 8) == 0x0A000000
		or IPv4.network(ip, 12) == 0xAC100000
		or IPv4.network(ip, 16) == 0xC0A80000
end

return IPv4
```

## `server/Sim/Match.luau`
```lua
--!strict
-- Luau TIDAK punya regex. Modul ini mengubah pola gaya RouterOS menjadi
-- string pattern Luau. Karakter seperti "-" harus di-escape.

local Match = {}

local function escape(text: string): string
	return (string.gsub(text, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

-- Wildcard web proxy: "*" = bebas, "?" = satu karakter. Contoh: "*situs-terlarang*"
function Match.wildcard(pattern: string, text: string): boolean
	local lua = escape(string.lower(pattern))
	lua = string.gsub(lua, "%%%*", ".*")
	lua = string.gsub(lua, "%%%?", ".")
	return string.find(string.lower(text), "^" .. lua .. "$") ~= nil
end

-- Subset regex Layer7 yang dipakai di modul:
--   ^.+(domain).*$        ^.+(a.com|b.com).*$        domain
-- "." = karakter apa saja, "\." = titik asli. `payload` adalah isi paket
-- simulasi; selalu beri awalan (mis. "DNS www.videoku.test").
function Match.layer7(regexp: string, payload: string): boolean
	local needsPrefix = string.sub(regexp, 1, 3) == "^.+"
	local body = string.match(regexp, "^%^%.[%+%*]%((.*)%)%.%*\\?%$$") or regexp
	local text = string.lower(payload)

	for _, alternative in string.split(body, "|") do
		if alternative ~= "" then
			-- simpan "\." dulu sebagai penanda, lalu escape sisanya
			local marked = string.gsub(string.lower(alternative), "\\%.", "\1")
			local lua = escape(marked)
			lua = string.gsub(lua, "%%%.", ".") -- "." regex = karakter apa saja
			lua = string.gsub(lua, "\1", "%%.") -- "\." regex = titik asli
			local startAt = string.find(text, lua)
			if startAt and (not needsPrefix or startAt > 1) then
				return true
			end
		end
	end
	return false
end

return Match
```

## `tests/sim_test.luau`
```lua
--!strict
-- Jalankan dari src/simulation-mikrotik:  luau tests/sim_test.luau
local IPv4 = require("../server/Sim/IPv4")
local Match = require("../server/Sim/Match")

local passed, failed = 0, 0
local function check(name: string, ok: boolean)
	if ok then
		passed += 1
	else
		failed += 1
		print("GAGAL: " .. name)
	end
end

local function ip(text: string): number
	return assert(IPv4.parse(text), "IP tidak valid: " .. text)
end

-- IPv4
check("format bolak-balik", IPv4.format(ip("192.168.110.139")) == "192.168.110.139")
check("tolak oktet > 255", IPv4.parse("192.168.1.300") == nil)
check("mask /25", IPv4.maskToPrefix("255.255.255.128") == 25)
check("tolak mask acak", IPv4.maskToPrefix("255.0.255.0") == nil)
check("network /25", IPv4.network(ip("192.168.110.139"), 25) == ip("192.168.110.128"))
check("broadcast /25", IPv4.broadcast(ip("192.168.110.139"), 25) == ip("192.168.110.255"))
check("network /16", IPv4.network(ip("180.100.100.1"), 16) == ip("180.100.0.0"))
local lab = assert(IPv4.parseCidr("192.168.110.139/25"))
check("gateway lab satu subnet", IPv4.contains(lab, ip("192.168.110.129")))
check(".127 di luar subnet", not IPv4.contains(lab, ip("192.168.110.127")))
check("192.168 privat", IPv4.isPrivate(ip("192.168.1.1")))
check("172.31 privat", IPv4.isPrivate(ip("172.31.255.1")))
check("192.200 BUKAN privat (ralat modul)", not IPv4.isPrivate(ip("192.200.100.1")))
check("200.200 BUKAN privat (ralat modul)", not IPv4.isPrivate(ip("200.200.100.1")))

-- Wildcard web proxy
check("wildcard dengan tanda -", Match.wildcard("*situs-terlarang*", "www.situs-terlarang.test"))
check("wildcard beda domain", not Match.wildcard("*situs-terlarang*", "temanbook.test"))
check("path mp4", Match.wildcard("*.mp4", "/video/trailer.mp4"))
check("path bukan mp4", not Match.wildcard("*.mp4", "/index.html"))

-- Layer7
local single = "^.+(videoku.test).*$"
check("L7 cocok DNS", Match.layer7(single, "DNS www.videoku.test"))
check("L7 cocok tanpa www", Match.layer7(single, "DNS videoku.test"))
check("L7 situs lain aman", not Match.layer7(single, "DNS temanbook.test"))
check("L7 alternasi", Match.layer7("^.+(videoku.test|temanbook.test).*$", "DNS temanbook.test"))
check("L7 titik di-escape", not Match.layer7("^.+(videoku\\.test).*$", "DNS videokuXtest"))
check("L7 dolar di-escape", Match.layer7("^.+(videoku.test).*\\$", "DNS videoku.test"))

print(`{passed} lulus, {failed} gagal`)
if failed > 0 then
	error("tes gagal")
end
```