extends Node

var Checkpoint: Vector2 = Vector2(0, 0)
var CheckpointKeys: Array = []
var EnemyKeys: Array = []

func StoreCheckpoint(location: Vector2):
	Checkpoint = location
	CheckpointKeys = EnemyKeys.duplicate()

func StoreKey(KeyName):
	EnemyKeys.append(KeyName)

func ClearCheckpoint():
	Checkpoint = Vector2(0, 0)
	EnemyKeys = []
	CheckpointKeys = []
