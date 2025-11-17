class_name Tests extends Node

## ---- Constants ----
const RUNS: int = 1#0000
## ---- Export Vars ----
@export var move_filter: TileFilter

## ---- Built-in Methods ----
func _ready() -> void:
	var grid: PackedInt32Array = [
		16, 16, 16, 16, 3,
		16, 16, 16, 16, 3,
		16, 16, 1, 16, 16,
		3, 16, 3, 3, 16,
		16, 16, 16, 16, 16,
	]
	var grid_dimensions: Rect2i = Rect2i(0, 0, 5, 5)
	var int_grid: Grid = Grid.new(grid, grid_dimensions)
	var byte_grid: ByteGrid = ByteGrid.new(grid, grid_dimensions)
	
	
	var origin: Vector2i = Vector2i(0, 0)
	var depth: int = 10
	
	var start_time: float
	var end_time: float
	var result: float
	
	start_time = Time.get_unix_time_from_system()
	
	for i: int in RUNS:
		int_grid.generate_flow_field(origin)
		#int_grid.get_reachable_tiles(origin, depth, move_filter)
	
	end_time = Time.get_unix_time_from_system()
	
	result = end_time - start_time
	print("Old Way Took: ", result, "s")
	
	start_time = Time.get_unix_time_from_system()
	
	#for i: int in RUNS:
	#	(byte_grid.get_reachable_tiles(origin, depth, move_filter))
	
	end_time = Time.get_unix_time_from_system()
	
	result = end_time - start_time
	print("New Way Took: ", result, "s")
## ---- Public Methods ----

## ---- Private Methods ----
