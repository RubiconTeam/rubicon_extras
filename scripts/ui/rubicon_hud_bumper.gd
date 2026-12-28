@tool
extends Node
class_name RubiconHudBumper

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

@export_custom(PROPERTY_HINT_LINK,"") var target_scale: Vector2 = Vector2.ONE

@export_group("Bump", "bump_")

@export var bump_every: BumpTime = BumpTime.MEASURE:
	set(value):
		if bump_every == value:
			return
		
		bump_every = value
		set_bump_time(value)

@export_range(1, 128) var bump_interval: int = 1
@export_custom(PROPERTY_HINT_LINK,"") var bump_amount: Vector2 = Vector2(0.015, 0.015)
@export var bump_interpolate_speed: float = 3.125

@export_group("Advanced")
@export var default_clock_to_unique: bool = true
@export var unique_clock_name: StringName = &"RubiconLevelClock"

var _hud: Control
var _pre_save_scale: Vector2

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_READY:
			if is_inside_tree():
				_get_default_clock()
		
		NOTIFICATION_PARENTED:
			var parent: Node = get_parent()
			if parent is Control:
				_hud = parent
			
			if is_inside_tree():
				_get_default_clock()
		
		NOTIFICATION_UNPARENTED:
			_hud = null
		
		NOTIFICATION_EDITOR_PRE_SAVE:
			_pre_save_scale = _hud.scale
			_hud.scale = target_scale
		
		NOTIFICATION_EDITOR_POST_SAVE:
			_hud.scale = _pre_save_scale

func set_bump_time(new_bump_time: BumpTime):
	if level_clock == null:
		return
	
	match bump_every:
		BumpTime.STEP:
			if level_clock.beat_change.is_connected(hud_bump):
				level_clock.beat_change.disconnect(hud_bump)
			
			if level_clock.measure_change.is_connected(hud_bump):
				level_clock.measure_change.disconnect(hud_bump)
			
			if !level_clock.step_change.is_connected(hud_bump):
				level_clock.step_change.connect(hud_bump)
		
		BumpTime.BEAT:
			if level_clock.step_change.is_connected(hud_bump):
				level_clock.step_change.disconnect(hud_bump)
			
			if level_clock.measure_change.is_connected(hud_bump):
				level_clock.measure_change.disconnect(hud_bump)
			
			if !level_clock.beat_change.is_connected(hud_bump):
				level_clock.beat_change.connect(hud_bump)
		
		BumpTime.MEASURE:
			if level_clock.step_change.is_connected(hud_bump):
				level_clock.step_change.disconnect(hud_bump)
			
			if level_clock.beat_change.is_connected(hud_bump):
				level_clock.beat_change.disconnect(hud_bump)
			
			if !level_clock.measure_change.is_connected(hud_bump):
				level_clock.measure_change.connect(hud_bump)

func hud_bump(time_value: int) -> void:
	if !enabled:
		return
	
	var cur_time: int = floorf(time_value)
	if cur_time % bump_interval != 0:
		return
	
	if _hud:
		_hud.scale += bump_amount

func _process(delta: float) -> void:
	if !enabled or !_hud:
		return
	
	_hud.scale = _hud.scale.lerp(target_scale, bump_interpolate_speed * delta)

func _get_default_clock() -> void:
	if Engine.is_editor_hint() and !level_clock and default_clock_to_unique:
		var root: Node = get_tree().edited_scene_root
		var unique_clock_path: String = "%%%s" % [unique_clock_name]
		if root.has_node(unique_clock_path):
			level_clock = root.get_node(unique_clock_path)
