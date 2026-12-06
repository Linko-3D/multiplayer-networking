extends Node


const SERVER_PORT = 8080


@export var player : PackedScene
@export var maps : Array[PackedScene]


func create_server():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(SERVER_PORT)
	multiplayer.multiplayer_peer = peer

	%Menu.hide()

	var map_instance = maps.pick_random().instantiate()
	%Map.add_child(map_instance, true)

	multiplayer.peer_disconnected.connect(
		func(id):
			%Players.get_node_or_null(str(id)).queue_free()
	)


func create_client():
	var peer = ENetMultiplayerPeer.new()
	peer.create_client("localhost", SERVER_PORT)
	multiplayer.multiplayer_peer = peer

	multiplayer.connected_to_server.connect(
		func hide_main_menu():
			%HostButton.hide()
			%JoinButton.hide()
			%SpawnButton.show()
	)

	multiplayer.server_disconnected.connect(
		func show_main_menu():
			%HostButton.show()
			%JoinButton.show()
			%SpawnButton.hide()
	)


func _on_spawn_button_pressed() -> void:
	rpc_id(1, "spawn_player")
	%SpawnButton.hide()


@rpc("any_peer", "reliable")
func spawn_player():
	var id = multiplayer.get_remote_sender_id()
	var player_instance = player.instantiate()
	player_instance.name = str(id)

	%Players.add_child(player_instance, true)
