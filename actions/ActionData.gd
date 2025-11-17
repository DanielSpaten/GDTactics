class_name ActionData extends RefCounted

## ---- Public Vars ----
var actor: GridEntity
var action: Action
var data: Variant

## ---- Built-In Methods ----
func _init(entity: GridEntity, action_resource: Action, data_variant: Variant) -> void:
	actor = entity
	action = action_resource
	data = data_variant
