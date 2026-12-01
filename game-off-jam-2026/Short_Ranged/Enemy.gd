extends CharacterBody3D

@onready var nav: NavigationAgent3D = $NavigationAgent3D
@onready var calm_music: AudioStreamPlayer = $CalmMusic
@onready var chase_music: AudioStreamPlayer = $ChaseMusic

# PLAYER
var player: Node3D

var music_disabled = false

# SETTINGS
@export var AttackReach: float = 1.5
@export var ChaseDistance: float = 10.0
@export var StopDistance: float = 20
@export var WalkSpeed: float = 3.0
@export var RunSpeed: float = 7
@export var WanderRadius: float = 8.0

@export_file("res://Scenes/mainmenu/mainmenu.tscn") var GameOverScene: String

# WANDERING
var wander_time: float = 0.0

# STATE
enum EnemyState {
	WANDER,
	CHASE
}

var current_state = EnemyState.WANDER
var caught_player = false


func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	randomise_wander()
	calm_music.play()


func _physics_process(delta: float) -> void:
	if caught_player:
		return

	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("Player")
		return

	var distance = global_position.distance_to(player.global_position)

	# PLAYER CAUGHT
	if distance <= AttackReach:
		caught_player = true
		calm_music.stop()
		chase_music.stop()
		get_tree().change_scene_to_file(GameOverScene)
		return

	# STATE CHANGES
	if distance <= ChaseDistance:
		if current_state != EnemyState.CHASE:
			current_state = EnemyState.CHASE
			calm_music.stop()
			chase_music.play()
	if distance >= StopDistance and current_state == EnemyState.CHASE:
		if current_state != EnemyState.WANDER:
			current_state = EnemyState.WANDER
			chase_music.stop()
			calm_music.play()
			randomise_wander()

	match current_state:
		EnemyState.WANDER:
			wander(delta)

		EnemyState.CHASE:
			chase()

	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()


# WANDERING
func randomise_wander() -> void:
	var random_direction = Vector3(
		randf_range(-1.0, 1.0),
		0.0,
		randf_range(-1.0, 1.0)
	).normalized()

	var destination = global_position + random_direction * randf_range(2.0, WanderRadius)

	nav.target_position = NavigationServer3D.map_get_closest_point(
		nav.get_navigation_map(),
		destination
	)

	wander_time = randf_range(1.5, 4.0)


func wander(delta: float) -> void:
	wander_time -= delta

	if nav.is_navigation_finished() or wander_time <= 0.0:
		randomise_wander()

	move_towards_target(WalkSpeed)


# CHASING
func chase() -> void:
	nav.target_position = player.global_position
	move_towards_target(RunSpeed)


# MOVEMENT
func move_towards_target(speed: float) -> void:
	var next_position = nav.get_next_path_position()

	var direction = next_position - global_position
	direction.y = 0.0
	direction = direction.normalized()

	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

func stop_music():
	music_disabled = true
	calm_music.stop()
	chase_music.stop()
