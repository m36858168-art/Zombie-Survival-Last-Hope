extends CharacterBody3D

@export var move_speed: float = 4.2
@export var look_sensitivity: float = 0.003
@export var max_health: int = 100

var health: int = 100
var hunger: float = 100.0
var thirst: float = 100.0
var mobile_move := Vector2.ZERO
var mobile_look := Vector2.ZERO
var look_delta := Vector2.ZERO
var flashlight_on := true

@onready var head: Node3D = $Head
@onready var flashlight: SpotLight3D = $Head/Flashlight

func _ready() -> void:
    health = max_health
    add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative)
    elif event is InputEventScreenDrag:
        # Screen drag is used by the HUD touch-look zone.
        pass
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(delta: Vector2) -> void:
    rotate_y(-delta.x * look_sensitivity)
    head.rotate_x(-delta.y * look_sensitivity)
    head.rotation.x = clamp(head.rotation.x, deg_to_rad(-78), deg_to_rad(78))

func set_mobile_move(value: Vector2) -> void:
    mobile_move = value.limit_length(1.0)

func add_mobile_look(value: Vector2) -> void:
    look_delta += value

func toggle_flashlight() -> void:
    flashlight_on = not flashlight_on
    flashlight.visible = flashlight_on

func _physics_process(delta: float) -> void:
    var keyboard := Vector2(
        float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
        float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    )
    var input_dir := (keyboard + mobile_move).limit_length(1.0)
    var basis := global_transform.basis
    var direction := (basis.x * input_dir.x + basis.z * input_dir.y).normalized()

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()

    if look_delta.length() > 0.0:
        _rotate_camera(look_delta)
        look_delta = Vector2.ZERO

    hunger = maxf(0.0, hunger - delta * 0.025)
    thirst = maxf(0.0, thirst - delta * 0.04)


func take_damage(amount: int) -> void:
    health = maxi(0, health - amount)
    if health == 0:
        get_tree().paused = true
