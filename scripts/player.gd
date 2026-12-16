extends CharacterBody3D

var stamina := 100.0
var walk_speed := 4.0
var run_speed := 7.0
var jump_velocity := 5.0
var gravity := 18.0
var joystick := Vector2.ZERO
var sprinting := false
var driving := false
var vehicle: Node3D
var first_person := false
var world

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

func setup(owner_world) -> void:
    world = owner_world
    camera.current = true

func _physics_process(delta: float) -> void:
    var input_vec := joystick
    if input_vec.length() < 0.05:
        input_vec = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := camera.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0
    right.y = 0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_vec.x + forward * -input_vec.y).normalized()
    var wants_run := sprinting and stamina > 0.5 and direction.length() > 0.1
    var speed := run_speed if wants_run else walk_speed
    if wants_run:
        stamina = maxf(0.0, stamina - 25.0 * delta)
    else:
        stamina = minf(100.0, stamina + 16.0 * delta)
    if direction.length() > 0.1:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0, walk_speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, walk_speed * 5 * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()

func set_move(v: Vector2) -> void:
    joystick = v

func set_sprint(v: bool) -> void:
    sprinting = v

func jump() -> void:
    if is_on_floor():
        velocity.y = jump_velocity

func toggle_camera() -> void:
    first_person = not first_person
    if first_person:
        camera.position = Vector3(0,0.45,0.08)
        camera.rotation_degrees = Vector3.ZERO
    else:
        camera.position = Vector3(0,1.0,5.5)
        camera.rotation_degrees = Vector3(-10,0,0)
