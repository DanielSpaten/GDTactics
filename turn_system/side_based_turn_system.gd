extends Node

## ---- Constants ----

## ---- Export Vars ----
@export var encounter_end_conditions: Resource
## ---- Public Vars ----
var teams: Array[GridTeam]
## ---- Private Vars ----
var _rounds: int = 0
var _current_team: int = 0

## ---- Onready Vars ----

## ---- Signals ----
signal new_round(round_number: int)

## ---- Public Methods ----
func start_round() -> void:
	_current_team = -1
	next_turn()

func next_turn() -> void:
	_current_team += 1
	if _current_team >= teams.size():
		_rounds += 1
		new_round.emit(_rounds)
	teams[_current_team].turn_ended.connect(next_turn, ConnectFlags.CONNECT_ONE_SHOT | ConnectFlags.CONNECT_DEFERRED)
	teams[_current_team].start_turn()

## ---- Private Methods ----
func _on_team_eliminated(team: GridTeam) -> void:
	teams.erase(team)
	## TODO encounter_end_conditions
	
