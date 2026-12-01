extends PlayfieldStage

@export
var PlayerArsenal: Node3D

@export
var HackermanScreen: Node2D

@export
var EnemiesGroup: Node3D

var MinSpawnBubbleRadius = 30
var MaxSpawnBubbleRadius = 40

@export
var EnemySlowdownOnDamageReceived = -1.2

@export
var FinalResultSupportScreen: Control

@export
var DynamicBackground: Node2D

#@export
#var HackermanCamera: Camera2D

# Bounding box for windows
# I expect this to change ALOT when I am editing the windows...
var WindowBoundingBox_UpperLeftCorner = Vector2(-400,-160)
var WindowBoundingBox_UpperRightCorner = Vector2(440,-160)
var WindowBoundingBox_LowerLeftCorner = Vector2(-400, 235)
var WindowBoundingBox_LowerRightCorner = Vector2(440, 235)
# ... Although, the top would likely never be used. I will just do this instead:
# Actually, scratch all of this. This is becoming a global variable...
#var WindowBoundingBox_LeftThreshold = -400
#var WindowBoundingBox_RightThreshold = 440
#var WindowBoundingBox_UpperThreshold = -160
#var WindowBoundingBox_LowerThreshold = 235

# Spawner. Not exactly a status machine, but what I was
# thinking is moreso just... it might as well be. It persists
# in the background, after all!
#@export
#var Spawner: StatusMachine

@export
var Boundary2D: PackedScene

@export
var Window_Basic: PackedScene

@export
var Enemy_Camera: PackedScene

@export
var TutorialWindow: PackedScene

@export
var SpeedUp1: Resource

@export
var SpeedUp2: Resource

@export
var SpeedUp3: Resource

@export
var SpeedupFinal: Resource


var CurrentResourceForCamera

var EnableSpecialSpawns = false

var SpecialEnemyCounter = 0

@export
var TimedModeTimer: Timer

@export
var TimerNode: PackedScene

@export
var SpawnQueue: Node

@export
var MinimumSpawnDelayInterval = 2.0

@export
var MaximumSpawnDelayInterval = 5.0
# End of spawner segment

@export
var CurrentExistingTimerNode: Node2D

@export
var TimeAliveCounter: Timer

@export
var SpawnFailsafe: Timer

# Start of Spawner segment
var EnemiesKilled = 0
var NumberOfTimesHit = 0
var TimeAlive = 0

var TimeAddedOnEnemyKill = 3

@export
var Tut_1: Node2D

@export
var Tut_2: Node2D

@export
var Tut_3: Node2D

@export
var Tut_4: Node2D

@export
var Tut_5: Node2D

@export
var Tut_6: Node2D

@export
var Tut_7: Node2D

var TutorialStep = 1

@export
var TutorialTrickleTimer: Timer

var TutorialFirstTime = true

@export
var EndOfDamagedTimer: Timer

@export
var TimerToUpdateOnTheEnd: float = 3.0

# MUSIC SEGMENT. MUSIC'S NOT MINE THOUGH
@export var Music1: AudioStreamMP3
@export var Music2: AudioStreamMP3
@export var Music3: AudioStreamMP3
@export var Music4: AudioStreamMP3
@export var Music5: AudioStreamMP3
@export var MusicPlayer: AudioStreamPlayer

var LastRecordToPlay = 0

var TimedModeDuration = 120

var FirstTimePlayingMusic = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalVariables.UpdateScreenSize()
	
	CurrentResourceForCamera = SpeedUp1
	
	GlobalVariables.PlayerCharacter = PlayerArsenal.PlayerBody
	GlobalVariables.CurrentPlayfield = self
	
	GlobalVariables.ControlModeChanged.connect(TutorialTrickleTimer.start)
	GlobalVariables.ControlModeChanged.connect(UpdateTimerBeforeFiring)
	
	Draw2DBoundaries()
	
	# Run Gamemode Parameters
	#InitGamemode()
	LoadStartingScene()
	
	pass # Replace with function body.\

