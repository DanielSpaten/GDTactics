@abstract
class_name Action extends Resource

## ---- Signals ----
signal finished

## ---- Public Methods ----
func get_action_data(grid: Grid, entity: GridEntity) -> ActionData:
	return ActionData.new(entity, self, _calculate_data(grid, entity))

## ---- Abstract Methods ----
@abstract
func on_preview_hover(grid_gui: GridGUI, action_data: ActionData) -> void

@abstract
func on_preview_unhover(grid_gui: GridGUI, action_data: ActionData) -> void

@abstract
func selection(grid_gui: GridGUI, action_data: ActionData) -> void

## ---- Private Methods ----
@abstract
@warning_ignore("untyped_declaration")
func _execute(action_data: ActionData, data) -> void


@abstract
@warning_ignore("untyped_declaration")
func _on_selection_hover(hover) -> void

@abstract
@warning_ignore("untyped_declaration")
func _on_selection_unhover(unhover) -> void

@abstract
func _calculate_data(grid: Grid, entity: GridEntity) -> Variant
