extends Control

signal action_pressed
signal camera_pressed
signal pack_pressed
signal sell_pressed
signal help_pressed

var joy_center := Vector2(105, 0)
var joy_active := false
var joy_id := -1
var sprinting := false
var player_ref

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    player_ref = get_parent().get_parent().get_node_or_null("Игрок")
    _make_button("Действие", Vector2(-190,-175), Vector2(142,58), func(): action_pressed.emit())
    _make_button("Камера", Vector2(-190,-105), Vector2(142,52), func(): camera_pressed.emit())
    _make_button("Упаковать", Vector2(-190,-40), Vector2(142,52), func(): pack_pressed.emit())
    _make_button("Продать", Vector2(-190,25), Vector2(142,52), func(): sell_pressed.emit())
    _make_button("Помощь", Vector2(18,18), Vector2(112,45), func(): help_pressed.emit())
    _make_button("ПРЫЖОК", Vector2(-330,-105), Vector2(110,58), func(): _jump())
    _make_button("БЕГ", Vector2(-330,-35), Vector2(110,58), func(): _set_sprint(true), func(): _set_sprint(false))
    queue_redraw()

func _make_button(label: String, offset: Vector2, size: Vector2, down: Callable, up: Callable = Callable()) -> void:
    var b := Button.new()
    b.text = label
    b.size = size
    b.anchor_left = 1.0 if offset.x < 0 else 0.0
    b.anchor_right = b.anchor_left
    b.anchor_top = 1.0 if offset.y < 0 else 0.0
    b.anchor_bottom = b.anchor_top
    b.position = offset
    b.add_theme_font_size_override("font_size", 16)
    b.modulate = Color(1,1,1,0.88)
    b.button_down.connect(down)
    if up.is_valid():
        b.button_up.connect(up)
    add_child(b)

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < get_viewport_rect().size.x * 0.38:
            joy_active = true
            joy_id = event.index
            _update_joy(event.position)
        elif not event.pressed and event.index == joy_id:
            joy_active = false
            joy_id = -1
            _send_joy(Vector2.ZERO)
    elif event is InputEventScreenDrag and event.index == joy_id:
        _update_joy(event.position)

func _update_joy(pos: Vector2) -> void:
    var center := Vector2(115, get_viewport_rect().size.y - 125)
    var delta := (pos - center).limit_length(75)
    _send_joy(Vector2(delta.x/75.0, delta.y/75.0))

func _send_joy(v: Vector2) -> void:
    var p = get_tree().current_scene.get_node_or_null("Игрок")
    if p:
        p.set_move(v)

func _set_sprint(v: bool) -> void:
    var p = get_tree().current_scene.get_node_or_null("Игрок")
    if p:
        p.set_sprint(v)

func _jump() -> void:
    var p = get_tree().current_scene.get_node_or_null("Игрок")
    if p:
        p.jump()

func _draw() -> void:
    var center := Vector2(115, size.y - 125)
    draw_circle(center, 78, Color(0.08,0.1,0.12,0.24))
    draw_circle(center, 30, Color(0.8,0.85,0.9,0.35))
