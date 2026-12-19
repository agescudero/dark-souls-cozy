class_name ActividadAldeano
extends Resource
## Una cosa que un aldeano puede hacer (dato puro, sin lógica): qué clip pone, en qué fase del «día de pega» cabe, si
## necesita un puesto del escenario y cuánto dura. Las listas de actividades viven en `PerfilAldeano`.

@export var nombre: StringName = &""  ## identificador (para pruebas y registros)
@export var clip: StringName = &"reposo"  ## clip que se pone al empezar (en bucle si el clip lo es)
@export var fase: int = PlanRutina.Fase.TRABAJO  ## fase en que puede elegirse (PlanRutina.Fase)
@export var puesto: StringName = &""  ## tipo de puesto que necesita ("" = se hace en el sitio)
@export var duracion := Vector2(6.0, 12.0)  ## s (mínimo, máximo)
@export var peso := 1.0  ## probabilidad relativa de elegirla
@export var golpe_en: int = -1  ## fotograma del golpe (hacha, martillo...), -1 si no lo tiene
@export var clip_entrada: StringName = &""  ## clip previo, una vez (sentarse); "" = ninguno
@export var clip_salida: StringName = &""  ## clip posterior, una vez (levantarse); "" = ninguno
