extends Node

var PlayerCharacter: CharacterBody3D
var CurrentPlayfield: Node3D

var CurrentSceneRoot

signal ControlModeChanged

# I would try to slow down the engine instead,
# but that can muck with the other operations
# such as window spawning and UI switches.
#
# The worst fear I have is for the engine to be
# slowed down AS THE PLAYER IS ABOUT TO END THE GAMEMODE.
# Then, the whole game will be slowed down for the entirety
# of the results screen. Bye bye user experience if that happens.
var EnemySpeedModifier = 1.0 # CURRENTEnemySpeedModifier
var MaxEnemySpeedModifier = 1.0
var EnemySpeedRegainRate = 1.5

# These variables are used to track game state.
# There's probably a more modular and robust way but this
# is the method I can think of at the moment.
#
# The onus is on me to update this on EVERY _ready of a scene...

# To keep track of enemies in scene...
var MaxEnemyCount = 0
var CurrentEnemyCount = 0
var EnemiesKilled = 0

# To control bounds of which enemies can spawn in...
# I... do not think these were ever used.
var MinimumSpawnDistanceFromPlayer = 0
var MaximumSpawnDistanceFromPlayer = 0

var ControlMode = "Body" # "Window", "Body"

var CurrentScreenSize

# NOTE: THESE VALUES ARE LEGACY. THEY ARE OFF THE MARK
# BECAUSE AT THE TIME THE CAMERA WAS CENTERED AND I TOOK
# COORDINATES BASED ON THE CENTERED PART.
#
# I HAVE SINCE MOVED THE CAMERA TO THE BOTTOM LEFT CORNER.
# Just to be safe, I am hardcoding the values.
#
# Was -400, -80 screen size
var WindowBoundingBox_LeftThreshold = 0

 # +80 screen size. Was 440
var WindowBoundingBox_RightThreshold = 1920

# 0. Do not go any higher. Was -160
var WindowBoundingBox_UpperThreshold = 0

# + 70. Was 235
var WindowBoundingBox_LowerThreshold = 1080

var Default_Window_Offset_Top = 160
var Default_Window_Offset_Bottom = 100
var Default_Window_Offset_Horizontal = -120

var PlayfieldBoundingBox_UpperLeftCorner = Vector2(-40,-40)
var PlayfieldBoundingBox_BottomRightCorner = Vector2(
	1920 + 40,
	1080 + 40
)
var PlayfieldBoundingBox_Offset = 30
# End of legacy code.

# Embarassing. These variables are ONLY here for
# the "start button"...
signal KilledOutSideOfInGameState
var InGameState = false

func _ready():
	KilledOutSideOfInGameState.connect(RestartGame)
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("SwapMode"):
		if ControlMode == "Window":
			ControlMode = "Body"
		elif ControlMode == "Body":
			ControlMode = "Window"
		else:
			print("Error Detected! Not Switching!")
			
		ControlModeChanged.emit()
			
func _process(delta: float) -> void:
	if EnemySpeedModifier < MaxEnemySpeedModifier:
		EnemySpeedModifier += EnemySpeedRegainRate * delta
			
func UpdateScreenSize():
	CurrentScreenSize = get_tree(
	).current_scene.get_viewport(
	).get_visible_rect(
	).size
	
	WindowBoundingBox_LeftThreshold = 0
	
	# 0. Do not go any higher. Was -160
	WindowBoundingBox_UpperThreshold = 0

	# +80 screen size. Was 440
	WindowBoundingBox_RightThreshold = CurrentScreenSize.x

	# + 70. Was 235
	WindowBoundingBox_LowerThreshold = CurrentScreenSize.y
	
	PlayfieldBoundingBox_UpperLeftCorner = Vector2(
		-PlayfieldBoundingBox_Offset,
		-PlayfieldBoundingBox_Offset,
	)
	PlayfieldBoundingBox_BottomRightCorner = Vector2(
		CurrentScreenSize.x + PlayfieldBoundingBox_Offset,
		CurrentScreenSize.y + PlayfieldBoundingBox_Offset
	)
	
func CalculateWindowClampForDirection(Direction, DivideByTwo = false):
	var FinalCalculation
	
	if Direction == "Left":
		FinalCalculation = WindowBoundingBox_LeftThreshold - Default_Window_Offset_Horizontal
	elif Direction == "Right":
		FinalCalculation = WindowBoundingBox_RightThreshold + Default_Window_Offset_Horizontal
	elif Direction == "Upper":
		FinalCalculation = WindowBoundingBox_UpperThreshold + Default_Window_Offset_Top
	elif Direction == "Lower":
		FinalCalculation = WindowBoundingBox_LowerThreshold - Default_Window_Offset_Bottom
	
	if FinalCalculation != null:
		if !DivideByTwo:
			return FinalCalculation
		else:
			return FinalCalculation / 2
	else:
		print("Error! Can't deduce! Parameter is invalid!")
		return FinalCalculation
		
func RestartGame():
	CurrentPlayfield.InitGamemode()
	# I mean... the if statement is irrelevant, right?
	#
	# I have a greater chance of getting struck by lightning
	# than having this suddenly fail. It's always set on loadin
	# for crying out loud!
	#
	# I am going to have to refactor SO MUCH of this code
	# when I am done.
	#
	# if CurrentPlaayfield != null

#func ModifyEnemySpeed(ModificationAmount):
	#EnemySpeedModifier += ModificationAmount