func SpawnEnemyWithWindow(
	EnemyPath, 
	WindowPath,
	EnemyResource: Resource = null
	):
	
	# Create, instantiate and add enemy
	var Enemy = EnemyPath.instantiate()
		
	print(MinSpawnBubbleRadius)
	print(MaxSpawnBubbleRadius)
	Enemy.global_position = GetRandomPositionInSphere(MinSpawnBubbleRadius, MaxSpawnBubbleRadius)
	
	if Enemy.has_signal("AboutToDespawn"):
		Enemy.AboutToDespawn.connect(EnemyAboutToLeaveScene)
		
	if EnemyResource != null:
		Enemy.Stats = EnemyResource
	
	# Create, instantiate and add enemy window
	var EnemyWindow = WindowPath.instantiate()
	
	EnemyWindow.WindowBody.global_position = Vector2(
		randf_range(
		GlobalVariables.CalculateWindowClampForDirection("Left"),
		GlobalVariables.CalculateWindowClampForDirection("Right"),
		),
		randf_range(
		GlobalVariables.CalculateWindowClampForDirection("Upper"),
		GlobalVariables.CalculateWindowClampForDirection("Lower"),
		)
		)
	
	# Get ROTATION of the parent...
	EnemyWindow.WindowBody.EnemyPOV.rotation = Enemy.rotation
	# ... But the POSITION of the marker 3D...!
	EnemyWindow.WindowBody.EnemyPOV.global_position = Enemy.InsertionPoint.global_position
	
	# Pass bounding box parameters to the window
	
	# Make the Window and enemy known to each other
	EnemyWindow.AssociatedEnemyBody = Enemy
	Enemy.AssociatedWindow = EnemyWindow
	
	get_tree().current_scene.EnemiesGroup.add_child(Enemy)
	get_tree().current_scene.HackermanScreen.add_child(EnemyWindow)
	pass

func SpawnEnemyOnly(EnemyPath):
	var Enemy = EnemyPath.instantiate()
	add_child(Enemy)
	
func Draw2DBoundaries():
	
	var LeftBound = Boundary2D.instantiate()
	var UpBound = Boundary2D.instantiate()
	var RightBound = Boundary2D.instantiate()
	var DownBound = Boundary2D.instantiate()
	
	LeftBound.global_position = GlobalVariables.PlayfieldBoundingBox_UpperLeftCorner
	UpBound.global_position = GlobalVariables.PlayfieldBoundingBox_UpperLeftCorner
	
	DownBound.global_position = GlobalVariables.PlayfieldBoundingBox_BottomRightCorner
	RightBound.global_position = GlobalVariables.PlayfieldBoundingBox_BottomRightCorner
	
	LeftBound.global_rotation_degrees = 90
	RightBound.global_rotation_degrees = 270
	UpBound.global_rotation_degrees = 180
	
	
	HackermanScreen.add_child(LeftBound)
	HackermanScreen.add_child(RightBound)
	HackermanScreen.add_child(UpBound)
	HackermanScreen.add_child(DownBound)
	pass
	
func GetRandomPositionInSphere(LowerRad, HigherRad):
	var theta := randf() * TAU
	var phi := acos(2.0 * randf() - 1.0)
	var sin_phi := sin(phi)
	var Location = Vector3(cos(theta) * sin_phi, sin(theta) * sin_phi, cos(phi))
	
	var Distance = randf_range(LowerRad, HigherRad)
	
	return Location * Distance

# Gamemode Specific Code now!
# Start of Spawner function segment

func InitGamemode():
	MaxEnemies = 3
	TimedModeTimer.wait_time = TimedModeDuration
	TutorialTrickleTimer.stop()
	FirstTimePlayingMusic = true
	GlobalVariables.ControlModeChanged.disconnect(TutorialTrickleTimer.start)
	GlobalVariables.ControlModeChanged.disconnect(UpdateTimerBeforeFiring)
	
	for CurrentChild in HackermanScreen.get_children():
		if CurrentChild.is_in_group("TutorialWindow"):
			CurrentChild.WindowBody.CallToDestroySelf()
	
	FinalResultSupportScreen.hide()
	
	EnableSpecialSpawns = false
	TimeAddedOnEnemyKill = 3
	TimeAlive = 0
	EnemiesKilled = 0
	NumberOfTimesHit = 0
	CurrentResourceForCamera = SpeedUp1
	
	PlayerArsenal.PlayerBody.CurrentGamemode = "Timed"
	
	await get_tree().create_timer(1).timeout
	
	InitializeTimer()
	
	await get_tree().create_timer(1).timeout
	
	PlayMusic()
	
	TimedModeTimer.start()
	SpawnFailsafe.start()
	
	PlayerArsenal.PlayerBody.EnteredDamagedStateInTimedMode.connect(
		TimedModeHitPenalty
		)
		
	GlobalVariables.InGameState = true
	TimeAliveCounter.start()
	
	EnforceSpawning()
	EnforceSpawning()
	EnforceSpawning()
	pass

