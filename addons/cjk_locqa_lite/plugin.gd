@tool
extends EditorPlugin
## CJK LocQA editor plugin.
##
## Lite edition: kinsoku/spacing + placeholder/BBCode checks only.
## Missing-glyph scan and overflow estimation are Full-edition
## features, deliberately absent here. No upsell UI.
##
## Adds one dock (right side) built by dock.gd. No network access, no
## analytics, no external assets.

const PLUGIN_NAME := "CJK LocQA Lite"
const Dock := preload("res://addons/cjk_locqa_lite/dock.gd")

var _dock: Control


func _enter_tree() -> void:
	_dock = Dock.new()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)


func _exit_tree() -> void:
	if _dock != null:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
