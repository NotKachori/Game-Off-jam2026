extends State
class_name EnemyAttack

@onready var enemy: CharacterBody3D = get_owner()

func enter():
	enemy.velocity = Vector3.ZERO

	# Player has been caught.
	get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")
