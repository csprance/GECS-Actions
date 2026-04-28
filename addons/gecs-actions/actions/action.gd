## Base class for generic query-driven actions — one of three independent action
## roots ([Action], [ItemAction], [ComponentAreaAction]). Each root carries its
## own typed [code]dispatch[/code] / [code]_execute[/code] pair; they share
## helpers via [ActionLib], not via inheritance.
##
## Callers invoke [method dispatch]; subclasses override [method _execute].
@abstract
class_name Action
extends Resource

@export var meta: Dictionary = {
	'name': 'Default Action Name',
	'description': 'Action has no description set.',
}

## Defines the ECS query that entities must match to be processed by this action.
## Override to restrict. Default matches any entity.
func query() -> QueryBuilder:
	return ActionLib.match_all()

## Subclasses override this to implement behavior. The entities array contains
## only entities that matched [method query].
@abstract func _execute(entities: Array) -> void

## Schedules this action via [ActionManager] for entities matching [method query].
## Skipped if no entities match.
func dispatch(query_entities: Array = []) -> void:
	var matching = query().matches(query_entities)
	if ActionLib.bail_if_empty(matching):
		return
	ActionLib.schedule(func(): _execute(matching), self)
