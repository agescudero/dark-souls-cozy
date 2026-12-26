class_name Trozos
extends RefCounted
## Reparte lo repetido en celdas del mundo, un MultiMeshInstance3D por celda con la misma malla y el mismo material,
## para que la cámara (y la sombra) descarten lo que no ven (tarea solo-lo-que-se-ve). Un MultiMesh entero se dibuja
## entero en cuanto asoma una esquina.

const LADO := 25.0  ## m de lado de cada celda


## Qué copias caen en cada celda (alineada en el mundo): Vector2i → índices, en el orden en que venían. Pura.
static func celdas(copias: Array[Transform3D], desplazamiento: Vector2, lado := LADO) -> Dictionary:
	var r: Dictionary = {}
	for i in copias.size():
		var o := copias[i].origin
		var c := Vector2i(((Vector2(o.x, o.z) + desplazamiento) / lado).floor())
		if not r.has(c):
			r[c] = PackedInt32Array()
		var lista: PackedInt32Array = r[c]
		lista.append(i)
		r[c] = lista
	return r


## Los nodos, colgados de «padre». El primero se llama «nombre» y los demás «nombre_1», «nombre_2»...: quien los busque,
## por prefijo. «colores», si los hay, uno por copia.
static func multimallas(padre: Node3D, nombre: String, malla: Mesh, material: Material, copias: Array[Transform3D],
		desplazamiento: Vector2, colores := PackedColorArray()) -> Array[MultiMeshInstance3D]:
	var nodos: Array[MultiMeshInstance3D] = []
	var reparto := celdas(copias, desplazamiento)
	for c: Vector2i in reparto:
		var indices: PackedInt32Array = reparto[c]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not colores.is_empty()
		mm.mesh = malla
		mm.instance_count = indices.size()
		for n in indices.size():
			mm.set_instance_transform(n, copias[indices[n]])
			if mm.use_colors:
				mm.set_instance_color(n, colores[indices[n]])
		var nodo := MultiMeshInstance3D.new()
		nodo.name = nombre if nodos.is_empty() else "%s_%d" % [nombre, nodos.size()]
		nodo.multimesh = mm
		nodo.material_override = material
		padre.add_child(nodo)
		nodos.append(nodo)
	return nodos
