extends StaticBody3D

func _physics_process(_delta: float) -> void:
	for body in $Area3D.get_overlapping_bodies():
		if body.is_in_group("Player"):
			var manager = body.get_node_or_null("PropertyManager")

			if manager != null:
				if manager.get_current_property() == PropertyManager.Property.HEAVY:
					print("BLOCK DESTROYED")
					queue_free()
					return
