extends CharacterBody2D


const BASESPEED = 400.0
const JUMP_VELOCITY = -800.0
const FRICTION = 50

@onready var Sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var Hitboxes = [$PunchHitbox, $DashHitbox, $SweepHitbox]
@onready var SmokeParticles: CPUParticles2D = $CPUParticles2D
@onready var Crank: ProgressBar = $ProgressBar

var PlayerAnimation = "Idle"
var CurrentAnimPriority = 0
var SPEED = BASESPEED
var Rage = 0
var AttackCooldown = 0
var AttackFrame = 0
var AttackCombo = 0
var DashTime = 0
var AttackRecoil = [0, 0]
var MovementLock = 0
var AnimSpeedMultiplier = false

func _physics_process(delta: float) -> void:
	if CurrentAnimPriority < 1:
		CurrentAnimPriority = 0
	if not is_on_floor():
		PlayAnimation("Jump", 0.7, 0)
		if velocity.y > 0:
			velocity += get_gravity() * delta
		else:
			velocity += get_gravity() * delta * 2

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var direction := Input.get_axis("Left", "Right")
	
	if DashTime > -40:
		DashTime -= 1
		if DashTime > 0:
			PlayAnimation("Dash", 0.8, 1)
	elif Input.is_action_just_pressed("Dash") and direction:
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
	
	Crank.value = Rage
	Rage = move_toward(Rage, 0, 1 * delta)
	Rage = clamp(Rage, 0, 11)
	
	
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
		if AttackCombo == 1:
			PlayAnimation("Punch2", 2, 1.1)
		else:
			PlayAnimation("Punch", 2, 1.1)
		if DashTime > 0:
			PlayAnimation("Headbutt", 2.5, 0.8)
	
	AttackRecoil = [0, 0]
	if Sprite.animation == "Punch":
		AttackCombo = 1
		SPEED = 200
		if SetHitbox(4, 5, 0, 0, 0):
			velocity.x += Direction * 200
	if Sprite.animation == "Punch2":
		AttackCombo = 0
		SPEED = 200
		if SetHitbox(3, 4, 0, 0, 0): 
			velocity.x += Direction * 200
	if Sprite.animation == "Headbutt":
		AttackCombo = 0
		SPEED = 200
		SetHitbox(1, 5, -1200, -400, 1)
	else:
		SPEED = BASESPEED

func SetHitbox(HitboxFrame, EndlagFrame, XRecoil, YRecoil, HitboxID):
	if Sprite.frame >= HitboxFrame and Sprite.frame < EndlagFrame:
		Hitboxes[HitboxID].monitoring = true
		AttackRecoil = [XRecoil, YRecoil]
		return true
		

func _on_hitbox_hit_detected() -> void:
	Rage += 2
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
