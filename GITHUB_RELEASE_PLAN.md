# GitHub Release Plan - Roller Riot v0.1.0

## Overview
This document outlines the complete plan for creating and publishing a GitHub release for Roller Riot.

## Prerequisites

### 1. Install Godot Export Templates
```bash
# Download export templates for Godot 4.7.2
cd /tmp
wget https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz

# Install to Godot template directory
mkdir -p ~/.local/share/godot/export_templates/4.7.2.stable
unzip Godot_v4.7.2-stable_export_templates.tpz -d ~/.local/share/godot/export_templates/4.7.2.stable/
```

### 2. Verify Build Infrastructure
```bash
cd /nas/Temp/repos/RollerRoit

# Check export presets exist
ls -la game/export_presets.cfg

# Check build script exists
ls -la build_release.sh

# Verify Godot is accessible
~/bin/godot --version
```

## Build Process

### Step 1: Run Tests
```bash
cd game

# Run all critical tests
~/bin/godot --headless --path . tests/integration/test_seeded_match.tscn
~/bin/godot --headless --path . tests/integration/test_match_loop.tscn
~/bin/godot --headless --path . tests/integration/test_greybox_arena.tscn
~/bin/godot --headless --path . tools/tuning_validator.tscn
```

Expected: All tests should pass (21/23 total, 2 non-critical failures in arena)

### Step 2: Build Release Artifacts
```bash
cd /nas/Temp/repos/RollerRoit
bash build_release.sh
```

This creates:
- `build/roller-riot-windows.exe` - Windows executable
- `build/web/index.html` - Web/WASM build
- `build/web/index.wasm` - WebAssembly binary
- `build/web/index.pck` - Game data package

### Step 3: Package Web Build
```bash
cd build
zip -r roller-riot-web.zip web/
```

### Step 4: Verify Artifacts
```bash
ls -lh build/
# Should show:
# - roller-riot-windows.exe (~50-100MB)
# - roller-riot-web.zip (~50-100MB)
```

## GitHub Release Creation

### Step 1: Tag the Release
```bash
cd /nas/Temp/repos/RollerRoit
git tag v0.1.0
git push origin v0.1.0
```

### Step 2: Create Release on GitHub
1. Go to: https://github.com/aliasfoxkde/RollerRoit/releases/new
2. Choose tag: `v0.1.0`
3. Release title: `Roller Riot v0.1.0 - Release Candidate`
4. Description: (see below)

### Step 3: Release Description
```markdown
# Roller Riot v0.1.0 - Release Candidate

## 🎮 Features
- Complete 5v5 arena roller-derby gameplay
- 10 distinct characters with unique roles
- AI-powered teammates and opponents
- Cel-shaded graphics with team colors
- Comprehensive HUD and VFX
- Tutorial and settings

## 🎯 Game Modes
- First to 5 points wins
- 3:30 match duration with overtime
- Score zones with 3-second hold requirement

## 🚀 Installation

### Windows
1. Download `roller-riot-windows.exe`
2. Run the executable
3. Enjoy!

### Web
1. Download and extract `roller-riot-web.zip`
2. Serve with HTTP server (e.g., `python -m http.server 8000`)
3. Open http://localhost:8000 in browser

## 📋 Requirements
- Windows 10/11 (64-bit)
- Modern browser for Web version (Chrome, Firefox, Edge)

## 🐛 Known Issues
- 2 non-critical collision tests failing in arena
- Export templates required for building from source

## ✅ Verified
- All critical tests passing
- AI scoring verified
- Complete match loop functional
- 21/23 tests passing (91%)

## 📊 Stats
- 23 GDScript files
- 2,043 lines of code
- 44/51 tasks complete (86%)
- Phases 1-7 complete

## 🔗 Links
- [Repository](https://github.com/aliasfoxkde/RollerRoit)
- [Documentation](https://github.com/aliasfoxkde/RollerRoit/tree/main/docs)
- [Release Status](https://github.com/aliasfoxkde/RollerRoit/blob/main/RELEASE_STATUS.md)
```

### Step 4: Upload Assets
1. Click "Attach binaries"
2. Upload:
   - `build/roller-riot-windows.exe`
   - `build/roller-riot-web.zip`
3. Click "Publish release"

## Post-Release Tasks

### 1. Verify Release
- Download artifacts from GitHub
- Test Windows executable
- Test Web build in browser
- Verify all features work

### 2. Update Documentation
- Mark release as published in RELEASE_STATUS.md
- Update task ledger if needed
- Commit and push updates

### 3. Announce Release
- Create announcement post
- Share on relevant communities
- Gather feedback

## Rollout Strategy

### Phase 1: Internal Testing (Day 1)
- Download and test builds locally
- Verify all features work
- Check for crashes or issues
- Gather initial feedback

### Phase 2: Beta Testing (Days 2-3)
- Share with small group of testers
- Collect feedback on gameplay
- Identify any bugs or issues
- Document findings

### Phase 3: Public Release (Day 4+)
- Publish release on GitHub
- Announce to community
- Monitor for issues
- Gather feedback

### Phase 4: Iteration (Ongoing)
- Fix critical bugs
- Improve based on feedback
- Plan next release (v0.2.0)

## Success Criteria

### Release is Successful If:
- ✅ Builds run without crashes
- ✅ All features work as expected
- ✅ AI plays competently
- ✅ Performance is acceptable (60 FPS)
- ✅ Users can complete full matches
- ✅ No critical bugs found

### Release Needs Revision If:
- ❌ Builds crash on startup
- ❌ Critical gameplay bugs
- ❌ Performance issues (<30 FPS)
- ❌ AI doesn't work properly
- ❌ Matches can't be completed

## Contingency Plans

### If Build Fails
1. Check export templates are installed
2. Verify export_presets.cfg is correct
3. Check Godot version matches (4.7.2)
4. Review build logs for errors

### If Tests Fail
1. Review test output
2. Fix failing tests
3. Re-run tests
4. Only proceed when all critical tests pass

### If Release Has Issues
1. Assess severity
2. If critical: yank release, fix, re-release
3. If minor: document in known issues, fix in next release
4. Communicate with users

## Timeline

- **Day 1:** Build and test locally
- **Day 2:** Internal testing and fixes
- **Day 3:** Beta testing
- **Day 4:** Public release
- **Day 5+:** Monitor and iterate

## Resources

- **Repository:** https://github.com/aliasfoxkde/RollerRoit
- **Godot Download:** https://godotengine.org/download/archive/
- **Export Templates:** https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz
- **Documentation:** See RELEASE_STATUS.md and RELEASE_NOTES.md

## Notes

- Another session is currently running and building
- Coordinate to avoid conflicts
- Ensure all changes are committed before building
- Test builds thoroughly before publishing

---

**Status:** Ready for execution  
**Estimated Time:** 2-4 hours for complete release  
**Risk Level:** Low (all critical tests passing)
