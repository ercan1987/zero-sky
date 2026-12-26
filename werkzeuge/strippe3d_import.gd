extends SceneTree
## godot --headless --path . --script res://werkzeuge/strippe3d_import.gd : roh3d/*.bin -> strippe3d/*.res
func _init() -> void:
	for g in ["m", "w"]:
		var pf := "res://roh3d/%s" % g
		if not FileAccess.file_exists(pf + ".json"): continue
		var K: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pf + ".json")); var B := FileAccess.get_file_as_bytes(pf + ".bin")
		var h := func(r: Array) -> PackedByteArray: return B.slice(int(r[0]), int(r[0]) + int(r[1]))
		var D := Strippendaten.new(); D.kopf = Vector3(K.kopf[0], K.kopf[1], K.kopf[2]); D.boden = K.boden; D.knochen = K.knochen; D.kopfknochen = K.kopfknochen; D.namen = PackedStringArray(K.namen); D.eltern = PackedInt32Array(K.eltern); D.gelenke = PackedVector3Array(K.gelenke.map(func(x): return Vector3(x[0], x[1], x[2])))
		for t: String in K.teile:
			var x: Dictionary = K.teile[t]; var a := []; a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = _v3(h.call(x.P)); a[Mesh.ARRAY_NORMAL] = _v3(h.call(x.N)); a[Mesh.ARRAY_TEX_UV] = _v2(h.call(x.U)); a[Mesh.ARRAY_TEX_UV2] = _v2(h.call(x.V))
			var c: PackedByteArray = h.call(x.C); var f := PackedColorArray(); f.resize(int(x.n))
			for i in int(x.n): f[i] = Color8(c[4 * i], c[4 * i + 1], c[4 * i + 2], c[4 * i + 3])
			a[Mesh.ARRAY_COLOR] = f; a[Mesh.ARRAY_CUSTOM0] = h.call(x.X).to_float32_array()
			if x.kopf: a[Mesh.ARRAY_CUSTOM1] = h.call(x.A).to_float32_array()
			a[Mesh.ARRAY_INDEX] = h.call(x.T).to_int32_array()
			var m := ArrayMesh.new(); var fl := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT if x.kopf else 0) # nur volle Zahlen: kleinere Formate liest der Browser-Renderer (4.5) falsch
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl); m.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); D.netze[t] = m
		var mx := 0
		for t: String in K.haare:
			var x: Dictionary = K.haare[t]; mx = maxi(mx, int(x.n))
			D.haare[t] = {"n": int(x.n), "k": int(x.k), "p": Image.create_from_data(int(x.pg[0]), int(x.pg[1]), false, Image.FORMAT_RGBAH, h.call(x.p)), "a": Image.create_from_data(int(x.ag[0]), int(x.ag[1]), false, Image.FORMAT_RGBAF, h.call(x.a)), "e": Image.create_from_data(int(x.ag[0]), int(x.ag[1]), false, Image.FORMAT_RGBAH, h.call(x.e))}
		for r: String in K.regler: var x: Dictionary = K.regler[r]; D.regler[r] = {"i": h.call(x.i).to_int32_array(), "d": _v3(h.call(x.d)), "n": _v3(h.call(x.n))}
		for w: String in K.bewegung:
			var x: Dictionary = K.bewegung[w]; var mu: Array = x.mund
			D.bewegung[w] = {"m": Image.create_from_data(int(K.knochen) * 3, int(x.bilder), false, Image.FORMAT_RGBAF, h.call(x.m)), "mund": Vector3(mu[0], mu[1], mu[2]) if mu.size() == 3 else Vector3.ZERO, "farbe": Color(x.farbe[0], x.farbe[1], x.farbe[2])}
		# Ein Band je Straehne: x = Straehne, y = Punkt, z = Seite. Die Lage kommt im Shader aus dem Bild.
		var V := PackedVector3Array(); var I := PackedInt32Array(); var k := 6
		for s in mx:
			for j in k: V.append(Vector3(s, j, -1)); V.append(Vector3(s, j, 1))
			for j in k - 1: var b := (s * k + j) * 2; I.append_array([b, b + 1, b + 3, b, b + 3, b + 2])
		var a2 := []; a2.resize(Mesh.ARRAY_MAX); a2[Mesh.ARRAY_VERTEX] = V; a2[Mesh.ARRAY_INDEX] = I
		var hm := ArrayMesh.new(); hm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2); hm.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); D.haarnetz = hm
		var e := ResourceSaver.save(D, "res://strippe3d/%s.res" % g, ResourceSaver.FLAG_COMPRESS); print(g, " gespeichert ", e, " Teile ", D.netze.size())
	quit()
func _v3(b: PackedByteArray) -> PackedVector3Array:
	var f := b.to_float32_array(); var r := PackedVector3Array(); r.resize(f.size() / 3)
	for i in r.size(): r[i] = Vector3(f[3 * i], f[3 * i + 1], f[3 * i + 2])
	return r
func _v2(b: PackedByteArray) -> PackedVector2Array:
	var f := b.to_float32_array(); var r := PackedVector2Array(); r.resize(f.size() / 2)
	for i in r.size(): r[i] = Vector2(f[2 * i], f[2 * i + 1])
	return r
