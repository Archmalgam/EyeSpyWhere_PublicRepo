extends Node

@export
var InitState : State
var CurrentState : State

var AdditionalParams: Dictionary = {}

# Creation of the state machine, for a specific instance
# And believe me, there will be LOTS of such instances.
func init(DictionaryToInitializeWith: Dictionary):
	GlobalVariables.ControlModeChanged.connect(DetectControlChanged)
	
	# Gets EVERY state node under the state machine...	
	for child in get_children():
		for DictionaryKey in DictionaryToInitializeWith:
			# ... and sets their parent.
			
			child[DictionaryKey] = DictionaryToInitializeWith[DictionaryKey]
			#child.Animations = AnimationSet
		
			# SPECIFICALLY just for checking its children
			# To see if they are calling a specific function, and
			# if they are then take whatever is from the signal and
			# just pass it to the relevant function
			#
			# It took me an hour to figure this out how can this be
			# I coded so many other projects prior why am I born this way
			# Is it the genes is it the lack of sleep is it the infectious
			# stupidity of my beloved friends is it life being a bish is 
			# it the circumstances in which I'm born I hate this I hate
			# this I hate this aaaaaaaaaa
			child.AttemptToChangeState.connect(ForceStateChange)
	pass
	
	ChangeState(InitState)
	
# All logic associated with changing states.
func ChangeState(
	StateToChangeTo,
	):
		
	if StateToChangeTo:
		var ParamsToTransfer: Dictionary = {}
		
		# Fow now, think of it as TWO states. State A (Current state)
		# And state B (State to change to)
		
		if CurrentState:
			# First, saves the parameters of the CURRENT state.
			# State A's transferred params are being held by the
			# State machine.
			ParamsToTransfer = CurrentState.ParamsToTransfer
			
			# Then, they are being CLEARED. Note that the state
			# machine's copy of params are still in memory.
			#
			# By default, anyway. This won't work if exit() 
			# so happens to be overridden.
			CurrentState.exit() # This has been configured to clear...
			
		# Saves the current state for reference by the state machine...
		# This makes it so that all processes function on THIS state now.
		CurrentState = StateToChangeTo
		
		# And then, runs the state.
		# Note that this doesn't automatically
		# Assign ParamsToTransfer to any variable.
		# The idea is to make it so that the params are
		# ONLY known during entry.
		CurrentState.enter(ParamsToTransfer)

func process_physics(delta: float) -> void:
	var new_state = CurrentState.process_physics(delta)
	ChangeState(new_state)

func process_input(event: InputEvent) -> void:
	var new_state = CurrentState.process_input(event)
	ChangeState(new_state)

func process_frame(delta: float) -> void:
	var new_state = CurrentState.process_frame(delta)
	ChangeState(new_state)
	
func ForceStateChange(StateToChangeTo) -> void:
	if StateToChangeTo:
		ChangeState(StateToChangeTo)

func DetectControlChanged():
	CurrentState.DetectControlChanged()
