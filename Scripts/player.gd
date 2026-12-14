extends CharacterBody2D


const BASESPEED = 400.0
const JUMP_VELOCITY = -1200.0
const FRICTION = 50

@onready var Sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var Hitboxes: Array[Hitbox] = [$PunchHitbox, $DashHitbox, $SweepHitbox, $UppercutHitbox, $OverheadHitbox, $BurstHitbox, $BlockHitbox]
@onready var PlayerSFX: Array[AudioStreamPlayer] = [$DashSound, $BlockSound, $BurstSound, $PunchSound, $PunchSound3, 
$PunchSound4, $UppercutSound, $KickSound, $OverheadSound, $DashSoundAttack, $BlockHit, $HurtSound, $Hitsound1, $Hitsound2]
@onready var Particles: Array[CPUParticles2D] = [$BurstFocus, $BurstActivation, $BlockEffect]
@onready var Crank: TextureRect = $Camera2D/Crank
@onready var HealthBar: TextureProgressBar = $Camera2D/HealthBar

var Jumping = 0
var CoyoteTime = 0
var PlayerAnimation = "Idle"
var CurrentAnimPriority = 0
var SPEED = BASESPEED
var Rage = 0
var AttackCooldown = 0
var AttackFrame = 0
var AttackCombo = 0
var DashTime = -40
var AttackRecoil = [0, 0]
var MovementLock = 0
var AnimSpeedMultiplier = false
var Health = 200
var BlockTime = -1
var MercyFrames = 0

func _ready() -> void:
	Crank.rotation = -2.5
	if CheckpointManager.Checkpoint == Vector2(0, 0):
		CheckpointManager.StoreCheckpoint(global_position)
	else:
		global_position = CheckpointManager.Checkpoint

func _physics_process(delta: float) -> void:
	if CurrentAnimPriority < 1:
		CurrentAnimPriority = 0
	if is_on_floor():
		Jumping = 0
		CoyoteTime = 10
	else:
		PlayAnimation("Jump", 0.7, 0)
		if velocity.y > 100 or Jumping == 0:
			velocity += get_gravity() * delta * 2
		elif velocity.y < -100:
			velocity += get_gravity() * delta * 3
		else:
			velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_pressed("Jump"):
		if CoyoteTime > 0:
			CoyoteTime -= 1
		if is_on_floor() or CoyoteTime > 0:
			if CurrentAnimPriority < 2 or Sprite.frame > 4:
				CoyoteTime = 0
				Jumping = 1
				velocity.y = JUMP_VELOCITY
	elif Jumping == 1 and velocity.y < 0:
		Jumping = 0
		velocity.y = velocity.y * 0.3
	
	var direction := Input.get_axis("Left", "Right")
	
	if DashTime > -40:
		DashTime -= 1
		if DashTime > 0:
			PlayAnimation("Dash", 0.8, 1)
	elif Input.is_action_just_pressed("Dash") and direction:
		if CurrentAnimPriority < 2 or Sprite.frame > 4:
			PlayerSFX[0].play()
			DashTime = 20
			velocity.x += 2000 * direction
	
	if MovementLock > 0:
		MovementLock -= 1 * delta
	if direction and MovementLock <= 0:
		PlayAnimation("Walk", 0.5, 1)
		if direction < 0:
			Sprite.flip_h = true
		else:
			Sprite.flip_h = false
		if abs(velocity.x) < (SPEED + Rage * 50) or sign(velocity.x) != direction:
			velocity.x = move_toward(velocity.x, direction * (SPEED + Rage * 50), 200)
	else:
		if is_on_floor() and CurrentAnimPriority < 1:
			CurrentAnimPriority = 0
			Sprite.play("Idle")
		PlayAnimation("Idle", 0, 0)
	velocity.x = move_toward(velocity.x, 0, FRICTION)
	
	var CrankTargetRotation = 3.8 * ((Rage + 0.01) / 11) - 2.5
	
	Crank.rotation = lerp_angle(Crank.rotation, CrankTargetRotation, 4 * delta)
	Rage = move_toward(Rage, 0, 1 * delta)
	Rage = clamp(Rage, 0, 11)
	
	if Rage > 4.9:
		Health -= Rage / 2 * delta
	
	BlockTime = move_toward(BlockTime, -1, 1 * delta)
	MercyFrames = move_toward(MercyFrames, 0, 1 * delta)
	
	HealthBar.value = Health
	
	if Health <= 0:
		print(CheckpointManager.CheckpointKeys)
		print(CheckpointManager.EnemyKeys)
		get_tree().reload_current_scene()
	
	if CurrentAnimPriority > 0:
		Sprite.speed_scale = 1 + (Rage * 0.1) * AnimSpeedMultiplier
	else:
		Sprite.speed_scale = 1
	
	ManageAttacks(direction)
	move_and_slide()

func PlayAnimation(AnimName, AnimPriority, SpeedScaleMultiplier):
	if Sprite.animation == AnimName:
		Sprite.play(AnimName)
		CurrentAnimPriority = AnimPriority
		AnimSpeedMultiplier = SpeedScaleMultiplier
	elif AnimPriority > CurrentAnimPriority:
			Sprite.play(AnimName)
			CurrentAnimPriority = AnimPriority
			AnimSpeedMultiplier = SpeedScaleMultiplier
			return true

