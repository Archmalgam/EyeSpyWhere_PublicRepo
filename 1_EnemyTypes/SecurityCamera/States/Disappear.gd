extends MaSt_Camera

signal DisableCamera

func enter(TransferredData: Dictionary = {}) -> void:
	super()
	
	parent.get_parent().AboutToDespawn.emit(TransferredData)
	
	await get_tree().create_timer(0.5).timeout
	
	# Disables all collisions for the camera, and hides
	# the mesh
	parent.get_parent(
	).AssociatedWindow.WindowBody.CallToDestroyCamera()
	
	parent.set_collision_layer_value(3, false)
	parent.set_collision_mask_value(2, false)
	parent.CamerasBodyVisual.hide()
	parent.DeathParticles.emitting = true
	
	await parent.DeathParticles.finished
	parent.get_parent().queue_free()
