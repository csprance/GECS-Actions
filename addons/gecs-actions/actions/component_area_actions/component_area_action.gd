## Base class for area-triggered actions. Independent root — does NOT inherit from
## [Action]. Shares helpers with the other roots via [ActionLib].
##
## Has four lifecycle hooks because an area is a multi-event subscription point, not
## a single dispatch. [ComponentArea3D] invokes [method dispatch] on enter/exit; the
## per-frame hooks ([method on_process], [method on_physics_process]) are invoked
## directly by [ComponentArea3D] and bypass [ActionManager] — see CODE_REVIEW.md
## "Future Work" for the planned migration of per-frame hooks to ECS Systems.
@abstract
class_name ComponentAreaAction
extends Resource

@export var meta: Dictionary = {
	'name': 'Default Area Action Name',
	'description': 'Area action has no description set.',
}

## Defines the ECS query that bodies must match. Override to restrict.
func query() -> QueryBuilder:
	return ActionLib.match_all()

## Called when a matching entity enters the area.
@abstract func on_enter(
	parent: Entity,
	body: Entity,
	body_rid: RID,
	body_shape_index: int,
	local_shape_index: int
) -> void

## Called when a matching entity exits the area.
@abstract func on_exit(
	parent: Entity,
	body: Entity,
	body_rid: RID,
	body_shape_index: int,
	local_shape_index: int
) -> void

## Called every physics frame while bodies are in the area. Override for continuous
## physics-based behaviors. Runs per-area, per-frame, bypassing [ActionManager].
func on_physics_process(
	delta: float,
	bodies: Array[Entity],
	parent: Entity
) -> void:
	return

## Called every frame while bodies are in the area. Override for continuous behaviors
## like visual effects. Runs per-area, per-frame, bypassing [ActionManager].
func on_process(
	delta: float,
	bodies: Array[Entity],
	parent: Entity
) -> void:
	return

## Schedules an enter/exit transition via [ActionManager]. Filters [param body] through
## [method query] and queues the appropriate lifecycle hook if it matches.
func dispatch(enter: bool, parent: Entity, body: Entity, body_rid: RID, body_shape_index: int, local_shape_index: int) -> void:
	var matched = query().matches([body])
	if matched.is_empty() or matched[0] == null:
		return
	if enter:
		ActionLib.schedule(
			func():
				if matched.is_empty() or matched[0] == null:
					return
				on_enter(parent, matched[0], body_rid, body_shape_index, local_shape_index),
			self
		)
	else:
		ActionLib.schedule(
			func():
				if matched.is_empty() or matched[0] == null:
					return
				on_exit(parent, matched[0], body_rid, body_shape_index, local_shape_index),
			self
		)
