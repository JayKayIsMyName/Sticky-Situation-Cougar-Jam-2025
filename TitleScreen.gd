extends Control

func _ready():
	$StartButton.pressed.connect(_on_start_button_pressed)
	$CloseButton.pressed.connect(_on_close_button_pressed)

func _on_start_button_pressed():
	GameData.reset()
	get_tree().change_scene_to_file("res://ComicScreen.tscn")

func _on_close_button_pressed():
	get_tree().quit()
