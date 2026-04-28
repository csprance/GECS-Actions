## Shared helpers for the three action base classes ([Action], [ItemAction],
## [ComponentAreaAction]).
##
## The three bases are independent roots (all [code]extends Resource[/code]) rather
## than a single inheritance chain — each needs its own typed [code]dispatch[/code]
## / [code]_execute[/code] pair, and GDScript doesn't allow changing a method's
## signature across inheritance. This lib captures the small boilerplate they do
## share (default query, empty-match bail, queue + log) so each base stays terse.
class_name ActionLib


## ECS query that matches any entity. Used as every action base's [code]query()[/code]
## default; subclasses override to filter.
static func match_all() -> QueryBuilder:
	return ECS.world.query


## Returns [code]true[/code] + emits a debug log when [param matching] is empty, so
## callers can early-return. Centralizes the message so diagnostics stay consistent.
static func bail_if_empty(matching: Array) -> bool:
	if matching.is_empty():
		Loggie.debug('No entities matched the query for the action')
		return true
	return false


## Queues [param callable] on [ActionManager] with [param action] as the log tag.
## Reads [code]action.meta[/code] for the info log when present.
static func schedule(callable: Callable, action: Resource) -> void:
	var m = action.meta if action and "meta" in action else {}
	Loggie.info('Scheduling Action: ', m)
	ActionManager.queue(callable, action)
