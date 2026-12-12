# Roller Riot - Deployment Status

**Date:** 2026-12-11
**Release:** v0.1.2
**Status:** ✅ RELEASE PUBLISHED + LIVE ON GITHUB PAGES

## GitHub Release

**URL:** https://github.com/aliasfoxkde/RollerRoit/releases/tag/v0.1.2

### Assets
| Asset | Size | Verification |
|---|---|---|
| `roller-riot-windows.exe` | ~105 MB, embedded PCK | boots headless under Wine (exit 0); not tested on real Windows hardware |
| `roller-riot-linux.x86_64` | ~71 MB, embedded PCK | boots headless natively (exit 0) |
| `roller-riot-web.zip` | ~10 MB | structural: all assets HTTP 200, wasm `\0asm` + PCK `GDPC` magic |

### SHA-256
```
6a239409305d9e37b402fd95327d26b0efeac4c4608df076615af0a2735d8848  roller-riot-windows.exe
217dd76eef08864f5fb4a26aa37136959567966cb26c386e12ff07b51b48e07d  roller-riot-linux.x86_64
568c91bb6f5daa016abb6a5b52a7f7cf97acebc5cf6958cb28c45bef01595821  roller-riot-web.zip
```

## v0.1.2 changes
- 3D visuals (arena, skaters, ball, chase camera, input) and audit fixes C1–C6.
- Hardened validators, six integration suites (new Sculta import suite, 21/21).
- RR-0008: Sculta→Godot asset pipeline proven end-to-end
  (`docs/art/sculta-proof-RR-0008.md`).
- Linux export preset; `build_release.sh` fails hard and emits checksums.
- `LICENSE` (MIT) + `NOTICE`; docs reconciled; superseded status docs removed.

## GitHub Pages Deployment

**Status:** ✅ LIVE (verified 2026-12-11 after deploy)

- **Landing page:** https://aliasfoxkde.github.io/RollerRoit/ (controls corrected to the
  real input map; version footer added)
- **Playable game:** https://aliasfoxkde.github.io/RollerRoit/app/
- `gh-pages` now serves only the landing page and `app/`; the stray full-repo copy
  previously committed to the branch was removed.
- Live `app/index.pck` byte-identical to the local build (182480 bytes).

## Verification notes (honest limits)
- Linux binary: native headless boot, exit 0.
- Windows binary: Wine headless boot, exit 0. No real-Windows hardware test.
- Web build: structurally verified only. In-browser rendering could not be verified in
  the build environment (headless Chrome hangs even on trivial pages; the browser tool
  times out on any URL). The web export uses the same pinned Godot 4.7.2 pipeline as the
  boot-verified desktop exports.

## Release pipeline

1. `bash build_release.sh` — Windows + Linux + Web exports, fails hard, checksums.
2. `cd build/web && zip -qr ../roller-riot-web.zip .`
3. `git tag v0.x.x && git push origin main v0.x.x`
4. `gh release create v0.x.x --notes-file notes.md build/roller-riot-windows.exe build/roller-riot-linux.x86_64 build/roller-riot-web.zip`
5. Deploy web build to `gh-pages:app/` (landing page at branch root).

---

**Status:** ✅ RELEASE PUBLISHED (v0.1.2)
**Web Build:** ✅ LIVE ON GITHUB PAGES
**CI:** see Actions on main for the run triggered by the v0.1.2 push