extends Control

@export var bob_height: float = 4.0
@export var bob_speed: float = 3.0
@export var tilt_degrees: float = 6.0
@export var tilt_speed: float = 2.2
@export var letter_offset: float = 0.7
@export var draggable: bool = true
@export var held_scale: float = 1.25
@export var spring_stiffness: float = 350.0
@export var spring_damping: float = 9.0

var letters: Array[Control] = []
var slots: Array[Vector2] = []
var order: Array[int] = []
var positions: Array[Vector2] = []
var velocities: Array[Vector2] = []
var held_index: int = -1
var grab_offset: Vector2 = Vector2.ZERO
var time: float = 0.0


func _ready() -> void:
	for child in get_children():
		if child is Control:
			letters.append(child)
			child.pivot_offset = child.size / 2.0
	for i in letters.size():
		slots.append(letters[i].position)
		order.append(i)
		positions.append(letters[i].position)
		velocities.append(Vector2.ZERO)


func _input(event: InputEvent) -> void:
	if not draggable or not is_visible_in_tree():
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.pressed:
		held_index = _letter_at(event.position)
		if held_index != -1:
			grab_offset = get_local_mouse_position() - positions[held_index]
			move_child(letters[held_index], -1)
			get_viewport().set_input_as_handled()
	elif held_index != -1:
		held_index = -1
		get_viewport().set_input_as_handled()


func _letter_at(point: Vector2) -> int:
	var best := -1
	for i in letters.size():
		if letters[i].get_global_rect().has_point(point):
			if best == -1 or letters[i].get_index() > letters[best].get_index():
				best = i
	return best


func _process(delta: float) -> void:
	time += delta

	if held_index != -1:
		var letter := letters[held_index]
		var min_pos := -global_position
		var max_pos := get_viewport_rect().size - global_position - letter.size
		positions[held_index] = (get_local_mouse_position() - grab_offset).clamp(min_pos, max_pos)
		velocities[held_index] = Vector2.ZERO
		var nearest := _nearest_slot(positions[held_index])
		if order.find(held_index) != nearest:
			order.erase(held_index)
			order.insert(nearest, held_index)

	for i in letters.size():
		if i != held_index:
			var target := slots[order.find(i)]
			velocities[i] += (target - positions[i]) * spring_stiffness * delta
			velocities[i] *= exp(-spring_damping * delta)
			positions[i] += velocities[i] * delta

		var phase := i * letter_offset
		var target_scale := Vector2.ONE * (held_scale if i == held_index else 1.0)
		letters[i].position = positions[i] + Vector2(0.0, sin(time * bob_speed + phase) * bob_height)
		letters[i].rotation = deg_to_rad(sin(time * tilt_speed + phase) * tilt_degrees)
		letters[i].scale = letters[i].scale.lerp(target_scale, 1.0 - exp(-15.0 * delta))


func _nearest_slot(point: Vector2) -> int:
	var best := 0
	for i in slots.size():
		if point.distance_squared_to(slots[i]) < point.distance_squared_to(slots[best]):
			best = i
	return best
