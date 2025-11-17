class_name FlowField extends RefCounted

## ---- Constants ----
const MAX_COST: int = 0b11111111

## ---- Private Variables ----
var _cost_field: PackedByteArray
var _size: Vector2i

## ---- Built-In Methods ----
func _init(field: PackedByteArray, size: Vector2i) -> void:
	_size = size
	_cost_field = field

## ---- Public Methods ----
func get_cost(coords: Vector2i) -> int:
	return _cost_field[coords.x + coords.y * _size.x]

func get_closest_tiles_to_distance(tiles: PackedVector2Array, distance: int = 1) -> Array[Vector2i]:
	var closest_tiles: Array[Vector2i]
	var furthest_distance: int = MAX_COST
	for tile: Vector2i in tiles:
		var dist: int = absi(get_cost(tile) - distance)
		if dist < furthest_distance:
			furthest_distance = dist
			closest_tiles = [tile]
		elif dist == furthest_distance:
			closest_tiles.append(tile)
	return closest_tiles


## Debug
func debug_print() -> void:
	for y: int in _size.y:
		var row: String = ""
		for x: int in _size.x:
			row += String(str(_cost_field[x + y * _size.x])).lpad(7)
		print(row)
