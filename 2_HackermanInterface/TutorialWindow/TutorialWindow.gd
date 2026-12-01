extends AnimatableBody2D

@export
var StateMachine: Node

var MouseInGrabArea = false
var DragStatus = false
var MouseInWindowBody = false
var MouseInCloseBox = false

var HackerManScreen: Node2D

@export
var InstructionsToDisplay: AnimatedSprite2D

var ExitSignal = null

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
var EntryNotificationSound: AudioStreamMP3

@export
var ClosedNotification: AudioStreamMP3

@export
var AudioPlayer: AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Find the node it should be a part of...
	HackerManScreen = FindHackerManNode(HackerManDestination)

	StateMachine.init(
		{
		"parent": self,
		"Animations": get_parent().WindowAnimations
		}
		)
		
	if get_owner().InitInstruction != null:
		InstructionsToDisplay.play(get_owner().InitInstruction)
	
	#if ExitSignal != null:
		#ExitSignal.connect(ExitFunction)
		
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
	
func CallToDestroySelf():
	StateMachine.CurrentState.DestroySelf()
	
func ActivateFromStasis():
	StateMachine.CurrentState.ActivateFromStasis()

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

func EnteredClosedBox() -> void:
	MouseInCloseBox = true
	pass # Replace with function body.

func ExitedClosedBox() -> void:
	MouseInCloseBox = false
	pass # Replace with function body.
	
#func ExitFunction():
	#InstructionsToDisplay.play("Done")
	#await get_tree().create_timer(1.0).timeout
	#CallToDestroySelf()
