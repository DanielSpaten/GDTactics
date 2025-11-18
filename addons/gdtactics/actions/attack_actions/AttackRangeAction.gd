class_name AttackRangeAction extends AttackAction

## ---- Export Vars ----
@export_range(1, 100, 1) var attack_range: int = 1
@export_range(0, 100, 1) var minium_range: int = 1
@export_range(1, 10, 1) var num_targets: int = 1 ## TODO handle multiple targets

## ---- Public Methods ----
func on_preview_hover(grid_gui: GridGUI, action_data: ActionData) -> void:
	grid_gui.activate_tiles(
		"targets", 
		action_data.data["tiles"] as PackedVector2Array, 
		false,
		{"Type": GridTile.ATTACK}
	)

func on_preview_unhover(grid_gui: GridGUI, _action_data: ActionData) -> void:
	grid_gui.clear_tiles("targets")


func selection(grid_gui: GridGUI, action_data: ActionData) -> void:
	action_data.actor.highlight()
	grid_gui.activate_tiles(
		"attack", 
		action_data.data["tiles"] as PackedVector2Array,
		false,
		{"Type": GridTile.ATTACK}
	)
	
	var entities: Array[GridEntity] = grid_gui.get_entities_by_id(action_data.data["targets"] as PackedInt32Array)
	
	var target: GridEntity = await grid_gui.select_entity_custom(
		entities,
		_on_selection_hover,
		_on_selection_unhover
	)
	
	## Unhighlight
	grid_gui.clear_tiles("attack")
	action_data.actor.highlight()
	
	if target:
		_execute(action_data, target)
	else:
		return # TODO 


## ---- Private Methods ----
func _execute(action_data: ActionData, target: GridEntity) -> void:
	action_data.actor.execute_attack(self, [target])
	await action_data.actor.action_finished
	finished.emit()


func _on_selection_hover(entity: GridEntity) -> void:
	entity.highlight()
func _on_selection_unhover(entity: GridEntity) -> void:
	entity.unhighlight()

func _calculate_data(grid: Grid, entity: GridEntity) -> Dictionary[String, Variant]:
	var tile_path: TilePath = grid.get_reachable_tiles(entity.get_grid_position(), attack_range, filter, minium_range)
	return {"tiles": tile_path.tiles, "targets": grid.get_entities_on_tiles(tile_path.tiles)}
