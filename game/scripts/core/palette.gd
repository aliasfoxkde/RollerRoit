class_name Palette
extends RefCounted
## Centralized color palette for Roller Riot UI.
## All colors defined here for consistency and colorblind-safe alternatives.

# Base palette
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const RIOT := Color("#FF2E91")
const BLITZ := Color("#B7F52B")
const GRID := Color("#777982")
const CYAN := Color("#36D9F2")
const PANEL_TRACK := Color("#2A2B33")
const WARNING := Color("#FFB020")
const FATIGUE := Color("#FF6B35")

# Character portrait colors
const SKIN := Color("#E8B892")
const HAIR := Color("#2A2028")

# Colorblind-safe team palettes (protanopia/deuteranopia: blue vs orange;
# tritanopia: red vs cyan). Selected by settings_manager.colorblind_mode.
const CB_PALETTES := {
	"protanopia": {"riot": Color("#0072B2"), "blitz": Color("#E69F00")},
	"deuteranopia": {"riot": Color("#0072B2"), "blitz": Color("#E69F00")},
	"tritanopia": {"riot": Color("#D55E00"), "blitz": Color("#56B4E9")},
}