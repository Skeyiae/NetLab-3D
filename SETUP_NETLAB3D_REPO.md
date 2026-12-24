# 🚀 Setup NetLab 3D - Repository Terpisah

**Tujuan:** Memisahkan NetLab 3D (simulation mikrotik) ke repository GitHub tersendiri dengan structure yang clean.

---

## 📁 Step 1: Buat Project Folder Baru

### **1. Buat Folder Baru:**

```bash
# Buka Command Prompt atau PowerShell
cd C:\Users\User\Music
mkdir NetLab3D
cd NetLab3D
```

---

## 📂 Step 2: Copy Files dari Project Lama

### **1. Copy Folder Simulation MikroTik:**

Dari folder `SekolahIndonesia`, copy:

```
SekolahIndonesia/src/simulation-mikrotik/
```

Ke:

```
NetLab3D/src/
```

**Cara:**
1. Buka File Explorer
2. Navigate ke: `C:\Users\User\Music\SekolahIndonesia\src\`
3. **Copy** folder `simulation-mikrotik`
4. Navigate ke: `C:\Users\User\Music\NetLab3D\`
5. Buat folder baru: **`src`**
6. **Paste** folder `simulation-mikrotik` ke dalam `src`

**Hasil:**
```
NetLab3D/
└── src/
    └── simulation-mikrotik/
        ├── client/
        ├── server/
        └── shared/
```

---

### **2. Copy Rojo Config:**

Copy file:
```
SekolahIndonesia/mikrotik.project.json
```

Ke:
```
NetLab3D/default.project.json
```

**Cara:**
1. Copy file `mikrotik.project.json` dari SekolahIndonesia
2. Paste ke `NetLab3D`
3. **Rename** jadi `default.project.json`

---

### **3. Copy Rojo Executable (Opsional):**

Kalau Anda pakai `rojo.exe` local (bukan global install):

```
SekolahIndonesia/rojo.exe → NetLab3D/rojo.exe
```

---

### **4. Copy Documentation Files:**

Copy dokumentasi yang relevan:

**From `SekolahIndonesia`:**
- `CLI_USAGE_GUIDE.md`
- `ROUTER_SETUP_GUIDE.md`
- `SWITCH_SETUP_GUIDE.md`
- `MODEL_SETUP_GUIDE.md`
- `PING_TEST_USAGE_GUIDE.md`
- `IMPLEMENTATION_STATUS.md`

**To `NetLab3D`:**
- Paste semua file di root folder NetLab3D

**Jangan copy:**
- ❌ File tentang drawing/quiz (tidak relevan)
- ❌ `MULTI_PLACE_SETUP.md` (NetLab3D single place)
- ❌ `lobby.project.json`, `drawing.project.json`, `quiz.project.json`

---

## 📝 Step 3: Update Rojo Config

### **Edit `NetLab3D/default.project.json`:**

Karena path berubah dari `simulation-mikrotik/` ke langsung di `src/`, update:

```json
{
  "name": "NetLab 3D",
  "tree": {
    "$className": "DataModel",

    "ReplicatedStorage": {
      "Shared": {
        "$path": "src/simulation-mikrotik/shared"
      }
    },

    "ServerScriptService": {
      "Server": {
        "$path": "src/simulation-mikrotik/server"
      }
    },

    "StarterPlayer": {
      "StarterPlayerScripts": {
        "Client": {
          "$path": "src/simulation-mikrotik/client"
        }
      }
    },

    "Workspace": {
      "$properties": {
        "FilteringEnabled": true
      },
      "Baseplate": {
        "$className": "Part",
        "$properties": {
          "Anchored": true,
          "Color": [0.38823, 0.37254, 0.38823],
          "Locked": true,
          "Position": [0, -10, 0],
          "Size": [512, 20, 512]
        }
      }
    },

    "Lighting": {
      "$properties": {
        "Ambient": [0, 0, 0],
        "Brightness": 2,
        "GlobalShadows": true,
        "Technology": "Future"
      }
    }
  }
}
```

---

## 📂 Step 4: Struktur Folder Final

Setelah semua copy, struktur harus seperti ini:

```
NetLab3D/
├── src/
│   └── simulation-mikrotik/
│       ├── client/
│       │   ├── CableRenderer.luau
│       │   ├── CiscoCommandParser.luau
│       │   ├── CliTerminal.luau
│       │   ├── ConfigPanel.luau
│       │   ├── ConfigPanel_Router.luau
│       │   ├── ConfigPanel_Switch.luau
│       │   ├── ConfigPanel_PC.luau
│       │   ├── ConnectionMode.luau
│       │   ├── DebugConfigUI.luau
│       │   ├── DeviceRaycast.luau
│       │   ├── HotbarUI.luau
│       │   ├── PlacementSystem.luau
│       │   ├── UIHelper.luau
│       │   └── init.client.luau
│       ├── server/
│       │   ├── ConnectionManager.luau
│       │   ├── DeviceManager.luau
│       │   ├── NetworkSimulator.luau
│       │   └── init.server.luau
│       └── shared/
│           ├── DeviceTypes.luau
│           └── NetworkRemotes.luau
│
├── default.project.json
├── rojo.exe (opsional)
├── .gitignore
├── README.md
├── CLI_USAGE_GUIDE.md
├── ROUTER_SETUP_GUIDE.md
├── SWITCH_SETUP_GUIDE.md
├── MODEL_SETUP_GUIDE.md
├── PING_TEST_USAGE_GUIDE.md
└── IMPLEMENTATION_STATUS.md
```

---

## 🔧 Step 5: Buat .gitignore

Buat file `.gitignore` di root `NetLab3D/`:

```gitignore
# Roblox Studio
*.rbxl
*.rbxlx
*.rbxm
*.rbxmx

