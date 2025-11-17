@tool
extends TileMapLayer

## ---- Constants ----
const TILE_TO_VALUE: Dictionary[int, int] = {
	0: 0b0,
	1: GridConfig.TileType.BLOCKED,
	2: GridConfig.TileType.STOPS,
	3: GridConfig.TileType.TRANSIT
}
## ---- Export Vars ----
@export_storage var grid_dimensions: Rect2i
@export_storage var grid: PackedInt32Array

## ---- Public Methods ----
func init() -> void:
	var tile_grid: Grid = Grid.new(grid, grid_dimensions)
	
	var grid_gui: GridGUI = get_parent() as GridGUI
	generate_tile_container(grid_gui)
	
	grid_gui.grid = tile_grid

## ---- GridGUI ----
func generate_tile_container(grid_gui: GridGUI) -> void:
	var tile_container: Array[GridTile]
	var TILE_PACKED: PackedScene = load("uid://dd8qx7q88bxi0") as PackedScene
	grid_gui._size = grid_dimensions.size
	for y: int in grid_dimensions.size.y:
		for x: int in grid_dimensions.size.x:
			var tile: GridTile = TILE_PACKED.instantiate() as GridTile
			grid_gui.add_child(tile)
			tile.grid_position = Vector2i(x, y)
			tile.global_position = _grid_to_global(Vector2i(x, y))
			tile_container.append(tile)
			tile.deactivate()
	grid_gui._tile_container = tile_container

func _grid_to_global(grid_position: Vector2i) -> Vector2:
	return (grid_position + grid_dimensions.position) * GridConfig.TILE_SIZE + Vector2(GridConfig.TILE_SIZE, GridConfig.TILE_SIZE)/2

## ---- Teams ----


## ---- Grid ----
func _update_cells(_coords: Array[Vector2i], _forced_cleanup: bool) -> void:
	_generate_grid_dimensions()
	_generate_grid()

func _generate_grid() -> void:
	## Populate Grid with BASE_TILE_VALUES's
	grid.resize(grid_dimensions.size.x * grid_dimensions.size.y)
	grid.fill(GridConfig.BASE_TILE_VALUE)
	
	for i: int in TILE_TO_VALUE:
		for j: int in 2:
			for coord: Vector2i in get_used_cells_by_id(0, Vector2i(i, j)):
				grid[coord.y * grid_dimensions.size.x + coord.x] = TILE_TO_VALUE[i] | (GridConfig.TileType.BLOCKS_SIGHT*j)
func _generate_grid_dimensions() -> void:
	var tiles: Array[Vector2i] = get_used_cells()
	
	if tiles.is_empty(): return
	
	var min_coords: Vector2i = tiles[0]
	var max_coords: Vector2i = tiles[0]
	
	for vector: Vector2i in tiles:
		min_coords = min_coords.min(vector)
		max_coords = max_coords.max(vector)
	
	grid_dimensions = Rect2i(min_coords.x, min_coords.y, absi(max_coords.x - min_coords.x)+1, absi(max_coords.y - min_coords.y)+1)
