extends RefCounted

# World coordinates measure height from the first platform. Ascending is positive.
const WIDTH := 540.0
const STEP := 1.0 / 60.0
const GRAVITY := 1820.0
const TAKEOFF := 880.0
const SPEED := 378.0
const ACCEL := 2850.0
const FOOT := 17.0
const UNIT := 5.0
const CHARGE := 8
const LEVELS := [0, 500, 1500, 3000, 5000, 10000]
const BIOMES := ["Prairie", "Forêt tropicale", "Montagnes", "Volcan", "Mer de nuages", "Espace"]
enum Tile { GRASS, ICE, CRACKED, CLOUD, WOOD, VOLCANO, MAGMA }
enum Item { EMPTY, EMBER, FLAME, ROCKET, SHIELD, MAGNET }
const ITEM_NAMES := ["", "Braise", "Flammèche", "Propulsion", "Bouclier", "Aimant"]
const PALETTE := ["ffffff", "ffb82b", "ff6433", "ffbb35", "4edfff", "fa6099"]

static func biome(metres: int) -> int:
	return LEVELS.bsearch(metres, false) - 1

static func dx(a: float, b: float) -> float:
	return wrapf(b - a, -WIDTH * 0.5, WIDTH * 0.5)

const ERUPTION_TIME := 0.9
const ROCKET_TIME := 0.5
const ERUPTION_SPEED := 950.0
const ROCKET_SPEED := 750.0
const SHOT_TIME := 0.40
const SHOT_WINDUP := 0.083
const TRAILS := ["Soleil","Lagon","Orchidée","Opale","Cerise","Boréale"]
const TRAIL_COLORS := ["ffbe3e","20eae7","bc8bff","fff4d4","ff5781","83f584"]
const GOALS := ["Sauts centrés","Détours réussis","Braises en une zone"]
const COUNTS := [3,2,10]
const BANDS := [0,150,500,1500,3000,5000,10000]
const WIDTHS := [148.0,136.0,124.0,114.0,106.0,98.0,94.0,78.0]
const TECHNICAL := [0.0,0.10,0.20,0.30,0.40,0.50,0.55]

static func next_goal(metres: int) -> int:
	for level in LEVELS:
		if level > metres:
			return level
	return 1000 * (floori(metres / 1000.0) + 1)

static func band(altitude: int) -> int:
	return BANDS.bsearch(altitude, false) - 1

static func progress(altitude: int, zone: int) -> float:
	var end: int = BANDS[zone+1] if zone < 6 else 17500
	return clampf(inverse_lerp(BANDS[zone],end,altitude),0.0,1.0)
