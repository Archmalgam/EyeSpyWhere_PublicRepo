extends MaSt_Player

@export
var OperationalState: State

@export
var DeathState: State

@export
var TimeToDetermineEndOfInvulnerability: Timer

func enter(TransferredData: Dictionary = {}) -> void:
	parent.CheckPostHitInvulnerability()
	
	GlobalVariables.EnemySpeedModifier = -5.0
	
	if parent.CurrentGamemode != "Timed":
		parent.HealthPoints -= TransferredData["DamageValue"]
	else:
		parent.EnteredDamagedStateInTimedMode.emit(
			parent.TimedModeLoss
			)
	
	if parent.HealthPoints <= 0:
		ForceSwitchState(DeathState)
		
	parent.AudioPlayer.volume_db = 40
	parent.AudioPlayer.stream = parent.DamagedSound
	parent.AudioPlayer.play()
	parent.AudioPlayer.volume_db = 0
		
	parent.PostHitInvulnerabilityState = true
	ForceSwitchState(OperationalState)
	TimeToDetermineEndOfInvulnerability.start()

func DamagedTimeEnd() -> void:
	parent.CheckPostHitInvulnerability()
	pass # Replace with function body.
	
func exit():
	pass
	#get_tree().paused = false
