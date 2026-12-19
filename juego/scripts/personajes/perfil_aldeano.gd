class_name PerfilAldeano
extends Resource
## Un tipo de aldeano como dato (como una `Pieza` del equipo): su talla de marcha, sus actividades y cómo reacciona al
## caballero. Una escena `aldeano_<tipo>.tscn` apunta a un perfil; el comportamiento común vive en `Aldeano`.

@export var tipo: StringName = &"granjero"
@export var actividades: Array[ActividadAldeano] = []
@export var vel_paseo := 0.55
@export var radio_paseo := 1.3  ## m alrededor de su sitio
@export var zancadas := Vector2(1.0, 2.0)  ## m por ciclo de caminar y correr (Animador.zancadas)
@export var sigue_al_caballero := false  ## los niños: lo siguen con curiosidad
@export var se_cuadra := false  ## el guardia: «firmes» con la coraza
@export var se_esconde := false  ## los niños: con la túnica se esconden en vez de asustarse en el sitio
@export var clips_reaccion: Array[StringName] = []  ## clips propios que debe tener el modelo (comprobación)


## Las actividades de una fase.
func de_fase(fase: int) -> Array[ActividadAldeano]:
	var lista: Array[ActividadAldeano] = []
	for a: ActividadAldeano in actividades:
		if a.fase == fase:
			lista.append(a)
	return lista
