class_name Enemy
extends StaticBody2D

@export var health = 100
var State = "Alive"
var invincibilityframes = 0
var gravitypower = 0

@export var CollisionShape: CollisionShape2D

func _physics_process(delta: float) -> void:
	if State == "Dead":
		# MUST ASSIGN COLLISION SHAPE IN INSPECTOR
		
		CollisionShape.set_deferred("disabled", true)
		if invincibilityframes > 0:
			invincibilityframes -= 1 * delta
		else:
			queue_free()
		position.y += gravitypower
		gravitypower += 1
	else:
		if invincibilityframes > 0:
			invincibilityframes -= 1
		if health <= 0:
			State = "Dead"
			gravitypower = -15
			invincibilityframes = 10

func _on_hurtbox_enemyhurt(damage: float) -> void:
	if invincibilityframes <= 0:
		health -= damage
		invincibilityframes = 0.8
		print(health)
