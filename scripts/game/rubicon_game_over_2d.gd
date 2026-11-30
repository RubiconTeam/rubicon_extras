@tool
extends Control
class_name RubiconGameOver2D

static var starting_character_position: Vector2
static var starting_camera_position: Vector2
static var starting_camera_zoom: Vector2
static var level_scene_redirect: String

@export var character: Node2D
@export var animation_player: AnimationPlayer:
	set(value):
		animation_player = value
		notify_property_list_changed()
@export var camera: Camera2D
@export var bgm_loop: AudioStreamPlayer
@export var restart_action_name: String = "ui_accept"

@export_group("Animations", "animation_name_")
@export var animation_name_start: StringName = &"start"
@export var animation_name_loop: StringName = &"loop"
@export var animation_name_finish: StringName = &"finish"

var _can_retry: bool = true

func _validate_property(property: Dictionary) -> void:
	if property.name.begins_with("animation_name_"):
		property.usage = PROPERTY_USAGE_DEFAULT if animation_player else PROPERTY_USAGE_STORAGE
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(animation_player.get_animation_list())

func _notification(what: int) -> void:
	if Engine.is_editor_hint():
		return
	
	match what:
		NOTIFICATION_READY:
			if character and starting_character_position:
				character.global_position = starting_character_position
			if camera:
				if camera is RubiconInterpolatedCamera2D:
					camera.position_interpolate_target = character.global_position
					return
				camera.global_position = starting_camera_position
				camera.zoom = starting_camera_zoom

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == animation_name_start:
		animation_player.play(animation_name_loop)
		bgm_loop.play(0.0)
		_can_retry = true

func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	
	if event.is_action_pressed(restart_action_name) and _can_retry:
		animation_player.play(animation_name_finish)
		bgm_loop.stop()

func return_to_level() -> void:
	if level_scene_redirect.is_empty() or Engine.is_editor_hint():
		return
	
	get_tree().change_scene_to_file(level_scene_redirect)
	level_scene_redirect = ""
