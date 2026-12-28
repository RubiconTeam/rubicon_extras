@tool
extends Node
class_name RubiconCameraBumper

enum BumpTime {
	STEP,
	BEAT,
	MEASURE,
}

@export var enabled: bool = true

@export var level_clock: RubiconLevelClock:
	set(value):
		level_clock = value
		set_bump_time(bump_every)

@export var bump_every: BumpTime = BumpTime.MEASURE:
	set(value):
		if bump_amount == value:
			return
		
		bump_every = value
		set_bump_time(value)

@export_range(1, 128) var bump_interval: int = 1

@export var bump_amount: float = 0.015

@export_group("Advanced")
@export var default_clock_to_unique: bool = true
@export var unique_clock_name: StringName = &"RubiconLevelClock"

var _level: RubiconLevel:
	get:
		return level_clock.level
	set(value):
		level_clock = value.clock

var _camera_2d: RubiconInterpolatedCamera2D
var _camera_3d: RubiconInterpolatedCamera3D

func _init() -> void:
	set_process_internal(true)

func is_attached_to_2d_camera() -> bool:
	return _camera_2d != null

func is_attached_to_3d_camera() -> bool:
	return _camera_3d != null

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_READY:
			if is_inside_tree():
				_get_default_clock()
		
		NOTIFICATION_PARENTED:
			var parent: Node = get_parent()
			if parent is RubiconInterpolatedCamera2D:
				_camera_2d = parent
			elif parent is RubiconInterpolatedCamera3D:
				_camera_3d = parent
			
			if is_inside_tree():
				_get_default_clock()
		
		NOTIFICATION_UNPARENTED:
			_camera_2d = null
			_camera_3d = null

func set_bump_time(new_bump_time: BumpTime):
	if level_clock == null:
		return
	
	match bump_every:
		BumpTime.STEP:
			if level_clock.beat_change.is_connected(camera_bump):
				level_clock.beat_change.disconnect(camera_bump)
			
			if level_clock.measure_change.is_connected(camera_bump):
				level_clock.measure_change.disconnect(camera_bump)
			
			if !level_clock.step_change.is_connected(camera_bump):
				level_clock.step_change.connect(camera_bump)
		
		BumpTime.BEAT:
			if level_clock.step_change.is_connected(camera_bump):
				level_clock.step_change.disconnect(camera_bump)
			
			if level_clock.measure_change.is_connected(camera_bump):
				level_clock.measure_change.disconnect(camera_bump)
			
			if !level_clock.beat_change.is_connected(camera_bump):
				level_clock.beat_change.connect(camera_bump)
		
		BumpTime.MEASURE:
			if level_clock.step_change.is_connected(camera_bump):
				level_clock.step_change.disconnect(camera_bump)
			
			if level_clock.beat_change.is_connected(camera_bump):
				level_clock.beat_change.disconnect(camera_bump)
			
			if !level_clock.measure_change.is_connected(camera_bump):
				level_clock.measure_change.connect(camera_bump)

func camera_bump(time_value: float) -> void:
	var cur_time: int = floorf(time_value)
	if cur_time % bump_interval != 0:
		return
	
	if _camera_2d != null:
		_camera_2d.zoom += Vector2(bump_amount, bump_amount)
	if _camera_3d != null:
		_camera_3d.fov += bump_amount

func _get_default_clock() -> void:
	if Engine.is_editor_hint() and !level_clock and default_clock_to_unique:
		var root: Node = get_tree().edited_scene_root
		var unique_clock_path: String = "%%%s" % [unique_clock_name]
		if root.has_node(unique_clock_path):
			level_clock = root.get_node(unique_clock_path)
