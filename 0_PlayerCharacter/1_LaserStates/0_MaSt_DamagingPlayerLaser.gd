class_name MaSt_DamagingPlayerLaser extends State

var Raycast: RayCast3D
var RaycastMesh: MeshInstance3D
var RaycastAimAssist: ShapeCast3D
var RaycastAimAssist_WideAOE: ShapeCast3D

@export
var LaserOffSetPosition = 0.5

var LaserTarget = null
var DetectedSomebody = false
var MainLaserDetectedSomebody = false

var SwitchToResumeFirstTargetAOEBehaviour = false

var PreviousBodiesInAOE = []
var CurrentFirstInAOE = null

func enter(TransferredData: Dictionary = {}) -> void:
	# Activates Collision
	Raycast.enabled = true
	RaycastAimAssist.enabled = true
	RaycastAimAssist_WideAOE.enabled = true
	
	DrawRaycast()
	
	# Show the laser.
	RaycastMesh.show()
	
func process_physics(delta: float) -> State:
	# 1.
	if RaycastAimAssist_WideAOE.is_colliding():
		
		var NumberOfCollisionsInWideAOE = RaycastAimAssist_WideAOE.get_collision_count()
		var CurrentBodies = []
		
		for x in range(NumberOfCollisionsInWideAOE):
			CurrentBodies.append(
				RaycastAimAssist_WideAOE.get_collider(x)
			)
			
		CurrentBodies.sort_custom(
			func(a,b): return (
				a.global_position.distance_squared_to(GlobalVariables.PlayerCharacter.global_position) < 
				b.global_position.distance_squared_to(GlobalVariables.PlayerCharacter.global_position)
				)
			)
			
		if CurrentBodies != PreviousBodiesInAOE:
			# Focus on 2 things:
			# Playing the entered animation for wideAOE
			# Playing the exited animation for bodies
			# not in it.
			
			var FirstInCurrentExistingBody = true
			for CurrentExistingBody in CurrentBodies:
				if !FirstInCurrentExistingBody:
					# If not the first aoe
					# This is literally every body that is not the first
					CurrentExistingBody.get_parent().AssociatedWindow.WindowBody.PlayTargetedAnimation()
				else:
					FirstInCurrentExistingBody = false
					CurrentFirstInAOE = CurrentExistingBody
					CurrentExistingBody.get_parent().AssociatedWindow.WindowBody.PlayTargetedAnimation_FirstOfWideAOE()
			pass
			
			for PreviousBody in PreviousBodiesInAOE:
				if not CurrentBodies.has(PreviousBody): #and is_instance_valid(PreviousBody):
					if !is_instance_valid(PreviousBody):
						continue

					var EnemyOwner = PreviousBody.get_owner()

					if !is_instance_valid(EnemyOwner):
						continue

					var AssociatedWindow = EnemyOwner.AssociatedWindow

					if !is_instance_valid(AssociatedWindow):
						continue

					var WindowBody = AssociatedWindow.WindowBody

					if !is_instance_valid(WindowBody):
						continue

					WindowBody.StopPlayingTargetedAnimation()
			
		# Already, if the wide AOE is not collding anything,
		# This should NOT be called.
		#
		# ... BUT JUST IN CASE...!
		#if !CurrentBodies.is_empty():
		CurrentFirstInAOE = CurrentBodies[0]
				
		PreviousBodiesInAOE = CurrentBodies
		MainLaserDetectedSomebody = false
		
		RotateTowardsTarget(
			delta, 
			CurrentBodies[0],
			parent.AutoaimStrength_WideAOE
			)
			
		
	else:
		# Setup exit function for caught bodies
		# Setup exit function specifically for the first in AOE
		if !PreviousBodiesInAOE.is_empty():
			for DetectedEnemy in PreviousBodiesInAOE:
				#if (
					#is_instance_valid(DetectedEnemy)
					#and is_instance_valid(
						#DetectedEnemy.get_owner().AssociatedWindow.WindowBody
						#)
						#):
					#DetectedEnemy.get_owner().AssociatedWindow.WindowBody.StopPlayingTargetedAnimation()
					
				# Above code results in error code:
				# ```Invalid access to property or key 'WindowBody' on a base object of type 'previously freed'.```
					
				# AI SIDE
				if !is_instance_valid(DetectedEnemy):
					continue

				var EnemyOwner = DetectedEnemy.get_owner()

				if !is_instance_valid(EnemyOwner):
					continue

				var AssociatedWindow = EnemyOwner.AssociatedWindow

				if !is_instance_valid(AssociatedWindow):
					continue

				var WindowBody = AssociatedWindow.WindowBody

				if !is_instance_valid(WindowBody):
					continue

				WindowBody.StopPlayingTargetedAnimation()
					# End of AI side
		
		PreviousBodiesInAOE = []
		CurrentFirstInAOE = null
		MainLaserDetectedSomebody = true
	
	if GlobalVariables.ControlMode == "Body":
		
		#0. Draw Raycast at all times...
		# While the body is going.
		DrawRaycast()
		
	# 2. Focus only on "gluing" to the target.
		if RaycastAimAssist.is_colliding(
		) and RaycastAimAssist.get_collider(
			0
			).is_in_group(
				"EnemyGroup"
				):
					RotateTowardsTarget(
						delta, 
						RaycastAimAssist.get_collider(0),
						parent.AutoaimStrength
						)
			
	# 3. Focus on drawing the raycast
		if Raycast.is_colliding(
		) and Raycast.get_collider().is_in_group(
				"EnemyGroup"
				):
			if (LaserTarget != Raycast.get_collider()):
				Raycast.get_collider(
				).get_parent(
				).AssociatedWindow.WindowBody.PlayTargetedAnimation_Bullseye()
			
			LaserTarget = Raycast.get_collider()
			DetectedSomebody = true
		else:
			
			if (
				# Had previously detected somebody.
				DetectedSomebody and
				
				# Previous target does exist and is valid.
				LaserTarget != null and
				is_instance_valid(LaserTarget)
			):
				var LaserTargetParent = LaserTarget.get_parent()

				if !is_instance_valid(LaserTargetParent):
					var AssociatedWindow = LaserTargetParent.AssociatedWindow
					if !is_instance_valid(AssociatedWindow):
						var WindowBody = AssociatedWindow.WindowBody
						if !is_instance_valid(WindowBody):
							if LaserTarget == CurrentFirstInAOE:
								WindowBody.PlayTargetedAnimation_FirstOfWideAOE()
							else:
								WindowBody.PlayTargetedAnimation()
			
				
			DetectedSomebody = false
			LaserTarget = null
			
			SwitchToResumeFirstTargetAOEBehaviour = true
			pass
			
	# 3 ifs...
	# 1. Wide raycast...
	# - gets all bodies and sorts them based on proximity
	# to the player body.
	# - Plays a special animation on the first window
	# - Plays special animations for all other windows
	# - Slowly curves towards the first window.
	# 
	# Now put check for other if statements
	# 2. Aimbot raycast...
	# - just orients the player to the first one hit.
	#
	# 3. Lastly... The actual hitbox...
	# Plays a special animation when colliding with current window.
	
	return null
	
