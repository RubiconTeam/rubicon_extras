extends Node

@export var enabled: bool = true

@export var health_module: RubiconHealthModule:
	set(value):
		if value == health_module:
			return
		if health_module != null:
			health_module.health_depleted.disconnect(health_depleted)
		
		health_module = value
		
		if health_module != null:
			health_module.health_depleted.connect(health_depleted)

@export var game_over_scene: PackedScene

@export_group("Keep Position")
@export var character: Node2D
@export var camera: Camera2D

func health_depleted() -> void:
	if !enabled:
		return
	
	if character != null:
		RubiconGameOver2D.starting_character_position = character.global_position
	if camera != null:
		RubiconGameOver2D.starting_camera_position = camera.global_position
		RubiconGameOver2D.starting_camera_zoom = camera.zoom
	
	RubiconGameOver2D.level_scene_redirect = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_packed(game_over_scene)
