extends Node2D
@onready var move_interval: Timer = $MoveInterval
@onready var move_duration: Timer = $MoveDuration
@onready var speech_interval: Timer = $SpeechInterval
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var balloon: Sprite2D = $balloon
@onready var dialog: Node2D = $ShopkeeperDialog
@onready var drag_area: Area2D = $Area2D

@onready var pick_sound: AudioStreamPlayer = $PickSound
@onready var hit_sound: AudioStreamPlayer = $HitSound

var swivel_timer = 0

const speech_lines = [
	"What a great day!",
	"Isn't the weather great?",
	"I love lobbying!",
	"I don't pay taxes",
	"I hate the environment!",
	"*rich laugh*",
	"I just bought Turkmenistan",
	"Thanks for all of your data!",
	"Ew, all I see is poor people",
	"My nuclear arsenal outnumbers that of Pakistan",
	"I love AI! Let me put it into everything you own!",
	"I love making my products worse over time!",
	"I hate my workers",
	"Operate at a loss to drive out local businesses!",
	"Make healthcare unaffordable!",
	"Don't give people insurance money after accidents!",
	"Just sue them, the system only cares about wealth!",
	"Off-shore all your revenue to avoid taxes",
	"Acquire your competitors and raise prices!",
	"Lower wages for everyone!",
	"Restrict the media so you can't be criticized!",
	"BIG BROTHER IS WATCHING",
	"money money money money money",
	"Flood your shop site with fake five-star reviews!",
	"Pay influencers extra to run undisclosed ads on your product!",
	"Buy a million bots to promote your product online!",
	"If you get arrested, you'll get bailed out instantly!",
	"To get into any college, just fund a campus building!",
	"Tear down historical landmarks to build giant billboards!",
	"Embezzle millions of dollars in funding!",
	"Turn the people against each other so they never unionize!"
]

const acceleration = 1800.0
const friction = 0.92
const gravity = 1600.0
const SCREEN_HEIGHT_BOTTOM = 90

var falling: bool = true
var last_dir = 1
var balloon_shown = false

var dragging := false
var drag_offset: Vector2

var move_dir = 1
var velocity = Vector2.ZERO
var screen_size: Vector2
var window_size = Vector2(400, 600)

func _ready() -> void:
	screen_size = Vector2(DisplayServer.screen_get_size())

func _physics_process(delta: float) -> void:
	if dragging:
		swivel_timer += delta
		if swivel_timer > 1200:
			swivel_timer = 0
		var mouse_pos = Vector2(DisplayServer.mouse_get_position())
		var new_win_pos = mouse_pos - drag_offset
		DisplayServer.window_set_position(Vector2i(roundi(new_win_pos.x), roundi(new_win_pos.y)))

	physics(delta)
	animate_npc(swivel_timer)

func _on_move_interval_timeout() -> void:
	move_interval.wait_time = randi_range(10, 20)
	move_dir = (randi_range(0,1)*2)-1
	move_duration.wait_time = randf_range(1.6, 2.8)
	move_duration.start()

func animate_npc(swivel):
	if dragging:
		sprite.play("idle")
		sprite.scale += (Vector2(2.3, 2.3) - sprite.scale) / 10
		sprite.rotation_degrees = sin(swivel_timer * 20) * 8
	else:
		sprite.scale += (Vector2(2, 2) - sprite.scale) / 10
		sprite.rotation_degrees += (- sprite.rotation_degrees)/5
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
	balloon_hide.parallel().tween_property(balloon, "position", Vector2(-2, 12), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.parallel().tween_property(balloon, "rotation_degrees", 20, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_hide.parallel().tween_property(balloon, "scale", Vector2(0.64, 0.64), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func show_balloon():
	balloon_shown = true
	var balloon_show = get_tree().create_tween()
	balloon_show.parallel().tween_property(balloon, "position", Vector2(6, -7), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.parallel().tween_property(balloon, "rotation_degrees", 0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	balloon_show.parallel().tween_property(balloon, "scale", Vector2(2.283, 2.283), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_speech_interval_timeout() -> void:
	speech_interval.wait_time = randi_range(60, 100)
	speech_interval.start()
	dialog.type_text(speech_lines.pick_random())
	await get_tree().create_timer(10).timeout
	dialog.clear()

func physics(delta):
	if not move_duration.is_stopped() and not falling:
		velocity.x += move_dir * delta * acceleration
	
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
	if window_pos.y > screen_size.y - window_size.y - SCREEN_HEIGHT_BOTTOM:
		window_pos.y = screen_size.y - window_size.y - SCREEN_HEIGHT_BOTTOM + 1
		if falling:
			falling = false
			if not hit_sound.playing:
				hit_sound.play()
		velocity.y = 0
	else:
		falling = true
		velocity.y += gravity * delta

	if not dragging:
		DisplayServer.window_set_position(Vector2i(roundi(window_pos.x), roundi(window_pos.y)))

func _on_area_input(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			swivel_timer = 0
			var mouse_pos = Vector2(DisplayServer.mouse_get_position())
			var win_pos = Vector2(DisplayServer.window_get_position())
			drag_offset = mouse_pos - win_pos
			if not pick_sound.playing:
				pick_sound.play()
		else:
			dragging = false
			if not pick_sound.playing:
				pick_sound.play()
			velocity = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event.is_action_released("click"):
		if dragging:
			dragging = false
			if not pick_sound.playing:
				pick_sound.play()
			velocity = Vector2.ZERO
