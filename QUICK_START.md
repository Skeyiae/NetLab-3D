# 🚀 NetLab 3D - Quick Start Guide

**Last Updated:** December 24, 2026

---

## ✅ Setup Checklist

Sebelum mulai, pastikan Anda sudah:

- [ ] Install Rojo (download dari https://rojo.space)
- [ ] Install Roblox Studio
- [ ] Punya place baru "NetLab 3D" di Roblox Studio
- [ ] Install Rojo plugin di Roblox Studio

---

## 🎯 Langkah-Langkah Setup

### **Step 1: Start Rojo Server**

Buka Command Prompt di folder ini:

```cmd
cd C:\Users\User\Music\NetLab3D
rojo serve
```

**Expected Output:**
```
Rojo server listening on port 34872
```

**Jangan tutup window ini!** Biarkan tetap running.

---

### **Step 2: Connect Roblox Studio**

1. **Buka Roblox Studio**
2. **Buat Place Baru** atau buka place "NetLab 3D" yang sudah ada
3. Di **toolbar**, cari **Rojo plugin**
4. Klik tombol **"Connect"**
5. Kalau muncul prompt, masukkan: `localhost:34872`
6. Kalau berhasil, akan muncul notifikasi **"Connected to Rojo"**

---

### **Step 3: Sync Code**

Setelah connected, Rojo akan otomatis sync:

1. **ReplicatedStorage** → folder **Shared** (DeviceTypes, NetworkRemotes)
2. **ServerScriptService** → folder **Server** (DeviceManager, NetworkSimulator, dll)
3. **StarterPlayer.StarterPlayerScripts** → folder **Client** (HotbarUI, PlacementSystem, ConfigPanel, dll)

**Check:** Buka Explorer di Studio, pastikan folder-folder tersebut muncul.

---

### **Step 4: Test Play**

1. Press **F5** atau klik **Play** button
2. **Hotbar** akan muncul di bawah layar (8 slots)
3. Coba place device: Press **1** → click di world → device muncul
4. Coba connect cable: Press **7** → click device 1 → pilih port → click device 2 → pilih port
5. Coba config: Dekat ke device → Press **E** → panel config muncul

---

## 🎮 Keyboard Controls

| Key | Action |
|-----|--------|
| **1-6** | Select device type (PC, Switch, Router, Firewall, AP, Server) |
| **7** | Straight cable |
| **8** | Crossover cable |
| **E** | Open config panel (saat dekat device) |
| **X** | Remove device (saat dekat device) |
| **ESC** | Close config panel |

---

## 🔧 Troubleshooting

### **Problem: "Rojo command not found"**

**Solution:**
1. Download Rojo dari https://rojo.space/docs/v7/getting-started/installation/
2. Extract `rojo.exe` ke folder NetLab3D
3. Jalankan `.\rojo.exe serve` (dengan `.\` di depan)

---

### **Problem: "Failed to connect to Rojo"**

**Solution:**
1. Pastikan Rojo serve masih running (jangan ditutup)
2. Check port di Command Prompt (harus 34872)
3. Di Studio, pastikan masukkan `localhost:34872` (bukan IP lain)
4. Kalau masih gagal, restart Rojo serve dan Studio

---

### **Problem: "Files not syncing"**

**Solution:**
1. Disconnect dari Rojo (klik tombol di plugin)
2. Reconnect
3. Kalau masih gagal, tutup Studio → restart Rojo serve → buka Studio lagi

---

### **Problem: "Hotbar tidak muncul"**

**Solution:**
1. Check di Studio Explorer: `StarterPlayer > StarterPlayerScripts > Client`
2. Pastikan ada file `init.client.luau` dan `HotbarUI.luau`
3. Kalau tidak ada, disconnect Rojo → reconnect
4. Check Output window (View → Output) untuk error messages

---

## 📁 File Structure Quick Reference

```
NetLab3D/
├── src/
│   └── simulation-mikrotik/
│       ├── client/              # UI & Interaction (runs on player)
│       │   ├── init.client.luau         # Entry point
│       │   ├── HotbarUI.luau            # Hotbar 8 slots
│       │   ├── PlacementSystem.luau     # Device placement
│       │   ├── DeviceRaycast.luau       # Click detection
│       │   ├── ConfigPanel.luau         # Main config router
│       │   ├── ConfigPanel_PC.luau      # PC config (CLI + Ping)
│       │   ├── ConfigPanel_Router.luau  # Router config
│       │   ├── ConfigPanel_Switch.luau  # Switch config
│       │   ├── ConnectionMode.luau      # Cable connection UI
│       │   ├── CableRenderer.luau       # Cable visuals
│       │   └── ...
│       │
│       ├── server/              # Logic & Simulation (runs on server)
│       │   ├── init.server.luau         # Entry point
│       │   ├── DeviceManager.luau       # Device management
│       │   ├── ConnectionManager.luau   # Cable management
│       │   └── NetworkSimulator.luau    # Ping simulation
│       │
│       └── shared/              # Shared definitions
│           ├── DeviceTypes.luau         # Device types
│           └── NetworkRemotes.luau      # Remote events
│
├── default.project.json         # Rojo config (DO NOT DELETE!)
├── rojo.exe                     # Rojo executable (optional)
├── .gitignore                   # Git ignore rules
└── README.md                    # Main documentation
```

---

## 🎓 Quick Tutorial: Praktikum Pertama

**Goal:** Hubungkan 2 PC dengan Switch, lalu test ping

### **1. Place Devices (30 detik)**
1. Press **2** (Switch) → click di tengah → Switch muncul
2. Press **1** (PC) → click kiri Switch → PC-1 muncul
3. Press **1** (PC) → click kanan Switch → PC-2 muncul

### **2. Connect Cables (1 menit)**
1. Press **7** (Straight cable)
2. Click **PC-1** → pilih port **1**
3. Click **Switch** → pilih port **1**
4. Press **7** lagi
5. Click **PC-2** → pilih port **1**
6. Click **Switch** → pilih port **2**

### **3. Configure IP (2 menit)**
**PC-1:**
1. Dekat ke PC-1 → Press **E**
2. IP: `192.168.1.10`
3. Subnet: `255.255.255.0`
4. Gateway: (kosongkan)
5. Click **Save**

**PC-2:**
1. Dekat ke PC-2 → Press **E**
2. IP: `192.168.1.20`
3. Subnet: `255.255.255.0`
4. Gateway: (kosongkan)
5. Click **Save**

### **4. Test Ping (30 detik)**
1. Buka PC-1 config (Press **E** dekat PC-1)
2. Switch ke **CLI** tab
3. Ketik: `ping 192.168.1.20`
4. Press Enter
5. **Expected:** ✅ "Reply from 192.168.1.20: bytes=32 time=10ms TTL=64"

**Selamat!** 🎉 Anda berhasil setup network pertama!

---

## 🔄 Development Workflow

### **Daily Coding:**

1. **Start Rojo:**
   ```cmd
   cd C:\Users\User\Music\NetLab3D
   rojo serve
   ```

2. **Open Studio** → Connect Rojo

3. **Edit code** di VSCode atau editor favorit

4. **Save file** → Rojo auto-sync ke Studio

5. **Test** di Studio (Press F5)

6. **Repeat** step 3-5

---

### **Publish ke Roblox:**

Setelah yakin semua works:

1. Di Studio: **File → Publish to Roblox**
2. Pilih place "NetLab 3D"
3. Klik **Publish**
4. Test di Roblox client (bukan Studio)

---

## 📞 Need Help?

**Check these files:**
- `CLI_USAGE_GUIDE.md` - Command reference untuk CLI
- `ROUTER_SETUP_GUIDE.md` - Setup router tutorial
- `SWITCH_SETUP_GUIDE.md` - Setup switch + VLAN
- `PING_TEST_USAGE_GUIDE.md` - Ping test reference
- `IMPLEMENTATION_STATUS.md` - Fitur apa saja yang sudah/belum ada

**Common Errors:**
- Output window (View → Output) di Studio
- Cari error message yang dimulai `[Server]` atau `[Client]`

---

**Happy Coding!** 🚀

---

**Created:** December 24, 2026  
**For:** NetLab 3D Development
