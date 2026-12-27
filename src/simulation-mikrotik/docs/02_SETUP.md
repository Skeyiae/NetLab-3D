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
| Rojo 7.8 + Rokit 1.2 | opsional | pengganti Script Sync untuk tim/CI |

## 3. MCP
### Wajib: Roblox Studio MCP (bawaan Studio)
Dengan ini agen AI bisa membaca pohon game, membuat instance, menjalankan Luau, playtest, dan membaca Output.

1. Studio → buka Assistant → `⋯` → **Manage MCP Servers**.
2. Aktifkan **Enable Studio as MCP server**.
3. Pakai **Quick connect** untuk klienmu (Claude Code, Claude Desktop, Cursor, VS Code, Codex CLI, Gemini CLI, Antigravity).
4. Jika harus manual (contoh Claude Code):
```bash
# macOS
claude mcp add Roblox_Studio -- /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP
# Windows (CMD)
claude mcp add Roblox_Studio -- cmd.exe /c "%LOCALAPPDATA%\Roblox\mcp.bat"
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
| Rojo | hanya jika memilih jalur Rojo |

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

AI lain tanpa skill tidak masalah: aturan intinya sudah ada di `00_MASTER_PROMPT.md`.

### Skill kamu (manusia)
Dasar Luau, Explorer dan Properties di Studio, client vs server dan RemoteEvent, membaca Output, Git dasar, dan materi jaringan Bab 1–3.

## 6. Struktur folder proyek
```
netlab/
├── AGENTS.md            (salinan 00_MASTER_PROMPT.md; untuk Claude Code beri nama CLAUDE.md)
├── docs/                (01–07)
│   └── referensi-winbox/   (screenshot Winbox)
├── tests/               (tes luau, tidak disinkron ke Studio)
├── ReplicatedStorage/
│   └── Shared/
├── ServerScriptService/
│   └── Server/
│       ├── init.server.luau
│       ├── Services/
│       ├── Content/
│       └── Sim/
└── StarterPlayerScripts/
    └── Client/
        ├── init.local.luau
        ├── Controllers/
        └── UI/
```

## 7. Langkah setup awal
1. Instal Studio, editor, dan Git.
2. Buat folder `netlab/`, jalankan `git init`, salin dokumen ke `docs/` dan master prompt ke `AGENTS.md`.
3. Salin isi `contoh_kode/` ke root `netlab/`.
4. Di Studio: **New → Baseplate**, simpan ke file di luar Git. Tambahkan `*.rbxl*` dan `*.rbxm*` ke `.gitignore`.
5. Di Explorer, klik kanan `ServerScriptService` → **Script Sync → Sync with Directory** → pilih folder `netlab`. Ulangi untuk `ReplicatedStorage` dan `StarterPlayerScripts`. Studio mencocokkan folder dengan nama service. Jika menu tidak ada, cek **File → Beta Features**.
6. Buat `ServerScriptService/Server/init.server.luau` berisi `print("[NetLab] server started")`, tekan Play, lihat Output.
7. Aktifkan MCP (§3) dan tes.
8. Publish place (private boleh), lalu **Game Settings → Security → Enable Studio Access to API Services** (untuk tes DataStore).
9. Jalankan `luau tests/sim_test.luau` → harus muncul `23 lulus, 0 gagal`.
10. `git add . && git commit -m "setup"`.
11. Untuk fitur kelas: isi `Content/TeacherConfig` dengan UserId guru (angka di URL profil), atur ukuran server ≥ jumlah kursi + 1, dan uji lewat **Test → Clients and Servers**.

## 8. Script Sync (default) atau Rojo (lanjutan)
| | Script Sync | Rojo |
|---|---|---|
| Instalasi | tidak perlu | Rokit + Rojo + plugin |
| Skrip client | `init.local.luau` | ganti nama ke `init.client.luau` |
| Konfigurasi | klik kanan di Explorer | `default.project.json` |

Perhatian: di Script Sync, `*.client.luau` menjadi Script ber-RunContext Client (bisa jalan dua kali di StarterPlayerScripts), jadi pakai `.local.luau`. Sebaliknya, Rojo 7.8 tidak mengenali `.local.luau`.

Jalur Rojo:
```bash
rokit init
rokit add rojo-rbx/rojo
rokit add Kampfkarren/selene
rokit add JohnnyMorganz/StyLua
rojo plugin install
rojo serve
```
`default.project.json`:
```json
{
  "name": "NetLab",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": { "Shared": { "$path": "ReplicatedStorage/Shared" } },
    "ServerScriptService": { "Server": { "$path": "ServerScriptService/Server" } },
    "StarterPlayer": {
      "StarterPlayerScripts": { "Client": { "$path": "StarterPlayerScripts/Client" } }
    }
  }
}
```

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
- Simpan di `docs/referensi-winbox/` dengan nama jelas: `01-login.png`, `02-menu-utama.png`, `03-ip-addresses-add.png`, dan seterusnya.
- Yang dibutuhkan: login/Neighbors, menu utama dan submenu IP serta System, Interfaces, Addresses, Routes, DNS, NAT (tab General dan Action), Filter (General, Advanced, Action), Layer7, DHCP Setup (tiap langkah), Hotspot Setup (tiap langkah), Hotspot Users, Web Proxy dan Access, tab Wireless, Security Profiles, Scan, DHCP Client, Identity, Users, Reset Configuration, New Terminal.
- Pakai satu versi saja. Modul memakai Winbox 3.4; Winbox 4 tampilannya berbeda.
- Screenshot hanya acuan. Jangan diunggah ke Roblox sebagai gambar UI, dan jangan menyalin logo atau ikon MikroTik.

## Checklist selesai setup
- [ ] Tombol Play memunculkan `[NetLab] server started`
- [ ] Agen AI bisa membaca Workspace lewat MCP
- [ ] `luau tests/sim_test.luau` lulus
- [ ] Commit pertama sudah dibuat
