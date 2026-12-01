extends CharacterBody3D

@export var walk_speed: float = 1.65
@export var detection_distance: float = 10.0
@export var contact_distance: float = 1.25

var attack_cooldown := 0.0
var health := 60

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var players := get_tree().get_nodes_in_group("player")
    if players.is_empty():
        return

    var player: CharacterBody3D = players[0]
    var distance := global_position.distance_to(player.global_position)
    if distance <= detection_distance:
        var target := player.global_position
        target.y = global_position.y
        var direction := global_position.direction_to(target)
        if distance > contact_distance:
            velocity.x = direction.x * walk_speed
            velocity.z = direction.z * walk_speed
            look_at(Vector3(target.x, global_position.y, target.z), Vector3.UP)
        else:
            velocity.x = 0
            velocity.z = 0
            if attack_cooldown <= 0.0:
                if player.has_method("take_damage"):
                    player.take_damage(8)
                attack_cooldown = 1.4
    else:
        velocity.x = move_toward(velocity.x, 0.0, 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 4.0 * delta)

    if not is_on_floor():
        velocity.y -= 22.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()
