extends "res://pruebas/prueba.gd"
## Directriz de triángulos por personaje (tarea mejora-modelos-triangulos): cada .glb de personaje de juego/arte/ tiene
## categoría, no pasa de su tope y, salvo los de PENDIENTES (aún sin rediseñar, que solo no pueden crecer), llega al suelo.

const CARPETA := "res://arte/"


func prueba_tabla() -> void:
	iguales(PresupuestoTriangulos.TOPES[&"protagonista"], 20000, "protagonista: 20.000")
	iguales(PresupuestoTriangulos.TOPES[&"realeza"], 16000, "realeza: 16.000")
	iguales(PresupuestoTriangulos.TOPES[&"jefe"], 18000, "jefe: 18.000")
	iguales(PresupuestoTriangulos.TOPES[&"comun"], 12000, "común: 12.000")
	iguales(PresupuestoTriangulos.suelo("rey_v2_animado.glb"), 13600, "suelo de la realeza: 85 %")
	iguales(PresupuestoTriangulos.categoria_de("res://arte/realeza/capitan_v2_animado.glb"), &"realeza", "el capitán es realeza")
	iguales(PresupuestoTriangulos.categoria_de("mago_negro_v1_animado"), &"jefe", "el mago negro es jefe")
	comprobar(PresupuestoTriangulos.categoria_de("inventado") == &"", "un glb desconocido no tiene categoría")
	comprobar(PresupuestoTriangulos.TOPES[&"protagonista"] > PresupuestoTriangulos.TOPES[&"jefe"]
			and PresupuestoTriangulos.TOPES[&"jefe"] > PresupuestoTriangulos.TOPES[&"realeza"]
			and PresupuestoTriangulos.TOPES[&"realeza"] > PresupuestoTriangulos.TOPES[&"comun"], "la jerarquía de detalle se mantiene")


func prueba_modelos_dentro_de_su_presupuesto() -> void:
	var vistos := 0
	for ruta in _glbs_de_personaje():
		var base := ruta.get_file().get_basename()
		if PresupuestoTriangulos.categoria_de(ruta) == &"":
			comprobar(false, "%s: tiene categoría en PresupuestoTriangulos.ASIGNACION" % base)
			continue
		var escena := (load(ruta) as PackedScene).instantiate()
		var por_conjunto := PresupuestoTriangulos.conjuntos(escena, ruta)
		escena.free()
		var tope := PresupuestoTriangulos.tope(ruta)
		var suelo := PresupuestoTriangulos.suelo(ruta)
		for c: StringName in por_conjunto:
			var n: int = por_conjunto[c]
			var cota := PresupuestoTriangulos.cota_pendiente(ruta, c)
			var que := "%s (%s)" % [base, c]
			if cota > 0:
				comprobar(n <= cota, "%s: no crece sobre su cota provisional %d" % [que, cota], str(n))
			else:
				comprobar(n <= tope and n >= suelo, "%s: entre %d y %d triángulos" % [que, suelo, tope], str(n))
		vistos += 1
	comprobar(vistos >= 28, "se han medido todos los personajes", str(vistos))


func prueba_pendientes_existen() -> void:
	for clave: String in PresupuestoTriangulos.PENDIENTES:
		var base := clave.get_slice(":", 0)
		comprobar(PresupuestoTriangulos.ASIGNACION.has(base), "pendiente %s está asignado a una categoría" % clave)


func _glbs_de_personaje() -> Array[String]:
	var lista: Array[String] = []
	for sub in DirAccess.get_directories_at(CARPETA):
		for f in DirAccess.get_files_at(CARPETA + sub):
			if f.ends_with("_animado.glb"):
				lista.append("%s%s/%s" % [CARPETA, sub, f])
	return lista
