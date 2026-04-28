## Dispatches every action in order on each [method dispatch] call.
class_name SequenceAction
extends ActionPicker


func _pick() -> Array[Resource]:
	return actions
