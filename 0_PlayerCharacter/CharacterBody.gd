extends CharacterBody3D

var MouseSensitivity: float = 0.25

@export
var LaserRaycastMasterNode: Node3D

@export
var PlayerStateMachine: Node
@export
var LaserStateMachine: Node

var HealthPoints = 3

var YRotation: float = 0.0
var XRotation: float = 0.0

var PostHitInvulnerabilityState = false

var TimedModeLoss = 15.0

signal EnteredDamagedStateInTimedMode(VariableToPass)

signal DeathHasOccurred

var CurrentGamemode

# This is for the laser!
var ShakeOffDamageSpeed = 0.1
var ShakeOffDamageSpeed_Rampup = 0.2
# End of laser segment!

# this is also for the laser!
var AutoaimStrength = 2
var AutoaimStrength_WideAOE = 0.2

# If I had my way, these would be the states and the
# HUD would then listen to them.
#
# I WOULD expend time on this matter but I am on a time
# crunch, so... Post-game jam I'll look into it!
#signal StartComboTime(ComboDuration)
signal RestartComboTime(ComboDuration)
signal EnteredCooldown(CooldownDuration)
#signal EnteredWindowControlModeDuringComboTime(
	#ComboMaxDuration,
	#ComboDuration
	#)
#signal ResumeComboTimeFromInactiveState(
	#ComboMaxDuration,
	#ComboDuration
	#)

@export
var DamagedSound: AudioStreamMP3

@export var ShootVFX: AudioStreamMP3
@export var ReloadVFX: AudioStreamMP3

@export
var AudioPlayer: AudioStreamPlayer2D
#
#@export 
#var DebugCamera: Camera3D
#@export
#var DebugDiamond: MeshInstance3D
func _ready():
	
	PlayerStateMachine.init({"parent": self})
	LaserStateMachine.init({
		"parent": self,
		"Raycast": LaserRaycastMasterNode.Raycast,
		"RaycastMesh": LaserRaycastMasterNode.RaycastedMesh,
		"RaycastAimAssist": LaserRaycastMasterNode.AimAssist,
		"RaycastAimAssist_WideAOE": LaserRaycastMasterNode.AimAssist_WideAOE
		}
		)
	
	pass
	
func _unhandled_input(event: InputEvent) -> void:
	PlayerStateMachine.process_input(event)

func _physics_process(delta: float) -> void:
	PlayerStateMachine.process_physics(delta)

func _process(delta: float) -> void:
	PlayerStateMachine.process_frame(delta)
	
func TakeDamage(DamageValue):
	PlayerStateMachine.CurrentState.TakeDamage(DamageValue)

func CheckPostHitInvulnerability():
	if !PostHitInvulnerabilityState:
		set_collision_layer_value(2, false)
		set_collision_mask_value(3, false)
		PostHitInvulnerabilityState = true
	else:
		set_collision_layer_value(2, true)
		set_collision_mask_value(3, true)
		PostHitInvulnerabilityState = false
		#print(-global_transform.basis.z)
		
#func _physics_process(delta: float) -> void:
	#if DamagingLaserRaycast.is_colliding():
		#var hit = DamagingLaserRaycast.get_collider()
		#
		#LaserIndicator.scale.z = -(
			#global_position.distance_to(
			#DamagingLaserRaycast.get_collision_point()
			#)
		#)
	#else:
		#LaserIndicator.scale.z = (
			#DamagingLaserRaycast.target_position.y
			#)
		#pass
		#
	#LaserIndicator.position.z = (
		#LaserIndicator.scale.z
			## Laser porition
			#) / 2 + -(1.5) # Offset
	#pass
