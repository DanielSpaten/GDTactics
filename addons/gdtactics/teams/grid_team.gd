@abstract
class_name GridTeam extends Node2D

## ---- Public Vars ----
var team_id: int
var entities: Array[GridEntity]
## ---- Private Vars ----
var _grid_gui: GridGUI
## ---- Signals ----
signal eliminated(grid_team: GridTeam)
signal turn_ended()

## ---- Public Methods ----
func init(grid_gui: GridGUI) -> void:
	_grid_gui = grid_gui
	team_id = _grid_gui.grid.generate_new_team_id()
	_grid_gui.teams[team_id] = self

func register_entity(entity: GridEntity, grid_position: Vector2i) -> void:
	if not is_ancestor_of(entity):
		if entity.is_inside_tree(): entity.reparent(self)
		else: add_child(entity)
	entities.append(entity)
	entity.died.connect(_entity_died.bind(entity))
	entity.grid_gui = _grid_gui
	entity.id = _grid_gui.grid.place_entity_in_grid(team_id, grid_position)
	_grid_gui.entities[entity.id] = entity
	
@abstract
func start_turn() -> void

## ---- Private Methods ----
func _entity_died(entity: GridEntity) -> void:
	entities.erase(entity)
	if entities.is_empty():
		eliminated.emit(self)
