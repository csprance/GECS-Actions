@tool
extends EditorPlugin


func _enter_tree() -> void:
	add_autoload_singleton("ActionManager", "res://addons/gecs-actions/autoloads/action_manager.gd")


func _exit_tree() -> void:
	remove_autoload_singleton("ActionManager")
