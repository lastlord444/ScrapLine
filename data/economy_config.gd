class_name EconomyConfig
extends RefCounted

## Authoritative central economy definitions for ScrapLine.
## No hardcoded prices or material rewards should be scattered across scenes.

const MATERIAL_PROPERTIES: Dictionary = {
	"iron": {
		"display_name": "Iron (Demir)",
		"value": 2,
		"color": Color(0.38, 0.44, 0.52), # Steel grey
		"border_color": Color(0.72, 0.80, 0.90),
		"shape": "hex",
		"symbol": "FE"
	},
	"copper": {
		"display_name": "Copper (Bakır)",
		"value": 3,
		"color": Color(0.85, 0.45, 0.22), # Warm copper
		"border_color": Color(1.0, 0.72, 0.48),
		"shape": "rect",
		"symbol": "CU"
	},
	"plastic": {
		"display_name": "Plastic (Plastik)",
		"value": 1,
		"color": Color(0.12, 0.70, 0.65), # Synthetic teal
		"border_color": Color(0.40, 0.95, 0.88),
		"shape": "tri",
		"symbol": "PET"
	}
}

const MATERIAL_SPAWN_WEIGHTS: Dictionary = {
	"iron": 0.50,
	"copper": 0.25,
	"plastic": 0.25
}

const MAGNET_COST: int = 30
const MAX_SPAWNED_SCRAP: int = 15
const SPAWN_INTERVAL_SECONDS: float = 2.0
