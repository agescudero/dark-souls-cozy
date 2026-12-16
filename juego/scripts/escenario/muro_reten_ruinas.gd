class_name MuroRetenRuinas
extends RefCounted
## Lo que se ve encima del muro de contención de la escalinata grande, para que se lea como un muro en ruinas y no como
## otra rampa: coronación de sillares rotos, derrumbes y piedras sueltas. Sin colisión (la del muro la pone
## DecoradoRuinas); una sola malla, con semilla fija. Las matas de encima las pone VegetacionRuinas.

const SEMILLA := 7
const SILLAR := Color(0.38, 0.41, 0.4)
const PIEDRA := Color(0.3, 0.34, 0.34)
## Dónde se ha venido abajo (z) y no queda coronación: ahí van los montones grandes.
const DERRUMBES: PackedFloat32Array = [26.5, 34.5, 43.0]
const MEDIO_DERRUMBE := 1.6


static func construir(padre: Node3D) -> void:
	var nodo := MeshInstance3D.new()
	nodo.name = "RuinaContencion"
	nodo.mesh = malla()
	nodo.material_override = EscalerasRuinas.material()
	padre.add_child(nodo)


static func malla() -> ArrayMesh:
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := MapaRuinas.MURO_RETEN_X
	var fin := MapaRuinas.MURO_RETEN_Z.y
	# Coronación: dos hileras de sillares de alturas desiguales, con huecos.
	for hilera: Array in [[x.y - 0.34, 0.6, 0.18], [x.x + 0.38, 0.65, 0.4]]:  # [x, fondo, probabilidad de hueco]
		var z := MapaRuinas.MURO_RETEN_Z.x + 0.2
		while z < fin - 0.5:
			var largo := azar.randf_range(0.7, 1.35)
			var medio := z + largo * 0.5
			if azar.randf() > float(hilera[2]) and not _derrumbado(medio):
				var alto := azar.randf_range(0.18, 0.55)
				var y := MapaRuinas.alto_muro_reten(medio + largo * 0.5) - 0.1
				var giro := Basis.from_euler(Vector3(azar.randf_range(-0.06, 0.06), azar.randf_range(-0.12, 0.12),
						azar.randf_range(-0.08, 0.08)))
				_caja(st, Transform3D(giro, Vector3(hilera[0], y + alto * 0.5, medio)), Vector3(hilera[1], alto + 0.3, largo - 0.06),
						SILLAR * azar.randf_range(0.75, 1.15))
			z += largo
	# Derrumbes: losas grandes vencidas y un montón de piedras.
	for zd in DERRUMBES:
		for n in 3:
			var z := zd + azar.randf_range(-1.1, 1.1)
			var giro := Basis.from_euler(Vector3(azar.randf_range(-0.5, 0.5), azar.randf() * TAU, azar.randf_range(-0.55, 0.55)))
			var p := Vector3(azar.randf_range(x.x + 0.7, x.y - 0.6), MapaRuinas.alto_muro_reten(z) + 0.18, z)
			_caja(st, Transform3D(giro, p), Vector3(azar.randf_range(0.8, 1.3), azar.randf_range(0.25, 0.4), azar.randf_range(0.6, 0.9)),
					SILLAR * azar.randf_range(0.7, 1.05))
		for n in 14:
			var z := zd + azar.randf_range(-MEDIO_DERRUMBE, MEDIO_DERRUMBE)
			var r := azar.randf_range(0.12, 0.38)
			_piedra(st, azar, Vector3(azar.randf_range(x.x + 0.3, x.y - 0.25), MapaRuinas.alto_muro_reten(z) + r * 0.3, z), r)
	# Piedras sueltas por toda la coronación.
	for n in 46:
		var z := azar.randf_range(MapaRuinas.MURO_RETEN_Z.x + 0.3, fin - 0.3)
		var r := azar.randf_range(0.07, 0.22)
		_piedra(st, azar, Vector3(azar.randf_range(x.x + 0.7, x.y - 0.6), MapaRuinas.alto_muro_reten(z) + r * 0.3, z), r)
	return st.commit()


static func _derrumbado(z: float) -> bool:
	for zd in DERRUMBES:
		if absf(z - zd) < MEDIO_DERRUMBE:
			return true
	return false


static func _caja(st: SurfaceTool, t: Transform3D, tam: Vector3, color: Color) -> void:
	for eje in 3:
		for signo: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[eje] = signo
			var u := Vector3.ZERO
			u[(eje + 1) % 3] = 1.0
			var w := Vector3.ZERO
			w[(eje + 2) % 3] = 1.0
			var v := []
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				v.append(t * ((n + u * q.x + w * q.y) * tam * 0.5))
			EscalerasRuinas._cara(st, v, color, t.basis * n)


# Un canto de caras planas: un octaedro aplastado y deformado.
static func _piedra(st: SurfaceTool, azar: RandomNumberGenerator, centro: Vector3, r: float) -> void:
	var p: Array[Vector3] = []
	for d: Vector3 in [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.UP, Vector3.DOWN]:
		var alto := 0.75 if d.y != 0.0 else 1.0
		p.append(centro + d * r * alto * azar.randf_range(0.7, 1.35))
	var color := PIEDRA * azar.randf_range(0.75, 1.3)
	for i in 4:
		for polo: int in [4, 5]:
			var a := p[i]
			var b := p[(i + 1) % 4]
			var c := p[polo]
			var normal := (b - a).cross(c - a).normalized()
			if normal.dot((a + b + c) / 3.0 - centro) < 0.0:
				var tmp := a
				a = b
				b = tmp
				normal = -normal
			st.set_normal(normal)
			st.set_color(color)
			st.add_vertex(a)
			st.add_vertex(c)
			st.add_vertex(b)
