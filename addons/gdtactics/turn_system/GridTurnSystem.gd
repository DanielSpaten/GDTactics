@abstract
class_name GridTurnSystem extends Resource

## ---- Export Vars ----
@export var encounter_end_conditions: Resource # TODO

@abstract
func start_game(teams: Array[GridTeam]) -> void