func EnemyAboutToLeaveScene(EnemyLeavingDetails):
	# if you want to be more specific... But I don't
	# think I have time left...
	#if EnemyLeavingDetails.has("EnemyID"):
		#pass
	
	if EnemyLeavingDetails.has(
		"DeathCause"
	) and (
		EnemyLeavingDetails["DeathCause"] == "Player"
		) and (
			GlobalVariables.InGameState
			):
		EnemiesKilled += 1
				
		if SpecialEnemyCounter > 0:
			SpecialEnemyCounter -= 1
			
		UpdateRules()
		TimedModeTimer.start(
			TimedModeTimer.time_left + TimeAddedOnEnemyKill
			)

	QueueSpawnAttempt()
	pass
	
func UpdateRules():
	# 10 kills = Speed I,
	# 20 kills = New Enemy,
	# 25 kills = Radius I,
	# 32 kills = Speed II,
	# 40 kills = Radius II,
	# 50 kills = Speed III,
	# 60 kills = Radius III
	# ... And announce final phase! NO more changes.
	
	# Yo my man... have you considered, I dunno...
	# RAISING THE F**KING MAX ENEMY CAP?!
	# WHAT FIGURATIVE DRUGS WERE YOU SMOKING WITH
	# THESE DIFFICULTY MODIFIERS?!
	if EnemiesKilled >= 80:
		MaxEnemies = 5
	elif EnemiesKilled >= 50:
		CurrentResourceForCamera = SpeedupFinal
	elif EnemiesKilled >= 45:
		MinSpawnBubbleRadius = 15
		MaxSpawnBubbleRadius = 25
	elif EnemiesKilled >= 36:
		TimeAddedOnEnemyKill = 0.5
		CurrentResourceForCamera = SpeedUp3
		MaxEnemies = 4
	elif EnemiesKilled >= 32:
		TimeAddedOnEnemyKill = 0.75
		MinSpawnBubbleRadius = 20
		MaxSpawnBubbleRadius = 30
	elif EnemiesKilled >= 26:
		TimeAddedOnEnemyKill = 1.25
		CurrentResourceForCamera = SpeedUp2
	elif EnemiesKilled >= 22:
		MinSpawnBubbleRadius = 25
		MaxSpawnBubbleRadius = 35
	elif EnemiesKilled >= 16:
		TimeAddedOnEnemyKill = 2
		EnableSpecialSpawns = true
	elif EnemiesKilled >= 8:
		TimeAddedOnEnemyKill = 2.25
		CurrentResourceForCamera = SpeedUp1
	pass
	
# ALERT! ALERT! ALERT! This is not working because
# You are getting the enemies when they are ABOUT TO DIE,
# not when they ACTUALLY die.
func EnforceSpawning():
	# Study this! AI Side!
	# Nevermind, I'm an idiot! I forgot this counts
	# The physical bodies of enemies, not windows!
	#
	# Left as is this will be a fat zero!
	#var EnemyCount = EnemiesGroup.get_children().filter(
		 #func(Enemy):
			#return Enemy.is_in_group("EnemyWindowGroup")
	#).size()
	#
	#if EnemyCount < MaxEnemies:
	# End of AI side...
	if (
		EnemiesGroup.get_child_count() < MaxEnemies
		and GlobalVariables.InGameState
		):
		if EnableSpecialSpawns:
			var Lottery = randi_range(1, 20)
			if Lottery <= 5:
				SpecialEnemyCounter = 3
				SpawnEnemyWithWindow(
					Enemy_Camera,
					Window_Basic,
					CurrentResourceForCamera
				)
			else:
				SpawnEnemyWithWindow(
					Enemy_Camera,
					Window_Basic,
					CurrentResourceForCamera
				)
		else:
			SpawnEnemyWithWindow(
				Enemy_Camera,
				Window_Basic,
				CurrentResourceForCamera
			)
			
	
