extends MaSt_TutorialWindow

@export
var DespawningState: State

var DragStatus = false

var CursorOffset: Vector2

func enter(TransferredData: Dictionary = {}) -> void:
	#super()
	#parent.InstructionsToDisplay.play(
		#parent.InitInstruction
	#)
	pass

func process_input(event: InputEvent) -> State:
	
	# Clicking on the draggable area
	#
	# Big mistake. I could have abstracted all this logic
	# into a master window, and have both wijndows
	# inherit it. I actually wasted some time just
	# ammending the logic for both of them.
	#
	# Especially after erealising that there was a problem
	# with the stacked body / area detection logic ToT
	#
	# But interestingly enough, right... All I can do in
	# this case is call super()... I can't just amend
	# elif on the logic anyway can I?!
	# 
	# I WOULD LOVE TO EXPLORE IF I CAN?! YOU BETTER
	# GET THAT REVISION IN OR ISTG-
	
	if (
		event.is_action_pressed("ShootOrDrag") and
		GlobalVariables.ControlMode == "Window" and 
		
		parent.MouseInGrabArea
		):
			
			var NewArrayOfCollidersParents = GetIntersections("Both")
			print(NewArrayOfCollidersParents)
			print(parent.get_owner())
			print(NewArrayOfCollidersParents[-1])
			
			if parent.get_owner() == NewArrayOfCollidersParents[-1]:
				print("Match!")
				MoveToFront(parent)
				
				DragStatus = true
			
				CursorOffset = (
					parent.get_global_mouse_position()
					- parent.global_position)
	
	# Clicking on the main body, 
	# NOT the draggable area...
	elif (
		event.is_action_pressed("ShootOrDrag")
		and GlobalVariables.ControlMode == "Window"
		
		and parent.MouseInWindowBody
		):
			var NewArrayOfCollidersParents = GetIntersections("Both")
			
			print(NewArrayOfCollidersParents)
			print(parent.get_owner())
			print(NewArrayOfCollidersParents[-1])
			
			if parent.get_owner() == NewArrayOfCollidersParents[-1]:
				print("Match!")
				MoveToFront(parent)
	
	if (
		event.is_action_pressed("ShootOrDrag")
		and GlobalVariables.ControlMode == "Window"
		
		and parent.MouseInCloseBox
	):
		var NewArrayOfCollidersParents = GetIntersections("Both")
		
		
		if parent.get_owner() == NewArrayOfCollidersParents[-1]:
			MoveToFront(parent)
			DestroySelf()
		pass
				
				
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
	
	# First, run a check to see if
	# The window is above everyone else.
	# ... On top of mouse ever cancelled button.
	
	return null
	
# HELPER FUNCTION, only exists in THIS state.
# Will not be directly called otherwise.
func MoveToFront(ThingToMoveToFront):
	if ThingToMoveToFront.HackerManScreen != null:
		ThingToMoveToFront.HackerManScreen.move_child(
			ThingToMoveToFront.get_parent(),
			#2
			ThingToMoveToFront.HackerManScreen.get_child_count() - 1
		)
		
		print("Fired~")
	else:
		print("DoofusJerry, aren't you?>")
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
	
func DestroySelf():
	ForceSwitchState(DespawningState)
