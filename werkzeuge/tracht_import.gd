extends SceneTree
## godot --headless --path . --script res://werkzeuge/tracht_import.gd : roh3d/tracht/*.bin -> strippe3d/t/*.res
func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://strippe3d/t")
	for f in DirAccess.get_files_at("res://roh3d/tracht"):
		if not f.ends_with(".json"): continue
		var n := f.trim_suffix(".json"); var K: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://roh3d/tracht/" + f)); var B := FileAccess.get_file_as_bytes("res://roh3d/tracht/%s.bin" % n)
		var h := func(k: String) -> PackedByteArray: return B.slice(int(K[k][0]), int(K[k][0]) + int(K[k][1]))
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _v3(h.call("P")); a[Mesh.ARRAY_NORMAL] = _v3(h.call("N")); var u := _v2(h.call("V")); a[Mesh.ARRAY_TEX_UV2] = u
		var c: PackedByteArray = h.call("C"); var q := PackedColorArray(); q.resize(c.size() / 4)
		for i in q.size(): q[i] = Color8(c[4 * i], c[4 * i + 1], c[4 * i + 2], c[4 * i + 3])
		a[Mesh.ARRAY_COLOR] = q; a[Mesh.ARRAY_CUSTOM0] = h.call("X").to_float32_array(); a[Mesh.ARRAY_INDEX] = h.call("T").to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
		ResourceSaver.save(m, "res://strippe3d/t/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
	print("TRACHT fertig"); quit()
func _v3(b: PackedByteArray) -> PackedVector3Array:
	var f := b.to_float32_array(); var r := PackedVector3Array(); r.resize(f.size() / 3)
	for i in r.size(): r[i] = Vector3(f[3 * i], f[3 * i + 1], f[3 * i + 2])
	return r
func _v2(b: PackedByteArray) -> PackedVector2Array:
	var f := b.to_float32_array(); var r := PackedVector2Array(); r.resize(f.size() / 2)
	for i in r.size(): r[i] = Vector2(f[2 * i], f[2 * i + 1])
	return r
