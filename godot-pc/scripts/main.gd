extends Node3D

const CAR_SCRIPT = preload("res://scripts/vehicle_controller.gd")
const CAMERA_SCRIPT = preload("res://scripts/follow_camera.gd")

var vehicle: VehicleBody3D
var camera_rig: Node3D
var map_root: Node3D
var map_id := "city"

func _ready() -> void:
    _setup_environment()
    load_map(map_id)
    spawn_vehicle(2)
    _make_hud()

func _setup_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.glow_enabled = true
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func load_map(which: String) -> void:
    if is_instance_valid(map_root):
        map_root.queue_free()
    map_id = which
    map_root = Node3D.new()
    map_root.name = "Map_" + which
    add_child(map_root)

    var ground := StaticBody3D.new()
    ground.name = "Ground"
    var mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(600, 600)
    mesh.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = _map_ground_color(which)
    mat.roughness = 0.92
    mesh.material_override = mat
    ground.add_child(mesh)
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(600, 1, 600)
    shape.shape = box
    shape.position.y = -0.5
    ground.add_child(shape)
    map_root.add_child(ground)

    # Temporary blockout landmarks; replace with authored map geometry during port.
    if which == "city":
        _make_city_blockout()
    elif which == "canyon":
        _make_canyon_blockout()
    elif which == "italia":
        _make_italia_blockout()
    elif which == "race":
        _make_race_blockout()
    elif which == "test":
        _make_test_blockout()

func _map_ground_color(which: String) -> Color:
    match which:
        "canyon": return Color(0.48, 0.28, 0.16)
        "italia": return Color(0.28, 0.38, 0.22)
        "race": return Color(0.12, 0.13, 0.15)
        "test": return Color(0.30, 0.32, 0.34)
        _: return Color(0.18, 0.25, 0.19)

func _block(name: String, pos: Vector3, size: Vector3, color: Color, collidable := true) -> void:
    var node: Node3D
    if collidable:
        node = StaticBody3D.new()
        var cs := CollisionShape3D.new()
        var bs := BoxShape3D.new()
        bs.size = size
        cs.shape = bs
        cs.position.y = size.y * 0.5
        node.add_child(cs)
    else:
        node = Node3D.new()
    node.name = name
    node.position = pos
    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mi.mesh = bm
    var sm := StandardMaterial3D.new()
    sm.albedo_color = color
    sm.roughness = 0.78
    mi.material_override = sm
    mi.position.y = size.y * 0.5
    node.add_child(mi)
    map_root.add_child(node)

func _make_city_blockout() -> void:
    for x in range(-3, 4):
        for z in range(-3, 4):
            if abs(x) == 0 or abs(z) == 0:
                continue
            var h := 9.0 + float((x * 13 + z * 7) % 5 + 5)
            _block("CityBuilding", Vector3(x * 38, 0, z * 38), Vector3(22, h, 22), Color(0.34, 0.39, 0.46))

func _make_canyon_blockout() -> void:
    for i in range(14):
        var x := -130.0 + i * 20.0
        _block("CanyonRock", Vector3(x, 0, -38), Vector3(17, 18 + float(i % 4) * 5, 16), Color(0.48, 0.25, 0.14))
        _block("CanyonRock", Vector3(x, 0, 38), Vector3(17, 20 + float(i % 3) * 7, 16), Color(0.56, 0.31, 0.17))

func _make_italia_blockout() -> void:
    for x in range(-3, 4):
        for z in range(-2, 3):
            if abs(x) < 1:
                continue
            var c := [Color(0.78,0.58,0.38), Color(0.72,0.68,0.52), Color(0.62,0.38,0.30)][abs(x+z)%3]
            _block("ItalianHouse", Vector3(x*34,0,z*34), Vector3(18,8,18), c)

func _make_race_blockout() -> void:
    _block("TrackStraight", Vector3(0,0,0), Vector3(24,0.15,500), Color(0.09,0.10,0.12), false)
    for side in [-1, 1]:
        _block("TrackBarrier", Vector3(side*14,0,0), Vector3(1,1.2,500), Color(0.82,0.82,0.78))

func _make_test_blockout() -> void:
    _block("TestRamp", Vector3(0,0,-24), Vector3(12,2,24), Color(0.42,0.44,0.48), false)
    _block("TestWall", Vector3(0,0,30), Vector3(18,5,2), Color(0.56,0.58,0.62))

func spawn_vehicle(car_index: int) -> void:
    if is_instance_valid(vehicle):
        vehicle.queue_free()
    vehicle = CAR_SCRIPT.new()
    vehicle.car_index = car_index
    vehicle.position = Vector3(0, 1.3, 0)
    add_child(vehicle)

    if is_instance_valid(camera_rig):
        camera_rig.queue_free()
    camera_rig = Node3D.new()
    camera_rig.set_script(CAMERA_SCRIPT)
    camera_rig.target = vehicle
    add_child(camera_rig)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.text = "CRASHLINE 3D  |  WASD: dirigir  |  ESPAÇO: freio de mão  |  R: reposicionar"
    label.position = Vector2(24, 20)
    label.add_theme_font_size_override("font_size", 18)
    layer.add_child(label)
