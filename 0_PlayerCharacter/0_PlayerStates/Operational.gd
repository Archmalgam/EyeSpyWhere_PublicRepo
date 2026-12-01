extends MaSt_Player

@export
var DamagedState: State

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	
	VerifyControlModeAndSet()

func process_physics(delta: float) -> State:
	parent.LaserStateMachine.process_physics(delta)
	return null
	
func process_input(event: InputEvent) -> State:
	if event is InputEventMouseMotion and GlobalVariables.ControlMode == "Body":
		
		parent.YRotation -= event.relative.x * parent.MouseSensitivity
		parent.XRotation -= event.relative.y * parent.MouseSensitivity
		
		# Interesting property... Maybe we can implement
		# A quick flip, instead of a hard cap!
		#
		# ... Out of my ability at this moment.
		parent.XRotation = clamp(
			parent.XRotation, -90, 90
			)
		
		# I used AI here...
		# And it doesn't work. I might as well
		# just reuse the clamp.
		#while parent.XRotation > 90:
			#parent.XRotation = 180 - parent.XRotation
			#parent.YRotation += 180
		## If looking beyond the lower pole...
		#while parent.XRotation < -90:
			#parent.XRotation = -180 - parent.XRotation
			#parent.YRotation += 180
		# End of AI use.
		
		# Old function, handling for 
		## Works as intended, player looks
		## left and right
		#parent.rotation_degrees.y = parent.YRotation
		#
		## Works as intended (...?)
		## Player now looks everywhere...
		#parent.rotation_degrees.x = parent.XRotation
		
		# Look, I used AI to translate the mathematical
		# check I wanted into code. Then ChatGPT said,
		#
		# There's an easier way. You do know that right?
		# And gave me this. 
		#
		# leave me alone, okay?
		#
		# Not flipped
		# I couldn't even get it to work. Fuck my life.
		# FUck it. This is 5 days left before I have to submit.
		# I polish up the gameplay, the art, the sound and ship it.
		# This is significantly tougher than I thought ToT
		
		parent.rotation_degrees.x = parent.XRotation
		parent.rotation_degrees.y = parent.YRotation
		
		## Not flipped
		#if cos(parent.rotation.x) > 0.0:
			#parent.rotation_degrees.y = parent.YRotation
		## Flipped
		#else:
			#parent.rotation_degrees.y = -parent.YRotation
	
	parent.LaserStateMachine.process_input(event)
	
	return null
	
func TakeDamage(DamageValue):
	ParamsToTransfer = {"DamageValue": DamageValue}
	ForceSwitchState(DamagedState)

func DetectControlChanged():
	VerifyControlModeAndSet()
		
func VerifyControlModeAndSet():
	if GlobalVariables.ControlMode == "Body":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif GlobalVariables.ControlMode == "Window":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
