extends MaSt_DamagingPlayerLaser

@export
var ReadyState: State

@export
var TimeToReload: Timer

func enter(TransferredData: Dictionary = {}) -> void:
	# Activates Collision
	Raycast.enabled = false
	RaycastAimAssist.enabled = false
	
	parent.ShakeOffDamageSpeed = 0.1
	
	parent.AudioPlayer.stream = parent.ReloadVFX
	parent.AudioPlayer.play()
	
	parent.EnteredCooldown.emit(TimeToReload.wait_time)
	
	# Show the laser.
	RaycastMesh.hide()
	
	CheckStateAndResumeOrPauseReloadBasedOnIt()

func ReloadFinished() -> void:
	ForceSwitchState(ReadyState)
	
func CheckStateAndResumeOrPauseReloadBasedOnIt():
	if GlobalVariables.ControlMode == "Body":
		TimeToReload.start()
	elif GlobalVariables.ControlMode == "Window":
		TimeToReload.stop()
	else:
		print("Ehhh... How did this happen...")
		print("Releasing the reload anyway...")
		
func DetectControlChanged():
	CheckStateAndResumeOrPauseReloadBasedOnIt()
