extends CharacterBody2D

signal died
signal leveled_up
signal damaged
signal health_changed(current: int, max_value: int)
signal exp_changed(current: int, required: int)

@export var speed: float = 220.0
@export var radius: float = 16.0
@export var max_health: int = 5

var health: int
var exp: int = 0
var level: int = 1
var exp_to_next_level: int = 5

func _ready() -> void:
	add_to_group("player")
	health = max_health
	health_changed.emit(health, max_health)
	exp_changed.emit(exp, exp_to_next_level)
	($CollisionShape2D.shape as CircleShape2D).radius = radius
	# ワールドサイズの定義箇所をGame.WORLD_SIZEに一本化する
	$Camera2D.limit_right = int(Game.WORLD_SIZE.x)
	$Camera2D.limit_bottom = int(Game.WORLD_SIZE.y)

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.WHITE)

func take_damage(amount: int) -> void:
	damaged.emit()
	health -= amount
	if health <= 0:
		health = 0
		died.emit()
	health_changed.emit(health, max_health)

func gain_exp(amount: int) -> void:
	exp += amount
	if exp >= exp_to_next_level:
		_level_up()
	exp_changed.emit(exp, exp_to_next_level)

func _level_up() -> void:
	level += 1
	exp -= exp_to_next_level
	exp_to_next_level = int(exp_to_next_level * 1.3)
	leveled_up.emit()

func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"speed":
			speed *= 1.1
		"fire_rate":
			$Weapon.fire_interval *= 0.85
		"max_health":
			max_health += 1
			health += 1
			health_changed.emit(health, max_health)

func _physics_process(_delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * speed
	move_and_slide()
	position = position.clamp(Vector2.ZERO, Game.WORLD_SIZE)
