class_name MoveRangeAction extends MoveAction

## ---- Export Vars ----
@export_range(1, 100, 1) var move_range: int = 3
@export_range(0, 100, 1) var minimum_range: int = 1
@export var filter: TileFilter


## ---- Public Methods ----
func on_preview_hover(grid_gui: GridGUI, action_data: ActionData) -> void:
	grid_gui.activate_tiles(
		"move_preview", 
		action_data.data as PackedVector2Array, 
		false,
		{
			"Type": GridTile.WALK, 
			"Start": action_data.actor.get_grid_position()
		}
	)

func on_preview_unhover(grid_gui: GridGUI, _action_data: ActionData) -> void:
	grid_gui.clear_tiles("move_preview")


func selection(grid_gui: GridGUI, action_data: ActionData) -> void:
	var tile: GridTile = await grid_gui.select_tile(
		action_data.data as PackedVector2Array,
		{"Type": GridTile.WALK, "Start": action_data.actor.get_grid_position()},
		_on_selection_hover,
		_on_selection_unhover
	)
	if tile:
		_execute(action_data, tile)
	else:
		return # TODO Cancel Action 


## ---- Private Methods ----
func _execute(action_data: ActionData, tile: GridTile) -> void:
	#var path: PackedVector2Array = combat_hub.grid.get_path_to_tile(
	#	_selected_entity.grid_position,
	#	selected_tile.grid_position
	#)
	## display path
	#var grid_path: Array[Vector2i]
	#for tile: Vector2 in path:
	#	grid_path.append(team.combat_grid.global_to_grid(tile))
	#tile_container.activate_tiles("path", grid_path, {"Type": Tile.MOVE, "OriginPosition": selected_entity.grid_position, "no_collision": "highlight"})
	action_data.actor.execute_move(tile.grid_position, move_type)
	#team.combat_grid.move_entity_in_grid(_selected_entity.id, _selected_entity.grid_position, selected_tile.grid_position)
	
	await action_data.actor.action_finished
	finished.emit()
	#tile_container.clear_tiles("path")


func _on_selection_hover(tile: GridTile) -> void:
	tile.highlight("Walk")
func _on_selection_unhover(tile: GridTile) -> void:
	tile.unhighlight()

func _calculate_data(battle_grid: Grid, entity: GridEntity) -> TilePath:
	return battle_grid.get_reachable_tiles(entity.get_grid_position(), move_range, filter, minimum_range)
