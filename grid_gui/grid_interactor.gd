class_name GridInteractor extends Node2D

## ---- Enums ----
enum {
	ENTITIES=1,
	TILES=2,
	CUSTOM=4,
}

## ---- Private Vars ----
var _current_selection: CollisionObject2D
var _on_hover: Callable
var _on_unhover: Callable
var _ray_query_parameters: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()

## ---- Onready Vars ----
@onready var direct_space_state: PhysicsDirectSpaceState2D = get_viewport().get_camera_2d().get_world_2d().direct_space_state

## ---- Signal ----
signal selected(selection: CollisionObject2D)

## ---- Built-In Methods ----
func _ready() -> void:
	set_physics_process(false)
	set_process_unhandled_input(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.button_index == MouseButton.MOUSE_BUTTON_LEFT and not mouse_event.pressed:
			if _current_selection:
				stop_observing()

func _physics_process(_delta: float) -> void:
	var collider_data: Array[Dictionary] = _get_collider_data()
	var hovering_selection: CollisionObject2D = null
	if not collider_data.is_empty():
		hovering_selection = collider_data[0]["collider"]
	
	if hovering_selection != _current_selection:
		if _current_selection:
			_on_unhover.call(_current_selection)
		
		_current_selection = hovering_selection
		
		if _current_selection:
			_on_hover.call(_current_selection)

## ---- Public Methods ----
func start_observing(
		collision_mask: int,
		on_hover_method: Callable = _highlight,
		on_unhover_method: Callable = _unhighlight
	) -> void:
	
	_ray_query_parameters.collision_mask = collision_mask
	_on_hover = on_hover_method
	_on_unhover = on_unhover_method
	
	_current_selection = null

	set_physics_process(true)
	set_process_unhandled_input(true)

## Call with argument "null" to cancel observation
func stop_observing(emit: CollisionObject2D = _current_selection) -> void:
	set_physics_process(false)
	set_process_unhandled_input(false)
	if _current_selection:
		_on_unhover.call(_current_selection)
	selected.emit(emit)

## ---- Private Methods ----
func _get_collider_data() -> Array[Dictionary]:
	_ray_query_parameters.position = get_global_mouse_position()
	return direct_space_state.intersect_point(_ray_query_parameters)

func _highlight(selection: GridTile) -> void:
	selection.highlight()

func _unhighlight(selection: GridTile) -> void:
	selection.unhighlight()
