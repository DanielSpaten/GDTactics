class_name SideBasedTurnSystem extends GridTurnSystem

## ---- Private Vars ----
var turn_queue: Array[GridTeam]

## ---- Public Methods ----
func start_game(teams: Array[GridTeam]) -> void:
	for team: GridTeam in teams:
		team.eliminated.connect(_on_team_eliminated)
	
	turn_queue = teams
	while turn_queue.size() > 0:
		var current_actor: GridTeam = turn_queue.pop_front()
		current_actor.start_turn()
		await current_actor.turn_ended
		turn_queue.append(current_actor)

## ---- Private Methods ----
func _on_team_eliminated(team: GridTeam) -> void:
	turn_queue.erase(team)
	## TODO encounter_end_conditions
	
