## Picks a single random action from the list each [method dispatch] call.
class_name RandomAction
extends ActionPicker


func _pick() -> Array[Resource]:
	return [actions.pick_random()]
