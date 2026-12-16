extends Node3D

signal harvested(crop_name: String)
var crop_name := "Овощ"
var is_harvested := false

func _ready() -> void:
    var stem := MeshInstance3D.new()
    var stem_mesh := CylinderMesh.new()
    stem_mesh.top_radius = 0.07
    stem_mesh.bottom_radius = 0.1
    stem_mesh.height = 0.65
    stem.mesh = stem_mesh
    stem.position.y = 0.35
    stem.material_override = _material(Color(0.18,0.42,0.12))
    add_child(stem)
    var fruit := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.28
    sphere.height = 0.45
    fruit.mesh = sphere
    fruit.position.y = 0.72
    var c := Color(0.85,0.22,0.12)
    if crop_name == "Огурец":
        c = Color(0.18,0.48,0.16)
    elif crop_name == "Морковь":
        c = Color(0.95,0.42,0.08)
    elif crop_name == "Капуста":
        c = Color(0.48,0.72,0.28)
    fruit.material_override = _material(c)
    add_child(fruit)

func harvest() -> void:
    if is_harvested:
        return
    is_harvested = true
    visible = false
    harvested.emit(crop_name)

func _material(c: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    return m
