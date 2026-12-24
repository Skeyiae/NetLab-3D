# Git Workflow Guide untuk NetLab3D (Rojo/Roblox)

## Branch Strategy

```
main          → Production-ready code (selalu stable)
dev           → Development integration branch
feature/*     → New features (feature/audio-system)
bugfix/*      → Bug fixes (bugfix/ghost-offset)
hotfix/*      → Urgent production fixes
```

## Daily Workflow

### 1. Mulai Kerja (Pagi)
```bash
# Update branch dev terbaru
git checkout dev
git pull origin dev

# Buat branch baru untuk fitur kamu
git checkout -b feature/nama-fitur
```

### 2. Kerja di Branch Feature
```bash
# Edit files dengan Rojo + Studio
# Save di Studio → Rojo auto-sync → Files berubah

# Lihat perubahan
git status

# Add files yang berubah
git add src/simulation-mikrotik/client/PlacementSystem.luau
# atau add semua
git add .

# Commit dengan pesan jelas
git commit -m "feat: add ghost positioning for PC model"

# Push ke GitHub
git push origin feature/nama-fitur
```

### 3. Selesai Fitur (Ready to Merge)
```bash
# Update dari dev (mungkin ada perubahan baru)
git checkout dev
git pull origin dev

# Merge dev ke feature branch kamu (tes conflict di branch kamu dulu)
git checkout feature/nama-fitur
git merge dev

# Kalau ada conflict, resolve dulu
# Edit file yang conflict, lalu:
git add .
git commit -m "merge: resolve conflicts with dev"

# Push update
git push origin feature/nama-fitur
```

### 4. Create Pull Request (di GitHub)
1. Buka GitHub repository
2. Klik "Pull Requests" → "New Pull Request"
3. Base: `dev` ← Compare: `feature/nama-fitur`
4. Tulis deskripsi perubahan
5. Request review dari teammate
6. Tunggu approval, lalu merge

### 5. After Merge (Cleanup)
```bash
# Update dev branch lokal
git checkout dev
git pull origin dev

# Hapus branch feature lokal (optional)
git branch -d feature/nama-fitur
```

## Commit Message Convention

Pakai format: `type: description`

**Types:**
- `feat:` - Fitur baru (feat: add audio system)
- `fix:` - Bug fix (fix: ghost model sinking issue)
- `refactor:` - Refactor code tanpa ubah functionality
- `docs:` - Update dokumentasi
- `style:` - Format code (tidak ubah logic)
- `test:` - Add atau update tests
- `chore:` - Update dependencies, config, dll

**Contoh:**
```bash
git commit -m "feat: add placement system for devices"
git commit -m "fix: PC model floating above ground"
git commit -m "refactor: clean up debug logs"
git commit -m "docs: update README with setup instructions"
```

## Handling Conflicts di Rojo

### Scenario 1: Conflict di File .luau
Kalau 2 orang edit file sama:

```lua
<<<<<<< HEAD (kode kamu)
local VOLUME = 0.5
print("Audio system v2")
=======
local VOLUME = 0.3  (kode teammate)
print("Background music")
>>>>>>> feature/audio-system
```

**Resolve:**
1. Edit file, pilih atau gabung kode:
```lua
local VOLUME = 0.3
print("Audio system v2 - Background music")
```

2. Remove conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`)

3. Test di Studio (pastikan jalan)

4. Commit hasil resolve:
```bash
git add PlacementSystem.luau
git commit -m "merge: resolve audio volume conflict"
```

### Scenario 2: Conflict di default.project.json
Jarang terjadi, tapi kalau ada:
- Biasanya karena tambah folder baru bersamaan
- Merge manual, pastikan JSON format valid
- Test dengan `rojo serve` untuk pastikan valid

### Scenario 3: Avoid Conflicts
**Best Practices:**
1. **Komunikasi** - Chat sebelum edit file yang sama
2. **Small commits** - Commit sering, jangan tunggu banyak perubahan
3. **Pull sering** - `git pull origin dev` sebelum mulai kerja
4. **Feature branches** - Jangan kerja langsung di dev
5. **File organization** - Pisahkan files per feature untuk minimize overlap

## Emergency: Undo Changes

### Undo uncommitted changes (belum `git add`)
```bash
# Undo 1 file
git checkout -- src/client/PlacementSystem.luau

# Undo semua
git reset --hard HEAD
```

### Undo committed changes (sudah commit, belum push)
```bash
# Undo commit terakhir, keep changes
git reset --soft HEAD~1

# Undo commit terakhir, discard changes
git reset --hard HEAD~1
```

### Undo pushed changes (sudah push ke GitHub)
```bash
# Revert commit (buat commit baru yang undo)
git revert <commit-hash>
git push origin feature/nama-fitur
```

## Tips & Tricks

### 1. Lihat History
```bash
git log --oneline --graph --all
```

### 2. Stash Changes (save temporary)
```bash
# Save current work tanpa commit
git stash

# Switch branch atau pull
git checkout dev
git pull origin dev

# Restore saved work
git stash pop
```

### 3. Lihat Diff
```bash
# Lihat perubahan yang belum di-add
git diff

# Lihat perubahan yang sudah di-add
git diff --staged
```

### 4. Rojo-Specific: Sync Check
Sebelum commit, pastikan Rojo masih sync:
1. Stop Rojo server
2. Restart: `START_ROJO.bat`
3. Check Studio - no errors
4. Then commit

## Common Issues

### Issue 1: "Merge conflict in *.rbxm"
Model files binary, don't merge!
```bash
# Pilih salah satu:
git checkout --ours file.rbxm    # Pakai versi kamu
git checkout --theirs file.rbxm  # Pakai versi teammate

git add file.rbxm
git commit -m "merge: resolve rbxm conflict"
```

### Issue 2: Rojo won't sync after pull
```bash
# Stop Rojo
# Delete .rojo cache (if exists)
# Restart: START_ROJO.bat
```

### Issue 3: Line ending conflicts (CRLF vs LF)
`.gitattributes` sudah setup untuk fix ini.
Kalau masih ada masalah:
```bash
git config core.autocrlf false
```

## Team Communication

**Before editing file:**
💬 "Aku mau edit PlacementSystem.luau ya"

**After pushing:**
💬 "Udah push feature/audio-system, please review PR!"

**Found bug:**
💬 "Ada bug di DeviceManager line 50, aku bikin hotfix"

## Summary

✅ **Always use branches** for new work
✅ **Pull before push** to avoid conflicts  
✅ **Commit often** with clear messages
✅ **Test in Studio** before committing
✅ **Communicate** with team about file edits
✅ **Use Pull Requests** for code review

Happy collaborating! 🚀
