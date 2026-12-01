extends MaSt_TutorialWindow

@export
var TimerForEarlyDeath: Timer

func enter(TransferredData: Dictionary = {}) -> void:
	#TimerForEarlyDeath.start()
	super()
	parent.AudioPlayer.stream = parent.ClosedNotification
	parent.AudioPlayer.play()
	
	await Animations.animation_finished
	
	parent.get_parent().queue_free()


# You might be confused, why not just check for
# tree_changed?
#
# Well... I want to make it a tad more hectic, so
# If the window is on the verge of going down, then another
# might spawn in that short window.
#
# It's a simple spell ~~but quite unbreakable~~
# my pathetic attempt at some small game juice
#
# I am going to have to decide whether death should be
# mandated by the camera or the window.
#func SignalEarlyDeath() -> void:
	#pass # Replace with function body.
