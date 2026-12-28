--!strict
local GuideContent = {}

GuideContent.Pages = {
	L0 = {
		"Tujuan: pelajari alur duduk, memakai aplikasi komputer, membaca buku, lalu berdiri.",
		"Kelas virtual memiliki komputer bernomor. Komputer dibuka dari kursi; desktop dan buku hanya alat bantu belajar.",
		"Dekati kursi dan pilih Duduk. Gunakan ikon aplikasi untuk membuka jendela. Tekan J atau Buku untuk tablet, lalu Berdiri untuk keluar.",
		"Belum ada perintah jaringan di pengenalan L0. Terminal memberi hasil dari server simulasi bila M1-SIM aktif.",
		"Komputer: perangkat untuk menjalankan aplikasi. Kursi: tempat memakai komputer. Desktop: layar utama komputer.",
	},
	L1 = {
		"Tujuan: kenali router, reset konfigurasi, ubah identity, dan buat akun admin.",
		"Router menghubungkan jaringan pada layer 3. Switch menghubungkan perangkat dalam satu LAN. Port router: ether1 internet, ether2–4 LAN. Default: 192.168.88.1, admin.",
		"Tahan reset, beri daya, lalu lepas saat LED USR berkedip. Masuk lewat MAC, pilih Remove Configuration, ubah Identity, lalu tambah user group full.",
		"/system identity set name=LAB-A\n/user add name=puskom group=full password=latihan123\n/system reset-configuration no-defaults=yes skip-backup=yes",
		"Router: penghubung antar-jaringan. Switch: penghubung dalam satu LAN. Identity: nama perangkat. MAC: alamat perangkat di jaringan lokal.",
	},
	L2A = {
		"Tujuan: hubungkan Lab A 192.168.100.0/24 dan Lab B 180.100.0.0/16 agar host bisa saling ping.",
		"IP router Lab A: 192.168.100.1/24. Lab B: 180.100.100.1/16. PC-A: 192.168.100.2, mask 255.255.255.0, gateway 192.168.100.1. PC-B: 180.100.100.2, mask 255.255.0.0, gateway 180.100.100.1.",
		"Sambungkan PC-A melalui swA ke ether2 dan PC-B melalui swB ke ether3. Ganti nama interface, beri IP, atur alamat host, lalu uji ping dua arah.",
		"/interface set ether2 name=ether2_NetworkA\n/interface set ether3 name=ether3_NetworkB\n/ip address add address=192.168.100.1/24 interface=ether2_NetworkA\n/ip address add address=180.100.100.1/16 interface=ether3_NetworkB\npcA 192.168.100.2/24 gateway 192.168.100.1\npcB 180.100.100.2/16 gateway 180.100.100.1\nping 180.100.100.2 · ping 192.168.100.2",
		"Subnet mask/prefix: pembagi bagian network dan host. Gateway: alamat router yang menjadi jalan keluar host.",
	},
	L2B = {
		"Tujuan: hubungkan dua router melalui jaringan tengah 172.16.1.0/24.",
		"r1: ether2 192.168.1.1/24, ether3 172.16.1.254/24. r2: ether2 10.1.100.1/24, ether3 172.16.1.253/24.",
		"Atur alamat pada kedua router, tambahkan route ke LAN jauh melalui router lain, lalu beri IP dan gateway pada PC. Uji ping dua arah.",
		"r1:\n/ip address add address=192.168.1.1/24 interface=ether2\n/ip address add address=172.16.1.254/24 interface=ether3\n/ip route add dst-address=10.1.100.0/24 gateway=172.16.1.253\nr2:\n/ip address add address=10.1.100.1/24 interface=ether2\n/ip address add address=172.16.1.253/24 interface=ether3\n/ip route add dst-address=192.168.1.0/24 gateway=172.16.1.254\npc1 192.168.1.254/24 gateway 192.168.1.1 · pc2 10.1.100.254/24 gateway 10.1.100.1",
		"Route: aturan jalan menuju jaringan. Gateway route: router tetangga yang meneruskan paket.",
	},
	L3 = {
		"Tujuan: bagikan koneksi internet lab ke LAN melalui r1.",
		"LabGW 192.168.110.129/25. DNS lab 43.254.127.186 dan 43.254.127.234. WAN router 192.168.110.139/25, gateway 192.168.110.129. LAN 192.200.100.1/24.",
		"Namai ether1 untuk internet dan ether2 untuk LAN. Tambah alamat WAN/LAN, DNS dengan Allow Remote Requests, default route, NAT masquerade, lalu atur IP PC.",
		"/interface set ether1 name=ether1_internet\n/interface set ether2 name=ether2_LAN\n/ip address add address=192.168.110.139/25 interface=ether1_internet\n/ip address add address=192.200.100.1/24 interface=ether2_LAN\n/ip dns set servers=192.168.110.129,43.254.127.186,43.254.127.234 allow-remote-requests=yes\n/ip route add dst-address=0.0.0.0/0 gateway=192.168.110.129\n/ip firewall nat add chain=srcnat out-interface=ether1_internet action=masquerade\npc1 192.200.100.2/24 gateway 192.200.100.1",
		"NAT/masquerade: menerjemahkan IP sumber LAN ke alamat router. DNS: penerjemah nama. Default route: jalan ke tujuan lain.",
	},
}

function GuideContent.get(levelId: string, page: number): string?
	local pages = GuideContent.Pages[levelId]
	if not pages then
		return nil
	end
	return pages[page]
end

return GuideContent
