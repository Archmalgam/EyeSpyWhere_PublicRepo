extends MaSt_Camera

# Dummy state for debugging. Do whatever with it!
#
# ... huh... Fancy that. I'm using this for something
# OUTSIDE of debugging. Funny.

@export
var DisappearingState: State

func process_input(event: InputEvent) -> State:
	return null

func process_frame(delta: float) -> State:
	return null

func process_physics(delta: float) -> State:
	return null

func TakeDamage(DamageValue):
	if !GlobalVariables.InGameState:
		GlobalVariables.KilledOutSideOfInGameState.emit()
		ForceSwitchState(DisappearingState)
	pass
