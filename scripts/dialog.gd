extends Node2D
@onready var back: NinePatchRect = $back
@onready var bottom: TextureRect = $bottom
@onready var label: Label = $Label

func display_text(text):
	visible = true
	label.text = text

	var font = label.get_theme_font("font")
	var font_size = label.get_theme_font_size("font_size")
	var minWidth = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	
	if minWidth >= 90:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.custom_minimum_size.x = 90
		label.size.x = 90
	else:
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.custom_minimum_size.x = 0
		label.size.x = minWidth
		label.size.y = 8
	
	label.position = Vector2(label.size.x/-2 + 0.5, label.size.y*-1 + 4)
	back.size = Vector2(label.size.x + 5, label.size.y + 4)
	back.position = Vector2(back.size.x/-2, -back.size.y+6)
	
func type_text(text):
	visible = true
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	for i in text.length():
		display_text(text.substr(0, i+1))
		await get_tree().create_timer(0.05).timeout


func clear() -> void:
	var visible_tween = get_tree().create_tween()
	visible_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	await visible_tween.finished
	label.text = ""
	visible = false
	modulate.a = 1.0
	back.size = Vector2(9,12)
