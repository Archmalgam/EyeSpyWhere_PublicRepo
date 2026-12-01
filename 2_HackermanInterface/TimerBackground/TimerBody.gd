extends RigidBody2D

@export
var CrushedDetector: Area2D

@export 
var BigClockText: Label

@export 
var SmallClockText: Label

@export
var AssociatedTimer: Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if AssociatedTimer != null:
		InitTimer(true)
		InitTimer(false)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if AssociatedTimer != null and !AssociatedTimer.is_stopped():
		UpdateTime(false)
		UpdateTime(true)
	pass
	
func UpdateTime(IsBigTime):
	# There is no need for a boolean, actually. But
	# this is in the event I want to add
	# a moment where the milliseconds
	# appear at like the last 15 seconds or something.
	#
	# .. For more tension, you know!
	#
	# ... ,although, I might not have the manpower
	# or fuel left to implement this in the jam window.
	#
	# This is for big time, the seconds.
	if IsBigTime:
		var m = int(AssociatedTimer.time_left/60)
		var s = AssociatedTimer.time_left - m * 60
		
		var CompiledText = '%d:%02d' % [m,s]
		
		BigClockText.text = CompiledText
		pass
	# And this is for small time, the milliseconds.
	else:
		var Milliseconds = (
			int(
				AssociatedTimer.time_left * 100
				) % 100
				)
				
		var CompiledText = '%02d' % [Milliseconds]
		
		SmallClockText.text = CompiledText
	pass

func InitTimer(IsBigTime):
	
	if IsBigTime:
		var m = int(AssociatedTimer.wait_time/60)
		var s = AssociatedTimer.wait_time - m * 60
		
		var CompiledText = '%d:%02d' % [m,s]
		
		BigClockText.text = CompiledText
	# And this is for small time, the milliseconds.
	else:
		var Milliseconds = (
			int(
				AssociatedTimer.wait_time * 100
				) % 100
				)
				
		var CompiledText = '%02d' % [Milliseconds]
		
		SmallClockText.text = CompiledText
	pass
	
func BeingCrushedByBody(body: Node2D) -> void:
	pass # Replace with function body.
