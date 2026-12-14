class_name Enemy
extends CharacterBody2D

@export var health = 100
var State = "Alive"
var invincibilityframes = 0
var AttackCooldown = 0
var StunTime = 0
@export var AttackHitboxes: Array[Hitbox] = []

@onready var Player: CharacterBody2D = get_tree().get_first_node_in_group("Player")

var distance = 0
var direction = 0
var Attacking: bool = false

@export var CollisionShape: CollisionShape2D
@export var AnimatedSprite: AnimatedSprite2D
@export var EnemyHurtbox: Hurtbox

func _enter_tree() -> void:
	if name in CheckpointManager.CheckpointKeys:
		queue_free()
	process_mode = Node.PROCESS_MODE_DISABLED

func _physics_process(delta: float) -> void:
	distance = Player.global_position.x - global_position.x
	direction = sign(distance)
	
	if StunTime > 0:
		StunTime -= 1 * delta
		AnimatedSprite.play("Stun")
	
	if State == "Dead":
		AnimatedSprite.play("Dead")
		# MUST ASSIGN COLLISION SHAPE IN INSPECTOR
		
		velocity += get_gravity() * delta * 3
		EnemyHurtbox.monitorable = false
		CollisionShape.set_deferred("disabled", true)
		
		if velocity.y > 0:
			modulate.a -= 0.04
		
		if invincibilityframes > 0:
			invincibilityframes -= 1 * delta
		else:
			CheckpointManager.StoreKey(name)
			queue_free()
	else:
		if not AnimatedSprite.is_playing():
			AnimatedSprite.play("Idle")
		
		if not is_on_floor():
			velocity += get_gravity() * delta * 2
		
		if invincibilityframes > 0:
			invincibilityframes -= 1
		if health <= 0:
			State = "Dead"
			velocity.y = -600
			invincibilityframes = 0.7
		
		if AttackCooldown > 0:
			AttackCooldown -= 1 * delta
	
	StunTime = move_toward(StunTime, 0, 1 * delta)
	
	if StunTime > 0:
		velocity.x = move_toward(velocity.x, 0, 10)
	else:
		velocity.x = move_toward(velocity.x, 0, 100)
	
	AttackManager()
	
	move_and_slide()

func _on_hurtbox_characterhurt(damage: float, knockback_x, knockback_y, Stun) -> void:
	if invincibilityframes <= 0:
		AttackCooldown = 0
		if damage == -999:
			StunTime = 3
		else:
			health -= damage
			invincibilityframes = 0.8
			print(health)
			if abs(knockback_y) > 0:
				velocity.x = knockback_x
				velocity.y = knockback_y
			if Stun > 0:
				StunTime = Stun

func AttackManager():
	for AttackHitbox: Hitbox in AttackHitboxes:
		AttackHitbox.monitoring = false
		if direction:
			AttackHitbox.scale.x = direction
		if not Attacking:
			AttackHitbox.Hits = 0
	Attacks()

func Attacks():
	pass

func SetHitbox(HitboxFrame, EndlagFrame, HitboxID):
		if AnimatedSprite.frame >= HitboxFrame and AnimatedSprite.frame < EndlagFrame:
			AttackHitboxes[HitboxID].monitoring = true
