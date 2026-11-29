extends StaticBody3D

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not body.is_in_group("Player"):
		return

	check_heavy(body)


func _physics_process(_delta: float) -> void:
	for body in $Area3D.get_overlapping_bodies():
		if body.is_in_group("Player"):
			check_heavy(body)


func check_heavy(body: Node3D) -> void:
	var manager = body.get_node_or_null("PropertyManager")

	if manager and manager.get_current_property() == 2:
		queue_free()
