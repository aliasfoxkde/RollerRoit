# Roller Riot - Deployment Status

**Date:** 2026-12-11
**Release:** v0.1.1
**Status:** ✅ RELEASE PUBLISHED + LIVE ON GITHUB PAGES

## GitHub Release

**URL:** https://github.com/aliasfoxkde/RollerRoit/releases/tag/v0.1.1

### Assets
- ✅ `roller-riot-windows.exe` (105 MB) - Self-contained Windows executable (embedded PCK)
- ✅ `roller-riot-web.zip` (9.9 MB) - Web/WASM build

### v0.1.1 Changes
- Fixed HUD initialization bug causing grey screen
- HudPresenter now creates UI nodes programmatically
- Fixed duplicate signal connection errors
- Rebuilt web export with all fixes

## GitHub Pages Deployment

**Status:** ✅ LIVE (repository is public)

- **Landing page:** https://aliasfoxkde.github.io/RollerRoit/
- **Playable game:** https://aliasfoxkde.github.io/RollerRoit/app/

The `gh-pages` branch serves the web build from the `app/` subdirectory, with a
landing page at the repository root linking to the game.

## Web Build Contents

The web build (`build/web/`, deployed to `gh-pages:app/`) includes:
- `index.html` - Main HTML page
- `index.js` - Godot engine JavaScript
- `index.wasm` - WebAssembly binary (~38 MB)
- `index.pck` - Game data package (~91 KB)
- `index.png` - Splash image
- `index.icon.png` / `index.apple-touch-icon.png` - Icons
- `index.audio.worklet.js` / `index.audio.position.worklet.js` - Audio worklets

**Total Size:** ~39 MB uncompressed, 9.9 MB zipped

## Testing Instructions

### Windows
1. Download `roller-riot-windows.exe` from the release
2. Run the executable - no additional files needed

### Web (Deployed)
Open https://aliasfoxkde.github.io/RollerRoit/app/ in a browser.

### Web (Local)
1. Download and extract `roller-riot-web.zip`
2. Start a local server: `python -m http.server 8000`
3. Open http://localhost:8000

## Release Pipeline

1. ✅ Code complete and tested (CI green on `main`)
2. ✅ Build infrastructure ready (`build_release.sh`)
3. ✅ Export templates installed (Godot 4.7.2)
4. ✅ GitHub release created with assets
5. ✅ Web build deployed to GitHub Pages

## Future Releases

1. Run `bash build_release.sh` to build Windows + web
2. Package web: `cd build/web && zip -r ../roller-riot-web.zip .`
3. Create tag: `git tag v0.x.x && git push origin v0.x.x`
4. Create release: `gh release create v0.x.x --notes-file notes.md build/roller-riot-windows.exe build/roller-riot-web.zip`
5. Deploy web build to `gh-pages:app/`

---

**Status:** ✅ RELEASE PUBLISHED (v0.1.1)
**Web Build:** ✅ LIVE ON GITHUB PAGES
**CI:** ✅ GREEN