func DrawRaycast():
	if Raycast.is_colliding():
		
		RaycastMesh.scale.z = -(
			parent.global_position.distance_to(
			Raycast.get_collision_point()
			)
		)
	else:
		RaycastMesh.scale.z = (
			Raycast.target_position.y
			)
		pass
		
	RaycastMesh.position.z = (
		RaycastMesh.scale.z
			# Laser position
			) / 2 + -(LaserOffSetPosition) # Offset
			
func exit():
	super()

func RotateTowardsTarget(
	delta, 
	TrackingTarget,
	AssistStrength
	):
	var Direction = (
		#RaycastAimAssist.get_collider(
			#0
			#).global_position - 
		#parent.global_position
		#).normalized()
		TrackingTarget.global_position - 
		parent.global_position
		).normalized()
	
		# AI SIDE! LEARN THIS FIRST
	var ConversionToAngle = atan2(
		-Direction.x, -Direction.z
		)
				
	parent.global_rotation.y = rotate_toward(
		parent.global_rotation.y,
		ConversionToAngle,
		AssistStrength * delta
	)
	
	var HorizontalDistance = Vector2(
		Direction.x,
		Direction.z
	).length()

	var ConversionToPitch = atan2(
		Direction.y,
		HorizontalDistance
		)
		
	parent.global_rotation.x = rotate_toward(
		parent.global_rotation.x,
		ConversionToPitch,
		parent.AutoaimStrength * delta
	)
	
	parent.YRotation = parent.rotation_degrees.y
	parent.XRotation = parent.rotation_degrees.x
	pass
