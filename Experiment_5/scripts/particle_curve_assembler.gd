@tool
extends Node

@export var particle_scene := preload("res://scenes/particles.tscn")
@export_range(0.1, 2.0) var scale_bias = 1.0 :
	set(value):
		scale_bias = value
		_resize_particle(scale_bias)
@export var particle_spacing := 0.5
@export var speed := 2.0

var particle_node
var particle_size : float

	
# instantiate particle scene
func _on_curve_baker_baking_finished(path_node: Node3D, position_data: ImageTexture, up_vector_data: ImageTexture, path_length: float, closed: bool, curve_aabb : AABB) -> void:
	print("setting up particles for: %s" % path_node.name)
	particle_node = particle_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	add_child(particle_node)
	particle_node.name = path_node.name
	if Engine.is_editor_hint():
		particle_node.owner = get_tree().edited_scene_root

	# bounding box
	particle_node.visibility_aabb = curve_aabb
	
	var avg_extent = (curve_aabb.size.x + curve_aabb.size.y + curve_aabb.size.z) / 3.0
	particle_size = avg_extent * 0.1
	
	var draw_mesh := particle_node.draw_pass_1 as QuadMesh
	if draw_mesh:
		draw_mesh.size = Vector2(particle_size, particle_size) * scale_bias
	else:
		printerr("Could not fetch particle draw mesh (QuadMesh)!")
	
	var amount = round(path_length / particle_spacing)
	
	# fallback if curve is too small for reasonable amount of samples
	if amount < 8:
		amount = 16
		particle_spacing = path_length / amount
	
	# particle material settings
	var material := (particle_node.process_material as ShaderMaterial).duplicate() as ShaderMaterial
	particle_node.process_material = material
	if material:
		material.set_shader_parameter("tex_position", position_data)
		material.set_shader_parameter("tex_up", up_vector_data)
		material.set_shader_parameter("path_length", path_length)
		material.set_shader_parameter("amount", amount)
		material.set_shader_parameter("speed", speed)
		material.set_shader_parameter("closed", closed)
	else: 
		printerr("Could not fetch particle process material!")
	
	# particle system settings
	particle_node.amount = amount
	particle_node.lifetime = path_length / speed
	particle_node.preprocess = path_length / speed 
	

func _resize_particle(factor : float) -> void:
	if particle_node:
		var draw_mesh := (particle_node.draw_pass_1 as QuadMesh).duplicate() as QuadMesh
		particle_node.draw_pass_1 = draw_mesh
		draw_mesh.size = Vector2(particle_size, particle_size) * scale_bias
		if draw_mesh:
			draw_mesh.size = Vector2(particle_size, particle_size) * factor
