class_name Player
extends CharacterBody2D

var cardinal_direction : Vector2 = Vector2.DOWN
var direction : Vector2 = Vector2.ZERO
var move_speed: float = 150
var state : String = "idle"

@onready var animation_player : AnimationPlayer = $AnimationPlayer
@onready var sprite : Node = $Sprite2D  # use AnimatedSprite2D or Sprite2D - treat generically

func _process(delta):
	direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")

	# Optional: normalize to keep consistent speed diagonally
	if direction != Vector2.ZERO:
		velocity = direction.normalized() * move_speed
	else:
		velocity = Vector2.ZERO

	var changed_state = SetState()
	var changed_dir = SetDirection()

	# Always update animation each frame to keep loops playing
	UpdateAnimation()

func _physics_process(delta):
	move_and_slide()

func SetDirection() -> bool:
	var new_dir : Vector2 = cardinal_direction
	if direction == Vector2.ZERO:
		return false
	if abs(direction.x) > 0 and abs(direction.y) == 0:
		new_dir = Vector2.LEFT if direction.x < 0 else Vector2.RIGHT
	elif abs(direction.y) > 0 and abs(direction.x) == 0:
		new_dir = Vector2.UP if direction.y < 0 else Vector2.DOWN
	else:
		# if diagonal, prefer horizontal direction for side sprite (optional)
		new_dir = Vector2.LEFT if direction.x < 0 else Vector2.RIGHT

	if new_dir == cardinal_direction:
		return false

	cardinal_direction = new_dir

	# flip handling — try flip_h if AnimatedSprite2D, else scale
	if sprite.has_method("set_flip_h"):
		# AnimatedSprite2D: has flip_h property
		sprite.flip_h = (cardinal_direction == Vector2.LEFT)
	else:
		sprite.scale.x = -1 if cardinal_direction == Vector2.LEFT else 1
	return true

func SetState() -> bool:
	var new_state : String = "idle" if direction == Vector2.ZERO else "walk"
	if new_state == state:
		return false
	state = new_state
	return true

func UpdateAnimation() -> void:
	var anim_name = state + "_" + AnimDirection()
	if animation_player.has_animation(anim_name):
		# debug print (remove when working)
		# print("Playing animation:", anim_name)
		animation_player.play(anim_name)
	else:
		# fallback: print warning in console
		# print("Missing animation:", anim_name)
		animation_player.stop()

func AnimDirection() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	else:
		return "side"
