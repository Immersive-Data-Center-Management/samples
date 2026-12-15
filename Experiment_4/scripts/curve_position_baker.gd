@tool
extends Node

@export_tool_button("Bake path3D positions")
var bake_btn = _on_bake_btn_pressed

## distance in world space between samples
@export_range(0.01, 1) var sample_spacing := 0.3

@export var path3D : Path3D
@export var texture_pos : ImageTexture
@export var texture_up : ImageTexture

@export_placeholder("Path length")
var path_length : String


var position_image : Image
var up_vector_image : Image
var position_data : PackedVector3Array
var up_vector_data : PackedVector3Array


## Signal is emitted once the position and up vector of the path3d have been baked
signal baking_finished(path_node: Node3D, 
					position_data: ImageTexture, 
					up_vector_data: ImageTexture, 
					path_length : float, 
					closed : bool,
					curve_aabb : AABB)


# wrapper method for button press
func _on_bake_btn_pressed() -> void:
	_trigger_baking()
	bake_positions(
		path3D, 
		sample_spacing,
		"res://textures/" + (path3D.name if path3D else ("" as StringName)))

@warning_ignore("shadowed_variable")
# function needs return type to use it as inspector button and pass parameters
func bake_positions(path : Path3D, sample_spacing : float, texture_path : String) -> void :
	if not path:
		return
	
	position_data.clear()
	up_vector_data.clear()
	position_image = Image.create_empty(1, 1, false, Image.FORMAT_RGBF)
	up_vector_image = Image.create_empty(1, 1, false, Image.FORMAT_RGBF)
	
	var path3D_length = path.curve.get_baked_length()
	# pass length value to UI
	path_length = str(path3D_length).pad_decimals(4)
	var samples : int = int(path3D_length / sample_spacing)
	
	# fallback if curve is too small for reasonable amount of samples
	if samples < 8:
		samples = 16
		sample_spacing = path3D_length / samples
		path.curve.bake_interval = sample_spacing
		
	var texture_width = nearest_po2(samples)
	var texture_height = 1
	# adjusted texture width might require different spacing of samples
	var spacing = path3D_length / texture_width
	
	## AABB calculation
	var min_pos := Vector3.INF
	var max_pos := -Vector3.INF

	
	print("Starting position baking")
	# Sample data
	for i in range(texture_width): # using texture width instead of 'samples' to fill all texture space with data
		var offset = i * spacing
		var sample_data = path.global_transform * path.curve.sample_baked_with_rotation(offset, true, true)

		var sample_pos = sample_data.origin
		
		## write AABB data
		min_pos = min_pos.min(sample_pos)
		max_pos = max_pos.max(sample_pos)

		position_data.append(sample_pos)
		up_vector_data.append(sample_data.basis.y)
		
	# calculate AABB
	var curve_aabb = AABB(min_pos, max_pos - min_pos)
	
	# Write to image
	position_image.set_data(texture_width, texture_height, false, Image.FORMAT_RGBF, position_data.to_byte_array())
	up_vector_image.set_data(texture_width, texture_height, false, Image.FORMAT_RGBF, up_vector_data.to_byte_array())
	
	# Save to texture
	texture_pos = ImageTexture.create_from_image(position_image)
	texture_up = ImageTexture.create_from_image(up_vector_image)
		
	# Write data to textures
	save_textures(texture_path)
	print("Done!")
	
	# Emit signal
	baking_finished.emit(path, texture_pos, texture_up, path3D_length, path.curve.closed, curve_aabb)

func save_resource(path: String, res : Resource) -> void:
	if FileAccess.file_exists(path):
		print("Overwriting existing file!")
		
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("Failed to save texture: %s" % error_string(err))
	else: 
		print("Texture saved to: %s" % path)
		
func save_textures(path : String) -> void:
	var path_pos = path + "_pos.tres"
	var path_up = path + "_up.tres"
	
	# save position file
	save_resource(path_pos, texture_pos)
	
	# save up vector file
	save_resource(path_up, texture_up)

# helper function 
func get_descendants(node: Node) -> Array:
	var result := []
	for child in node.get_children():
		result.append(child)
		result.append_array(get_descendants(child))
	return result


# trigger baking process 
func _trigger_baking() -> void:
	var nodes
	# get complete node hierarchy of usdStageNode
	if Engine.is_editor_hint():
		nodes = get_descendants(get_tree().edited_scene_root)
	else:
		nodes = get_descendants(get_tree().current_scene)
	var path_nodes = []
	
	# collect UsdPathNodes for baking
	for entry in nodes:
		if entry is UsdPathNode3D:
			path_nodes.append(entry)
			print("found %s node" % entry.name)

	# bake position / orientation data
	for path in path_nodes:
		bake_positions(
			path,							# Path3D
			0.3,							# sample spacing
			"res://textures/" + path.name)	# output path
