## ActionManager is responsible for collecting and running actions
## This is used in the ActionSystem to process the action queue
extends Node

# Not currently consumed; uncomment if a system needs to react to action results.
# signal action_processed(callback: Callable, action: Action, result: Variant)

var action_queue: Array = []

## Queues an action to be run. [param action] is any of the three action roots
## ([Action], [ItemAction], [ComponentAreaAction]); typed as [Resource] since
## they're independent hierarchies.
func queue(callback: Callable, action: Resource = null):
	action_queue.push_back([callback, action])

## runs all the actions in the queue
func process_action_queue():
	while action_queue.size() > 0:
		var action_tuple = action_queue.pop_front()
		var callback: Callable = action_tuple[0]
		var action = action_tuple[1]
		# Execute the action
		if callback.is_valid():
			var result = callback.call()
			Loggie.debug('Ran Action: ',  action, result)
			# action_processed.emit(callback, action, result)  # see signal note above
