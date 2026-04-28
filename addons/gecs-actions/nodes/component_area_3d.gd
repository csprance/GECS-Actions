## A specialized [Area3D] that provides automated action execution for entities entering/exiting a defined 3D area.
##
## ComponentArea3D serves as the foundation for area-triggered gameplay mechanics in the ZAMN ECS system.
## It automatically detects when entities enter or exit its bounds and executes configurable
## [ComponentAreaAction] resources in response, enabling complex area-based behaviors without custom scripting.
##
## Common use cases include pressure plates, damage zones, trigger areas for doors/events,
## AI detection zones, and item pickup areas. The system supports continuous processing
## while entities remain in the area and provides detailed collision information to actions.
##
## [b]Setup:[/b]
## [codeblock]
## # 1. Add CollisionShape3D child nodes to define the area
## # 2. Assign parent Entity (the "owner" that won't trigger itself)
## # 3. Add ComponentAreaActions to define enter/exit behaviors
## # 4. Actions automatically execute when entities enter/exit
## [/codeblock]
##
## The [member parent] entity is excluded from triggering enter/exit events to prevent
## self-activation. For example, a pressure plate entity won't trigger its own activation.
##
## See [code]addons/gecs-actions/actions/component_area_actions/[/code] for available action types.
class_name ComponentArea3D
extends Area3D

## Emitted when any entity (except [member parent]) enters this area.
signal entity_entered(entity: Entity, parent: Entity)

## Emitted when any entity (except [member parent]) exits this area.
signal entity_exited(entity: Entity, parent: Entity)

@export_group('Base')
## The entity that owns this ComponentArea3D. This entity will be excluded from
## triggering enter/exit events to prevent self-activation.
@export var parent: Entity

## Array of [ComponentAreaAction] resources that define what happens when entities enter/exit
## this area. Actions are executed in array order and receive the parent entity,
## entering/exiting entity, and collision details for sophisticated area-based mechanics.
@export var actions: Array[ComponentAreaAction]

## Internal array tracking all entities currently inside this area.
## Used by actions during [method _process] and [method _physics_process] calls.
var caa_bodies: Array[Entity] = []


func _ready() -> void:
	body_shape_entered.connect(_on_area_entered)
	body_shape_exited.connect(_on_area_exited)

## Called every frame to update all [ComponentAreaAction] resources that need continuous processing.
## This enables actions to perform ongoing behaviors while entities remain in the area,
## such as applying damage over time, updating UI elements, or monitoring conditions.
##
## Runs at display refresh rate (typically 60 FPS). Use for visual effects, UI updates,
## non-critical game logic, and smooth interpolation. Skipped in editor to prevent
## unwanted behavior during scene editing.
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for action in actions:
		action.on_process(delta, caa_bodies, parent)

## Called every physics frame to update [ComponentAreaAction] resources that need physics-rate processing.
## This enables actions to perform behaviors that need to stay synchronized with physics
## simulation, such as applying forces, checking collision states, or movement-based effects.
##
## Runs at fixed physics rate (typically 60 Hz). Use for physics-based effects,
## precise collision monitoring, movement logic, and critical game state updates.
## Skipped in editor to prevent unwanted behavior during scene editing.
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for action in actions:
		action.on_physics_process(delta, caa_bodies, parent)


## Virtual method for custom enter validation logic.
## Override this in derived classes to add additional conditions for when an entity
## should trigger enter events. The base implementation always returns [code]true[/code].
##
## Common use cases include line-of-sight checks for AI detection areas, team/faction
## filtering (only enemies trigger), component requirements (only entities with specific
## components), or distance/angle-based filtering.
func enter_check(_body_rid: RID, _body, _body_shape_index: int, _local_shape_index: int) -> bool:
	return true

## Virtual method for custom exit validation logic.
## Override this in derived classes to add conditions for when an entity should
## trigger exit events. Typically mirrors the logic in [method enter_check].
func exit_check(_body_rid: RID, _body, _body_shape_index: int, _local_shape_index: int) -> bool:
	return true


## Internal signal handler for when a physics body enters this area.
## Performs validation checks and triggers enter logic if the body qualifies:
## must be an [Entity], must not be the [member parent] entity, and must pass [method enter_check].
func _on_area_entered(body_rid: RID, body, body_shape_index: int, local_shape_index: int) -> void:
	if body == parent or not body is Entity:
		return
	if not enter_check(body_rid, body, body_shape_index, local_shape_index):
		return
	caa_bodies.append(body)
	_run_on_enter(body, body_rid, body_shape_index, local_shape_index)

## Executes all enter-related behaviors for a validated entity.
## Emits [signal entity_entered] and runs all [ComponentAreaAction] resources with enter behavior.
func _run_on_enter(body: Entity, body_rid: RID, body_shape_index: int, local_shape_index: int) -> void:
	entity_entered.emit(body, parent)
	for action in actions:
		action.dispatch(true, parent, body, body_rid, body_shape_index, local_shape_index)

## Internal signal handler for when a physics body exits this area.
## Performs validation checks and triggers exit logic if the body qualifies:
## must be an [Entity], must not be the [member parent] entity, and must pass [method exit_check].
func _on_area_exited(body_rid: RID, body, body_shape_index: int, local_shape_index: int) -> void:
	if body == parent or not body is Entity:
		return
	if not exit_check(body_rid, body, body_shape_index, local_shape_index):
		return
	caa_bodies.erase(body)
	_run_on_exit(body, body_rid, body_shape_index, local_shape_index)

## Executes all exit-related behaviors for a validated entity.
## Emits [signal entity_exited] and runs all [ComponentAreaAction] resources with exit behavior.
func _run_on_exit(body: Entity, body_rid: RID, body_shape_index: int, local_shape_index: int) -> void:
	entity_exited.emit(body, parent)
	for action in actions:
		action.dispatch(false, parent, body, body_rid, body_shape_index, local_shape_index)
