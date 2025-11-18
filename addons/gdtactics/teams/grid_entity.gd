class_name GridEntity extends StaticBody2D

## ---- Constants ----

## ---- Export Vars ----

## ---- Public Vars ----
var id: int ## EntityID contains TeamID
var grid_gui: GridGUI
## ---- Private Vars ----
var _dead: bool
## ---- Signals ----
signal died()
signal action_finished()

## ---- Built-in Methods ----

## ---- Public Methods ----
func get_grid_position() -> Vector2i:
	return grid_gui.grid.get_grid_position(id)

func die() -> void:
	_dead = true
	died.emit()
	#animator.play("death")
	#await animator.finished
	queue_free()

func highlight() -> void:
	return

func unhighlight() -> void:
	return
	
## ---- Private Methods ----
