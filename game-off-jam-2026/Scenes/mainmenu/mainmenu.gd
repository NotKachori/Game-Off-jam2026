extends Control

@onready var main_buttons: VBoxContainer = $CenterContainer/VBoxContainer
@onready var controls_panel: VBoxContainer = $CenterContainer/ControlsPanel
@onready var play_button: Button = $CenterContainer/VBoxContainer/Play
@onready var controls_button: Button = $CenterContainer/VBoxContainer/Controls
@onready var back_button: Button = $CenterContainer/ControlsPanel/Back
@onready var click: AudioStreamPlayer = $Click


func _ready() -> void:
	_add_key_to_action("ui_up", KEY_W)
	_add_key_to_action("ui_down", KEY_S)
	_add_key_to_action("ui_left", KEY_A)
	_add_key_to_action("ui_right", KEY_D)
	for button in find_children("*", "Button"):
		_setup_button(button)
	play_button.grab_focus()


func _setup_button(button: Button) -> void:
	button.add_theme_stylebox_override("hover", button.get_theme_stylebox("normal"))
	button.add_theme_color_override("font_hover_color", button.get_theme_color("font_color"))
	button.mouse_entered.connect(button.grab_focus)


func _add_key_to_action(action: StringName, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)


func _on_play_pressed() -> void:
	click.play()
	get_tree().change_scene_to_file("res://Scenes/map_1.tscn")


func _on_controls_pressed() -> void:
	main_buttons.hide()
	controls_panel.show()
	back_button.grab_focus()
	click.play()

func _on_back_pressed() -> void:
	controls_panel.hide() 
	main_buttons.show()
	controls_button.grab_focus()
	click.play()


func _on_quit_pressed() -> void:
	click.play()
	get_tree().quit()
