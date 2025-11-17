class_name TileFilter extends Resource

enum {
	TILE_COST 	= 0b01,
	STOPS		= 0b10
}

## flags to determine where the calculation will stop
@export_flags(
	"Blocked:1",
	"Out of Sight:2",
	"Transit:4",   
	"Team Occupied:8",
	"Opponent Occupied:16",
) var stop: int = Grid.Filter.BLOCKED | Grid.Filter.TRANSIT

## flags to filter out tiles after calculating all reachable tiles
@export_flags(
	"Blocked:1",
	"Out of Sight:2",
	"Transit:4",   
	"Team Occupied:8",
	"Opponent Occupied:16",
) var post: int = 0

## Flags to check what will be handled in the tile filter
@export_flags(
	"Tile Cost:1",
	"Stops:2",
) var handle: int = 0
