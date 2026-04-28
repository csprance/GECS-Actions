## THis system is responsible for processing the action queue. It is a simple system that processes the action queue every frame.
class_name ActionsSystem
extends System


func process(entities: Array[Entity], components: Array, delta: float) -> void:
	# Every frame, process the action queue in the ActionManager
	ActionManager.process_action_queue()
