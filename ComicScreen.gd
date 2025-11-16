extends Control

@onready var page_1 = $Page1
@onready var page_2 = $Page2

func _ready():
	$NextButton.pressed.connect(_on_next_button_pressed)

func _on_next_button_pressed():
	if page_1.visible:
		page_1.visible = false
		page_2.visible = true
	else:
		get_tree().change_scene_to_file("res://prototype_level.tscn")
