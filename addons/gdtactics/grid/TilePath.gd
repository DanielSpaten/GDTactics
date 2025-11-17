class_name TilePath extends RefCounted

## ---- Public Vars ----
var tiles: PackedVector2Array
## ---- Private Vars ----
## Path-Dictionary, entries are stored as indices
var _path_data: Dictionary[int, int]
var _width: int

## ---- Built-in Methods ----
func _init(reachable_tiles: PackedVector2Array, path_data: Dictionary[int, int] = {}, width: int = 0) -> void:
	tiles = reachable_tiles
	_path_data = path_data
	_width = width

## ---- Public Methods ----
func get_path_to(tile: Vector2i) -> PackedVector2Array:
	var path: PackedVector2Array
	var precedent: int = tile.y * _width + tile.x
	
	if not _path_data.has(precedent):
		return []
	
	while precedent != -1:
		path.append(Vector2(precedent % _width, precedent / _width))
		precedent = _path_data[precedent]
	
	path.reverse()
	return path
