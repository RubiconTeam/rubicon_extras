@tool
extends Node
class_name RubiconDancer

enum BumpTime {
	STEP,
	BEAT,
	MEASURE,
}

@export var _level: RubiconLevel:
	set(value):
		var clock_anim_player: AnimationPlayer
		if _level:
			clock_anim_player = _level.clock.animation_player
			if clock_anim_player.animation_started.is_connected(song_started):
				clock_anim_player.animation_started.disconnect(song_started)
		
		_level = value
		set_dance_time(dance_every)
		
		if _level:
			clock_anim_player = _level.clock.animation_player
			clock_anim_player.animation_started.connect(song_started)

@export var animation_player: AnimationPlayer:
	set(value):
		animation_player = value
		notify_property_list_changed()
		update_configuration_warnings()

@export var dance_every: BumpTime = BumpTime.MEASURE:
	set(value):
		dance_every = value
		set_dance_time(value)

@export_range(1, 128) var dance_interval: int = 1

@export_group("Dancing", "dancing_")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var dancing_should_dance: bool = true
@export var dancing_force_dance:bool = true
@export var dancing_animations:Array[StringName] = []:
	set(value):
		if value == dancing_animations:
			return

		dancing_animations = value
		_dance_anim_size = dancing_animations.size()
		_dance_anim_index = 0

@export var dancing_retain_animation_queue: bool = false

const no_animation_name: StringName = &"[NONE]"

var anim_player_list:PackedStringArray:
	get():
		if animation_player != null:
			var anims:PackedStringArray = [no_animation_name]
			anims.append_array(animation_player.get_animation_list())
			return anims
		return [no_animation_name]

var _dance_measure_step: float = 0.5
var _dance_step_offset: int = 0
var _dance_step_interval: int = 8
var _last_dance_step:int

var _dance_anim_index:int
var _dance_anim_size:int

func set_dance_time(new_bump_time: BumpTime):
	if _level == null:
		return
	
	match dance_every:
		BumpTime.STEP:
			if _level.clock.beat_change.is_connected(dance):
				_level.clock.beat_change.disconnect(dance)
			
			if _level.clock.measure_change.is_connected(dance):
				_level.clock.measure_change.disconnect(dance)
			
			if !_level.clock.step_change.is_connected(dance):
				_level.clock.step_change.connect(dance)
		
		BumpTime.BEAT:
			if _level.clock.step_change.is_connected(dance):
				_level.clock.step_change.disconnect(dance)
			
			if _level.clock.measure_change.is_connected(dance):
				_level.clock.measure_change.disconnect(dance)
			
			if !_level.clock.beat_change.is_connected(dance):
				_level.clock.beat_change.connect(dance)
		
		BumpTime.MEASURE:
			if _level.clock.step_change.is_connected(dance):
				_level.clock.step_change.disconnect(dance)
			
			if _level.clock.beat_change.is_connected(dance):
				_level.clock.beat_change.disconnect(dance)
			
			if !_level.clock.measure_change.is_connected(dance):
				_level.clock.measure_change.connect(dance)

func song_started(_anim_name: StringName) -> void:
	_dance_anim_index = 0
	dance(0)

func dance(time_value: int) -> void:
	if not dancing_should_dance or dancing_animations.is_empty():
		return
	
	if time_value % dance_interval != 0:
		return

	var anim:StringName = dancing_animations[_dance_anim_index]
	if !anim.is_empty() and anim != no_animation_name:
		play(anim, true)

	_dance_anim_index = wrapi(_dance_anim_index + 1, 0, _dance_anim_size)

func play(anim_name:StringName, warn_missing_animation:bool = false) -> void:
	if animation_player == null:
		printerr("Animation Player is null in character " + scene_file_path.get_file())
		return

	if !animation_player.has_animation(anim_name):
		if warn_missing_animation:
			printerr('No animation "'+anim_name+'" found in character: ' + scene_file_path.get_file())
		return

	var same_animation_queue : Array[StringName]
	if dancing_retain_animation_queue and animation_player.current_animation == anim_name:
		same_animation_queue = animation_player.get_queue()
	
	animation_player.stop()
	animation_player.play(anim_name)
	animation_player.seek(0.0, true)

func _validate_property(property: Dictionary) -> void:
	if property.name == &"dancing_animations":
		if animation_player != null:
			property.usage = PROPERTY_USAGE_DEFAULT
			property.hint_string = "%d/%d:%s" % [TYPE_STRING_NAME, PROPERTY_HINT_ENUM, ",".join(anim_player_list)]
		else:
			property.usage = PROPERTY_USAGE_STORAGE
