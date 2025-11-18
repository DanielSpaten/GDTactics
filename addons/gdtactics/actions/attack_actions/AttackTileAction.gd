class_name AttackTileAction extends AttackAction

## ---- Export Vars ----
@export_range(1, 100, 1) var attack_range: int = 1
@export_range(0, 100, 1) var minimum_range: int = 1
@export_range(1, 10, 1) var num_targets: int = 1
@export var tile_shape: TileShape

## ---- Public Methods ----
func on_preview_hover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	for tile: Vector2i in action_data.data:
		grid_gui.activate_tiles(
			"preview_tiles",
			[tile],
			false,
			{"Type": GridTile.ATTACK_TILE, "shape": action_data.data[tile]["shape"]}
		)

func on_preview_unhover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.unhighlight()
	grid_gui.clear_tiles("preview_tiles")


func selection(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	for tile: Vector2i in (action_data.data as Dictionary[Vector2i, Dictionary]).keys() as Array[Vector2i]:
		grid_gui.activate_tiles(
			"tiles", 
			[tile], 
			true,
			{"Type": GridTile.ATTACK_TILE, "shape": action_data.data[tile]["shape"] as Array})
	
	grid_gui.grid_interactor.start_observing(
		GridInteractor.TILES, 
		_on_selection_hover.bind(action_data),
		_on_selection_unhover.bind(action_data)
	)
	
	var tile: GridTile = await grid_gui.grid_interactor.selected
	
	## Unhighlight
	grid_gui.clear_tiles("tiles")
	action_data.actor.highlight()
	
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
	var tiles: PackedVector2Array = grid.get_reachable_tiles(entity.get_grid_position(), attack_range, filter).tiles
	
	for tile: Vector2i in tiles:
		var shape: PackedVector2Array = []
		for shape_tile: Vector2i in tile_shape.shape:
			var new_tile: Vector2i = tile + shape_tile
			if grid.is_in_bounds(new_tile): # TODO tile_filter
				shape.append(new_tile)
		data[tile] = {
			"shape": shape,
			"targets": grid.get_entities_on_tiles(shape + PackedVector2Array([tile]), [entity.id & GridConfig.TEAM_ID_MASK])
		}
	return data
