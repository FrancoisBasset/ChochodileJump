extends RefCounted

# World coordinates measure height from the first platform. Ascending is positive.
const WIDTH := 540.0
const STEP := 1.0 / 60.0
const GRAVITY := 1820.0
const TAKEOFF := 880.0
const APEX := TAKEOFF*TAKEOFF/(2.0*GRAVITY)
const SPEED := 378.0
const ACCEL := 2850.0
const FOOT := 17.0
const UNIT := 5.0
const LEVELS := [0, 500, 1500, 3000, 5000, 10000]
const BIOMES := ["Prairie", "Forêt tropicale", "Montagnes", "Volcan", "Mer de nuages", "Espace"]
enum Tile { GRASS, ICE, CRACKED, CLOUD, WOOD }

static func biome(metres: int) -> int:
	return LEVELS.bsearch(metres, false) - 1

static func dx(a: float, b: float) -> float:
	return wrapf(b - a, -WIDTH * 0.5, WIDTH * 0.5)

# Fast initial ramp, then two slower scales. No bands, resets or final level.
static func difficulty(m: float) -> float:
	return 0.55*m/(m+340.0) + 0.30*m/(m+2600.0) + 0.15*m/(m+18500.0)

static func airtime(rise: float) -> float:
	return (TAKEOFF + sqrt(TAKEOFF*TAKEOFF - 2.0*GRAVITY*rise)) / GRAVITY

# Leave time to react, accelerate and brake. The entire movement envelope
# of both ledges counts, including the worst phase on a change of direction.
static func reach(rise: float, width: float, icy: bool) -> float:
	var response := 0.15 + (0.117 if icy else 0.09)
	return SPEED * (airtime(rise)-response) + width*0.5 + FOOT - 18.0
