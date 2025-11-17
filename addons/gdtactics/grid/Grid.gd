class_name Grid extends RefCounted

## ---- Private Vars ---- 
var _entity_id_counter: int = 0
var _entity_positions: Dictionary[int, Vector2i]
var _team_id_counter: int = 0

## Bits
## 0-1 (2 Bits): Tile Type: Blocked, Blocked_See_Through, Walkable, (Stopping?)
## 2-7 (6 Bits): Entity-ID = 2**6
## Sum: 8 Bits
var _grid: PackedInt32Array
var _grid_dimensions: Rect2i
var _offset: Vector2i

func _init(grid: PackedInt32Array, dimensions: Rect2i) -> void:
	_grid = grid
	_grid_dimensions = Rect2i(Vector2.ZERO, dimensions.size)
	_offset = dimensions.position

## ---- Private Methods ----
func _coords_to_idx(coords: Vector2i) -> int: return coords.y * _grid_dimensions.size.x + coords.x
func _get_tile_value(grid_position: Vector2i) -> int: return _grid[grid_position.y * _grid_dimensions.size.x + grid_position.x]
func _generate_new_entity_id(team_id: int) -> int:
	_entity_id_counter += 1
	if _entity_id_counter >= GridConfig.MAX_ENTITY_IDS:
		printerr("TileGrid:: entity ID's out of bounds")
		return -1
	return (_entity_id_counter << (GridConfig.TileType.BITS + GridConfig.TILE_COST_BITS)) | team_id
func generate_new_team_id() -> int:
	_team_id_counter += 1
	if _team_id_counter >= GridConfig.MAX_TEAM_IDS:
		printerr("TileGrid:: team ID's out of bounds")
		return -1
	return _team_id_counter << (GridConfig.ENTITY_ID_BITS + GridConfig.TileType.BITS + GridConfig.TILE_COST_BITS)

## ---- Entity Movement ----
func place_entity_in_grid(team_id: int, grid_position: Vector2i) -> int:
	var id: int = _generate_new_entity_id(team_id)
	_entity_positions[id] = grid_position
	_grid[_coords_to_idx(grid_position)] |= id
	return id
func remove_entity_from_grid(entity_id: int) -> void:
	_grid[_coords_to_idx(_entity_positions[entity_id])] ^= entity_id
	_entity_positions.erase(entity_id)
func move_entity_in_grid(entity_id: int, end_position: Vector2i) -> void:
	_grid[_coords_to_idx(_entity_positions[entity_id])] ^= entity_id ## - entity_id
	_grid[_coords_to_idx(end_position)] |= entity_id ## + entity_id
	_entity_positions[entity_id] = end_position

func set_tile_type(grid_position: Vector2i, type: int) -> void:
	var tile_value: int = _get_tile_value(grid_position)
	tile_value &= ~GridConfig.TYPE_MASK
	_grid[_coords_to_idx(grid_position)] = tile_value | type
func set_tile_cost(grid_position: Vector2i, cost: int) -> void:
	var tile_value: int = _get_tile_value(grid_position)
	tile_value &= ~GridConfig.COST_MASK
	_grid[_coords_to_idx(grid_position)] = tile_value | (cost << GridConfig.TileType.BITS)

## ---- Getters ----
func is_in_bounds(grid_position: Vector2i) -> bool: return _grid_dimensions.has_point(grid_position)
func get_tile_cost(grid_position: Vector2i) -> int:
	var tile_cost: int = _get_tile_value(grid_position) & GridConfig.COST_MASK
	return tile_cost >> GridConfig.TileType.BITS
func get_grid_position(id: int) -> Vector2i: return _entity_positions[id]
func grid_to_global(grid_position: Vector2i) -> Vector2: return (grid_position + _offset) * GridConfig.TILE_SIZE + Vector2(GridConfig.TILE_SIZE, GridConfig.TILE_SIZE)/2
func get_entity_on_tile(grid_position: Vector2i) -> int: return _get_tile_value(grid_position) & GridConfig.ENTITY_ID_MASK
func get_entities_on_tiles(tiles: PackedVector2Array, team_exceptions: PackedInt32Array = []) -> PackedInt32Array:
	var entities: PackedInt32Array = []
	for tile: Vector2 in tiles:
		var tile_value: int = _get_tile_value(tile) & GridConfig.ENTITY_ID_MASK
		if tile_value:
			if tile_value & GridConfig.TEAM_ID_MASK in team_exceptions:
				continue
			entities.append(tile_value)
	return entities

