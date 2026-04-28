class_name ActionPickerAreaAction
extends ComponentAreaAction

## The actions to pick from on exit
@export var exit_actions: ActionPicker
## The actions to pick from on enter
@export var enter_actions: ActionPicker


func on_enter(victim: Entity, body: Entity, _body_rid: RID, _body_shape_index: int, _local_shape_index: int) -> void:
	if enter_actions:
		enter_actions.dispatch([true, victim, body, _body_rid, _body_shape_index, _local_shape_index])


func on_exit(parent: Entity, body: Entity, _body_rid: RID, _body_shape_index: int, _local_shape_index: int) -> void:
	if exit_actions:
		exit_actions.dispatch([false, parent, body, _body_rid, _body_shape_index, _local_shape_index])
