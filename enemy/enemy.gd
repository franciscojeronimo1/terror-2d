extends CharacterBody2D

@export var speed: float = 60.0
@export var gravity: float = 1200.0
@export var max_health: int = 3
@export var contact_damage: int = 1
@export var knockback_strength: float = 220.0
@export var damage_cooldown: float = 0.8
@export var chase_range: float = 500.0
@export var stop_distance: float = 6.0

@onready var damage_area: Area2D = $DamageArea
@onready var sprite: Sprite2D = $Sprite2D

var _health := 0
var _cooldown := 0.0
var _player: Node2D

func _ready():
	_health = max_health
	_player = _find_player()

func _physics_process(delta):
	if _cooldown > 0.0:
		_cooldown = max(_cooldown - delta, 0.0)

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	var dir := 0.0
	if _player == null or not is_instance_valid(_player):
		_player = _find_player()
	if _player:
		var to_player := _player.global_position - global_position
		if to_player.length() <= chase_range and abs(to_player.x) > stop_distance:
			dir = sign(to_player.x)

	velocity.x = dir * speed
	move_and_slide()

	if dir != 0:
		sprite.flip_h = dir < 0

	_apply_contact_damage()

func _find_player() -> Node2D:
	var node := get_tree().get_first_node_in_group("player")
	if node is Node2D:
		return node
	return null

func _apply_contact_damage() -> void:
	if _cooldown > 0.0:
		return
	var bodies := damage_area.get_overlapping_bodies()
	for body in bodies:
		if body == null:
			continue
		if body.has_method("take_damage"):
			body.take_damage(global_position, contact_damage, knockback_strength)
			_cooldown = damage_cooldown
			break

func take_damage(source_pos: Vector2, damage: int, knockback_strength: float) -> void:
	_health = max(_health - damage, 0)
	var dir := (global_position - source_pos).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.LEFT
	velocity = Vector2(dir.x * knockback_strength, -abs(knockback_strength) * 0.35)
	if _health <= 0:
		queue_free()
