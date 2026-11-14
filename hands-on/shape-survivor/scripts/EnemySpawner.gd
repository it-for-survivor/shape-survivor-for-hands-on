extends Node2D

@export var enemy_scene: PackedScene
@export var enemy_tank_scene: PackedScene
@export var spawn_interval: float = 1.5
@export var min_spawn_interval: float = 0.4
@export var spawn_radius: float = 480.0
@export var difficulty_ramp_per_second: float = 0.01
@export var tank_unlock_time: float = 20.0
@export var tank_spawn_chance: float = 0.3

var _player: Node2D
var _timer: Timer
var _elapsed: float = 0.0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_timer = Timer.new()
	_timer.wait_time = spawn_interval
	_timer.autostart = true
	_timer.timeout.connect(_on_timeout)
	add_child(_timer)

func _process(delta: float) -> void:
	_elapsed += delta
	_timer.wait_time = max(min_spawn_interval, spawn_interval - _elapsed * difficulty_ramp_per_second)

func _on_timeout() -> void:
	if not is_instance_valid(_player):
		return
	var scene_to_spawn := enemy_scene
	if _elapsed >= tank_unlock_time and enemy_tank_scene and randf() < tank_spawn_chance:
		scene_to_spawn = enemy_tank_scene
	if not scene_to_spawn:
		return
	var angle := randf() * TAU
	var offset := Vector2.RIGHT.rotated(angle) * spawn_radius
	var enemy := scene_to_spawn.instantiate()
	enemy.global_position = _player.global_position + offset
	get_tree().current_scene.add_child(enemy)
