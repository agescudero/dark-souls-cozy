class_name Percepcion
extends RefCounted
## Reglas del sigilo (tarea sigilo): qué ve y qué oye un enemigo, cuánto ruido hace el caballero y cuánto daño hace
## un golpe furtivo. Clase pura, sin motor y sin estado: se prueba con unitarias (prueba_combate.gd). Quien la usa:
## Enemigo (detección y alerta), Jugador (ruido_radio) y BolaFuego (ruido de la explosión).
##
## Ruido en «personajes» (ver Medidas): RUIDO_NADA (0) es SILENCIO, no «radio 0». Así, andar pegado a la espalda de un
## esqueleto no lo alerta.

const SEMIANGULO := 60.0  ## grados a cada lado del frente que abarca la vista (cono de 120°)
const UMBRAL_SIGILO := 1.3  ## × la velocidad de andar del equipo: por debajo, el caballero no hace ruido
const RUIDO_NADA := 0
const RUIDO_TROTE := 8  ## 4,25 m: trotar (más rápido que el umbral)
const RUIDO_RODAR := 8
const RUIDO_ATERRIZAJE := 8
const RUIDO_CARRERA := 12  ## 6,25 m: correr (botón de esquivar mantenido) y la estocada en carrera
const RUIDO_EXPLOSION := 8  ## en el punto donde estalla la bola de fuego del caballero
const MULT_FURTIVO := 2  ## daño del golpe a un enemigo desprevenido
## Distraído (tarea t5-tabas-vigia: los que juegan a las tabas): ve poco y oye a la mitad de distancia.
const DISTRAIDO_VISTA := 1.5  ## m
const DISTRAIDO_OIDO := 0.5  ## × la distancia a la que se oye cada ruido


## ¿Está «p» dentro del cono de visión de quien está en «desde» mirando a «frente»? Solo en horizontal (la altura no
## cuenta: el arquero y los magos ven hacia abajo desde su pilar). No mira si algo tapa: eso lo hace el enemigo con un
## rayo, después de esta comprobación barata.
static func en_cono(desde: Vector3, frente: Vector3, p: Vector3, semiangulo: float, alcance: float) -> bool:
	var d := (p - desde) * Vector3(1, 0, 1)
	var dist := d.length()
	if dist > alcance or dist < 0.01:
		return false
	var f := (frente * Vector3(1, 0, 1)).normalized()
	return d.dot(f) / dist >= cos(deg_to_rad(semiangulo))


## ¿Se oye a «dist» m un ruido de radio «ruido» (en personajes)? El silencio (0) no se oye nunca.
static func oye(dist: float, ruido: int, distraido := false) -> bool:
	return ruido > RUIDO_NADA and dist <= Medidas.radio(ruido) * (DISTRAIDO_OIDO if distraido else 1.0)


## Metros que alcanza la vista de quien ve normalmente hasta «normal».
static func vista(normal: float, distraido: bool) -> float:
	return minf(normal, DISTRAIDO_VISTA) if distraido else normal


## Ruido que hace el caballero (radio en personajes). vel_h: velocidad horizontal en un estado en el que se mueve por
## su cuenta (0 si está atacando: los tajos no hacen ruido por sí mismos); vel_caminar: la de andar con su equipo.
static func ruido_jugador(vel_h: float, vel_caminar: float, en_suelo: bool, rodando: bool, corriendo: bool,
		aterrizando: bool) -> int:
	if corriendo:
		return RUIDO_CARRERA
	if rodando:
		return RUIDO_RODAR
	if aterrizando:
		return RUIDO_ATERRIZAJE
	if not en_suelo:
		return RUIDO_NADA
	return RUIDO_TROTE if vel_h > UMBRAL_SIGILO * vel_caminar else RUIDO_NADA
