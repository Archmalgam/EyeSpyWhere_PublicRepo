extends MaSt_TutorialWindow

@export
var DisplayingState: State

@export
var DeathState: State

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	
	parent.AudioPlayer.stream = parent.EntryNotificationSound
	parent.AudioPlayer.play()
	
	await Animations.animation_finished
	
	ForceSwitchState(DisplayingState)
	pass
	
func exit() -> void:
	parent.FinishedSpawnIn.emit()
	
func DestroySelf():
	ForceSwitchState(DeathState)
