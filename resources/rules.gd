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