func QueueSpawnAttempt(
				):
	var NewSpawnTimer = Timer.new()
	
	SpawnQueue.add_child(NewSpawnTimer)
	
	NewSpawnTimer.wait_time = randf_range(
		MinimumSpawnDelayInterval, 
		MaximumSpawnDelayInterval)
		
	NewSpawnTimer.one_shot = true
	
	NewSpawnTimer.timeout.connect(EnforceSpawning)
	NewSpawnTimer.timeout.connect(NewSpawnTimer.queue_free)
	
	NewSpawnTimer.start()
	
	# Create a timer and then upon expiry call Enquiryh
	
	EnforceSpawning()
	pass
	
	
func InitializeTimer():
	CurrentExistingTimerNode.show()
	
	# Spawn in the dead center
	#CurrentExistingTimerNode.global_position = GlobalVariables.CurrentScreenSize / 2
	CurrentExistingTimerNode.AssociatedTimer = TimedModeTimer
	
func TimedModeHitPenalty(TimeLoss):
	if TimedModeTimer.time_left > 0:
		var new_time = maxf(
			TimedModeTimer.time_left - TimeLoss,
			0.1
			)
		TimedModeTimer.start(new_time)
		
	NumberOfTimesHit += 1
	DynamicBackground.DamagedTint.play("Damaged")
	EndOfDamagedTimer.start()
	pass

# End of Spawner Functions segment

func EndOfTimedMode() -> void:
	SpawnEndScreen()
	pass # Replace with function body.

# !!! ALERT !!!
# The 2 functions you are about to see below are - in all
# honesty - hardcoded travesties that are only finding
# a home here because of running out of time! (And energy.
# And experience. Boo hoo)
#
# I am not comfortable hardcoding these but here we are.

func LoadStartingScene(EndScreenVersion = false):
	# Create a camera, with a window at a specific area.
	# This camera has a special signal where, upon
	# Activating, will begin running a scene here.
	#
	# ... The detection logic has been delegated
	# to the global variables.
	var Enemy = Enemy_Camera.instantiate()
	
	var EnemiesBody = Enemy.EnemyBody
		
	EnemiesBody.global_position = Vector3(0,0,40)
	
	if !GlobalVariables.InGameState:
		# Inert. Make this camera NEVER swim.
		EnemiesBody.StateMachine.InitState = EnemiesBody.AltInitState
		pass
	
	# Create, instantiate and add enemy window
	var EnemyWindow = Window_Basic.instantiate()
	
	if EndScreenVersion:
		EnemyWindow.WindowBody.global_position = Vector2(
		GlobalVariables.WindowBoundingBox_RightThreshold * 0.8,
		GlobalVariables.WindowBoundingBox_LowerThreshold * 0.5
		)
	else:
		
		EnemyWindow.WindowBody.global_position = Vector2(
		GlobalVariables.WindowBoundingBox_RightThreshold * 0.5,
		GlobalVariables.WindowBoundingBox_LowerThreshold * 0.65
		)
	
	# Get ROTATION of the parent...
	EnemyWindow.WindowBody.EnemyPOV.rotation = EnemiesBody.rotation
	# ... But the POSITION of the marker 3D...!
	EnemyWindow.WindowBody.EnemyPOV.global_position = EnemiesBody.InsertionPoint.global_position
	
	# Pass bounding box parameters to the window
	
	# Make the Window and enemy known to each other
	EnemyWindow.AssociatedEnemyBody = Enemy
	Enemy.AssociatedWindow = EnemyWindow
	
	get_tree().current_scene.EnemiesGroup.add_child(Enemy)
	get_tree().current_scene.HackermanScreen.add_child(EnemyWindow)
	pass
	
func SpawnEndScreen():
	FadeOutMusic()
	CurrentExistingTimerNode.hide()
	GlobalVariables.InGameState = false
	# First... clear ALL enemies on screen.
	for CurrentCamera in EnemiesGroup.get_children():
		CurrentCamera.EnemyBody.SelfDestruct()
		
	# I guess you can add a timer to wait out the explosion deaths?
	
	# Then, draw a dialog box to display number of
	# enemies killed.
	# ...
	# ... Wait, draw? Draw?! Are you mad?!
	# Make one in a separate scene and then show it
	# You gobsmacked fool!
	var m = int(TimeAlive/60)
	var s = TimeAlive - m * 60
	
	var CompiledText = '%d:%02d' % [m,s]
	
	FinalResultSupportScreen.TimeSurvived.text = str(CompiledText)
	FinalResultSupportScreen.EnemiesKilled.text = str(EnemiesKilled)
	FinalResultSupportScreen.HitsTaken.text = str(NumberOfTimesHit)
	#
	#... Then, spawn the special camera. And... that's
	# about it!
	
	TimeAliveCounter.stop()
	SpawnFailsafe.stop()
	
	FinalResultSupportScreen.show()
	LoadStartingScene(true)
	pass

