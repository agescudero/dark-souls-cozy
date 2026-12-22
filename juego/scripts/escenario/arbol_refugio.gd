class_name ArbolRefugio
extends Node3D
## El árbol hueco del refugiado (tarea t5-refugiado): un tocón grueso y roto, de una sola malla (corteza con surcos y
## la base ensanchada, borde de madera astillada, interior negro) abierto por la boca bajo un arco que no tapa al niño
## desde la cámara, con raíces y dos muñones de rama sin colisión. Choca con cajas en U (nunca cilindro).
## El origen está en el suelo, en el centro del tronco.

const GAJOS := 20  ## lados del tronco
const RADIO_FUERA := 1.08
const RADIO_DENTRO := 0.88
const ENSANCHE := 0.3  ## m que se abre la base
const ALTO_ZOCALO := 0.6  ## m hasta donde llega el ensanche
const ALTO_ARCO := 1.65  ## m: la boca, por debajo
const MEDIA_BOCA := 1.25  ## rad a cada lado de la boca (unos 143°)
## m: el borde roto, lado a lado (se repite).
const BORDE := [2.5, 2.75, 2.35, 2.2, 2.6, 3.05, 2.55, 2.3, 2.45, 2.9, 2.4]
const RAMAS := [[2.2, 1.5], [-2.5, 1.9]]  ## [giro desde la boca (rad), altura] de los muñones
const RAICES := [1.5, 2.45, 3.6, 4.75]  ## giro desde la boca (rad)
const CORTEZA := Color("5a3f29")
const ASTILLA := Color("8d6c48")
const HUECO := Color("140e0a")

var radio := 1.0  ## m: escala el ancho (1 = los radios de arriba)
var boca := 0.0  ## rad en el plano X–Z hacia donde abre (atan2(z, x))


func _ready() -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Choque"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	add_child(cuerpo)
	var corteza := _herramienta()
	var astilla := _herramienta()
	var hueco := _herramienta()
	var paso := TAU / GAJOS
	for i in GAJOS:
		var a := boca - MEDIA_BOCA + paso * i  # el primer gajo abre la boca
		var b := a + paso
		var abierto := i * paso + paso * 0.5 < MEDIA_BOCA * 2.0
		var alto_a: float = BORDE[i % BORDE.size()]
		var alto_b: float = BORDE[((i + 1) % GAJOS) % BORDE.size()]
		var surco_a := 0.07 if i % 2 == 0 else -0.02
		var surco_b := 0.07 if (i + 1) % 2 == 0 else -0.02
		var base := ALTO_ARCO if abierto else 0.0
		var zocalo := maxf(base, ALTO_ZOCALO)
		var fa := (RADIO_FUERA + surco_a) * radio
		var fb := (RADIO_FUERA + surco_b) * radio
		var fuera := _dir((a + b) * 0.5)
		if not abierto:
			_cara(corteza, _p(a, fa + ENSANCHE, 0.0), _p(b, fb + ENSANCHE, 0.0), _p(b, fb, ALTO_ZOCALO), _p(a, fa, ALTO_ZOCALO),
					fuera + Vector3.UP * 0.4)
		_cara(corteza, _p(a, fa, zocalo), _p(b, fb, zocalo), _p(b, fb * 0.96, alto_b), _p(a, fa * 0.96, alto_a), fuera)
		var da := RADIO_DENTRO * radio
		_cara(hueco, _p(a, da, base), _p(b, da, base), _p(b, da, alto_b - 0.12), _p(a, da, alto_a - 0.12), -fuera)
		_cara(astilla, _p(a, fa * 0.96, alto_a), _p(b, fb * 0.96, alto_b), _p(b, da, alto_b - 0.12), _p(a, da, alto_a - 0.12),
				Vector3.UP)
		if abierto:  # el techo del arco
			_cara(astilla, _p(a, fa, base), _p(b, fb, base), _p(b, da, base), _p(a, da, base), Vector3.DOWN)
		else:
			_choque(cuerpo, (a + b) * 0.5, paso)
	# Los cantos de la boca: la madera rota a cada lado.
	for lado: float in [-1.0, 1.0]:
		var ang := boca + lado * MEDIA_BOCA
		var canto := RADIO_FUERA * radio
		_cara(astilla, _p(ang, canto + ENSANCHE, 0.0), _p(ang, RADIO_DENTRO * radio, 0.0),
				_p(ang, RADIO_DENTRO * radio, ALTO_ARCO), _p(ang, canto, ALTO_ARCO), _dir(ang - lado * PI * 0.5))
	_malla("Corteza", corteza, CORTEZA)
	_malla("Astillas", astilla, ASTILLA)
	_malla("Interior", hueco, HUECO)
	for g: float in RAICES:
		_fuste("Raiz", _p(boca + g, radio, 0.4), _p(boca + g + 0.15, radio + 0.95, -0.03), 0.22, 0.05)
	for r: Array in RAMAS:
		var desde := _p(boca + (r[0] as float), radio, r[1])
		_fuste("Rama", desde, desde + _dir(boca + (r[0] as float)) * 0.6 + Vector3.UP * 0.45, 0.19, 0.11)
	var disco := CylinderMesh.new()
	disco.top_radius = RADIO_DENTRO * radio
	disco.bottom_radius = disco.top_radius
	disco.height = 0.02
	disco.radial_segments = GAJOS
	var suelo := MeshInstance3D.new()
	suelo.name = "Suelo"
	suelo.mesh = disco
	suelo.material_override = _material(HUECO)
	suelo.position.y = 0.012
	add_child(suelo)


