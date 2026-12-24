# Module Separation Guide - NetLab3D

## Project Structure

```
NetLab3D/
├── src/
│   ├── simulation-mikrotik/      ← Developer A (Temanmu)
│   │   ├── client/
│   │   │   ├── PlacementSystem.luau
│   │   │   ├── ConnectionMode.luau
│   │   │   ├── ConfigPanel.luau
│   │   │   └── init.client.luau
│   │   ├── server/
│   │   │   ├── DeviceManager.luau
│   │   │   ├── ConnectionManager.luau
│   │   │   ├── NetworkSimulator.luau
│   │   │   └── init.server.luau
│   │   └── shared/
│   │       ├── DeviceTypes.luau
│   │       └── NetworkRemotes.luau
│   │
│   └── simulation-topologi/      ← Developer B (Kamu)
│       ├── client/
│       │   ├── TopologyRenderer.luau
│       │   ├── TopologyUI.luau
│       │   └── init.client.luau
│       ├── server/
│       │   ├── TopologyManager.luau
│       │   └── init.server.luau
│       └── shared/
│           ├── TopologyTypes.luau
│           └── TopologyRemotes.luau
│
├── default.project.json          ← SHARED (coordinate edits!)
├── README.md
└── ...
```

## Responsibility Division

### Developer A (simulation-mikrotik/)
**You are responsible for:**
- ✅ Device placement system
- ✅ Connection/cable management
- ✅ Configuration panels
- ✅ Network simulation logic
- ✅ Device types & properties

**Your files:**
- `src/simulation-mikrotik/**/*`

**Don't touch:**
- ❌ `src/simulation-topologi/**/*` (unless coordinated)

### Developer B (simulation-topologi/)
**You are responsible for:**
- ✅ Topology visualization
- ✅ Network diagram rendering
- ✅ Topology UI/UX
- ✅ Graph algorithms
- ✅ Layout calculations

**Your files:**
- `src/simulation-topologi/**/*`

**Don't touch:**
- ❌ `src/simulation-mikrotik/**/*` (unless coordinated)

## Shared Files (Requires Coordination)

### Files that BOTH might need to edit:
1. `default.project.json` - Project structure
2. `README.md` - Documentation
3. Root-level config files

### How to handle shared files:

**Option 1: Take turns (Recommended)**
```
💬 "Aku mau edit default.project.json ya, tunggu 5 menit"
→ Edit, commit, push
💬 "Udah selesai, free to edit"
```

**Option 2: Separate sections**
```json
// default.project.json
{
  "name": "NetLab3D",
  "tree": {
    "SimulationMikrotik": {  // Developer A's section
      "$path": "src/simulation-mikrotik"
    },
    "SimulationTopologi": {  // Developer B's section
      "$path": "src/simulation-topologi"
    }
  }
}
```

Each developer only edits their section!

## Workflow (No Branches)

### Every Day - Before Starting Work:
```bash
# ALWAYS pull first!
git pull origin main
```

### During Work - Commit Often:
```bash
# Developer A
git add src/simulation-mikrotik/
git commit -m "feat: add device placement logic"
git push origin main

# Developer B
git add src/simulation-topologi/
git commit -m "feat: add topology renderer"
git push origin main
```

### If Pull Shows Changes:
```bash
git pull origin main
# → Files from other module updated
# → Your files untouched
# → NO CONFLICT! Just auto-merge ✅
```

## Communication Protocol

### Before Editing Shared Files:
1. Check Discord/Telegram: "Mau edit default.project.json"
2. Wait for confirmation
3. Edit quickly
4. Commit & push immediately
5. Notify: "Selesai edit default.project.json"

### For Breaking Changes in Shared Types:
If Developer A changes DeviceTypes interface that Developer B uses:

```
💬 Developer A: "Aku mau ubah DeviceTypes interface:
   - Tambah property 'layer: number'
   - Ini breaking change, kamu pakai tidak?"

💬 Developer B: "Aku pakai! Kasih tau interface barunya dulu"

💬 Developer A: [shares new interface]

💬 Developer B: "OK, aku update code dulu. Push kalau aku udah ready"
```

## Module Interaction

### If Topologi needs to use Mikrotik code:

**Good (Loose Coupling):**
```lua
-- simulation-topologi/client/TopologyRenderer.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Use shared types (OK to depend on shared/)
local DeviceTypes = require(ReplicatedStorage.SimulationMikrotik.Shared.DeviceTypes)

-- Get devices via RemoteFunction (not direct access)
local getDevices = ReplicatedStorage.SimulationMikrotik.Shared.NetworkRemotes.GetDevices
local devices = getDevices:InvokeServer()
```

**Bad (Tight Coupling - Avoid!):**
```lua
-- DON'T directly require internal implementation!
local DeviceManager = require(script.Parent.Parent.SimulationMikrotik.Server.DeviceManager)
-- ❌ This creates tight coupling and potential conflicts
```

### API Contract Between Modules:

Create a shared interface that both agree on:

```lua
-- src/simulation-mikrotik/shared/DeviceTypes.luau
-- This is the "contract" - Developer A maintains, Developer B uses

export type Device = {
	ID: string,
	Type: string,
	Position: Vector3,
	Config: {
		IP: string?,
		Subnet: string?,
		Gateway: string?,
	},
}

return DeviceTypes
```

**Rule:** If Developer A changes this interface → Notify Developer B immediately!

## Conflict Prevention Checklist

Before pushing code:

- [ ] Did I only edit files in MY module?
- [ ] Did I communicate about shared file edits?
- [ ] Did I pull latest changes first?
- [ ] Did I test my code after pulling?
- [ ] Did I commit with clear message?

## Emergency: Rare Conflict Occurs

If you somehow get a conflict (very rare):

```bash
# Pull and see conflict
git pull origin main
# > CONFLICT in default.project.json

# Open file, you'll see:
<<<<<<< HEAD
  "SimulationTopologi": {
    "$path": "src/simulation-topologi",
    "newProperty": true  // Your addition
=======
  "SimulationTopologi": {
    "$path": "src/simulation-topologi",
    "anotherProperty": true  // Teammate's addition
>>>>>>> origin/main

# Merge manually (combine both):
  "SimulationTopologi": {
    "$path": "src/simulation-topologi",
    "newProperty": true,
    "anotherProperty": true
  }

# Remove conflict markers, save, then:
git add default.project.json
git commit -m "merge: resolve project.json conflict"
git push origin main
```

## Benefits of This Approach

✅ **No branch overhead** - Simple workflow
✅ **Near-zero conflicts** - Different folders = no overlap
✅ **Fast development** - Push directly to main
✅ **Easy to understand** - Clear file ownership
✅ **Parallel work** - Both can work simultaneously
✅ **No merge delays** - Instant integration

## Drawbacks

⚠️ **No code review** - Changes go straight to main
⚠️ **No rollback per feature** - Must revert commits manually
⚠️ **Breaking changes hit immediately** - No isolation
⚠️ **Shared files need coordination** - Communication required

## When to Use Branches Instead

Consider branches if:
- Working on SAME module/files
- Need code review before merging
- Want to test risky changes in isolation
- Multiple people on same feature

But for **separate modules** like your case:
**Direct push to main is PERFECT!** 🎯

## Summary

📁 **Different folders = Different developers**
🔄 **Pull before work, push after work**
💬 **Communicate for shared files**
✅ **99.9% conflict-free workflow**

Happy collaborating! 🚀
