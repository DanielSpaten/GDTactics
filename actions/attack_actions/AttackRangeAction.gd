class_name AttackRangeAction extends AttackAction

## ---- Export Vars ----
@export_range(1, 20, 1) var attack_range: int = 1
@export_range(0, 20, 1) var minium_range: int = 1
@export var num_targets: int = 1 ## TODO handle multiple targets



## ---- Public Methods ----
func on_hover(grid_gui: GridGUI, action_data: ActionData) -> void:
	#action_data.actor.highlight(DataBus.PICO_RED)
	grid_gui.activate_tiles(
		"targets", 
		action_data.data["Tiles"] as Array, 
		false,
		{"Type": GridTile.ATTACK}
	)

func on_unhover(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	grid_gui.clear_tiles("targets")


func selection(mouse_selector, action_data: ActionData) -> void:
	#action_data.actor.highlight(DataBus.PICO_BLUE)
	action_data.actor.battle_hub.grid_gui.activate_tiles(
		"attack", 
		action_data.data as PackedVector2Array,
		true,
		{"Type": GridTile.ATTACK}
		
	)
	for entity: GridEntity in action_data.data["Targets"]:
		entity.collision_layer |= MouseSelector2D.CUSTOM
		
	mouse_selector.start_observing(
		MouseSelector2D.CUSTOM, 
		_on_selection_hover, 
		_on_selection_unhover
	)
	
	var target: GridEntity = await mouse_selector.selected
	
	## Unhighlight
	action_data.actor.battle_hub.grid_gui.clear_tiles("attack")
	action_data.actor.highlight()
	for entity: GridEntity in action_data.data["Targets"]:
		entity.collision_layer ^= MouseSelector2D.CUSTOM
	
	if target:
		_execute(action_data, target)
	else:
		mouse_selector.stop_observing()
		return # TODO 


## ---- Private Methods ----
func _execute(action_data: ActionData, target: GridEntity) -> void:
	#var path: PackedVector2Array = combat_hub.grid.get_path_to_tile(
	#	_selected_entity.grid_position,
	#	selected_tile.grid_position
	#)
	## display path
	#var grid_path: Array[Vector2i]
	#for tile: Vector2 in path:
	#	grid_path.append(team.combat_grid.global_to_grid(tile))
	#tile_container.activate_tiles("path", grid_path, {"Type": Tile.MOVE, "OriginPosition": selected_entity.grid_position, "no_collision": "highlight"})
	action_data.actor.execute_attack(self, [target])
	#team.combat_grid.move_entity_in_grid(_selected_entity.id, _selected_entity.grid_position, selected_tile.grid_position)
	
	await action_data.actor.action_finished
	#tile_container.clear_tiles("path")
	finished.emit()


func _on_selection_hover(entity: GridEntity) -> void:
	#entity.highlight(DataBus.PICO_RED)
	pass
func _on_selection_unhover(entity: GridEntity) -> void:
	entity.highlight()

func _calculate_data(battle_grid: Grid, entity: GridEntity) -> Dictionary[String, Variant]:
	var tiles: PackedVector2Array = battle_grid.get_reachable_tiles(entity.get_grid_position(), attack_range, filter, minium_range)
	return {"Tiles": tiles, "Targets": battle_grid.get_entities_on_tiles(tiles)}
