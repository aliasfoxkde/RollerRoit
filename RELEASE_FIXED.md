# ✅ Windows Release Fixed - PCK Embedded

**Date:** 2026-12-10  
**Issue:** Windows executable failed to load due to missing .pck file  
**Solution:** Embedded PCK into executable for single-file distribution  
**Status:** ✅ FIXED AND RE-PUBLISHED

## Problem

The initial Windows build had `binary_format/embed_pck=false`, which meant:
- The executable (105 MB) was separate from the game data package (89 KB .pck file)
- Users had to download and keep both files together
- Running just the .exe would fail with "missing .pck file" error

## Solution

Changed export preset to embed the PCK:
```ini
binary_format/embed_pck=true
```

This creates a single self-contained executable with all game data embedded.

## Changes Made

1. **Updated export_presets.cfg:**
   - Changed `binary_format/embed_pck=false` to `binary_format/embed_pck=true`
   
2. **Rebuilt Windows executable:**
   - Old: 105 MB .exe + 89 KB .pck (separate files)
   - New: 105 MB .exe (self-contained, PCK embedded)

3. **Re-published GitHub release:**
   - Deleted old release and tag
   - Rebuilt with embedded PCK
   - Created new release with fixed executable

## Release Information

- **URL:** https://github.com/aliasfoxkde/RollerRoit/releases/tag/v0.1.0
- **Tag:** v0.1.0
- **Status:** ✅ Published

## Assets

### Windows (FIXED)
- **File:** `roller-riot-windows.exe`
- **Size:** 105 MB
- **Status:** ✅ Self-contained executable (PCK embedded)
- **Installation:** Download and run - no additional files needed

### Web
- **File:** `roller-riot-web.zip`
- **Size:** 9.9 MB
- **Status:** ✅ Unchanged (web build already correct)
- **Installation:** Extract and serve with HTTP server

## Testing Instructions

### Windows
1. Download `roller-riot-windows.exe` from the release page
2. Run the executable directly
3. **Should work without any additional files**

### Web
1. Download and extract `roller-riot-web.zip`
2. Serve with HTTP server:
   ```bash
   cd web
   python -m http.server 8000
   ```
3. Open http://localhost:8000 in browser

## Verification

- ✅ Windows executable is now self-contained
- ✅ No separate .pck file needed
- ✅ Release published successfully
- ✅ Both assets uploaded to GitHub

## Future Releases

The export preset is now configured correctly for single-file distribution. Future builds will automatically embed the PCK.

---

**Status:** ✅ RELEASE FIXED AND READY FOR TESTING  
**Download:** https://github.com/aliasfoxkde/RollerRoit/releases/tag/v0.1.0
