class_name Hitbox
extends Area2D

var Hits = 0
var Hitcooldown = 0
@export var Hit_limit = 1
@export var Damage = 20
@export var Knockback_x = 0
@export var Knockback_y = 0
@export var Stun = 0.0
@export var Hitstop = 0.0

signal HitboxHitDetected()

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Hurtbox) -> void:
	# MUST HAVE CORRECT MASK COLLISION LAYER
	
	if Hits < Hit_limit and Hitcooldown <= 0:
		Hitcooldown = 0
		Hits += 1
		area.emit_signal("characterhurt", Damage, Knockback_x * scale.x, Knockback_y, Stun)
		emit_signal("HitboxHitDetected")
		
		if Hitstop > 0:
			HitstopManager.hitstop(Hitstop)
	
