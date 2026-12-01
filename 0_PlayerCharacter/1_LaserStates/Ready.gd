extends MaSt_DamagingPlayerLaser

@export
var ReloadingState: State

@export
var ComboState: State

func enter(TransferredData: Dictionary = {}) -> void:
	super()

func process_input(event: InputEvent) -> State:
	if event.is_action_pressed("ShootOrDrag") and GlobalVariables.ControlMode == "Body":
		
		parent.AudioPlayer.stream = parent.ShootVFX
		parent.AudioPlayer.play()
	
		if Raycast.is_colliding():
			# Trigger what happens to the hit body
			var HitTarget = Raycast.get_collider()
			HitTarget.TakeDamage(1)
			
			if GlobalVariables.EnemySpeedModifier < GlobalVariables.MaxEnemySpeedModifier:
				GlobalVariables.EnemySpeedModifier = min(
					GlobalVariables.EnemySpeedModifier + parent.ShakeOffDamageSpeed,
					GlobalVariables.MaxEnemySpeedModifier
					)
				parent.ShakeOffDamageSpeed += parent.ShakeOffDamageSpeed_Rampup
			
			if GlobalVariables.InGameState:
				return ComboState
			else:
				return null
		elif !Raycast.is_colliding():
			return ReloadingState
		else:
			print("An error Occured!!!")
			return null
			
	return null
