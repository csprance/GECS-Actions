## Picks one or more action resources from a list and dispatches them.
##
## Holds [code]Array[Resource][/code] rather than a single-action-type array because
## actions live in three independent hierarchies ([Action], [ItemAction], [ComponentAreaAction]).
## The picker is structurally-typed via [code]callv("dispatch", args)[/code]: callers
## decide what argument tuple matches the held action type and pass it through.
##
## Subclasses ([RandomAction], [SequenceAction]) override [method _pick] for selection policy.
@abstract
class_name ActionPicker
extends Resource

@export var actions: Array[Resource]


## Subclasses override to return the action(s) to dispatch this call.
@abstract func _pick() -> Array[Resource]


## Picks via [method _pick] and forwards [param args] verbatim to each picked action's
## [code]dispatch[/code] method. Caller chooses the argument shape to match the held
## action type.
func dispatch(args: Array = []) -> void:
	assert(actions.size() > 0, "No actions to pick from")
	for action in _pick():
		action.callv("dispatch", args)
