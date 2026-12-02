extends Node2D
@onready var move_interval: Timer = $MoveInterval
@onready var move_duration: Timer = $MoveDuration
@onready var speech_interval: Timer = $SpeechInterval
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var balloon: Sprite2D = $balloon
@onready var dialog: Node2D = $ShopkeeperDialog

const speech_lines = [
	"What a great day!",
	"Isn't the weather great?",
	"Do you have any coins?",
	"Would you be interested in any of my merchandise?"
]

const acceleration = 800.0
const friction = 0.82
var falling: bool
var last_dir = 1
var direction = 0
var balloon_shown = false

var velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	animate_npc()

func _on_move_interval_timeout() -> void:
	move_interval.wait_time = randi_range(15, 25)
	move_duration.start()

func animate_npc():
	if falling:
		sprite.play("balloon")
		if not balloon_shown:
			show_balloon()
	else:
		if balloon_shown:
			hide_balloon()
		if velocity.x >= 6:
			sprite.play("right")
		elif velocity.x <= -6:
			sprite.play("left")
		else:
			sprite.play("idle")


func hide_balloon():
	balloon_shown = false
	var balloon_hide = get_tree().create_tween()
	balloon_hide.parallel().tween_property(balloon, "position", Vector2(-0.313, 2.337), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.parallel().tween_property(balloon, "rotation_degrees", 20, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.parallel().tween_property(balloon, "scale", Vector2(0.32, 0.32), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.connect("finished", Callable(self, "_on_balloon_hidden"))

func show_balloon():
	balloon_shown = true
	var balloon_show = get_tree().create_tween()
	balloon_show.parallel().tween_property(balloon, "position", Vector2(3, -5), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.parallel().tween_property(balloon, "rotation_degrees", 0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.parallel().tween_property(balloon, "scale", Vector2(1, 1), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.connect("finished", Callable(self, "_on_balloon_shown"))

func _on_speech_interval_timeout() -> void:
	speech_interval.wait_time = randi_range(60, 100)
	speech_interval.start()
	dialog.type_text(speech_lines.pick_random())
	await get_tree().create_timer(10).timeout
	dialog.clear()
