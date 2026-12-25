class_name Piezas
extends RefCounted
## Las piezas de un modelo de personaje, esté fundido o suelto (tarea fundir-personajes). Al fundirlo al importar
## (arte/fundir_personaje.gd), las partes (torso, mano_R...) pasan a huesos de «Huesos» y sus mallas a unos pocos
## grupos, que llevan en el metadato PARTE de qué parte son. No depende de nada del juego: la importación la usa.

const HUESOS := "Huesos"
const SOMBRA := "sombra_unida"  ## principio del nombre de las mallas que solo proyectan sombra
const PARTE := &"parte"
const CATEGORIA := &"categoria"  ## en las mallas fundidas del caballero: la pieza de equipo de la que son
const CAJAS := &"cajas"  ## en las mallas rígidas fundidas: [hueso, transformación, caja] de cada pieza que llevan  ## metadato de una malla fundida: «mano_R», «mano_L»

## Lo que no es hueso ni extremidad (arma, armadura, ropa, huecos de la cara) no sale en la silueta de un dormido: por el
## principio del nombre de la pieza (MarcaDelatora). El fundido lo usa para no mezclarlo con el hueso.
const SIN_HUESO := ["hoja", "empunadura", "guarda", "pomo", "acanaladura", "daga", "capa", "faldon", "coraza", "peto",
		"cinturon", "bolsa", "hebilla", "gola", "lama", "mancha", "amuleto", "hombrera", "escudo", "cuenca", "boca", "boquete"]


static func sin_hueso(nombre: String) -> bool:
	return SIN_HUESO.any(func(principio: String) -> bool: return nombre.begins_with(principio))


## Las mallas de una parte: las que cuelgan de ella (modelo suelto, o añadidas en juego) y los grupos fundidos suyos.
static func de_parte(modelo: Node3D, parte: String) -> Array[MeshInstance3D]:
	var mallas: Array[MeshInstance3D] = []
	var nodo := modelo.find_child(parte, true, false)
	if nodo:
		for n: Node in nodo.find_children("*", "MeshInstance3D", true, false):
			mallas.append(n as MeshInstance3D)
	var esqueleto := huesos(modelo)
	if esqueleto:
		for n: Node in esqueleto.get_children():
			if n is MeshInstance3D and String(n.get_meta(PARTE, "")) == parte:
				mallas.append(n as MeshInstance3D)
	return mallas


## El esqueleto de las partes de un modelo fundido (cuelga de la raíz del muñeco), o null si va suelto.
static func huesos(modelo: Node3D) -> Skeleton3D:
	return modelo.find_child(HUESOS, true, false) as Skeleton3D


## La ruta de una pista tal como sería con las partes como nodos («Esqueleto/Huesos:mano_R» →
## «Esqueleto/torso/hombro_R/mano_R»): por ella filtra Animador sus capas. Si la pista no es de «Huesos», tal cual.
static func ruta_por_partes(modelo: Node3D, ruta: NodePath) -> String:
	var esqueleto := huesos(modelo)
	if esqueleto == null:
		return String(ruta)
	var base := String(modelo.get_path_to(esqueleto))
	var nombres := String(ruta.get_concatenated_names())
	var sub := String(ruta.get_concatenated_subnames())
	var raiz := base.trim_suffix(HUESOS)  # «Esqueleto/»
	if nombres == base and sub != "":
		return raiz + _cadena(esqueleto, sub)
	if nombres.begins_with(base + "/"):
		var tramos := nombres.substr(base.length() + 1).split("/")
		return raiz + _cadena(esqueleto, tramos[0]) + "/" + "/".join(tramos.slice(1))
	return String(ruta)


static func _cadena(esqueleto: Skeleton3D, hueso: String) -> String:
	var i := esqueleto.find_bone(hueso)
	var cadena := PackedStringArray()
	while i >= 0:
		cadena.insert(0, esqueleto.get_bone_name(i))
		i = esqueleto.get_bone_parent(i)
	return "/".join(cadena) if not cadena.is_empty() else hueso


## ¿Es el material de los fundidos? A esos no se les cambia el material: se les habla por instancia.
static func es_comun(material: Material) -> bool:
	return material != null and material.resource_name == "personaje_comun"


## Copias sueltas (sin piel, en los ejes de la mano) de lo que se lleva en «parte»: las armas que quedan en el suelo.
static func armas_de(modelo: Node3D, parte: String) -> Array[MeshInstance3D]:
	var copias: Array[MeshInstance3D] = []
	for m: MeshInstance3D in de_parte(modelo, parte):
		var copia := m.duplicate() as MeshInstance3D
		copia.skin = null
		copia.skeleton = NodePath("")
		copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		copias.append(copia)
	return copias
