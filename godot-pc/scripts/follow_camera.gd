extends Node3D

@export var target: Node3D
@export var distance := 8.5
@export var height := 3.6
@export var smoothing := 5.5

func _process(delta: float) -> void:
    if not is_instance_valid(target):
        return
    var desired := target.global_position + target.global_basis * Vector3(0, height, distance)
    global_position = global_position.lerp(desired, 1.0 - exp(-smoothing * delta))
    look_at(target.global_position + Vector3(0, 1.0, 0), Vector3.UP)

    if get_child_count() == 0:
        var camera := Camera3D.new()
        camera.current = true
        camera.fov = 72.0
        add_child(camera)
