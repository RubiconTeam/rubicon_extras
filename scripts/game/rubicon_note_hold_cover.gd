@tool
extends Node
class_name RubiconNoteHoldCover

@export var enabled: bool = true
@export var animation_player: AnimationPlayer:
	set(value):
		if animation_player:
			if animation_player.animation_finished.is_connected(_animation_finished):
				animation_player.animation_finished.disconnect(_animation_finished)
		
		animation_player = value
		notify_property_list_changed()
		
		if animation_player:
			animation_player.animation_finished.connect(_animation_finished)

@export var starting_cover_animation: StringName = &"start"
@export var loop_cover_animation: StringName
@export var end_cover_animation: StringName
@export var miss_cover_animation: StringName = &"miss"

var _note_handler: RubiconLevelNoteHandler:
	set(value):
		if _note_handler == value:
			return
		
		if _note_handler != null:
			if _note_handler._controller.note_changed.is_connected(note_changed):
				_note_handler._controller.note_changed.disconnect(note_changed)
		
		_note_handler = value
		
		if _note_handler != null:
			_note_handler._controller.connect(&"note_changed", note_changed)

var _initialize_base_properties: bool = true

func note_changed(result: RubiconLevelNoteHitResult, has_ending_row: bool) -> void:
	if result == null or animation_player == null:
		return
	
	# Prevent hold covers when scrubbing through the song for performance reasons
	if Engine.is_editor_hint():
		var clock_player: AnimationPlayer = _note_handler._controller.get_level_clock().animation_player
		if !clock_player.is_playing():
			return
	
	if result.handler.get_unique_id() != _note_handler.get_unique_id() or !has_ending_row:
		return
	
	var cover_anim: StringName
	if result.scoring_hit == result.Hit.HIT_INCOMPLETE:
		cover_anim = _get_starting_cover_animation()
	
	if result.scoring_hit == result.Hit.HIT_COMPLETE:
		cover_anim = _get_end_cover_animation()
	
	if result.scoring_rating == result.Judgment.JUDGMENT_MISS:
		cover_anim = _get_miss_cover_animation()
	
	if cover_anim.is_empty() or cover_anim == null:
		return
	
	animation_player.play(cover_anim)
	animation_player.seek(0.0, true)

func _get_starting_cover_animation() -> StringName:
	return starting_cover_animation

func _get_loop_cover_animation() -> StringName:
	return loop_cover_animation

func _get_end_cover_animation() -> StringName:
	return end_cover_animation

func _get_miss_cover_animation() -> StringName:
	return miss_cover_animation

func _validate_property(property: Dictionary) -> void:
	if property.name.ends_with("_cover_animation"):
		if animation_player != null and _initialize_base_properties:
			property.usage = PROPERTY_USAGE_DEFAULT
			property.hint = PROPERTY_HINT_ENUM
			property.hint_string = ",".join(animation_player.get_animation_list())
			return
		property.usage = PROPERTY_USAGE_STORAGE

func _animation_finished(anim_name: StringName) -> void:
	if anim_name == _get_starting_cover_animation():
		animation_player.play(_get_loop_cover_animation())

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	
	if _get_starting_cover_animation().is_empty():
		warnings.append(tr(&"You need to set a starting cover animation for the hold cover to be displayed. Set it in the inspector after selecting a valid AnimationPlayer."))
	
	return warnings

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PARENTED:
			_note_handler = null
			
			var parent : Node = get_parent()
			if parent is RubiconLevelNoteHandler:
				_note_handler = parent
		
		NOTIFICATION_EDITOR_PRE_SAVE:
			animation_player.stop()
			if animation_player.has_animation(&"RESET"):
				animation_player.play(&"RESET")
