extends MaSt_BasicWindow

@export
var DespawningState: State

var DragStatus = false

var CursorOffset: Vector2

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	
	if TransferredData != {}:
		Animations.play(TransferredData["AnimationToInitWith"])
		
		if TransferredData.has("ArrowAnimation"):
			parent.FirstInAOEIndicator.show()
			ArrowAnimations.play(
				TransferredData["ArrowAnimation"]
				)
	pass

func process_physics(delta: float) -> State:
	
	# This is a Terrible terrible thing to do, but I am operating
	# on "Make it work first".
	#
	# Post jam I'm shoving the bloody enemy / camera down the
	# Subviewport and abolishing this terribleness.
	#
	# If I had my way the subviewport would be pointing to a 
	# camera attached to the enemy
	
	if parent.get_parent().AssociatedEnemyBody != null:
		
		var AssociatedEnemyBody = parent.get_parent().AssociatedEnemyBody.EnemyBody
	# Get ROTATION of the parent...
		parent.EnemyPOV.rotation = AssociatedEnemyBody.rotation
		
	# ... But the POSITION of the marker 3D...!
		parent.EnemyPOV.global_position = AssociatedEnemyBody.InsertionPoint.global_position
		
	return null

func process_input(event: InputEvent) -> State:
	# Check for 3 criteria:
	# Is it within the area to grab? 
	#
	# ONE MORE!
	# Is it within the overall collision area AND
	# it is clicked on?
	#
	# Is the action "ShootOrDrag"?
	# Is the current control scheme "Window" (Not body)?
	# 

	
	if (
		parent.MouseInGrabArea and
		event.is_action_pressed("ShootOrDrag") and
		GlobalVariables.ControlMode == "Window"
		):
			
			var NewArrayOfCollidersParents = GetIntersections("Both")
			
			if parent.get_owner() == NewArrayOfCollidersParents[-1]:
				MoveToFront(parent)
				
				DragStatus = true
			
				CursorOffset = (
					parent.get_global_mouse_position()
					- parent.global_position)
			
	elif (
		event.is_action_pressed("ShootOrDrag")
		and GlobalVariables.ControlMode == "Window"
		and parent.MouseInWindowBody
		):
			var NewArrayOfCollidersParents = GetIntersections("Both")
			
			if parent.get_owner() == NewArrayOfCollidersParents[-1]:
				MoveToFront(parent)
				
				
	if DragStatus:
		parent.global_position = (
			# First, calculate where the mouse drags to...
			parent.get_global_mouse_position()
			- CursorOffset
			).clamp(
				# But, but, but! Restrict it only to these values
				Vector2(
					GlobalVariables.CalculateWindowClampForDirection("Left"),
					GlobalVariables.CalculateWindowClampForDirection("Upper")
				),
				Vector2(
					GlobalVariables.CalculateWindowClampForDirection("Right"),
					GlobalVariables.CalculateWindowClampForDirection("Lower")
				)
			)
			
	if (
		event.is_action_released("ShootOrDrag") and
		DragStatus
	):
		DragStatus = false
		CursorOffset = Vector2(0,0)
	
	return null
	
func DestroyCamera():
	ForceSwitchState(DespawningState)
	
func PlayTargetedAnimation():
	Animations.play("BeingAutoaimed")
	
func StopPlayingTargetedAnimation():
	Animations.play("RESET")
	parent.FirstInAOEIndicator.hide()
	
func PlayTargetedAnimation_Bullseye():
	Animations.play("BeingTargeted")
	parent.FirstInAOEIndicator.hide()
	
func StopPlayingTargetedAnimation_Bullseye():
	Animations.play("BeingAutoaimed")
	parent.FirstInAOEIndicator.hide()

func PlayTargetedAnimation_FirstOfWideAOE():
	parent.FirstInAOEIndicator.show()
	ArrowAnimations.play("FirstAutoaimedIndicator")
	Animations.play("BeingAutoaimed")
	
func StopPlayingTargetedAnimation_FirstOfWideAOE():
	parent.FirstInAOEIndicator.hide()
	Animations.play("BeingAutoaimed")
	
func exit() -> void:
	super()
	Animations.play("RESET")
	parent.FirstInAOEIndicator.hide()
	
# HELPER FUNCTION, only exists in THIS state.
# Will not be directly called otherwise.
func MoveToFront(ThingToMoveToFront):
	if ThingToMoveToFront.HackerManScreen != null:
		ThingToMoveToFront.HackerManScreen.move_child(
			ThingToMoveToFront.get_parent(),
			#2
			ThingToMoveToFront.HackerManScreen.get_child_count() - 1
		)
	pass
	
func GetIntersections(ModeToGet = "Body"):
	var AllClicked: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
			
	if ModeToGet == "Area":
		AllClicked.collide_with_areas = true
		AllClicked.collide_with_bodies = false
	elif ModeToGet == "Both":
		AllClicked.collide_with_areas = true
	#else:
	#	AllClicked.collide_with_bodies = true... which is already true...

	AllClicked.position = parent.get_global_mouse_position()
	
	var ClickedObjects = parent.get_world_2d().direct_space_state.intersect_point(
		AllClicked
	)
	
	var ArrayOfCollidersParents = ClickedObjects.map(
		func(dict):
			return dict.collider.get_owner()
	)
	
	ArrayOfCollidersParents.sort_custom(
		func(c1, c2):
			return c1.get_index() < c2.get_index()
	)
	
	return ArrayOfCollidersParents
	
	
