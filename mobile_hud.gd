extends CanvasLayer

var player: Node
var joystick_origin := Vector2.ZERO
var joystick_active := false
var look_finger := -1
var move_finger := -1
var joystick_radius := 78.0
var move_value := Vector2.ZERO
var health_label: Label
var status_label: Label
var flash_button: Button
var message_label: Label

func _ready() -> void:
    player = get_parent()
    _build_ui()

func _build_ui() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    health_label = Label.new()
    health_label.position = Vector2(24, 20)
    health_label.add_theme_font_size_override("font_size", 24)
    health_label.text = "سلامتی: ۱۰۰"
    root.add_child(health_label)

    status_label = Label.new()
    status_label.position = Vector2(24, 55)
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.text = "گرسنگی: ۱۰۰  |  تشنگی: ۱۰۰"
    root.add_child(status_label)

    message_label = Label.new()
    message_label.anchor_left = 0.5
    message_label.anchor_right = 0.5
    message_label.position = Vector2(-150, 24)
    message_label.size = Vector2(300, 40)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.text = "بیمارستان متروکه"
    root.add_child(message_label)

    flash_button = Button.new()
    flash_button.text = "چراغ‌قوه"
    flash_button.position = Vector2(-145, -95)
    flash_button.anchor_left = 1.0
    flash_button.anchor_right = 1.0
    flash_button.anchor_top = 1.0
    flash_button.anchor_bottom = 1.0
    flash_button.size = Vector2(120, 58)
    flash_button.pressed.connect(_on_flash_pressed)
    root.add_child(flash_button)

    var hint := Label.new()
    hint.text = "سمت چپ: حرکت  |  سمت راست: چرخاندن دید"
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.anchor_top = 1.0
    hint.anchor_bottom = 1.0
    hint.position = Vector2(-190, -32)
    hint.size = Vector2(380, 24)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 14)
    root.add_child(hint)

func _on_flash_pressed() -> void:
    if player and player.has_method("toggle_flashlight"):
        player.toggle_flashlight()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var half := get_viewport().get_visible_rect().size.x * 0.5
        if event.pressed:
            if event.position.x < half and move_finger == -1:
                move_finger = event.index
                joystick_origin = event.position
                joystick_active = true
            elif event.position.x >= half and look_finger == -1:
                look_finger = event.index
        else:
            if event.index == move_finger:
                move_finger = -1
                joystick_active = false
                move_value = Vector2.ZERO
                player.set_mobile_move(Vector2.ZERO)
            if event.index == look_finger:
                look_finger = -1

    elif event is InputEventScreenDrag:
        if event.index == move_finger:
            var offset: Vector2 = event.position - joystick_origin
            move_value = (offset / joystick_radius).limit_length(1.0)
            player.set_mobile_move(move_value)
        elif event.index == look_finger:
            player.add_mobile_look(event.relative * 0.8)

    elif event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
    if player:
        health_label.text = "سلامتی: %d" % player.health
        status_label.text = "گرسنگی: %d  |  تشنگی: %d" % [int(player.hunger), int(player.thirst)]
