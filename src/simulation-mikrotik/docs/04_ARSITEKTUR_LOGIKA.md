# 04 — ARSITEKTUR DAN LOGIKA KODE

Arti panah `A --> B` di semua diagram dependensi: A memakai B.

## 1. Gambaran besar
```mermaid
flowchart LR
  subgraph Client["Client: StarterPlayerScripts/Client"]
    CInit["init.local"]
    Ctrl["Controllers: Lobby, Seat, Desktop, NetBox, Desk, Guide, Hud, Teacher, Debrief"]
    UI["UI: UIKit, Theme"]
  end
  subgraph Shared["ReplicatedStorage/Shared"]
    Sh["Types, RemoteNames, LevelCatalog, Glossary"]
  end
  subgraph Server["ServerScriptService/Server"]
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
| `Shared/Types` | tipe payload dan tampilan | – |
| `Shared/RemoteNames` | daftar nama remote | – |
| `Shared/LevelCatalog` | judul, modul, briefing, catatan IP, urutan (tanpa jawaban) | `list()`, `get(id)` |
| `Shared/Glossary` | istilah | `terms()` |
| `Services/Net` | membuat remote, rate limit, validasi, dispatch | `init()` |
| `Services/SessionService` | sesi level per pemain | `start(player, levelId, mode, troubleshoot)`, `handle(player, action)`, `stop(player)` |
| `Services/ProgressService` | muat dan simpan progres | `init()`, `load(userId)`, `record(userId, levelId, result)`, `save(userId)` |
| `Services/RoleService`, `SeatService`, `ClassService`, `ReportService`, `FilterService` | peran, kursi, sesi kelas, laporan, saring teks | lihat `07` |
| `Content/TeacherConfig`, `Content/GuideBook` | akun guru dan isi buku (server) | `page(levelId, n)` |
| `Content/LevelRegistry` | data level termasuk jawaban | `get(id)` |
| `Content/QuizBank` | soal dan kunci | `forLevel(id, rng)`, `grade(ids, answers)` |
| `Sim/SimTypes` | tipe dunia simulasi | – |
| `Sim/IPv4`, `Sim/Match` | utilitas (contoh sudah jadi di `contoh_kode/`) | – |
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
| `Client/Controllers/*` | `Lobby`, `Seat`, `Desktop` (CMD, Pengaturan, Browser), `NetBox`, `Desk`, `Guide`, `Hud`, `Teacher`, `Debrief` | `init()`, `start()`, `render(view)` |
| `Client/UI/UIKit`, `Theme` | komponen UI | `window()`, `button()`, `table()`, `form()`, `terminal()` |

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
Folder `ReplicatedStorage/Remotes`, dibuat server.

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
`require` Services → `ProgressService.init()` → `Net.init()` → `print("[NetLab] server started")`. `PlayerRemoving` → `SessionService.stop` lalu `ProgressService.save`.

### 6.2 `Net`
1. Buat folder `Remotes` dari `RemoteNames`.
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
- `init.local`: `require` controllers → `init()` semua → `start()` semua.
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
