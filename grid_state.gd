class_name GridState extends Node2D

## ---- Public Vars ----
var grid: Grid
var teams: Dictionary[int, GridTeam]
var entities: Dictionary[int, GridEntity]

## ---- Public Methods ----
func get_entities_by_id(ids: PackedInt32Array) -> Array[GridEntity]:
	var entity_array: Array[GridEntity]
	for id: int in ids:
		entity_array.append(entities[id])
	
	return entity_array
