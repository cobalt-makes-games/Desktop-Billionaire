extends Node2D
@onready var back: NinePatchRect = $back
@onready var bottom: TextureRect = $bottom
@onready var label: Label = $Label

func display_text(text):
	visible = true
	label.text = text
	await get_tree().process_frame
	label.size.x = label.get_minimum_size().x
	label.position.x = label.size.x/-2 + 0.5
	back.size.x = label.size.x + 5
	back.position.x = back.size.x/-2

func type_text(text):
	visible = true
	label.visible_characters = 0
	for i in range(1, (text.length()+1)):
		label.text = text.substr(0, i)
		await get_tree().process_frame
		label.size.x = label.get_minimum_size().x
		label.position.x = label.size.x/-2 + 0.5
		back.size.x = label.size.x + 5
		back.position.x = back.size.x/-2
		await get_tree().create_timer(0.05).timeout

func _on_character_body_2d_say(text: Variant) -> void:
	type_text(text)

func _on_character_body_2d_clear() -> void:
	label.text = ""
	var visible_tween = get_tree().create_tween()
	visible_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	await visible_tween.finished
	visible = false
	modulate.a = 1.0
	back.size = Vector2(9,12)

func _ready() -> void:
	type_text("Hi! I am Ansh!")