# Rojo
rojo.exe
*.lock

# OS
.DS_Store
Thumbs.db
desktop.ini

# IDE
.vscode/
.idea/
*.code-workspace

# Logs
*.log

# Temp
temp/
tmp/
```

---

## 📄 Step 6: Buat README.md Baru

Buat `README.md` khusus untuk NetLab 3D:

```markdown
# NetLab 3D - Network Simulation Platform

Professional network simulation platform built on Roblox for Cisco networking education.

## 🎯 Features

- **Router Configuration** - Full Cisco IOS CLI with 20+ commands
- **Switch Management** - VLAN support, trunk/access ports, 15 ports
- **PC/Server Simulation** - IP configuration, ping test, traceroute
- **3D Immersive Environment** - First-person network lab experience
- **Multiplayer Collaboration** - Team-based topology design and troubleshooting
- **Mobile Support** - Cross-platform (PC, Mobile, Tablet)

## 🚀 Quick Start

### Prerequisites

- [Rojo](https://rojo.space/) 7.4.0 or higher
- Roblox Studio

### Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/[your-username]/netlab3d.git
   cd netlab3d
   ```

2. Start Rojo server:
   ```bash
   rojo serve
   ```

3. Open Roblox Studio and connect to Rojo (localhost:34872)

## 📚 Documentation

- [CLI Usage Guide](CLI_USAGE_GUIDE.md) - Complete CLI command reference
- [Router Setup](ROUTER_SETUP_GUIDE.md) - Router configuration tutorial
- [Switch Setup](SWITCH_SETUP_GUIDE.md) - Switch VLAN configuration
- [Model Setup](MODEL_SETUP_GUIDE.md) - 3D model preparation

## 🛠️ Tech Stack

- **Platform:** Roblox
- **Language:** Luau
- **Build Tool:** Rojo
- **Architecture:** Client-Server with RemoteEvents

## 📊 Project Structure

```
src/
└── simulation-mikrotik/
    ├── client/     # Client-side UI and interaction
    ├── server/     # Server-side network simulation
    └── shared/     # Shared types and remotes
```

## 🎓 Educational Use

NetLab 3D is designed for:
- Vocational High Schools (SMK) - Networking major (TKJ)
- Cisco CCNA curriculum
- Network engineering training
- Remote/hybrid learning environments

## 📝 License

[Your License Here - MIT, Apache, etc.]

## 🤝 Contributing

Contributions are welcome! Please read CONTRIBUTING.md first.

## 📞 Contact

[Your Name/Email]
```

---

## 🌐 Step 7: Setup GitHub Repository

### **1. Buat Repository Baru di GitHub:**

1. Buka https://github.com
2. Klik **"New repository"** (tombol hijau)
3. Isi form:
   - **Repository name:** `netlab3d`
   - **Description:** `Professional 3D network simulation platform for Cisco networking education built on Roblox`
   - **Visibility:** Public atau Private (terserah Anda)
   - **Initialize:** ❌ JANGAN centang "Add README" (kita sudah bikin)
4. Klik **"Create repository"**

### **2. Connect Local Project ke GitHub:**

```bash
# Di Command Prompt, navigate ke folder NetLab3D
cd C:\Users\User\Music\NetLab3D

# Initialize Git
git init

# Add all files
git add .

# Commit pertama
git commit -m "Initial commit: NetLab 3D network simulation platform"

# Add remote (ganti [your-username] dengan username GitHub Anda)
git remote add origin https://github.com/[your-username]/netlab3d.git

# Push ke GitHub
git branch -M main
git push -u origin main
```

### **3. Verify:**

1. Refresh halaman GitHub repository Anda
2. Semua files harus ter-upload
3. README.md harus muncul di halaman utama

---

## ✅ Checklist Setup

Setelah semua langkah di atas:

- [ ] Folder `NetLab3D` dibuat di `C:\Users\User\Music\`
- [ ] Folder `src/simulation-mikrotik/` ter-copy
- [ ] File `default.project.json` dibuat dan di-edit
- [ ] File `.gitignore` dibuat
- [ ] File `README.md` dibuat
- [ ] Documentation files ter-copy
- [ ] GitHub repository dibuat
- [ ] Git initialized dan pushed
- [ ] Rojo serve berfungsi (`rojo serve`)
- [ ] Roblox Studio connect berhasil
- [ ] Test di Studio (Hotbar UI, device placement, CLI)

---

## 🔄 Workflow Development (Setelah Setup)

### **Daily Development:**

```bash
# Terminal 1: Start Rojo
cd C:\Users\User\Music\NetLab3D
rojo serve

# Edit code di VSCode/editor favorit
# Save → Auto sync ke Roblox Studio

# Setelah selesai develop:
git add .
git commit -m "feat: add new feature XYZ"
git push origin main
```

---

## 🎮 Roblox Studio Workflow

1. Open place **"NetLab 3D"** di Studio
2. Rojo plugin → Connect → `localhost:34872`
3. Code auto-sync dari filesystem
4. Test (F5)
5. Publish to Roblox (kalau sudah OK)

---

## 📦 Kolaborasi dengan Team

Kalau ada team member mau join develop:

```bash
# Team member clone repo:
git clone https://github.com/[your-username]/netlab3d.git
cd netlab3d

# Install Rojo (kalau belum)
# Download dari https://rojo.space

# Start Rojo
rojo serve

# Open NetLab 3D place di Studio
# Connect Rojo
# Start coding!
```

---

## 🆘 Troubleshooting

### **Problem: "Git command not found"**
**Solution:** Install Git from https://git-scm.com/downloads

### **Problem: "Rojo serve failed"**
**Solution:**
- Pastikan `default.project.json` ada
- Cek path di `default.project.json` benar (src/simulation-mikrotik/)

### **Problem: "GitHub push failed - authentication"**
**Solution:**
- Gunakan Personal Access Token (bukan password)
- GitHub Settings → Developer settings → Personal access tokens

---

## 🎯 Keuntungan Repository Terpisah

1. ✅ **Clean structure** - Hanya code networking simulator
2. ✅ **Independent versioning** - Tidak affect SekolahIndonesia
3. ✅ **Easier collaboration** - Team fokus ke 1 project
4. ✅ **Portfolio ready** - Bisa showcase untuk TA/job application
5. ✅ **Better documentation** - README fokus ke NetLab 3D
6. ✅ **Smaller repo size** - Faster clone/pull

---

**Created:** December 23, 2026  
**Status:** Ready to execute
