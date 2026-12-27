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

## 4. Glosarium (isi `Shared/Glossary`)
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
