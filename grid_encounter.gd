class_name GridEncounter extends Node2D

## ---- Export Vars ----
@export var turn_system: GridTurnSystem

## ---- Public Vars ----
var grid_gui: GridGUI

func start_encounter() -> void:
	turn_system.start_game(grid_gui.teams.values())
