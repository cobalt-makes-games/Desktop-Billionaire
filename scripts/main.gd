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
const friction = 0.92
var falling: bool = true
var last_dir = 1
var balloon_shown = false

var move_dir = 1
var velocity = Vector2.ZERO
var screen_size: Vector2
var window_size = Vector2(400, 600)

func _ready() -> void:
	screen_size = Vector2(DisplayServer.screen_get_size())

func _physics_process(delta: float) -> void:
	physics(delta)
	animate_npc()

func _on_move_interval_timeout() -> void:
	move_interval.wait_time = randi_range(6, 8)
	move_dir = (randi_range(0,1)*2)-1
	move_duration.wait_time = randf_range(1.6, 2.8)
	move_duration.start()

func animate_npc():
	if falling:
		sprite.play("balloon")
		if not balloon_shown:
			show_balloon()
	else:
		if balloon_shown:
			hide_balloon()
		if velocity.x >= 20:
			sprite.play("right")
		elif velocity.x <= -20:
			sprite.play("left")
		else:
			sprite.play("idle")


func hide_balloon():
	balloon_shown = false
	var balloon_hide = get_tree().create_tween()
	balloon_hide.parallel().tween_property(balloon, "position", Vector2(-2, 18), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.parallel().tween_property(balloon, "rotation_degrees", 20, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.parallel().tween_property(balloon, "scale", Vector2(0.64, 0.64), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func show_balloon():
	balloon_shown = true
	var balloon_show = get_tree().create_tween()
	balloon_show.parallel().tween_property(balloon, "position", Vector2(6, -1), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.parallel().tween_property(balloon, "rotation_degrees", 0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.parallel().tween_property(balloon, "scale", Vector2(2.283, 2.283), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_speech_interval_timeout() -> void:
	speech_interval.wait_time = randi_range(60, 100)
	speech_interval.start()
	dialog.type_text(speech_lines.pick_random())
	await get_tree().create_timer(10).timeout
	dialog.clear()

func physics(delta):
	
	if not move_duration.is_stopped():
		velocity.x += move_dir * delta * 1800
	
	velocity.x *= friction
	
	var window_pos = Vector2(DisplayServer.window_get_position())
	window_pos += velocity * delta
	
	var xMin = -140
	var xMax = screen_size.x - window_size.x + 140
	
	if window_pos.x < xMin or window_pos.x > xMax:
		velocity = Vector2(0-velocity.normalized().x, velocity.normalized().y) * velocity.length()
		move_dir = 0 - move_dir
	
	window_pos.x = clamp(window_pos.x, xMin, xMax)
	
	window_pos.y = max(window_pos.y, 0)
	if window_pos.y > screen_size.y - window_size.y - 110:
		window_pos.y = screen_size.y - window_size.y - 109
		falling = false
		velocity.y = 0
	else:
		falling = true
		velocity.y += 1600 * delta

	DisplayServer.window_set_position(Vector2i(roundi(window_pos.x), roundi(window_pos.y)))
