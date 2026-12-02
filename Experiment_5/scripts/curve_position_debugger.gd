@tool
extends Node

@export var spawn_debug_mesh := true
## mesh that is spawned at prebaked path3d points.
@export var debug_mesh : Mesh = _create_debug_mesh()

@export_tool_button("Clear mesh instances")
var btn_clear = _clear_debug_meshes

var multi_mesh := MultiMesh.new()
var multi_mesh_instance : MultiMeshInstance3D


func _create_debug_mesh() -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0
	mesh.cap_top = false
	mesh.bottom_radius = 0.05
	mesh.height = 0.1
	mesh.rings = 1
	return mesh


func _clear_debug_meshes() -> void:
	print("clearing meshes")
	multi_mesh_instance.multimesh.instance_count = 0
	
	
func display_debug_meshes(position_data: PackedVector3Array, up_vector_data: PackedVector3Array) -> void:
	multi_mesh_instance = get_node_or_null("MultiMeshInstance3D")
	_clear_debug_meshes()
	# prepare nodes if needed
	if multi_mesh_instance == null:
		multi_mesh_instance = MultiMeshInstance3D.new()
		multi_mesh_instance.name = "MultiMeshInstance3D"
		add_child(multi_mesh_instance)
	
	multi_mesh.mesh = debug_mesh
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.instance_count = position_data.size()
	
	# pass data to multi mesh
	for i in range(position_data.size()):
		# orientation
		var up = up_vector_data[i].normalized()
		var basis := Basis.looking_at(up, Vector3.FORWARD)
		# basis = basis.rotated(Vector3.RIGHT, PI/2)
		
		var transform := Transform3D(basis, position_data[i])
		
		multi_mesh.set_instance_transform(i, transform)
	
	# assign the prepared multi mesh data
	multi_mesh_instance.multimesh = multi_mesh




# Spawn meshes 
func _on_bake_data_baking_finished(path_node: Node3D, position_data: ImageTexture, up_vector_data: ImageTexture, path_length: float, closed: bool, curve_aabb: AABB) -> void:
	if spawn_debug_mesh:
		var pos_data : PackedVector3Array
		var up_data : PackedVector3Array
		var image_pos: Image = position_data.get_image()
		var image_up: Image = up_vector_data.get_image()
		
		pos_data.append_array(image_pos.get_data().to_vector3_array())
		up_data.append_array(image_up.get_data().to_vector3_array())
		
		display_debug_meshes(pos_data, up_data)
