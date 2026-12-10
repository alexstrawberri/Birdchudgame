class_name Hitbox
extends Area2D

var Hits = 0
var Hitcooldown = 0
@export var Hit_limit = 1
@export var Damage = 20

signal HitboxHitDetected()

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Hurtbox) -> void:
	if Hits < Hit_limit and Hitcooldown <= 0:
		Hitcooldown = 0
		Hits += 1
		area.emit_signal("enemyhurt", Damage)
		emit_signal("HitboxHitDetected")