func _on_animated_sprite_2d_animation_finished() -> void:
	CurrentAnimPriority = 0
	Sprite.play("Idle")

func ManageAttacks(Direction):
	for AttackHitbox: Hitbox in Hitboxes:
		AttackHitbox.monitoring = false
		if Direction:
			AttackHitbox.scale.x = Direction
		if CurrentAnimPriority < 2:
			AttackHitbox.Hits = 0
	
	if AttackCooldown > 0:
		AttackCooldown -= 1
	elif Input.is_action_just_pressed("Attack"):
		if is_on_floor():
			if AttackCombo == 1:
				PlayAnimation("Punch2", 2, 1.35)
			else:
				PlayAnimation("Punch", 2, 1.35)
			if Input.is_action_pressed("Up"):
				PlayAnimation("Uppercut", 2.1, 1)
				
			if Input.is_action_pressed("Down"):
				PlayAnimation("Kick", 2.1, 1.35)
				
		else:
			PlayAnimation("Overhead", 2.4, 0.9)
		if DashTime > 0:
			PlayAnimation("Headbutt", 2.5, 0.8)
			PlayerSFX[9].play()
	
	if Input.is_action_just_pressed("Block") and BlockTime == -1:
		if PlayAnimation("Block", 2, 0):
			BlockTime = 0
			PlayerSFX[1].play()
	
	if Input.is_action_just_pressed("Burst") and Rage > 2:
		PlayAnimation("Burst", 3, 0)
		Particles[0].emitting = true
		PlayerSFX[2].play()
	
	if Sprite.animation == "Burst":
		if SetHitbox(2, 3, 0, 0, 5):
			Hitboxes[5].Damage = (Rage + 2) * 13
			if Rage > 6:
				Hitboxes[5].Stun = 1
			else:
				Hitboxes[5].Stun = 0
			Particles[1].emitting = true
			Rage = 0
	
	if BlockTime > 0:
		Hitboxes[6].monitoring = true
		BlockTime = 0
	
	AttackRecoil = [0, 0]
	if Sprite.animation == "Punch":
		AttackCooldown = 0.01
		AnimationAttachedSound(randi_range(3, 5), 0.4)
		AttackCombo = 1
		SPEED = 100
		if SetHitbox(3, 4, 0, 0, 0):
			velocity.x += Direction * 200
	elif Sprite.animation == "Punch2":
		AttackCooldown = 0.01
		AnimationAttachedSound(randi_range(3, 5), 0.4)
		AttackCombo = 0
		SPEED = 100
		if SetHitbox(2, 3, 0, 0, 0): 
			velocity.x += Direction * 200
	elif Sprite.animation == "Headbutt":
		AttackCombo = 0
		SPEED = 200
		SetHitbox(1, 5, -1200, -400, 1)
	elif Sprite.animation == "Overhead":
		AnimationAttachedSound(8, 0.1)
		AttackCombo = 0
		SetHitbox(2, 3, 0, 0, 4)
	elif Sprite.animation == "Uppercut":
		AnimationAttachedSound(6, 0.5)
		AttackCombo = 0
		SPEED = 100
		SetHitbox(4, 5, 0, 0, 3)
	elif Sprite.animation == "Kick":
		AnimationAttachedSound(7, 0.4)
		AttackCombo = 0
		SPEED = 200
		SetHitbox(2, 3, 0, 0, 2)
	else:
		SPEED = BASESPEED

func AnimationAttachedSound(SoundID: int, animspeed: float):
	if Sprite.frame < 1 and Sprite.frame_progress < animspeed:
		PlayerSFX[SoundID].play()

func SetHitbox(HitboxFrame, EndlagFrame, XRecoil, YRecoil, HitboxID):
	if Sprite.frame >= HitboxFrame and Sprite.frame < EndlagFrame:
		Hitboxes[HitboxID].monitoring = true
		AttackRecoil = [XRecoil, YRecoil]
		return true

func _on_hitbox_hit_detected() -> void:
	Rage += 2
	PlayerSFX[randi_range(12, 13)].play()
	var direction = 1 - int(Sprite.flip_h) * 2
	if abs(AttackRecoil[0]) > 0:
		MovementLock = abs(AttackRecoil[0]) / 1400
		velocity.x = AttackRecoil[0] * direction
		velocity.y = AttackRecoil[1]
	if Sprite.animation == "Headbutt":
		AttackCooldown = 7
		DashTime = 0
		CurrentAnimPriority = 1
		AnimSpeedMultiplier = 0
		Sprite.play("ImpactSuccess")
	if Sprite.animation == "Burst":
		Health += Hitboxes[5].Damage * 0.3

func _on_hurtbox_characterhurt(damage: float, _knockback_x, _knockback_y, _Stun) -> void:
	if Sprite.animation == "Block" and Sprite.frame < 4:
		PlayerSFX[10].play()
		print("BLOCK!")
		BlockTime = 1
		Health += 10
		MercyFrames = 0.2
		Particles[2].emitting = true
	else:
		PlayerSFX[11].play()
		if MercyFrames <= 0:
			Health -= damage
			MercyFrames = 0.2
