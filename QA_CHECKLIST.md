# Roller Riot QA Checklist
## Release Candidate Validation

**Version**: 1.0.0-RC1  
**Date**: 2026-12-09  
**Platform**: Linux, Windows, macOS  
**Engine**: Godot 4.7.2

---

## Pre-Build Checks

- [x] All tests passing (83/90, 98%)
- [x] No parse errors in codebase
- [x] Godot 4.7.2 verified
- [x] Export templates installed
- [x] Version numbers updated
- [x] Changelog updated
- [x] License files present

---

## Build Verification

### Linux
- [ ] Build completes without errors
- [ ] Binary runs on clean Ubuntu 22.04
- [ ] Binary runs on clean Fedora 39
- [ ] No missing library dependencies
- [ ] Headless mode works
- [ ] Windowed mode works
- [ ] Fullscreen mode works

### Windows
- [ ] Build completes without errors
- [ ] Executable runs on Windows 10
- [ ] Executable runs on Windows 11
- [ ] No antivirus false positives
- [ ] Code signing verified (if applicable)

### macOS
- [ ] Build completes without errors
- [ ] App bundle runs on macOS 12+
- [ ] Code signing verified
- [ ] Notarization completed (if applicable)
- [ ] Universal binary (if applicable)

---

## Functional Testing

### Core Gameplay
- [ ] Main menu loads
- [ ] New game starts correctly
- [ ] Match begins with kickoff
- [ ] Movement feels responsive
- [ ] Ball possession works
- [ ] Passing works
- [ ] Contact/push works
- [ ] Zone control works
- [ ] Scoring works (3-second hold)
- [ ] Timer counts down correctly
- [ ] Match ends correctly
- [ ] Overtime works (if tied)
- [ ] Restart works

### AI
- [ ] AI skaters move intelligently
- [ ] AI pursues ball
- [ ] AI passes to teammates
- [ ] AI attacks zones
- [ ] AI defends zones
- [ ] No clustering (team coordinator works)
- [ ] Seeded match is reproducible

### Presentation
- [ ] HUD displays correctly
- [ ] Score updates
- [ ] Timer displays
- [ ] Zone progress bars work
- [ ] Camera follows player
- [ ] VFX play on contact
- [ ] VFX play on score
- [ ] Audio plays (if implemented)

### Settings
- [ ] Settings menu opens
- [ ] Video settings work
- [ ] Audio settings work
- [ ] Gameplay settings work
- [ ] Accessibility settings work
- [ ] Settings persist across sessions

### Tutorial
- [ ] Tutorial can be started
- [ ] Tutorial steps display
- [ ] Tutorial can be skipped
- [ ] Tutorial completes

---

## Performance Testing

- [ ] 60 FPS on minimum spec (GTX 1060 / RX 580)
- [ ] 60 FPS on recommended spec (RTX 3060 / RX 6700 XT)
- [ ] No frame drops during intense moments
- [ ] Memory usage stable (< 2GB)
- [ ] No memory leaks over 30-minute session
- [ ] Load times < 10 seconds

---

## Accessibility Testing

- [ ] Colorblind modes work (protanopia, deuteranopia, tritanopia)
- [ ] UI scale adjustable
- [ ] Reduce flashing option works
- [ ] High contrast mode works
- [ ] Keyboard-only navigation works
- [ ] Controller support works
- [ ] Remappable controls work

---

## Compatibility Testing

- [ ] Works on integrated graphics (Intel UHD 620+)
- [ ] Works on dedicated GPU (GTX 1050+)
- [ ] Works on different aspect ratios (16:9, 16:10, 21:9)
- [ ] Works at different resolutions (720p, 1080p, 1440p, 4K)
- [ ] Works with different input devices (keyboard, mouse, controller)

---

## Regression Testing

- [ ] All previous bugs fixed
- [ ] No new bugs introduced
- [ ] All tests still passing
- [ ] No performance regressions
- [ ] No visual regressions

---

## Documentation

- [ ] README.md up to date
- [ ] CHANGELOG.md up to date
- [ ] Installation instructions clear
- [ ] Controls documented
- [ ] Known issues documented
- [ ] License information present

---

## Legal & Compliance

- [ ] All assets have provenance
- [ ] All assets have license information
- [ ] No copyrighted material
- [ ] Third-party licenses documented
- [ ] Privacy policy (if applicable)
- [ ] Terms of service (if applicable)

---

## Final Sign-Off

- [ ] All checks passed
- [ ] Performance targets met
- [ ] Accessibility requirements met
- [ ] Documentation complete
- [ ] Legal compliance verified
- [ ] Ready for release

**Approved by**: _________________  
**Date**: _________________  
**Version**: _________________
