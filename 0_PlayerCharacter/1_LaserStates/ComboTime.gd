extends MaSt_DamagingPlayerLaser

@export
var ComboTimer: Timer

@export
var ReloadingState: State

@export 
var MinimumComboTime: float = 4.0

# VariableDump! This is for the figurative Gauge bar later
# down the line.
var TimeInfluenceFactor = 3.0

@export
var CurrentMaxTime = 10.0

@export
var TimeReductionOnSuccessfulHit = 0.5

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	CurrentMaxTime = 10.0
	ComboTimer.wait_time = CurrentMaxTime
	ComboTimer.start()
	
	parent.RestartComboTime.emit(ComboTimer.wait_time)
	pass

func process_input(event: InputEvent) -> State:
	if event.is_action_pressed("ShootOrDrag") and GlobalVariables.ControlMode == "Body":
		
		parent.AudioPlayer.stream = parent.ShootVFX
		parent.AudioPlayer.play()
		
		if Raycast.is_colliding():
			# Trigger what happens to the hit body
			var hit = Raycast.get_collider()
			hit.TakeDamage(1)
			
			if GlobalVariables.EnemySpeedModifier < GlobalVariables.MaxEnemySpeedModifier:
				GlobalVariables.EnemySpeedModifier = min(
					GlobalVariables.EnemySpeedModifier + parent.ShakeOffDamageSpeed,
					GlobalVariables.MaxEnemySpeedModifier
					)
				parent.ShakeOffDamageSpeed += parent.ShakeOffDamageSpeed_Rampup
			
			# Different!
			if ComboTimer.wait_time >= MinimumComboTime:
				CurrentMaxTime = max(
					CurrentMaxTime - TimeReductionOnSuccessfulHit,
					MinimumComboTime
					)
				ComboTimer.wait_time = CurrentMaxTime
				parent.RestartComboTime.emit(ComboTimer.wait_time)
				ComboTimer.start()
			return null
			# End of different!
			
		elif !Raycast.is_colliding():
			#EndComboTime()
			ComboTimer.stop()
			return ReloadingState
		else:
			return null
	#elif event.is_action_pressed("SwapMode"):
		#if GlobalVariables.ControlMode == "Window":
			#parent.EnteredWindowControlModeDuringComboTime.emit(
				#CurrentMaxTime * 3,
				#ComboTimer.wait_time * 3
			#)
		#elif GlobalVariables.ControlMode == "Body":
			#parent.ResumeComboTimeFromInactiveState.emit(
				#CurrentMaxTime,
				#ComboTimer.wait_time
			#)
		
	return null

func ComboTimeUp() -> void:
	#EndComboTime()
	ForceSwitchState(ReloadingState)
	pass
	
#func exit():
	#parent.EnteredCooldown.emit(1.5)
	#pass
	
# Just in case I want to add more to the exit in the future.
# ...
# ... Wait, don't I have an exit function for that?
#func EndComboTime():
	#parent.EndOfComboTime.emit()
	
#func DetectControlChanged():
	#if GlobalVariables.ControlMode == "Window":
		#pass
	#elif GlobalVariables.ControlMode == "Body":
		#pass
		#
#func ChangeTimer(HowToChange):
	## For now, we'll skip this.
	## But essentially I want to make the timer slow down
	## For combo time when in window mode. 
	##
	## Okay, calm down, okay, woah.
	## Identify what we need to do, as always.
	## Your goal is to get the current t
	#pass
	
