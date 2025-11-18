class_name AttackShapeAction extends AttackAction

## ---- Export Vars ----
@export var tiles_shape: TileShape
@export var attack_shape: TileShape
@export_range(1, 10, 1) var num_targets: int = 1

## ---- Public Methods ----
func on_preview_hover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	grid_gui.activate_tiles(
		"preview_tiles",
		action_data.data["tiles"] as PackedVector2Array,
		false,
		{"Type": GridTile.ATTACK_TILE}
	)

func on_preview_unhover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.unhighlight()
	grid_gui.clear_tiles("preview_tiles")

func selection(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	
	var tile: GridTile = await grid_gui.select_tile(
		action_data.data["tiles"] as PackedVector2Array,
		{"Type": GridTile.ATTACK_TILE},
		_on_selection_hover.bind(action_data),
		_on_selection_unhover.bind(action_data),
	)
	
	## Unhighlight
	grid_gui.clear_tiles("tiles")
	action_data.actor.unhighlight()
	
	if tile:
		_execute(action_data, tile)
	else:
		return # TODO 


## ---- Private Methods ----
func _execute(action_data: ActionData, tile: GridTile) -> void:
	action_data.actor.execute_attack(
		self,
		action_data.data[tile.grid_position]["targets"] as Array[GridEntity], 
	)
	await action_data.actor.action_finished 
	finished.emit()


func _on_selection_hover(tile: GridTile, action_data: ActionData = null) -> void:
	tile.highlight("AttackTile")
	action_data.actor.grid_gui.activate_tiles(
		"attack_shape",
		tile.data["Shape"] as Array,
		false,
		{"Type": GridTile.ATTACK_TILE}
	)
	for target: GridEntity in action_data.data[tile.grid_position]["targets"]:
		target.highlight()

func _on_selection_unhover(tile: GridTile, action_data: ActionData = null) -> void:
	tile.unhighlight()
	action_data.actor.grid_gui.clear_tiles("attack_shape")
	for target: GridEntity in action_data.data[tile.grid_position]["Targets"]:
		target.highlight()

func _calculate_data(grid: Grid, entity: GridEntity) -> Dictionary[Vector2i, Dictionary]:
	var data: Dictionary[Vector2i, Dictionary]
	
	for tile: Vector2i in tiles_shape.shape:
		var shape: PackedVector2Array = []
		for shape_tile: Vector2i in attack_shape.shape:
			var new_tile: Vector2i = tile + shape_tile
			if grid.is_in_bounds(new_tile): # TODO tile_filter
				shape.append(new_tile)
		data[tile] = {
			"shape": shape,
			"targets": grid.get_entities_on_tiles(shape + PackedVector2Array([tile]), [entity.id & GridConfig.TEAM_ID_MASK])
		}
	return data
