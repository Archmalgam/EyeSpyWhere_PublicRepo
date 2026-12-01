extends MaSt_DamagingPlayerLaser

@export
var ReadyState: State

func enter(TransferredData: Dictionary = {}) -> void:
	ForceSwitchState(ReadyState)
	pass

func process_physics(delta: float) -> State:
	return null
