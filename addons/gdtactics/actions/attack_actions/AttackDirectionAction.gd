class_name AttackDirectionAction extends AttackAction

## ---- Export Vars ----
@export var tile_shape: TileShape

## ---- Public Methods ----
func on_preview_hover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	for direction: Vector2i in action_data.data:
		grid_gui.activate_tiles(
			"direction",
			[direction],
			false,
			{"Type": GridTile.ATTACK_DIRECTION, "Shape": action_data.data[direction]["tiles"], "Direction": direction - action_data.actor.get_grid_position()}
		)

func on_preview_unhover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	grid_gui.clear_tiles("direction")

func selection(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	for direction: Vector2i in action_data.data:
		grid_gui.activate_tiles(
			"direction",
			[direction],
			true,
			{"Type": GridTile.ATTACK_DIRECTION, "shape": action_data.data[direction]["tiles"], "direction": direction - action_data.actor.get_grid_position()}
		)
	
	grid_gui.grid_interactor.start_observing(
		GridInteractor.TILES,
		_on_selection_hover.bind(action_data),
		_on_selection_unhover.bind(action_data)
	)
	
	var direction: GridTile = await grid_gui.grid_interactor.selected
	
	action_data.actor.unhighlight()
	grid_gui.clear_tiles("direction")
	
	if direction:
		_execute(action_data, direction)
	else:
		return # TODO


## ---- Private Methods ----
func _execute(action_data: ActionData, tile: GridTile) -> void:
	action_data.actor.execute_attack(self,
		action_data.data[tile.grid_position]["targets"] as Array[GridEntity], 
	)
	
	await action_data.actor.action_finished 
	finished.emit()


func _on_selection_hover(tile: GridTile, action_data: ActionData = null) -> void:
	tile.highlight()
	action_data.actor.grid_gui.activate_tiles(
		"directional_tiles",
		tile.data["shape"] as Array,
		false,
		{"Type": GridTile.ATTACK}
	)
	for target: GridEntity in action_data.data[tile.grid_position]["targets"]:
		target.highlight()

func _on_selection_unhover(tile: GridTile, action_data: ActionData = null) -> void:
	tile.unhighlight()
	action_data.actor.grid_gui.clear_tiles("directional_tiles")
	for target: GridEntity in action_data.data[tile.grid_position]["targets"]:
		target.unhighlight()

## Calculates Data of Action in current battle_grid state
func _calculate_data(grid: Grid, entity: GridEntity) -> Dictionary[Vector2i, Dictionary]:
	var data: Dictionary[Vector2i, Dictionary]
	var grid_position: Vector2i = entity.get_grid_position()
	
	for direction: Array[Vector2i] in tile_shape.tile_shapes:
		
		var attack_dir: Vector2i = direction[0] + grid_position
		var shape: Array = direction.duplicate()
		var new_shape: Array[Vector2i] = []
		
		for i: int in shape.size():
			shape[i] += grid_position
			if grid.is_in_bounds(shape[i] as Vector2i): # TODO filter blocked?
				new_shape.append(shape[i])
		
		if not new_shape.is_empty():
			var targets: Array[GridEntity] = grid.get_entities_on_tiles(new_shape, [entity.id & GridConfig.TEAM_ID_MASK])  # TODO friendly_fire?
			#if targets.is_empty(): # TODO allow empty targets?
			#	continue
			new_shape.erase(attack_dir)
			data[attack_dir] = {
				"tiles": new_shape,
				"targets": targets
			}
	return data
