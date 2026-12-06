extends CharacterBody2D


const SPEED = 500


func _enter_tree():
	set_multiplayer_authority(int(name))


func _ready():
	set_physics_process(is_multiplayer_authority())
	%DisplayOwner.visible = is_multiplayer_authority()

	if is_multiplayer_authority():
		if get_tree().get_nodes_in_group("spawn_location"):
			var spawn_location = get_tree().get_nodes_in_group("spawn_location").pick_random()
			global_position = spawn_location.global_position


func _physics_process(_delta):
	velocity = Input.get_vector("left", "right", "up", "down") * SPEED
	move_and_slide()
