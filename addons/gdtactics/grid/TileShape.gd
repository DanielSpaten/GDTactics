@tool
class_name TileShape extends Resource

enum {
	RIGHT,
	TOP,
	LEFT,
	BOTTOM,
}
@export var shape: Array[Vector2i] = [Vector2i.RIGHT]:
	set(value):
		shape = value
		_generate_tile_shapes()
@export_enum("Non-Directional:0", "4-Directional:4", "8-Directional:8") var directions: int = 4:
	set(value):
		directions = value
		_generate_tile_shapes()

@export_storage var tile_shapes: Array[Array]

func _generate_tile_shapes() -> void:
	tile_shapes.clear()
	if directions == 0:
		return
	for i: int in directions:
		tile_shapes.append([])
	
	for coord: Vector2i in shape:
		var x: int = coord.x
		var y: int = coord.y
		
		# Cardinal directions
		tile_shapes[0].append(Vector2i(x, y))
		tile_shapes[1].append(Vector2i(-y, x))
		tile_shapes[2].append(Vector2i(-x, -y))
		tile_shapes[3].append(Vector2i(y, -x))

		# Intercardinal directions
		if directions == 8:
			tile_shapes[4].append(Vector2i(x - y, x + y))
			tile_shapes[5].append(Vector2i(-x - y, x - y))
			tile_shapes[6].append(Vector2i(-x + y, -x - y))
			tile_shapes[7].append(Vector2i(x + y, -x + y))
