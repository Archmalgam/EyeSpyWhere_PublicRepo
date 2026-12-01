extends MaSt_Camera

@export
var DisappearState: State

func enter(TransferredData: Dictionary = {}) -> void:
	parent.CurrentSpeed = parent.Speed

func process_physics(delta: float) -> State:
	parent.linear_velocity = (
		(
			-parent.global_transform.basis.z
		* parent.CurrentSpeed
		) * GlobalVariables.EnemySpeedModifier
	)
	return null
	
func SlowdownAreaEntryTriggered():
	
	parent.CurrentSpeed = parent.SlowdownSpeed
	pass 

func SlowdownAreaExitTriggered():
	parent.CurrentSpeed = parent.Speed
	pass
	
func CollidedWithPlayer(body):
	body.TakeDamage(1)
	ParamsToTransfer = {
		"EnemyID": self,
		"DeathCause" : "Damaged_Player"
		}
	ForceSwitchState(DisappearState) # Returns disappear state
	
# In hindsight, I probably could have
# Just used TakeDamage to cleanup the stage on timeout
#
# Alas, it is too late now.
# Revision, my friend, revision!
#
# How can this be, as well... I studied quite a lot!
#
# Guess I'm not used to THIS level of IoT?!
func TakeDamage(DamageValue):
	# Immediately disappear... I'm just going to assume
	# that the camera only has 1 hp.
	#
	# In the future, maybe this won't be the case.
	# For now, I'm too ametuer a programmer to think
	# Any further.
	ParamsToTransfer = {
		"EnemyID": self,
		"DeathCause" : "Player"
		}
	ForceSwitchState(DisappearState)
	
func SelfDestruct():
	ParamsToTransfer = {
		"EnemyID": self,
		"DeathCause" : "SelfDestruct_Cleanup"
		}
		
	ForceSwitchState(DisappearState)
	pass
