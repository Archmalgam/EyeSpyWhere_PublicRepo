extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%NumOfPeopleDead.text = str(GlobalVariables.FinalAlivent)
	%NumOfPeopleSaved.text = str(GlobalVariables.FinalAlive)
	
	GlobalVariables.HaveNotCompletedTheGameYet = true
	pass # Replace with function body.
	
	
func _on_button_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://Scenes/MainPlayfield/Playfield.tscn"
		)
	pass # Replace with function body.
