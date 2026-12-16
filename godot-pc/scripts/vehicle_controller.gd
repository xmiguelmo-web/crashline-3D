extends VehicleBody3D
class_name CrashlineVehicle

# Parâmetros aproximados lidos do protótipo HTML; serão calibrados na migração física.
const CAR_DATA := [
    {"name":"Picape Offroad","mass":2400.0,"engine":11000.0,"max_speed":42.0,"grip":7.0,"wheel":0.52,"width":2.0,"length":4.9,"height":0.95,"color":Color("#4b7a3d")},
    {"name":"Sedan","mass":1450.0,"engine":10000.0,"max_speed":50.0,"grip":8.0,"wheel":0.34,"width":1.8,"length":4.6,"height":0.70,"color":Color("#4f6d8f")},
    {"name":"Coupé Esportivo","mass":1350.0,"engine":14000.0,"max_speed":62.0,"grip":9.5,"wheel":0.34,"width":1.85,"length":4.4,"height":0.60,"color":Color("#c4282d")},
    {"name":"Superesportivo","mass":1400.0,"engine":22000.0,"max_speed":80.0,"grip":12.0,"wheel":0.35,"width":2.0,"length":4.5,"height":0.50,"color":Color("#ffb400")},
    {"name":"Clássico V12","mass":1250.0,"engine":15000.0,"max_speed":70.0,"grip":8.0,"wheel":0.32,"width":1.8,"length":4.3,"height":0.55,"color":Color("#1e6b52")},
    {"name":"Buggy","mass":750.0,"engine":13000.0,"max_speed":46.0,"grip":6.0,"wheel":0.46,"width":1.9,"length":3.1,"height":0.40,"color":Color("#e8690f")},
    {"name":"Van","mass":2600.0,"engine":7500.0,"max_speed":38.0,"grip":6.5,"wheel":0.40,"width":1.95,"length":5.2,"height":1.5,"color":Color("#e6e6ea")}
]

@export_range(0, 6) var car_index := 2
@export var steering_limit := 0.48
@export var suspension_travel := 0.22
@export var suspension_stiffness := 28.0
@export var suspension_damping := 4.2

var damage := 0.0
var detached_parts: Array[Node3D] = []
var wheels: Array[VehicleWheel3D] = []
var spec: Dictionary

func _ready() -> void:
    spec = CAR_DATA[clampi(car_index, 0, CAR_DATA.size()-1)]
    mass = spec.mass
    engine_force = 0.0
    _build_placeholder_vehicle()
    _configure_wheels()

func _build_placeholder_vehicle() -> void:
    var body_mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(spec.width, spec.height, spec.length)
    body_mesh.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = spec.color
    material.metallic = 0.45
    material.roughness = 0.28
    body_mesh.material_override = material
    body_mesh.position.y = 0.75
    body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    add_child(body_mesh)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(spec.width * 0.92, spec.height * 0.85, spec.length * 0.9)
    collision.shape = shape
    collision.position.y = 0.75
    add_child(collision)

func _configure_wheels() -> void:
    var radius: float = spec.wheel
    var positions := [
        Vector3(-spec.width*0.38, 0.42, -spec.length*0.32),
        Vector3(spec.width*0.38, 0.42, -spec.length*0.32),
        Vector3(-spec.width*0.38, 0.42, spec.length*0.32),
        Vector3(spec.width*0.38, 0.42, spec.length*0.32)
    ]
    for i in range(4):
        var wheel := VehicleWheel3D.new()
        wheel.position = positions[i]
        wheel.wheel_radius = radius
        wheel.wheel_rest_length = suspension_travel
        wheel.suspension_stiffness = suspension_stiffness
        wheel.damping_compression = suspension_damping
        wheel.damping_relaxation = suspension_damping
        wheel.use_as_steering = i < 2
        wheel.use_as_traction = i >= 2
        add_child(wheel)
        wheels.append(wheel)

func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("reset_car"):
        global_position = Vector3(0, 1.5, 0)
        rotation = Vector3.ZERO
        linear_velocity = Vector3.ZERO
        angular_velocity = Vector3.ZERO

    var throttle := Input.get_action_strength("accelerate")
    var brake_input := Input.get_action_strength("brake")
    var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
    var handbrake_input := Input.is_action_pressed("handbrake")

    var speed_kmh := linear_velocity.length() * 3.6
    var speed_factor := clampf(1.0 - speed_kmh / maxf(float(spec.max_speed) * 3.6, 1.0), 0.12, 1.0)
    engine_force = throttle * float(spec.engine) * speed_factor
    brake = brake_input * 100.0 + (65.0 if handbrake_input else 0.0)
    steering = steer * steering_limit * clampf(1.0 - speed_kmh * 0.0022, 0.58, 1.0)

func apply_crash_damage(amount: float, local_hit_position: Vector3) -> void:
    # Base de danos: dano localizado e pontos de vida por peça serão adicionados
    # quando a carroceria modular for portada do protótipo.
    damage = clampf(damage + amount, 0.0, 100.0)
    var mesh := get_child(0) as MeshInstance3D
    if mesh and mesh.material_override is StandardMaterial3D:
        var mat := mesh.material_override as StandardMaterial3D
        mat.roughness = minf(0.95, 0.28 + damage / 150.0)
