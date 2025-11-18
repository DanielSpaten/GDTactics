class_name GridGUI extends Node2D

var grid_interactor: GridInteractor
var grid: Grid
var teams: Dictionary[int, GridTeam]
var entities: Dictionary[int, GridEntity]

## ---- Private Vars ----
var _tile_container: Array[GridTile]
var _active_tiles: Dictionary[String, Array]
var _size: Vector2i

## ---- Public Methods ----
func get_entities_by_id(ids: PackedInt32Array) -> Array[GridEntity]:
	var entity_array: Array[GridEntity]
	for id: int in ids:
		entity_array.append(entities[id])
	return entity_array

func activate_tiles(key: String, tiles: Array, collidable: bool, custom_data: Dictionary[String, Variant]) -> void:
	_active_tiles.get_or_add(key, [] as Array[GridTile])
	for tile_coords: Vector2i in tiles as Array[Vector2i]:
		var tile: GridTile = _tile_container[tile_coords.y * _size.x + tile_coords.x]
		tile.process_mode = Node.PROCESS_MODE_INHERIT
		tile.activate(custom_data["Type"] as int, collidable, custom_data)
		_active_tiles[key].append(tile)

func clear_tiles(key: String) -> void:
	if not _active_tiles.has(key):
		print_debug("Trying to clear tiles which are not activated")
		return
	for tile: GridTile in _active_tiles[key] as Array[GridTile]:
		tile.deactivate()
	_active_tiles.erase(key)

func get_tile(grid_position: Vector2i) -> GridTile:
	if grid_position.mini(0) != Vector2i.ZERO or grid_position.max(_size-Vector2i.ONE) != _size-Vector2i.ONE:
		return null
	return _tile_container[grid_position.y * _size.x + grid_position.x]


func select_tile(tiles: PackedVector2Array, tile_data: Dictionary[String, Variant], custom_hover: Callable = Callable(), custom_unhover: Callable = Callable()) -> GridTile:
	activate_tiles(
		"TILE_SELECTION",
		tiles,
		true,
		tile_data
	)
	if custom_hover.is_null() or custom_unhover.is_null():
		grid_interactor.start_observing(GridInteractor.TILES)
	else:
		grid_interactor.start_observing(GridInteractor.TILES, custom_hover, custom_unhover)
	var tile: GridTile = await grid_interactor.selected
	clear_tiles("TILE_SELECTION")
	return tile

func select_entity_custom(custom_entities: Array[GridEntity], custom_hover: Callable = Callable(), custom_unhover: Callable = Callable()) -> GridEntity:
	for entity: GridEntity in custom_entities:
		entity.collision_layer |= GridInteractor.CUSTOM
	
	if custom_hover.is_null() or custom_unhover.is_null():
		grid_interactor.start_observing(GridInteractor.CUSTOM)
	else:
		grid_interactor.start_observing(GridInteractor.CUSTOM, custom_hover, custom_unhover)
	
	for entity: GridEntity in custom_entities:
		entity.collision_layer ^= GridInteractor.CUSTOM
	
	var entity: GridEntity = await grid_interactor.selected
	return entity

func select_entity(custom_hover: Callable = Callable(), custom_unhover: Callable = Callable()) -> GridEntity:
	if custom_hover.is_null() or custom_unhover.is_null():
		grid_interactor.start_observing(GridInteractor.ENTITIES)
	else:
		grid_interactor.start_observing(GridInteractor.ENTITIES, custom_hover, custom_unhover)
	var entity: GridEntity = await grid_interactor.selected
	return entity
