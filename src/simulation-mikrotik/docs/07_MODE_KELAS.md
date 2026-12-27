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
| `Client/Controllers/LobbyController` | keypad nomor absen |
| `Client/Controllers/SeatController` | kamera duduk, Layar/Meja |
| `Client/Controllers/GuideController` | tablet buku panduan |
| `Client/Controllers/TeacherController` | tablet guru |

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
