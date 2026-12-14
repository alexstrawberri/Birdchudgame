class_name RangedEnemy
extends Enemy

const PROJECTILE_SPEED = 2
var ProjectileFired = false
var PressureTime = 0
var TargetDirection = 0

@export var SPEED = 300
@export var ProjectileFrame = 6
@export var EnemyProjectile: PackedScene
@export var AttackSound: AudioStreamPlayer2D
@export var ATTACK_RANGE = 400

func _ready() -> void:
	AnimatedSprite.play("Idle")

func _process(delta: float) -> void:
	if not State == "Dead" and StunTime <= 0:
		
		if direction > 0:
			AnimatedSprite.flip_h = false
		elif direction < 0:
			AnimatedSprite.flip_h = true
		
		if is_on_wall() and is_on_floor():
			velocity.y = -1000
		
		if AttackCooldown <= 0:
			if abs(distance) > ATTACK_RANGE and abs(distance) < ATTACK_RANGE + 100 or PressureTime > 1:
				PressureTime = 0
				AnimatedSprite.play("Throw")
				AttackSound.play()
				AttackCooldown = 2
			else:
				PressureTime += 1 * delta
				if not Attacking:
					if abs(distance) < ATTACK_RANGE:
						direction = direction * -1
					velocity.x = move_toward(velocity.x, direction * SPEED, 200)
					AnimatedSprite.play("Walk")

func Attacks():
	Attacking = true
	
	if AnimatedSprite.animation == "Throw":
		if AnimatedSprite.frame < ProjectileFrame - 1:
			TargetDirection = Vector2(Vector2(Player.global_position.x, Player.global_position.y - 130) - Vector2(global_position.x, global_position.y - 50))
		
		if AnimatedSprite.frame == ProjectileFrame and not ProjectileFired:
			var CanHead: Projectile = EnemyProjectile.instantiate()
			CanHead.position = position
			CanHead.position.y -= 50
			CanHead.linear_velocity = Vector2(TargetDirection * PROJECTILE_SPEED)
			get_tree().current_scene.add_child(CanHead)
			
			ProjectileFired = true
			
	else:
		Attacking = false
		ProjectileFired = false
