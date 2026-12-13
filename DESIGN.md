# Roller Riot — Visual World

Committed world per `docs/art/art-bible.md` and the committed comps
(`assets/source/hud-layout.svg`, `assets/source/arena-topdown.svg`,
`assets/source/role-silhouette-sheet.svg`, `assets/source/roller-riot-logo.svg`).
The comps are spatial contracts: HUD regions sit at their comp boxes (1440x810),
arena markings follow the top-down comp.

## Palette tokens
| Token | Hex | Use |
|---|---|---|
| Riot Pink | `#FF2E91` | Riot team identity: bug border, zone, ring, dots |
| Riot Deep | `#8F1459` | Riot helmet/deep accents |
| Blitz Lime | `#B7F52B` | Blitz team identity: bug border, boost ring, center dot |
| Blitz Deep | `#527D16` | Blitz helmet/deep accents |
| Asphalt | `#25262D` | Center circle fill |
| Concrete | `#B9B4AA` | Board band around the floor edge |
| Ink | `#101116` | Panels, walls, background plates |
| Chalk | `#F4F0E8` | Boundary lines, text foreground, carrier ring |
| Electric Cyan | `#36D9F2` | Ball-on-minimap dot |
| Surround | `#202128` | Out-of-play apron and world background |
| Floor | `#34343C` | Play floor |
| Grid | `#777982` | Minimap pitch ellipse |

## Type
Comp lettering is heavy (Arial 900). The Godot default theme font is single-weight, so
display text carries a same-color 2px outline for weight until a licensed display face
is bundled (open follow-up). Size steps follow the comp: 48 clock, 38 boost, 34 score,
25 team name, 22 zone title/speed, 17 zone status, 16 minimap label, 64 banner.

## HUD layout (comp 1440x810, anchor-mapped)
- Team bugs 270x142, radius 12, 5px team border, at (20,18) and mirrored right.
- Clock plate: trapezoid 500..940 x 18..112, ink fill, 4px chalk stroke; clock 48px
  centered, "FIRST TO 5" 15px lime below.
- Score zone panel 300x110 at right y=205, 3px pink border; live hold status.
- Speed block 235x170 bottom-left; boost ring r74 bottom-center; minimap r105
  bottom-right with pitch ellipse and team dots; carrier gets a chalk ring.
- One authored feedback moment: center banner (kickoff, score, overtime, full time)
  with exponential fade; score bugs pulse on goal.

## Arena layers (bottom to top)
Surround apron → floor → concrete board band + chalk boundary → ink walls with chalk
top stripe → markings (dashed center line, center circle, dashed pink oval) → zone
tints + team rings + world-space zone labels → lighting (strong key, dark ambient).

## Motion
Impact bursts on push land (attacker team color), score bursts at the zone, pass
trails between passer and target, drop puff in chalk. Camera shake is a separate
accessibility-controlled follow-up (RR-0602).

## States
Banner fades out; zone status switches between contested and holding copy; boost ring
tracks meter; minimap dots track live positions. No hover states: in-match HUD is
read-only and mouse-ignored.