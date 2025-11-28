extends CharacterBody2D

const SPEED := 200.0
const JUMP_VELOCITY := -400.0
const SPECIAL_JUMP_SPEED := 600.0
const PUSH_FORCE := 120.0
var gravity := ProjectSettings.get_setting("physics/2d/default_gravity") as float
var _pre_move_velocity := Vector2.ZERO
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta):
    var direction := Input.get_axis("move_left", "move_right")
    _pre_move_velocity = velocity

    velocity.x = direction * SPEED

    if not is_on_floor():
        velocity.y += gravity * delta

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    if Input.is_action_just_pressed("down"):
        _special_jump()

    _update_animation(direction)
    move_and_slide()
    _push_rigid_bodies()

func _special_jump():
    var mouse_direction := get_global_mouse_position() - global_position
    if mouse_direction.length() == 0:
        return

    velocity = mouse_direction.normalized() * SPECIAL_JUMP_SPEED

func _push_rigid_bodies():
    if _pre_move_velocity.length() < 0.1:
        return

    for i in range(get_slide_collision_count()):
        var collision := get_slide_collision(i)
        if collision == null:
            continue
        var collider := collision.get_collider()
        if collider is RigidBody2D:
            var impulse_dir := -collision.get_normal()
            collider.apply_central_impulse(impulse_dir * PUSH_FORCE)

func _update_animation(direction: float) -> void:
    if direction > 0.01:
        sprite.flip_h = false
        if not sprite.is_playing():
            sprite.play()
    elif direction < -0.01:
        sprite.flip_h = true
        if not sprite.is_playing():
            sprite.play()
    else:
        if sprite.is_playing():
            sprite.stop()
            sprite.frame = 0
