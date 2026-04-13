extends Node3D

func _ready():
	# Find all MeshInstance3D nodes in the scene tree recursively (including instantiated scenes)
	var meshes = find_children("*", "MeshInstance3D", true, false)
	
	# Generate collision trimesh for each of them (EXCLUDING objective items)
	for mesh in meshes:
		var skip = false
		var parent = mesh.get_parent()
		while parent:
			if parent.is_in_group("objective") or parent.name == "VRPlayer":
				skip = true
				break
			parent = parent.get_parent()
		
		if not skip:
			mesh.create_trimesh_collision()
