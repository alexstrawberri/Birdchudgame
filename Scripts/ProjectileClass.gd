class_name Projectile
extends RigidBody2D

@export var BreakOnImpact: bool
@export var ProjectileHitbox: Hitbox

@export var Lifespan = 5
var Decay = 0

func _physics_process(delta: float) -> void:
	if Decay > 0:
		Decay -= 1 * delta
		modulate.a -= 0.05
		ProjectileHitbox.monitorable = false
		if Decay <= 0:
			queue_free()
	else:
		Lifespan -= 1 * delta
		contact_monitor = true
		max_contacts_reported = 1
		
		if BreakOnImpact and get_contact_count() > 0:
			modulate.a = 0.5
			Decay = 0.3
		if Lifespan <= 0:
			queue_free()

func _on_hitbox_hit_detected() -> void:
	queue_free()
