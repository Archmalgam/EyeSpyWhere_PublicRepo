extends MaSt_TutorialWindow

@export
var SpawningState: State

@export
var DeathState: State

func enter(TransferredData: Dictionary = {}) -> void:
	pass
	
func exit() -> void:
	parent.FinishedSpawnIn.emit()
	
func DestroySelf():
	ForceSwitchState(DeathState)
	
func ActivateFromStasis():
	ForceSwitchState(SpawningState)
	pass
