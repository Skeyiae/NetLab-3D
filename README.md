# NetLab 3D

Network simulation and topology visualization platform for Roblox.

## 🚀 Quick Start

1. **Start Rojo server:**
   ```bash
   start.bat
   # Or: scripts\START_ROJO.bat
   ```

2. **Open Roblox Studio** and connect to Rojo (localhost:34872)

3. **Press F5** to test

For detailed setup: See `docs/QUICK_START.md`

## 📁 Project Structure

```
NetLab3D/
├── src/                        # Source code
│   ├── simulation-topologi/    # Network topology (Developer A)
│   └── simulation-mikrotik/    # Mikrotik simulation (Developer B)
│
├── docs/                       # Documentation
│   ├── QUICK_START.md         # Setup guide
│   ├── COLLABORATION_SUMMARY.md
│   └── ...
│
├── scripts/                    # Utility scripts
│   └── START_ROJO.bat         # Rojo server launcher
│
├── assets/                     # Assets & resources
│   ├── Rojo-7.8.1.rbxm        # Rojo plugin
│   └── QUICK_COLLABORATION_REFERENCE.txt
│
├── default.project.json        # Rojo config
├── start.bat                   # Quick start (shortcut)
└── README.md                   # This file
```

## 👥 Collaboration

This project uses **folder separation** for conflict-free collaboration:
- **Developer A**: `src/simulation-topologi/` (Full implementation)
- **Developer B**: `src/simulation-mikrotik/` (New module)

**Workflow:**
```bash
git pull origin main           # Pull latest
# Edit your folder
git add src/your-module/
git commit -m "feat: your change"
git push origin main           # Push directly (no conflicts!)
```

See `COLLABORATION_SUMMARY.md` for complete workflow.

## 📖 Documentation

### Setup & Usage:
- `docs/QUICK_START.md` - Setup guide
- `docs/TROUBLESHOOTING.md` - Common issues

### Collaboration:
- `docs/COLLABORATION_SUMMARY.md` - Team workflow overview
- `docs/MODULE_SEPARATION_GUIDE.md` - Detailed collaboration guide
- `assets/QUICK_COLLABORATION_REFERENCE.txt` - Quick cheat sheet

### Features:
- `docs/MODEL_SETUP_GUIDE.md` - Add device models
- `docs/ROUTER_SETUP_GUIDE.md` - Router configuration
- `docs/SWITCH_SETUP_GUIDE.md` - Switch configuration  
- `docs/PING_TEST_USAGE_GUIDE.md` - Network testing

## 🎮 Current Features (Simulation Topologi)

- ✅ Interactive device placement (PC, Router, Switch)
- ✅ Cable connections with visual rendering
- ✅ Configuration panels per device type
- ✅ Network simulation & ping testing
- ✅ CLI terminal for commands
- ✅ Background music & ambient audio

## 🛠️ Tools & Requirements

- **Rojo 7.8.1** (included: `rojo.exe`)
- **Roblox Studio**
- **Rojo plugin** for Studio (auto-install on first connect)
- **Git** for version control

## 🚀 Development Workflow

### Daily workflow (no branches needed!):
```bash
# Morning
git pull origin main

# Work on your module
# ... edit files ...

# Evening
git add src/simulation-topologi/  # or simulation-mikrotik
git commit -m "feat: add new feature"
git push origin main
```

### Key principles:
- ✅ Each developer owns their module folder
- ✅ No conflicts (different folders)
- ✅ Direct push to main
- ✅ Coordinate for shared files only

## 📝 License

[Your License Here]

## 🤝 Contributing

1. Pull latest: `git pull origin main`
2. Edit your module: `src/simulation-topologi/` or `src/simulation-mikrotik/`
3. Commit: `git commit -m "feat: description"`
4. Push: `git push origin main`

**No branches needed** for separate modules!

## 🆘 Support

Check `docs/TROUBLESHOOTING.md` or `docs/COLLABORATION_SUMMARY.md` for help.