func _dir(ang: float) -> Vector3:
	return Vector3(cos(ang), 0.0, sin(ang))


func _p(ang: float, r: float, y: float) -> Vector3:
	return _dir(ang) * r + Vector3.UP * y


func _herramienta() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Un cuadrilátero de caras planas mirando hacia «hacia» (en Godot, la cara buena es la de sentido horario).
func _cara(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, hacia: Vector3) -> void:
	for t: Array in [[a, b, c], [a, c, d]]:
		var p: Vector3 = t[0]
		var q: Vector3 = t[1]
		var r: Vector3 = t[2]
		var n := (r - p).cross(q - p)
		if n.length_squared() < 1e-9:
			continue
		if n.dot(hacia) < 0.0:
			var cambio := q
			q = r
			r = cambio
			n = -n
		st.set_normal(n.normalized())
		for v: Vector3 in [p, q, r]:
			st.add_vertex(v)


func _malla(nombre: String, st: SurfaceTool, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = st.commit()
	mi.material_override = _material(color)
	add_child(mi)


## Un tronco de pocas caras que va de «a» a «b», más fino en la punta.
func _fuste(nombre: String, a: Vector3, b: Vector3, grueso_a: float, grueso_b: float) -> void:
	var malla := CylinderMesh.new()
	malla.bottom_radius = grueso_a
	malla.top_radius = grueso_b
	malla.height = a.distance_to(b)
	malla.radial_segments = 6
	malla.rings = 0
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = malla
	mi.material_override = _material(CORTEZA)
	mi.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) * 0.5)
	add_child(mi)


func _choque(cuerpo: StaticBody3D, ang: float, paso: float) -> void:
	var forma := BoxShape3D.new()
	var medio := (RADIO_FUERA + RADIO_DENTRO) * 0.5 * radio
	forma.size = Vector3(medio * paso + 0.08, 2.4, (RADIO_FUERA - RADIO_DENTRO) * radio + 0.1)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.transform = Transform3D(Basis(Vector3.UP, PI * 0.5 - ang), _p(ang, medio, 1.2))
	cuerpo.add_child(col)


func _material(color: Color) -> StandardMaterial3D:
	return Recursos.obtener(StringName("arbol_refugio_" + color.to_html()), func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 1.0
		return m)
