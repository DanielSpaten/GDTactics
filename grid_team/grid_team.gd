@abstract
class_name GridTeam extends Node2D

## ---- Export Vars ----
@export var team_behaviour: GridTeamBehaviour

## ---- Public Vars ----
var team_id: int
var entities: Array[GridEntity]
## ---- Onready Vars ----
@onready var grid_gui: GridGUI = get_parent() as GridGUI
## ---- Signals ----
signal eliminated(grid_team: GridTeam)
signal turn_ended()

## ---- Public Methods ----
func register_entity(entity: GridEntity, grid_position: Vector2i) -> void:
	entities.append(entity)
	entity.died.connect(_entity_died.bind(entity))
	entity.grid_gui = grid_gui
	entity.id = grid_gui.grid.place_entity_in_grid(team_id, grid_position)
	
@abstract
func start_turn() -> void

## ---- Private Methods ----
func _entity_died(entity: GridEntity) -> void:
	entities.erase(entity)
	if entities.is_empty():
		eliminated.emit(self)
