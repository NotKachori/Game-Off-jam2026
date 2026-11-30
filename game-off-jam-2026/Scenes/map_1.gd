extends Node3D

@onready var enemy = $"Enemy(SR)"
@onready var horror_area = $Area3D

func _ready():
	horror_area.player_entered.connect(enemy.stop_music)
