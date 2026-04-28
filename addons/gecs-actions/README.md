# GECS Actions
> Dispatch gameplay logic via Actions

## Overview
Actions are self-contained logic modules. The three base classes ([`Action`](../actions/action.gd), [`ItemAction`](../actions/item_actions/item_action.gd), [`ComponentAreaAction`](../actions/component_area_actions/component_area_action.gd)) are **independent roots** — all `extends Resource`, none inherits from another. They share small boilerplate via [`ActionLib`](../actions/lib/action_lib.gd) rather than through an inheritance chain, because each needs its own typed `dispatch` / `_execute` signature and GDScript doesn't allow changing a method's signature across inheritance.

## One Mental Model

For every action type:

- **Callers** invoke `dispatch(...)` to schedule the action via [`ActionManager`](../autoloads/action_manager.gd).
- **Subclasses** override `_execute(...)` to implement the behavior.

The argument shapes differ per type (see table below) and intellisense shows the right signature for whichever base class you extend. `ComponentAreaAction` additionally exposes lifecycle hooks (`on_enter`, `on_exit`, `on_process`, `on_physics_process`) since an area is a multi-event subscription point.

## Types of Actions

### Base Actions ([`Action`](../actions/action.gd))
- Override `query()` to filter entities and `_execute(entities: Array)` for the behavior.
- Caller: `dispatch(query_entities: Array)`.
- Examples: `SpawnPlayerAction`, `PickupPointsAction`, `HealPlayerAction`.

### Item Actions ([`ItemAction`](../actions/item_actions/item_action.gd))
- Override `_execute(item: Entity, player: Entity)` for per-item behavior.
- Caller: `dispatch(entities: Array, player: Entity)`.
- Examples: `UseSpeedShoesAction`, `UseHealthKitAction`, `RequestFireWeaponItemAction`, `DefaultPickupAction`.

### Component Area Actions ([`ComponentAreaAction`](../actions/component_area_actions/component_area_action.gd))
- Designed for use with [`ComponentArea3D`](../nodes/component_area_3d.gd) nodes.
- Override `on_enter(...)` / `on_exit(...)` for transitions; `on_process(delta, bodies, parent)` / `on_physics_process(...)` for continuous logic while bodies are inside.
- Caller: `dispatch(enter, parent, body, body_rid, body_shape_index, local_shape_index)` (called by `ComponentArea3D` itself).
- Examples: `DashInAreaAction`, `AttackInAreaAction`, `CheckPressurePlateMassOpenDoorAction`.

### Action Pickers ([`ActionPicker`](../actions/action_picker.gd))
- Holds `Array[Resource]` (any action base type), picks one or more via `_pick()`, and forwards a caller-supplied argument tuple to each picked action's `dispatch` via `callv("dispatch", args)`.
- [`RandomAction`](../actions/random_action.gd) (single random) and [`SequenceAction`](../actions/sequence_action.gd) (all in order).
- Caller: `picker.dispatch(args)` — the picker is structurally-typed, so the caller chooses the argument shape to match the held action type.

## Dependencies

- **Required**: `addons/gecs` (Entity, Component, System, World, QueryBuilder)
- **Required**: `addons/loggie` (used by ActionLib and ActionManager for debug logging)

## Best Practices
- Use `query()` to filter only relevant entities; the base `dispatch` runs the filter for you.
- Pickers are pure — never store per-call state on the resource.
