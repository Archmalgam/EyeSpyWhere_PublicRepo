extends RigidBody3D

@export
var InsertionPoint: Marker3D

@export
var StateMachine: Node

@export
var DeathParticles: CPUParticles3D

@export
var CamerasBodyVisual: AnimatedSprite3D

var CurrentSpeed

var Speed = 5
var SlowdownSpeed = Speed * 0.4

var Damage = 1
var RangeOffset = 0

@export
var AltInitState: State

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	SetStatsFromResource(get_parent().Stats)
	
	CurrentSpeed = Speed
	
	if GlobalVariables.PlayerCharacter != null:
	
		look_at(
			GlobalVariables.PlayerCharacter.global_position, 
			Vector3.UP
			)
	
	## 2. Initialize a new state machine
	StateMachine.init(
		{"parent": self}
		)
	
	if get_parent().AssociatedWindow != null:
		
		# This can be tweaked to fire a function instead, this
		# is unnecessary! You were suffering from code fever!
		# You overthinked! F**K!
		get_parent().AssociatedWindow.WindowBody.FinishedSpawnIn.connect(
			DetectWindowFinishedSpawnIn
			)
	pass
	
func _unhandled_input(event: InputEvent) -> void:
	StateMachine.process_input(event)

func _physics_process(delta: float) -> void:
	StateMachine.process_physics(delta)

func _process(delta: float) -> void:
	StateMachine.process_frame(delta)

func BodyEntersSlowdownArea(body: Node3D) -> void:
	
	if body.is_in_group("PlayerGroup"):
		StateMachine.CurrentState.SlowdownAreaEntryTriggered()
	pass # Replace with function body.

func BodyExitsSlowdownArea(body: Node3D) -> void:
	if body.is_in_group("PlayerGroup"):
		StateMachine.CurrentState.SlowdownAreaExitTriggered()
	pass # Replace with function body.

func OnCollisionWithPlayer(body: Node) -> void:
	
	if body.is_in_group("PlayerGroup"):
		StateMachine.CurrentState.CollidedWithPlayer(body)
	pass # Replace with function body.
	
func DetectWindowFinishedSpawnIn():
	StateMachine.CurrentState.HandleWindowFinishedSpawnIn()

func TakeDamage(DamageValue):
	StateMachine.CurrentState.TakeDamage(DamageValue)
	
func SelfDestruct():
	StateMachine.CurrentState.SelfDestruct()
	
func SetStatsFromResource(Stats):
	Speed = Stats.Speed
	SlowdownSpeed = Stats.SlowdownSpeed

	Damage = Stats.Damage
	RangeOffset = Stats.RangeOffset
	pass
