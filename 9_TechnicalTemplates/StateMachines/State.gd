class_name State extends Node

# NOTE! THESE ARE ALL FUNCTIONS INHERITED BY THE STATE CLASS.
# ALL STATE CLASSES WILL RUN THIS NO MATTER WHAT, UNLESS
# SPECIFICALLY CODED TO DO OTHERWISE
# Decides what animation to play
@export
var AnimationName: String

signal AttemptToChangeState(StateToChangeTo)

# Gets the parent node, that all the states will try to manipulate...
var parent

# Gets the list of animations sprites 2D...
# Made abstract as there can now be many types of anims...
var Animations

var ParamsToTransfer: Dictionary = {}

# This is probably a bad idea to only NOW put _ready
# But I really do not want to touch enter and
# risk it biting my ass down the line in let's say
# 5 days.
#
# This was flawed from the start. This literally connects
# ALL states in the known universe to listen to this.
#
# You boutta have a P5 all out attack on your UI if
# you try this, IDK.
#func _ready():
	#GlobalVariables.ControlModeChanged.connect(DetectControlChanged)
	#print("The bluetooth device, is a connected a successfully.")

# Entry and exit, nothing basic.
# Okay... upon entry... play a specific animation...!
#
# In hindsight, I should have removed TransferredData's
# auto null setter. This has given me a lot of confusion.
func enter(TransferredData: Dictionary = {}) -> void:
	if AnimationName != null and Animations != null:
		Animations.play(AnimationName)
	pass
	
func exit() -> void:
	ParamsToTransfer = {}
	pass

# Default State Functions.
func process_input(event: InputEvent) -> State:
	return null

func process_frame(delta: float) -> State:
	return null

func process_physics(delta: float) -> State:
	return null

func ForceSwitchState(
	StateToSwitchTo: State
	):
	AttemptToChangeState.emit(StateToSwitchTo)
	
# General Functions
func HandleWindowFinishedSpawnIn():
	pass
	
func TakeDamage(DamageValue):
	pass
	
func DetectControlChanged():
	pass
	
# Helper functions
func GetCoordsOnScreen():
	# Gets screen size...
	var ScreenSize = get_viewport().get_visible_rect().size
	
	var LeftmostSide = int(ScreenSize.x) * 0.1
	var RightmostSide = int(ScreenSize.x) * 0.9
	var TopmostSide = int(ScreenSize.y) * 0.1
	var BotMostSide = int(ScreenSize.y) * 0.9
	
	# Preferably, somewhere near the middle of the screen
	var XPlane = randi_range(LeftmostSide, RightmostSide)
	var YPlane = randi_range(TopmostSide, BotMostSide)
	
	return Vector2(XPlane, YPlane)
