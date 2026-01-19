extends CharacterBody2D

@export var speed: float = 200.0
@export var jump_force: float = -400.0
@export var gravity: float = 1200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var is_attacking := false

func _ready():
	sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(delta):
	# =======================
	# ATAQUE
	# =======================
	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		sprite.play("attack1")
		print("atacou")
		return # impede trocar animação/movimento durante ataque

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
	velocity.x = direction * speed

	# Pulo
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_force

	move_and_slide()

	# =======================
	# ANIMAÇÕES
	# =======================
	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0:
		sprite.play("run")
	else:
		sprite.play("idle")

	# Virar sprite
	if direction != 0:
		sprite.flip_h = direction < 0

func _on_animation_finished():
	if sprite.animation == "attack1":
		is_attacking = false
