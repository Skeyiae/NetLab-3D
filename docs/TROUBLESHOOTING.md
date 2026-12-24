# 🔧 NetLab 3D - Troubleshooting Guide

**Last Updated:** December 24, 2026

---

## ❌ Error: "attempt to index number with 'protocolVersion'"

### **Penyebab:**
Version mismatch antara Rojo server (7.8.1) dan Rojo plugin di Studio.

### **Solusi:**

#### **Fix 1: Update Rojo Plugin di Studio (PALING MUDAH)**

1. **Buka Roblox Studio**
2. **Klik tab "Plugins"** di toolbar atas
3. **Klik "Manage Plugins"**
4. Cari **"Rojo"** dalam daftar
5. **Klik "Update"** atau **"Reinstall"**
6. **Restart Roblox Studio**
7. Jalankan `START_ROJO.bat` lagi
8. Connect dari Studio

**Expected:** Sekarang bisa connect tanpa error!

---

#### **Fix 2: Install Rojo Plugin Manual**

Kalau Fix 1 tidak berhasil (plugin tidak ada tombol Update):

1. **Download plugin terbaru:**
   - Buka: https://github.com/rojo-rbx/rojo/releases/latest
   - Scroll ke **"Assets"**
   - Download file: **`Rojo.rbxm`**

2. **Install ke Studio:**
   - Buka Roblox Studio
   - Klik **"Plugins"** → **"Plugins Folder"**
   - Folder plugins akan terbuka di File Explorer
   - **Copy** file `Rojo.rbxm` ke folder ini
   - **Hapus** file Rojo lama kalau ada (nama biasanya `Rojo.rbxm` atau `user_RojoManagedPlugin.rbxm`)
   - **Restart Studio**

3. **Verify:**
   - Buka Studio
   - Toolbar harus ada tombol **"Rojo"**
   - Klik tombol → harus muncul panel Rojo
   - Klik **"Connect"** → masukkan `localhost:34872`

---

#### **Fix 3: Pakai Rojo Versi Spesifik**

Kalau plugin di Studio tidak bisa update (misalnya Studio versi lama):

**Check versi plugin:**
1. Buka Studio
2. Klik tombol Rojo
3. Di panel Rojo, lihat version number (biasanya di bawah)

