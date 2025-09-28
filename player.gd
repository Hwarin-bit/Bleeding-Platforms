extends CharacterBody2D
class_name Player
signal healthchanged

const SPEED = 200
const JUMP_VELOCITY = -400.0
const FRICTION = 30000
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@export var platform_scene: PackedScene = preload("res://Scenes/temporary_platform.tscn")
@onready var timer: Timer = $Timer
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var can_spawn_platform: bool = true
var maxhealth: int = 100
var health: int = 100
var respawn_position: Vector2 = Vector2(100, 100)
var is_dead: bool = false

func _ready():
	anim.play("Idle")
	timer.wait_time = 2.0
	timer.one_shot = true
	timer.timeout.connect(_on_Timer_timeout)
	emit_signal("healthchanged") # initialize health bar

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction = Input.get_axis("ui_left", "ui_right")
	var moving = false
	if direction != 0:
		velocity.x = direction * SPEED
		moving = true
		anim.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	if is_on_floor():
		if moving:
			anim.play("Walk")
		else:
			anim.play("Idle")
	else:
		if velocity.y > 0:
			anim.play("Fall")
		elif velocity.y < 0:
			anim.play("Jump")

	move_and_slide()

	if global_position.y > 1000 and not is_dead:
		_trigger_death_once()

func _process(delta):
	if is_dead:
		return

	if Input.is_action_just_pressed("activate_platform") and can_spawn_platform:
		if platform_scene != null:
			_spawn_platform()
			health -= 5
			health = max(health, 0)
			emit_signal("healthchanged")
			can_spawn_platform = false
			timer.start()
			if health <= 0:
				_trigger_death_once()

func _spawn_platform():
	var platform = platform_scene.instantiate()
	get_tree().get_current_scene().add_child(platform)
	platform.global_position = global_position + Vector2(0, 48)

func _on_Timer_timeout():
	can_spawn_platform = true

func _trigger_death_once():
	if is_dead:
		return
	is_dead = true
	_on_player_death()

func _on_player_death():
	velocity = Vector2.ZERO
	can_spawn_platform = false
	set_physics_process(false)
	if is_instance_valid(collision_shape):
		collision_shape.disabled = true

	if is_instance_valid(anim) and anim.sprite_frames.has_animation("Death"):
		anim.play("Death")
	else:
		anim.stop()

	await anim.animation_finished
	_respawn_player()

func _respawn_player():
	global_position = respawn_position
	velocity = Vector2.ZERO
	can_spawn_platform = true
	is_dead = false
	health = maxhealth
	emit_signal("healthchanged")
	if is_instance_valid(collision_shape):
		collision_shape.disabled = false
	anim.play("Idle")
	set_physics_process(true)
