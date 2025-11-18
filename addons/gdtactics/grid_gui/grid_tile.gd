class_name GridTile extends StaticBody2D

## ---- Enums ----
enum {
	WALK=1,
	TELEPORT,
	ATTACK=12,
	ATTACK_DIRECTION=18,
	ATTACK_TILE=24,
	HEAL,
	BUFF, # TODO combine with heal?
}

## ---- Constants ----
const HALF_PI: float = PI/2
const QUARTER_PI: float = PI/4

## ---- Public Vars ----
var grid_position: Vector2i
var data: Dictionary[String, Variant]

## ---- Private Vars ----
var _base_frame: int

## ---- Onready Vars ----
@onready var collision_shape: CollisionShape2D = $CollisionShape as CollisionShape2D
@onready var sprite: Sprite2D = $Sprite as Sprite2D
@onready var animator: AnimationPlayer = $AnimationPlayer as AnimationPlayer

func _ready() -> void:
	deactivate()

## ---- Public Methods ----
func activate(frame: int, collidable: bool, custom_data: Dictionary[String, Variant]) -> void:
	sprite.frame = frame
	_base_frame = frame
	data = custom_data
	
	if collidable:
		unhighlight()
		collision_shape.disabled = false
	else:
		highlight()
		collision_shape.disabled = true
		
		
		
		
	
	match data["Type"]:
		WALK:
			sprite.rotation = snappedf(
				Vector2(data["Start"] as Vector2).angle_to_point(grid_position),
				PI/2
			)
		ATTACK_DIRECTION:
			var angle: float = snappedf(Vector2(data["Direction"] as Vector2).angle(), QUARTER_PI)
			if is_equal_approx(fmod(angle, HALF_PI), 0.0):
				sprite.rotation = snappedf(angle+HALF_PI, HALF_PI)
			else:
				_base_frame += 1
				sprite.frame = _base_frame
				sprite.rotation = snappedf(angle+QUARTER_PI, HALF_PI)
	show()

func deactivate() -> void:
	hide()
	sprite.rotation = 0.0
	process_mode = Node.PROCESS_MODE_DISABLED


func highlight(animation: String = "") -> void:
	sprite.modulate.a = 1.0
	if animation:
		animator.play(animation)

func unhighlight() -> void:
	sprite.modulate.a = 0.5
	animator.stop()
	sprite.frame = _base_frame