## BFSearch with filters
func get_reachable_tiles(origin: Vector2i, depth: int, filter: TileFilter, minimum_range: int = 0) -> TilePath:
	
	var pathing: Dictionary[int, int] = {_coords_to_idx(origin): -1} ## Stores pathfinding information
	var reachable: PackedVector2Array ## List of reachable tiles
	var visited: Dictionary[Vector2i, int] = {origin: depth} ## Dictionary of visited tiles storing the moves left from this tile onwards
	var queue: Array[Vector2i] = [origin] ## Queue for BFS
	
	var cost_factor: int = filter.handle & TileFilter.TILE_COST
	
	while queue.size() > 0:
		var pos: Vector2i = queue.pop_front() as Vector2i
		var tile_value: int = _grid[pos.y * _grid_dimensions.size.x + pos.x]
		var moves_left: int = visited[pos]
		
		if _check_tile_flags(filter.post, pos, origin, tile_value) and depth - moves_left >= minimum_range:
			reachable.append(pos)
		
		if filter.handle & TileFilter.STOPS and tile_value & GridConfig.TileType.STOPS:
			continue
		
		## Explore neighbors
		for dir: Vector2i in GridConfig.ADJACENT_TILE_DIRECTIONS:
			var neighbor: Vector2i = pos + dir
			
			if not _grid_dimensions.has_point(neighbor):
				continue
			
			var neighbor_value: int = _grid[neighbor.y * _grid_dimensions.size.x + neighbor.x]
			var neighbor_moves_left: int = moves_left - 1*(1-cost_factor)+cost_factor*((neighbor_value & GridConfig.COST_MASK) >> GridConfig.TileType.BITS)
			
			## Check if in bounds and not yet visited with less moves
			if visited.get(neighbor, 0) >= neighbor_moves_left or neighbor_moves_left < 0:
				continue
			
			visited[neighbor] = neighbor_moves_left # Mark neighbor as visited
			
			## Check filters
			if _check_tile_flags(filter.stop, neighbor, origin, neighbor_value):
				pathing[neighbor.y * _grid_dimensions.size.x + neighbor.x] = pos.y * _grid_dimensions.size.x + pos.x
				queue.append(neighbor)
	
	return TilePath.new(reachable, pathing, _grid_dimensions.size.x)

func generate_flow_field(origin: Vector2i, filter: TileFilter = TileFilter.new()) -> FlowField:
	var visited: Dictionary[Vector2i, int] = {origin: 0} ## Dictionary of visited tiles storing the moves left from this tile onwards
	var queue: Array[Vector2i] = [origin] ## Queue for BFS
	
	var cost_field: PackedByteArray
	cost_field.resize(_grid_dimensions.size.x * _grid_dimensions.size.y)
	cost_field.fill(FlowField.MAX_COST)
	
	while queue.size() > 0:
		var pos: Vector2i = queue.pop_front() as Vector2i
		var tile_value: int = _grid[pos.y * _grid_dimensions.size.x + pos.x]
		var cost: int = visited[pos]
		
		cost_field[pos.y * _grid_dimensions.size.x + pos.x] = cost
		
		## Explore neighbors
		for dir: Vector2i in GridConfig.ADJACENT_TILE_DIRECTIONS:
			var neighbor: Vector2i = pos + dir
			
			if not _grid_dimensions.has_point(neighbor):
				continue
			
			var neighbor_value: int = _grid[neighbor.y * _grid_dimensions.size.x + neighbor.x]
			var neighbor_cost: int = cost + ((neighbor_value & GridConfig.COST_MASK) >> GridConfig.TileType.BITS)
			
			## Check if in bounds and not yet visited with less moves
			if visited.get(neighbor, FlowField.MAX_COST) <= neighbor_cost or neighbor_cost >= FlowField.MAX_COST:
				continue
			
			visited[neighbor] = neighbor_cost # Mark neighbor as visited
			
			## Check filters
			if _check_tile_flags(filter.stop, neighbor, origin, neighbor_value):
				queue.append(neighbor)
	
	return FlowField.new(cost_field, _grid_dimensions.size)

