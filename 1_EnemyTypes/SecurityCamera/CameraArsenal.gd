extends Node3D

@export
var EnemyBody: RigidBody3D

@export
var InsertionPoint: Marker3D

var AssociatedWindow

signal AboutToDespawn(
	TransferredParameters
	)

@export
var Stats: CameraEnemy_Stats
