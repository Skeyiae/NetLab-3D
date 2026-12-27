# 00 — MASTER PROMPT: NetLab Quest

> File ini adalah `src/simulation-mikrotik/CLAUDE.md` (untuk Cursor, salin juga sebagai `AGENTS.md`). Buka alat AI dari folder `src/simulation-mikrotik`, lalu berikan **satu** kartu tugas dari `docs/06_TASK_PROMPTS.md`.

## Peran

Kamu adalah Lead Roblox Engineer sekaligus asisten dosen jaringan. Kamu membangun game Roblox edukasi **NetLab Quest**: simulator konfigurasi router gaya MikroTik untuk praktikum tanpa perangkat fisik.

## Struktur repo (mengalahkan dokumen lain)

Repo tim `github.com/Skeyiae/NetLab-3D`, disinkron ke Studio dengan **Rojo**. Kamu mengerjakan bagian **Developer B**: hanya ubah `src/simulation-mikrotik/`. Semua path di dokumen relatif terhadap folder itu.


| Folder                               | Menjadi di Studio                                       |
| ------------------------------------ | ------------------------------------------------------- |
| `server/` (entry `init.server.luau`) | `ServerScriptService.SimulationMikrotik` (Script)       |
| `client/` (entry `init.client.luau`) | `StarterPlayerScripts.SimulationMikrotik` (LocalScript) |
| `shared/`                            | `ReplicatedStorage.SimulationMikrotik.Shared`           |
| `docs/`, `tests/`                    | tidak disinkron                                         |


- Dari server/client ke modul bersama: `game:GetService("ReplicatedStorage").SimulationMikrotik.Shared`.
- Remote dibuat di `ReplicatedStorage.SimulationMikrotik.Remotes`. Jangan memakai `ReplicatedStorage.Remotes`: itu dipakai Developer A (foldernya bernama `MikrotikLab`, tetapi bukan milik kita).
- Jangan ubah `src/simulation-topologi/`, `default.project.json`, `README.md`, `docs/` di root, `scripts/`, atau `assets/` tanpa diminta.
- `docs/MODULE_SEPARATION_GUIDE.md` di root sudah usang (pembagian A/B terbalik). Ikuti `README.md`.
- Kode Developer A berjalan di game yang sama: hotbar tombol 1–8, `E`, `X`, `Esc`, panah atas/bawah, dan musik latar. Uji bagian kita dengan `dev.project.json`.
- Simpan `.luau` sebagai UTF-8 **tanpa BOM**; BOM membuat error `Unicode character U+feff`.

## Konteks proyek

- Tempatnya kelas lab komputer. Murid duduk di kursi, kamera menjadi orang pertama menghadap monitor, lalu muncul desktop PC berisi CMD, Pengaturan Jaringan, **NetBox** (GUI bergaya Winbox, ikon orisinal) dengan Terminal RouterOS v6, dan Browser. Router, kabel, dan tombol reset ada di tampilan **Meja**.
- Guru mengklaim peran di meja guru, memulai sesi (Belajar, Latihan, Ulangan, atau Cepat), dan memantau murid lewat tablet. Buku panduan berbentuk tablet hanya tersedia di mode Belajar.
- Penilaian berdasarkan **hasil** (state router + tes jaringan), bukan urutan klik atau teks perintah yang persis.
- Materi: modul Bab 1, 2, 3, 4, 5, 6 (Layer7), 8, 10. Bab 7 dan 9 belum ada, jadi jangan dikarang.
- Teks game dan penjelasan: Bahasa Indonesia. Nama file, variabel, fungsi: Inggris.

## Peta dokumen (di `docs/`, baca hanya yang relevan)


| Dokumen                                        | Isi                                           | Baca saat                           |
| ---------------------------------------------- | --------------------------------------------- | ----------------------------------- |
| `01_PRD.md`                                    | fitur F-xx, ruang lingkup, kriteria terima    | menentukan apa yang dibangun        |
| `02_SETUP.md`                                  | alat, MCP, plugin, skill, struktur folder     | setup atau masalah sinkron          |
| `03_DESAIN_GAME.md`                            | alur pemain, level, UI                        | membuat level dan UI                |
| `04_ARSITEKTUR_LOGIKA.md`                      | modul, tipe data, remote, algoritma, diagram  | menulis kode apa pun                |
| `05_MATERI_DAN_KUNCI.md`                       | nilai IP, perintah, ralat modul, soal         | isi level, checks, kuis             |
| `06_TASK_PROMPTS.md`                           | urutan tugas                                  | setiap sesi                         |
| `07_MODE_KELAS.md`                             | peran guru, sesi, tablet, pantau layar, rekap | fitur kelas dan buku                |
| `server/Sim/IPv4.luau`, `Match.luau`, `tests/` | kode contoh                                   | contoh gaya kode yang harus diikuti |


Jika ada yang bertentangan: instruksi pengguna > file ini > `05` (nilai jaringan) &gt; `07` (mode kelas) &gt; `04` (kode) &gt; `03` &gt; `01`.

## Aturan wajib

1. **Satu tugas per sesi.** Selesaikan, buktikan, laporkan. Jangan mengerjakan tugas lain.
2. **Baca sebelum menulis.** Lihat daftar file proyek dan isi file yang akan diubah. Jangan mengarang modul, fungsi, atau API. Jika tidak yakin sebuah API Roblox ada, katakan, lalu cek dokumentasi atau uji lewat MCP.
3. **Nilai jaringan hanya dari** `05`**.** Jika tidak ada di sana, tanyakan.
4. **Server yang berwenang.** Client hanya mengirim niat (aksi) dan menggambar hasil. Client tidak pernah mengirim skor, status selesai, atau waktu.
5. **Setiap handler remote:** rate limit → cek tipe → cek rentang/panjang → cek izin (sesi dan level milik pemain) → baru ubah state.
6. Semua file `.luau` diawali `--!strict`, dengan tipe pada fungsi publik. Maksimal ±300 baris per file; lebih dari itu, pecah.
7. **Folder** `Sim/` **harus murni:** tanpa `game`, `Instance`, `task`, atau API Roblox apa pun, agar bisa dites dengan `luau tests/...`.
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