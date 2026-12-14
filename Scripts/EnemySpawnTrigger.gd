class_name SpawnTrigger
extends Area2D

@export var EnemySpawns: Array[Enemy] = []
@export var CombatDoors: Array[StaticBody2D] = []

var Activated = 0

signal EnemyTriggerActive

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(_body: Node2D):
	if not Activated:
		Activated = 1
		for EnemySpawn in EnemySpawns:
			if is_instance_valid(EnemySpawn):
				EnemySpawn.process_mode = Node.PROCESS_MODE_INHERIT

func _process(_delta: float) -> void:
	if Activated:
		var EnemiesAlive = 0
		for EnemySpawn in EnemySpawns:
			if is_instance_valid(EnemySpawn):
				EnemiesAlive += 1
		for Door in CombatDoors:
			var DoorCollision: CollisionShape2D = Door.get_node("CollisionShape2D")
			DoorCollision.set_deferred("disabled", false)
			Door.visible = true
		if EnemiesAlive == 0:
			Activated = 2
			for Door in CombatDoors:
				var DoorCollision: CollisionShape2D = Door.get_node("CollisionShape2D")
				DoorCollision.set_deferred("disabled", true)
				Door.visible = false
