## Base class for item-use actions. Independent root — does NOT inherit from [Action]
## because GDScript enforces matching signatures across method overrides, and
## [ItemAction.dispatch] carries a [code]player[/code] argument [Action.dispatch]
## doesn't. Shares helpers with the other roots via [ActionLib].
##
## Callers invoke [method dispatch] with (entities, player); subclasses override
## [method _execute_item].
@abstract
class_name ItemAction
extends Resource

@export var meta: Dictionary = {
	'name': 'Default Item Action Name',
	'description': 'Item action has no description set.',
}


## Defines the ECS query that entities must match to be processed by this action.
## Override to restrict. Default matches any entity.
func query() -> QueryBuilder:
	return ActionLib.match_all()


## Subclasses override this to implement the per-item behavior.
@abstract func _execute_item(item: Entity, player: Entity) -> void


## Schedules the item action via [ActionManager] for each entity matching [method query].
func dispatch(entities: Array, player: Entity) -> void:
	assert(player, "Player entity must be passed in")
	assert(entities.size(), "Entities must be passed in")
	for entity in query().matches(entities):
		ActionLib.schedule(func(): _execute_item(entity, player), self)
