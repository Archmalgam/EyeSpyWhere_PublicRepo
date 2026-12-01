class_name PlayfieldStage extends Node3D

@export
var MaxEnemies: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Re-initializes the stage... No new enemies, and no
	# previous enemies killed refreshed.
	GlobalVariables.CurrentEnemyCount = 0
	GlobalVariables.EnemiesKilled = 0
	
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
