extends MaSt_Player

@export
var DeactivatedState: State

@export
var ActivatedState: State

@export
var DamagedTimeTimer: Timer

@export 
var max_spin_speed: Vector3 = Vector3(10.0, 10.0, 10.0)
var random_spin_vector: Vector3

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	
	
	
	#random_spin_vector = Vector3(
		#randf_range(-max_spin_speed.x, max_spin_speed.x),
		#randf_range(-max_spin_speed.y, max_spin_speed.y),
		#randf_range(-max_spin_speed.z, max_spin_speed.z)
	#)
		
func process_physics(delta: float) -> State:
	## Speen out of control, with the magnitude of speen
	## Slowing down
	#parent.rotate_x(random_spin_vector.x * delta)
	#parent.rotate_y(random_spin_vector.y * delta)
	#parent.rotate_z(random_spin_vector.z * delta)
	#
	#parent.move_and_slide()
	##
	## Pause all movement from enemies, or significantly
	## slow them down.
	#return null
	return null
	
func exit():
	parent.global_position = Vector3(0,0,0)
	#get_tree().paused = false
