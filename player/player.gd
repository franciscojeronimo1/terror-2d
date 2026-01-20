extends CharacterBody2D

@export var speed: float = 200.0
@export var jump_force: float = -400.0
@export var gravity: float = 1200.0
@export var max_health: int = 5
@export var invincible_time: float = 0.6
@export var hurt_time: float = 0.25
@export var attack_damage: int = 1
@export var attack_knockback: float = 220.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackArea
@onready var attack_shape: CollisionShape2D = $AttackArea/CollisionShape2D

var is_attacking := false
var is_hurt := false
var _facing_dir := 1.0
var _health := 0
var _invincible_timer := 0.0
var _hurt_timer := 0.0
var _attack_hits: Dictionary = {}
var _attack_base_pos := Vector2.ZERO

func _ready():
	sprite.animation_finished.connect(_on_animation_finished)
	attack_area.monitoring = false
	attack_shape.disabled = true
	_attack_base_pos = attack_area.position
	_health = max_health
	add_to_group("player")

func _physics_process(delta):
	# =======================
	# ATAQUE
	# =======================
	if Input.is_action_just_pressed("attack") and not is_attacking and not is_hurt:
		_start_attack()

	if _invincible_timer > 0.0:
		_invincible_timer = max(_invincible_timer - delta, 0.0)
	if _hurt_timer > 0.0:
		_hurt_timer = max(_hurt_timer - delta, 0.0)
		if _hurt_timer == 0.0:
			is_hurt = false

	# =======================
	# GRAVIDADE
	# =======================
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	# =======================
	# MOVIMENTO
	# =======================
	var direction := Input.get_axis("ui_left", "ui_right")
	if not is_attacking and not is_hurt:
		velocity.x = direction * speed
	elif is_attacking:
		velocity.x = 0

	# Pulo
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_attacking and not is_hurt:
		velocity.y = jump_force

	move_and_slide()

	if direction != 0 and not is_attacking and not is_hurt:
		_update_facing(direction)

	if is_attacking:
		_apply_attack_hits()

	# =======================
	# ANIMAÇÕES
	# =======================
	if is_attacking:
		return
	if is_hurt:
		sprite.play("hit")
		return
	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0:
		sprite.play("run")
	else:
		sprite.play("idle")

func _on_animation_finished():
	if sprite.animation == "attack1":
		_end_attack()

func _start_attack() -> void:
	is_attacking = true
	_attack_hits.clear()
	sprite.play("attack1")
	attack_area.monitoring = true
	attack_shape.disabled = false
	_apply_attack_hits()

func _end_attack() -> void:
	is_attacking = false
	attack_area.monitoring = false
	attack_shape.disabled = true
	_attack_hits.clear()

func _apply_attack_hits() -> void:
	var bodies := attack_area.get_overlapping_bodies()
	for body in bodies:
		if body == self:
			continue
		if _attack_hits.has(body):
			continue
		if body.has_method("take_damage"):
			body.take_damage(global_position, attack_damage, attack_knockback)
			_attack_hits[body] = true

func _update_facing(direction: float) -> void:
	_facing_dir = sign(direction)
	sprite.flip_h = _facing_dir < 0
	attack_area.position = Vector2(abs(_attack_base_pos.x) * _facing_dir, _attack_base_pos.y)

func take_damage(source_pos: Vector2, damage: int, knockback_strength: float) -> void:
	if _invincible_timer > 0.0:
		return
	_health = max(_health - damage, 0)
	_invincible_timer = invincible_time
	is_hurt = true
	_hurt_timer = hurt_time
	_end_attack()
	var dir := (global_position - source_pos).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(_facing_dir, 0)
	velocity = Vector2(dir.x * knockback_strength, -abs(knockback_strength) * 0.4)
	sprite.play("hit")
