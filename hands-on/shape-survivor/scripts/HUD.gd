extends Control

@onready var hp_bar: ProgressBar = $HPBar
@onready var exp_bar: ProgressBar = $ExpBar
@onready var level_label: Label = $LevelLabel
@onready var time_label: Label = $TimeLabel

func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player):
		return
	player.health_changed.connect(_on_health_changed)
	player.exp_changed.connect(_on_exp_changed)
	player.leveled_up.connect(_on_leveled_up.bind(player))
	_on_health_changed(player.health, player.max_health)
	_on_exp_changed(player.exp, player.exp_to_next_level)
	level_label.text = "Lv. %d" % player.level

func _on_health_changed(current: int, max_value: int) -> void:
	hp_bar.max_value = max_value
	hp_bar.value = current

func _on_exp_changed(current: int, required: int) -> void:
	exp_bar.max_value = required
	exp_bar.value = current

func _on_leveled_up(player: Node) -> void:
	level_label.text = "Lv. %d" % player.level

func set_time(seconds: float) -> void:
	var m := int(seconds) / 60
	var s := int(seconds) % 60
	time_label.text = "%02d:%02d" % [m, s]
