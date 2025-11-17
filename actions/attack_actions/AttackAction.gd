@abstract
class_name AttackAction extends Action
## Abstract base class for Attack Action's

## The name of the [Animation] the [GridEntity] should play when executing the attack
@export var animation: StringName = "Attack1"

## The [AttackData] that will be applied to the targets of the Attack
@export var attack_data: AttackData

## The [TileFilter] used for calculating the targetable tiles of the Attack
@export var filter: TileFilter
