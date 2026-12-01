extends MaSt_Camera

@export
var DeathState: State

@export
var SwimmingState: State
	
func HandleWindowFinishedSpawnIn():
	ForceSwitchState(SwimmingState)
	
func SelfDestruct():
	ParamsToTransfer = {
		"EnemyID": self,
		"DeathCause" : "SelfDestruct_Cleanup"
		}
		
	ForceSwitchState(DeathState)
	pass
