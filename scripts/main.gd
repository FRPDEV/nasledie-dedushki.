extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const CropScript = preload("res://scripts/crop.gd")
const TouchControlsScript = preload("res://scripts/touch_controls.gd")

var player
var hud: CanvasLayer
var status_label: Label
var inventory_label: Label
var money := 35
var harvested := 0
var packed := 0
var market_open := false
var crops: Array[Node3D] = []

func _ready() -> void:
    _make_environment()
    _make_house()
    _make_greenhouse()
    _make_garden()
    _make_market()
    _make_player()
    _make_hud()
    _load_game()
    _refresh_hud()

func _process(_delta: float) -> void:
    if player:
        _refresh_hud()

func _make_environment() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    add_child(sun)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.72, 0.78, 0.83)
    e.ambient_light_energy = 0.7
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)
    _box("Земля", Vector3(0,-0.35,0), Vector3(70,0.5,70), Color(0.25,0.42,0.22))
    _box("Дорога", Vector3(0,-0.08,-13), Vector3(70,0.12,5), Color(0.28,0.28,0.27))
    _box("Тропа", Vector3(0,-0.06,1), Vector3(2.2,0.1,25), Color(0.55,0.43,0.29))
    for i in range(14):
        var x := -29.0 + float(i) * 4.5
        _tree(Vector3(x,0,-24 - float(i%3)*3))
    for i in range(10):
        _tree(Vector3(-27,0,-8 + float(i)*4.5))

func _make_house() -> void:
    _box("Дом дедушки", Vector3(-9,1.5,1), Vector3(8,3,7), Color(0.72,0.57,0.39))
    _box("Крыша", Vector3(-9,3.5,1), Vector3(8.8,1,7.8), Color(0.42,0.18,0.14))
    _box("Дверь", Vector3(-9,0.8,-2.56), Vector3(1.2,1.8,0.12), Color(0.25,0.12,0.07))
    _box("Окно", Vector3(-11.5,1.8,-2.58), Vector3(1.3,1.1,0.1), Color(0.35,0.65,0.78))

func _make_greenhouse() -> void:
    _box("Теплица основание", Vector3(8,0.1,3), Vector3(10,0.25,7), Color(0.35,0.28,0.18))
    for x in [-5.0,5.0]:
        _box("Каркас теплицы", Vector3(8+x,1.5,3), Vector3(0.16,3,7), Color(0.75,0.78,0.76))
    for z in [-3.5,3.5]:
        _box("Каркас теплицы", Vector3(8,1.5,3+z), Vector3(10,3,0.16), Color(0.75,0.78,0.76))
    _box("Крыша теплицы", Vector3(8,3,3), Vector3(10,0.12,7), Color(0.55,0.78,0.82,0.55))
    for i in range(5):
        _add_crop(Vector3(5.0 + float(i)*1.5,0.3,1.2), "Помидор")
    for i in range(4):
        _add_crop(Vector3(5.5 + float(i)*1.7,0.3,4.2), "Огурец")

func _make_garden() -> void:
    _box("Грядки", Vector3(0,0.02,7), Vector3(11,0.18,7), Color(0.32,0.20,0.12))
    for i in range(5):
        _add_crop(Vector3(-4.2 + float(i)*2.0,0.3,5.5), "Морковь")
    for i in range(5):
        _add_crop(Vector3(-4.2 + float(i)*2.0,0.3,8.5), "Капуста")
    _tree(Vector3(15,0,7), true)
    _tree(Vector3(18,0,10), true)

