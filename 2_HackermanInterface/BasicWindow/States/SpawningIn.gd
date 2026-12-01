extends MaSt_BasicWindow

@export
var DisplayingState: State

@export
var DelayBeforeInitatingAttack: float

var PassedAnimation = ""
var PassedArrowAnimation = null

func enter(TransferredData: Dictionary = {}) -> void:
	if parent.get_parent().AssociatedEnemyBody != null:
		
		var AssociatedEnemyBody = parent.get_parent().AssociatedEnemyBody.EnemyBody
	# Get ROTATION of the parent...
		parent.EnemyPOV.rotation = AssociatedEnemyBody.rotation
		
	# ... But the POSITION of the marker 3D...!
		parent.EnemyPOV.global_position = AssociatedEnemyBody.InsertionPoint.global_position
		
	super()
	
	parent.AudioStreamDevice.stream = parent.EntrySound
	parent.AudioStreamDevice.play()
	
	ForceSwitchState(DisplayingState)
	pass
	
func exit() -> void:
	await get_tree().create_timer(
		DelayBeforeInitatingAttack
		).timeout
	parent.FinishedSpawnIn.emit()
	ParamsToTransfer = {
		AnimationToInitWith = PassedAnimation
		}
		
	if PassedArrowAnimation != null:
		ParamsToTransfer["ArrowAnimation"] = PassedArrowAnimation
	
# Animation Queues
func PlayTargetedAnimation():
	PassedAnimation = "BeingAutoaimed"
	
func StopPlayingTargetedAnimation():
	PassedAnimation = "RESET"
	
func PlayTargetedAnimation_Bullseye():
	PassedAnimation = "BeingTargeted"
	
func StopPlayingTargetedAnimation_Bullseye():
	PassedAnimation = "BeingAutoaimed"

func PlayTargetedAnimation_FirstOfWideAOE():
	PassedAnimation = "BeingAutoaimed"
	PassedArrowAnimation = "FirstAutoaimedIndicator"
	
func StopPlayingTargetedAnimation_FirstOfWideAOE():
	PassedAnimation = "BeingAutoaimed"