## DDA-Algorithm fast grid-based raycast
func is_tile_visible(origin_position: Vector2, target_position: Vector2i) -> bool:
	const MAX_RAY_STEPS: int = 100
	var direction: Vector2 = origin_position.direction_to(target_position)
	var unit_step_size: Vector2 = Vector2(
		sqrt(1 + pow(direction.y / direction.x, 2)),
		sqrt(1 + pow(direction.x / direction.y, 2))
	)
	
	var step: Vector2i = direction.sign()
	var current_cell: Vector2i = origin_position
	var ray_step: Vector2 = Vector2(0.5, 0.5) * unit_step_size
	var iterations: int = 0
	
	while iterations <= MAX_RAY_STEPS:
		if ray_step.x == ray_step.y:
			current_cell += step
			ray_step += unit_step_size
			
		elif ray_step.x < ray_step.y:
			current_cell.x += step.x
			ray_step.x += unit_step_size.x
		else:
			current_cell.y += step.y
			ray_step.y += unit_step_size.y
		
		
		 ## Change order with if-statement below if you want to exclude the target_position in case it BLOCK_SIGHT
		if current_cell == target_position:
			return true
		
		if _get_tile_value(current_cell) & GridConfig.TileType.BLOCKS_SIGHT:
			return false
		
		iterations += 1
	push_warning("Grid:: DDA: Iterations > ", MAX_RAY_STEPS)
	return false

enum Filter {
	BLOCKED				= 0b00001,
	OUT_OF_SIGHT		= 0b00010,
	TRANSIT				= 0b00100,
	TEAM_OCCUPIED		= 0b01000,
	OPPONENT_OCCUPIED	= 0b10000,
}
var _flag_dict: Dictionary[Filter, Callable] = {
	Filter.BLOCKED: is_tile_blocked,
	Filter.OUT_OF_SIGHT: is_tile_out_of_sight,
	Filter.TRANSIT: is_tile_transit,
	Filter.TEAM_OCCUPIED: is_tile_occupied_by_team,
	Filter.OPPONENT_OCCUPIED: is_tile_occupied_by_opponent
}

## If true -> passed all checks
func _check_tile_flags(flags: int, tile: Vector2i, origin: Vector2i, tile_value: int) -> bool:
	while flags:
		# --- FIND THE LOWEST SET BIT (LSB) VALUE ---
		# This operation isolates the value of the LSB (e.g., 1, 2, 4, 8, etc.)
		if _flag_dict[flags & -flags].call(tile, origin, tile_value):
			return false

		# --- CLEAR THE LSB ---
		# This operation unsets the bit that was just processed.
		flags = flags & (flags - 1)
	return true

func is_tile_blocked(_tile: Vector2i, _origin: Vector2i, tile_value: int) -> bool:
	return tile_value & GridConfig.TileType.BLOCKED
func is_tile_out_of_sight(tile: Vector2i, entity_position: Vector2i, _tile_value: int) -> bool:
	return not is_tile_visible(entity_position, tile)
func is_tile_transit(_tile: Vector2i, _origin: Vector2i, tile_value: int) -> bool:
	return tile_value & GridConfig.TileType.TRANSIT
func is_tile_stopping(_tile: Vector2i, _origin: Vector2i, tile_value: int) -> bool:
	return tile_value & GridConfig.TileType.STOPS
func is_tile_occupied_by_team(_tile: Vector2i, origin: Vector2i, tile_value: int) -> bool:
	return (tile_value & GridConfig.TEAM_ID_MASK) == (_get_tile_value(origin) & GridConfig.TEAM_ID_MASK)
func is_tile_occupied_by_opponent(_tile: Vector2i, origin: Vector2i, tile_value: int) -> bool:
	return (tile_value & GridConfig.TEAM_ID_MASK) != (_get_tile_value(origin) & GridConfig.TEAM_ID_MASK)