**Download Rojo server yang match:**
1. Buka: https://github.com/rojo-rbx/rojo/releases
2. Cari **release yang versinya sama** dengan plugin Anda
3. Download `rojo-X.X.X-windows.zip`
4. Extract `rojo.exe`
5. **Replace** `rojo.exe` di folder `C:\Users\User\Music\NetLab3D\`
6. Jalankan `START_ROJO.bat` lagi

**Example:**
- Plugin version: 7.4.0 → Download Rojo 7.4.0
- Plugin version: 7.8.0 → Download Rojo 7.8.0

---

## ❌ Error: "Rojo command not found"

### **Penyebab:**
`rojo.exe` tidak ditemukan atau tidak di PATH.

### **Solusi:**

**Check apakah rojo.exe ada:**
```cmd
dir rojo.exe
```

Kalau **tidak ada**:

1. **Download Rojo:**
   - Buka: https://rojo.space/docs/v7/getting-started/installation/
   - Pilih **Windows**
   - Download `rojo-7.8.1-windows.zip` (atau versi terbaru)

2. **Extract:**
   - Extract file `rojo.exe` dari zip
   - Copy ke `C:\Users\User\Music\NetLab3D\`

3. **Verify:**
   ```cmd
   .\rojo.exe --version
   ```
   
   **Expected output:** `Rojo 7.8.1`

---

## ❌ Error: "Failed to connect to localhost:34872"

### **Penyebab:**
Rojo server tidak running atau port blocked.

### **Solusi:**

**Check 1: Apakah Rojo serve masih running?**
- Lihat window Command Prompt dari `START_ROJO.bat`
- Harus ada text: `Rojo server listening on port 34872`
- Kalau tidak ada, berarti server crashed atau ditutup

**Fix:**
- Close semua window Command Prompt
- Jalankan `START_ROJO.bat` lagi
- Tunggu sampai muncul "listening on port 34872"
- Baru connect dari Studio

---

**Check 2: Apakah port benar?**
- Di Studio, saat connect, pastikan masukkan: `localhost:34872`
- **BUKAN** `127.0.0.1:34872` (pakai `localhost`)
- **BUKAN** port lain

---

**Check 3: Apakah firewall blocking?**

Windows Firewall mungkin block Rojo.

**Fix:**
1. Jalankan `START_ROJO.bat`
2. Kalau muncul popup **Windows Defender Firewall**, klik **"Allow access"**
3. Kalau tidak muncul, manually allow:
   - Open **Windows Security**
   - **Firewall & network protection** → **Allow an app**
   - Cari `rojo.exe` → **Centang "Private" dan "Public"**

---

## ❌ Error: "Hotbar tidak muncul saat Play"

### **Penyebab:**
Code tidak sync ke Studio atau ada error di script.

### **Solusi:**

**Check 1: Apakah Rojo connected?**
- Di Rojo plugin panel, harus ada text **"Connected"** (hijau)
- Kalau tidak, disconnect → reconnect

---

**Check 2: Apakah files ter-sync?**

Di Studio Explorer, check:

1. **ReplicatedStorage**:
   - Harus ada folder **"Shared"**
   - Di dalamnya: `DeviceTypes`, `NetworkRemotes`

2. **ServerScriptService**:
   - Harus ada folder **"Server"**
   - Di dalamnya: `init`, `DeviceManager`, `ConnectionManager`, `NetworkSimulator`

3. **StarterPlayer → StarterPlayerScripts**:
   - Harus ada folder **"Client"**
   - Di dalamnya: `init`, `HotbarUI`, `PlacementSystem`, dll (banyak files)

**Kalau TIDAK ADA**, berarti sync gagal:
- Disconnect Rojo
- Reconnect
- Wait 5 detik
- Check lagi

---

**Check 3: Apakah ada error di Output?**

1. Di Studio, buka **View** → **Output** (atau press F9)
2. Clear output (klik icon 🗑️)
3. Press **F5** untuk Play
4. Lihat apakah ada error messages (merah)

**Common errors:**

**Error:** `attempt to index nil value`
- **Fix:** Ada file yang belum ter-sync. Reconnect Rojo.

**Error:** `Module 'DeviceTypes' not found`
- **Fix:** Shared folder belum ter-sync. Disconnect → Reconnect Rojo.

**Error:** `Players.LocalPlayer.PlayerScripts.Client.init:X: ...`
- **Fix:** Ada typo di code. Check line number, fix code, save file, Rojo auto-sync.

---

## ❌ Error: "Device tidak ter-place saat click"

### **Penyebab:**
Server-side script error atau RemoteEvent tidak connect.

### **Solusi:**

**Check Output window:**

1. Press **F9** (atau View → Output)
2. Look for **[Server]** error messages
3. Common errors:

**Error:** `DeviceManager:XX: attempt to index nil`
- **Fix:** `DeviceManager.luau` belum ter-sync. Reconnect Rojo.

**Error:** `PlaceDevice is not a valid member of ReplicatedStorage`
- **Fix:** `NetworkRemotes.luau` belum ter-sync atau salah lokasi.

---

**Check RemoteEvents:**

Di Studio Explorer:
1. **ReplicatedStorage** → **Shared** → **NetworkRemotes**
2. Pastikan ada RemoteEvents:
   - `PlaceDevice`
   - `RemoveDevice`
   - `ConnectDevices`
   - `UpdateDeviceConfig`
   - `PingRequest`
   - `PingResult`

**Kalau TIDAK ADA:**
- File `NetworkRemotes.luau` tidak ter-sync
- Disconnect Rojo → Reconnect

---

## ❌ Error: "Config panel tidak muncul saat press E"

### **Penyebab:**
ProximityPrompt tidak terbuat atau ConfigPanel script error.

### **Solusi:**

**Check 1: Apakah device punya ProximityPrompt?**

1. Place device di Studio (saat Play)
2. Di Explorer, cari device di **Workspace**
3. Device harus punya **ProximityPrompt** child
4. ProximityPrompt properties:
   - `ActionText`: "Configure"
   - `KeyboardKeyCode`: Enum.KeyCode.E
   - `MaxActivationDistance`: 10

**Kalau TIDAK ADA ProximityPrompt:**
- File `DeviceRaycast.luau` atau `DeviceManager.luau` belum ter-sync
- Reconnect Rojo

---

**Check 2: Apakah ada error di Output?**

Press **E** dekat device, lalu check Output:

**Error:** `ConfigPanel:XX: attempt to index nil`
- **Fix:** ConfigPanel script error. Check line number, fix code.

**Error:** `Module 'ConfigPanel_PC' not found`
- **Fix:** Device-specific config panels belum ter-sync. Reconnect Rojo.

---

## ❌ Error: "Ping tidak berfungsi"

### **Penyebab:**
NetworkSimulator error atau IP tidak valid.

### **Solusi:**

**Check 1: Apakah devices punya IP?**

Pastikan kedua devices (source & destination) sudah configure IP:
- IP Address: `192.168.1.10` (format valid)
- Subnet Mask: `255.255.255.0`

---

**Check 2: Apakah devices connected?**

Pastikan ada cable connection (visual Beam line) antara devices.

---

**Check 3: Output errors:**

Saat ping, check Output untuk error:

**Error:** `NetworkSimulator:XX: attempt to index nil`
- **Fix:** `NetworkSimulator.luau` error. Check code at line XX.

**Error:** `Ping result: No route to host`
- **Fix:** Ini bukan error code, ini **expected result** kalau devices tidak connected. Tambahkan cable connection.

---

## 🆘 Masih Tidak Bisa?

### **Nuclear Option: Fresh Start**

Kalau semua solusi di atas gagal, coba fresh start:

1. **Close Roblox Studio**
2. **Stop Rojo server** (Ctrl+C di Command Prompt)
3. **Delete folder:** `C:\Users\User\AppData\Local\Roblox Studio\Plugins\`
4. **Reinstall Rojo plugin** (Follow Fix 2 di atas)
5. **Restart PC** (optional tapi bisa help)
6. **Start from Step 1** di `QUICK_START.md`

---

## 📞 Butuh Bantuan Lebih?

**Check these logs:**

1. **Studio Output:** View → Output (F9)
2. **Studio Log File:** `%LOCALAPPDATA%\Roblox\logs\`
3. **Rojo server logs:** Lihat window Command Prompt dari `START_ROJO.bat`

**Copy error messages** dan tanyakan ke:
- Rojo Discord: https://discord.gg/wH5ncNS
- Roblox DevForum: https://devforum.roblox.com/

---

**Good luck!** 🚀

---

**Created:** December 24, 2026  
**For:** NetLab 3D Troubleshooting
