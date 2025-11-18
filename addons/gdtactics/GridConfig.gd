class_name GridConfig extends Object

## Configuration for the [Grid] of the GDTactics-Plugin

## Adjust this Array to include all directions which are considered neighbors for a tile
const ADJACENT_TILE_DIRECTIONS: PackedVector2Array = [
	Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN,
	Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)
]


const TILE_SIZE: float = 16

# TODO swap tiletype and tilecost
## Tile-Value (32-Bits):
## TEAM_ID, ENTITY_ID, COST, TYPE
## Base Value = BLOCKED | BLOCKS_VISION
const BASE_TILE_VALUE: int = 0b10000 | TileType.BLOCKED | TileType.BLOCKS_SIGHT

enum TileType {
	BLOCKED			= 0b0001, ## Blocks Movement
	BLOCKS_SIGHT	= 0b0010, ## Blocks Vision
	STOPS			= 0b0100, ## Ends Movement (has to be stopped on)
	TRANSIT			= 0b1000, ## Passable, but not possible to stop on (e.g. flight, jump)
	
	BITS=4 ## Number of bits for TYPE_MASK
}
const TYPE_MASK: int = ((2**TileType.BITS) - 1)

const TILE_COST_BITS: int = 5
const COST_MASK: int = ((2**TILE_COST_BITS) - 1) << TileType.BITS

const MAX_ENTITY_IDS: int = 128 ## has to be a power of 2 (1, 2, 4, 8, 16, 32, 64, 128, ...)
const ENTITY_ID_BITS: int = log(MAX_ENTITY_IDS)/log(2)
const ENTITY_ID_MASK: int = (MAX_ENTITY_IDS-1) << (TileType.BITS + TILE_COST_BITS)

const MAX_TEAM_IDS: int = 4 ## has to be a power of 2 (1, 2, 4, 8, 16, 32, 64, 128, ...)
const TEAM_ID_MASK: int = (MAX_TEAM_IDS-1) << (ENTITY_ID_BITS + TileType.BITS + TILE_COST_BITS)
