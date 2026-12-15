extends Node2D

@onready var player: Node2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var hud: Control = $UI/HUD
@onready var damage_flash: ColorRect = $UI/DamageFlash
@onready var start_screen: Control = $UI/StartScreen
@onready var start_button: Button = $UI/StartScreen/VBoxContainer/StartButton
@onready var game_over_panel: Control = $UI/GameOverPanel
@onready var game_over_time_label: Label = $UI/GameOverPanel/VBoxContainer/TimeLabel
@onready var retry_button: Button = $UI/GameOverPanel/VBoxContainer/RetryButton
@onready var level_up_panel: Control = $UI/LevelUpPanel
@onready var speed_button: Button = $UI/LevelUpPanel/VBoxContainer/SpeedButton
@onready var fire_rate_button: Button = $UI/LevelUpPanel/VBoxContainer/FireRateButton
@onready var max_health_button: Button = $UI/LevelUpPanel/VBoxContainer/MaxHealthButton

var survival_time: float = 0.0

func _ready() -> void:
	player.died.connect(_on_player_died)
	player.leveled_up.connect(_on_player_leveled_up)
	player.damaged.connect(_on_player_damaged)
	speed_button.pressed.connect(_on_upgrade_chosen.bind("speed"))
	fire_rate_button.pressed.connect(_on_upgrade_chosen.bind("fire_rate"))
	max_health_button.pressed.connect(_on_upgrade_chosen.bind("max_health"))
	start_button.pressed.connect(_on_start_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	get_tree().paused = true
	# マウスなしで矢印キー+Enter/Spaceだけで操作できるよう、起動時はスタートボタンにフォーカスする
	start_button.grab_focus()

func _process(delta: float) -> void:
	survival_time += delta
	hud.set_time(survival_time)

func _on_start_pressed() -> void:
	start_screen.visible = false
	get_tree().paused = false

func _on_player_damaged() -> void:
	camera.shake(6.0)
	damage_flash.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(damage_flash, "modulate:a", 0.0, 0.3)
	
func _on_player_died() -> void:
	game_over_time_label.text = "生存時間: %s" % _format_time(survival_time)
	game_over_panel.visible = true
	get_tree().paused = true
	retry_button.grab_focus()

func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_player_leveled_up() -> void:
	level_up_panel.visible = true
	get_tree().paused = true
	# マウスなしで矢印キー+Enter/Spaceだけで選択できるよう、最初の選択肢にフォーカスする
	speed_button.grab_focus()

func _on_upgrade_chosen(upgrade_id: String) -> void:
	player.apply_upgrade(upgrade_id)
	level_up_panel.visible = false
	get_tree().paused = false

func _format_time(seconds: float) -> String:
	var m := int(seconds) / 60
	var s := int(seconds) % 60
	return "%02d:%02d" % [m, s]
