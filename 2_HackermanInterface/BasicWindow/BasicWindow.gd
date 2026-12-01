extends AnimatableBody2D

@export
var EnemyPOV: Camera3D

@export
var StateMachine: Node
@export
var FirstInAOEIndicator: Path2D

var MouseInGrabArea = false
var DragStatus = false
var MouseInWindowBody = false

var HackerManScreen: Node2D

# Boundaries for preventing the
# window from going offscreen and
# thus being inaccessible.
#
# I WOULD put these here, put I put them in globalvariables instead
#var UpperClampLimit
#var LeftClampLimit
#var RightClampLimit
#var LowerClampLimit

# Simple signal just to let the corresponding camera
# know it has finished spawning in
signal FinishedSpawnIn

@export
var HackerManDestination: String = "HackermanScreen"

@export
var EntrySound: AudioStreamMP3

@export
var EndSound: AudioStreamMP3

@export
var AudioStreamDevice: AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Find the node it should be a part of...
	HackerManScreen = FindHackerManNode(HackerManDestination)

	StateMachine.init(
		{
		"parent": self,
		"Animations": get_parent().WindowAnimations,
		"ArrowAnimations": get_parent().ArrowAnimations
		}
		)
		
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	StateMachine.process_input(event)

func _physics_process(delta: float) -> void:
	StateMachine.process_physics(delta)
#
func _process(delta: float) -> void:
	StateMachine.process_frame(delta)
	
func FindHackerManNode(StringToMatch: String):
	# Gets the first parent
	var current = get_parent()
	
	# While current isn't null, and thus means no parents left...
	while current != null:
		
		# If the current node is who we need:
		if current.name == StringToMatch:
			# Return the parent node
			return current
		
		# else... (else is not needed here but helps with readability)
		else:
			# Get the next parent
			current = current.get_parent()
	return null
	
func CallToDestroyCamera():
	StateMachine.CurrentState.DestroyCamera()
	
func PlayTargetedAnimation():
	StateMachine.CurrentState.PlayTargetedAnimation()

func StopPlayingTargetedAnimation():
	StateMachine.CurrentState.StopPlayingTargetedAnimation()
	
func PlayTargetedAnimation_Bullseye():
	StateMachine.CurrentState.PlayTargetedAnimation_Bullseye()

func StopPlayingTargetedAnimation_Bullseye():
	StateMachine.CurrentState.StopPlayingTargetedAnimation_Bullseye()

func PlayTargetedAnimation_FirstOfWideAOE():
	StateMachine.CurrentState.PlayTargetedAnimation_FirstOfWideAOE()

func StopPlayingTargetedAnimation_FirstOfWideAOE():
	StateMachine.CurrentState.StopPlayingTargetedAnimation_FirstOfWideAOE()

func MouseEnteredWindowBody() -> void:
	MouseInWindowBody = true
	pass # Replace with function body.

func MouseExitedWindowBody() -> void:
	MouseInWindowBody = false
	pass # Replace with function body.

func MouseEnteredGrab() -> void:
	MouseInGrabArea = true

func MouseExitedGrab() -> void:
	MouseInGrabArea = false