func _make_market() -> void:
    _box("Площадь базара", Vector3(0,-0.05,-21), Vector3(24,0.15,11), Color(0.55,0.49,0.38))
    _box("Прилавок", Vector3(0,0.8,-19), Vector3(5,1.5,1.5), Color(0.42,0.22,0.1))
    _box("Навес", Vector3(0,2,-19), Vector3(5.8,0.18,2.5), Color(0.65,0.15,0.12))
    var npc := CharacterBody3D.new()
    npc.name = "Покупатель"
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.height = 1.7
    capsule.radius = 0.35
    mesh.mesh = capsule
    mesh.position.y = 0.9
    mesh.material_override = _mat(Color(0.22,0.38,0.72))
    npc.add_child(mesh)
    npc.position = Vector3(4,0,-19)
    add_child(npc)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Игрок"
    player.set_script(PlayerScript)
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.height = 1.8
    capsule.radius = 0.34
    body.mesh = capsule
    body.position.y = 0.9
    body.material_override = _mat(Color(0.82,0.68,0.48))
    player.add_child(body)
    var cam_pivot := Node3D.new()
    cam_pivot.name = "CameraPivot"
    cam_pivot.position.y = 1.5
    player.add_child(cam_pivot)
    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.position = Vector3(0,1.0,5.5)
    camera.rotation_degrees.x = -10
    cam_pivot.add_child(camera)
    player.position = Vector3(-1,0,15)
    add_child(player)
    player.setup(self)

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18,18)
    panel.custom_minimum_size = Vector2(300,90)
    hud.add_child(panel)
    var v := VBoxContainer.new()
    panel.add_child(v)
    status_label = Label.new()
    status_label.text = "Наследие дедушки"
    v.add_child(status_label)
    inventory_label = Label.new()
    v.add_child(inventory_label)
    var controls = TouchControlsScript.new()
    controls.name = "TouchControls"
    hud.add_child(controls)
    controls.action_pressed.connect(_on_action)
    controls.camera_pressed.connect(func(): player.toggle_camera())
    controls.pack_pressed.connect(_pack_goods)
    controls.sell_pressed.connect(_sell_goods)
    controls.help_pressed.connect(_show_help)

func _add_crop(pos: Vector3, crop_name: String) -> void:
    var crop := Node3D.new()
    crop.set_script(CropScript)
    crop.crop_name = crop_name
    crop.position = pos
    add_child(crop)
    crop.harvested.connect(_on_harvested)
    crops.append(crop)

func _on_harvested(_crop_name: String) -> void:
    harvested += 1
    _refresh_hud()
    _save_game()

func _on_action() -> void:
    var nearest: Node3D = null
    var best := 3.0
    for c in crops:
        if is_instance_valid(c) and not c.is_harvested:
            var d := player.global_position.distance_to(c.global_position)
            if d < best:
                best = d
                nearest = c
    if nearest:
        nearest.harvest()
    elif player.global_position.distance_to(Vector3(0,0,-19)) < 5.0:
        status_label.text = "Базар: упакуй урожай и нажми «Продать»."
    else:
        status_label.text = "Подойди к грядке или теплице и нажми «Действие»."

func _pack_goods() -> void:
    if harvested > packed:
        packed = harvested
        status_label.text = "Урожай упакован в ящики!"
        _save_game()
    else:
        status_label.text = "Сначала собери урожай."

func _sell_goods() -> void:
    if player.global_position.distance_to(Vector3(0,0,-19)) > 7.0:
        status_label.text = "Чтобы продавать, подойди к прилавку на базаре."
        return
    var amount := packed
    if amount <= 0:
        status_label.text = "Нет упакованной продукции."
        return
    var earned := amount * 8
    money += earned
    harvested -= amount
    packed = 0
    status_label.text = "Продано: %d шт. Заработано: %d монет." % [amount, earned]
    _save_game()

func _show_help() -> void:
    status_label.text = "Собери урожай → упакуй → иди к базару → продай!"

func _refresh_hud() -> void:
    if not is_instance_valid(status_label):
        return
    var stamina := int(player.stamina) if player else 100
    inventory_label.text = "Деньги: %d  |  Урожай: %d  |  Упаковано: %d  |  Выносливость: %d%%" % [money, harvested, packed, stamina]

func _save_game() -> void:
    var data := {"money":money, "harvested":harvested, "packed":packed}
    var f := FileAccess.open("user://savegame.json", FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data))

func _load_game() -> void:
    if not FileAccess.file_exists("user://savegame.json"):
        return
    var f := FileAccess.open("user://savegame.json", FileAccess.READ)
    if f:
        var parsed = JSON.parse_string(f.get_as_text())
        if parsed is Dictionary:
            money = int(parsed.get("money", money))
            harvested = int(parsed.get("harvested", harvested))
            packed = int(parsed.get("packed", packed))

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = _mat(color)
    body.add_child(mesh)
    var shape := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = size
    shape.shape = bs
    body.add_child(shape)
    add_child(body)

func _tree(pos: Vector3, fruit := false) -> void:
    _box("Ствол", pos + Vector3(0,1,0), Vector3(0.45,2,0.45), Color(0.30,0.16,0.08))
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.4 if fruit else 1.2
    sphere.height = 2.5
    crown.mesh = sphere
    crown.position = pos + Vector3(0,2.5,0)
    crown.material_override = _mat(Color(0.22,0.48,0.19) if not fruit else Color(0.27,0.52,0.18))
    add_child(crown)

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.9
    return m
