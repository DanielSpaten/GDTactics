@abstract
class_name MoveAction extends Action

enum Type { # MoveAction
	WALK,
	RUN,
	TELEPORT,
	JUMP,
	FLY,
}

## ---- Export Vars ----
@export var animation: StringName
@export var move_type: Type