func RecordTimeAlivePopoff() -> void:
	TimeAlive += 1
	pass # Replace with function body.
	
#func SpawnTutorialWindow(AnimationToPlay = "",
		#LocationOfWindow: Vector2 = Vector2(
		#GlobalVariables.WindowBoundingBox_RightThreshold * 0.5,
		#GlobalVariables.WindowBoundingBox_LowerThreshold * 0.5
		#),
		#SignalToConnect = null
		#):
	#var CurrTutorialWindow = TutorialWindow.instantiate()
	#
	#var TutorialWindowBody = CurrTutorialWindow.WindowBody
		#
	#TutorialWindowBody.global_position = LocationOfWindow
	#
	## Sprite...
	#if AnimationToPlay != "":
		#TutorialWindowBody.InitInstruction = AnimationToPlay
	#
	#if SignalToConnect != null:
		#TutorialWindow.ExitSignal = SignalToConnect
	#
	#get_tree().current_scene.HackermanScreen.add_child(TutorialWindow)
	#pass
	
func RevealTutorialWindow(TutorialWindow):
	TutorialWindow.show()

func FailureToSpawnToCapFailsafe() -> void:
	EnforceSpawning()
	EnforceSpawning()
	pass # Replace with function body.

func LaunchTutorial():
	if TutorialStep == 2:
		RevealTutorialWindow(Tut_2)
	if TutorialStep == 3:
		RevealTutorialWindow(Tut_3)
	if TutorialStep == 4:
		RevealTutorialWindow(Tut_4)
	if TutorialStep == 5:
		RevealTutorialWindow(Tut_5)
	if TutorialStep == 6:
		RevealTutorialWindow(Tut_6)
	if TutorialStep == 7:
		RevealTutorialWindow(Tut_7)
	pass


#func CheckForTutorialWindowsOnly(node: Node) -> void:
	#if node.is_in_group("TutorialWindow"):
		#LaunchTutorial()
		#TutorialStep += 1
		#pass
	#pass # Replace with function body.

func UpdateTimerBeforeFiring():
	if TutorialFirstTime:
		TutorialTrickleTimer.wait_time = TimerToUpdateOnTheEnd
		TutorialFirstTime = false

func PlayNextTutorialPhase() -> void:
	TutorialStep += 1
	LaunchTutorial()
	pass # Replace with function body.

func EndOfDamagedTimeout() -> void:
	DynamicBackground.DamagedTint.play("RESET")
	pass # Replace with function body.
	
func PlayMusic():
	
	var DecibleLevel = 0
	var RecordToPlay = randi_range(1, 5)

	while RecordToPlay == LastRecordToPlay:
		RecordToPlay = randi_range(1, 5)
		
	LastRecordToPlay = RecordToPlay
	
	if RecordToPlay == 1:
		DecibleLevel = -15
		MusicPlayer.stream = Music1
	elif RecordToPlay == 2:
		DecibleLevel = -10
		MusicPlayer.stream = Music2
	elif RecordToPlay == 3:
		DecibleLevel = -15
		MusicPlayer.stream = Music3
	elif RecordToPlay == 4:
		MusicPlayer.stream = Music4
	elif RecordToPlay == 5:
		DecibleLevel = -15
		MusicPlayer.stream = Music5
		
	if FirstTimePlayingMusic:
		FirstTimePlayingMusic = false
		
		MusicPlayer.volume_db = -80.0
		
		var MusicUp = create_tween()
		MusicUp.tween_property(
		MusicPlayer,
		"volume_db",
		DecibleLevel,
		5
		)
	else:
		MusicPlayer.volume_db = DecibleLevel
		
	MusicPlayer.play()

func MusicFinishedPlaying() -> void:
	PlayMusic()
	pass # Replace with function body.
	
func FadeOutMusic():
	var MusicFade = create_tween()
	
	MusicFade.tween_property(
		MusicPlayer,
		"volume_db",
		-80.0,
		3.0
		)
		
	MusicFade.tween_callback(MusicPlayer.stop)
