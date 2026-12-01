extends MaSt_Player

@export
var OperationalState: State

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	ForceSwitchState(OperationalState)

func exit():
	pass
