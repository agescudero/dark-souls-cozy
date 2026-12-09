extends Node
## Autoload «Recursos»: caché de mallas, materiales y formas que se reutilizan (como un @Component singleton
## con un Map de Spring). Crear un material o una malla cuesta memoria y tiempo; si mil chispas usan el mismo,
## se crea una vez y se comparte.
##
## Por qué aquí y no en variables estáticas: en Godot, un script con estado estático que se usa desde la
## escena no se libera al cerrar el juego, y Godot avisa de fugas («leaked at exit») que taparían las de
## verdad. Un autoload es un nodo normal: se libera con todo lo demás. Regla en docs/arquitectura.md.
##
## Uso:  var malla: Mesh = Recursos.obtener(&"chispa", func() -> Mesh: return BoxMesh.new())

var _cache := {}  ## clave → recurso ya creado

## Estado de la parada de impacto (Efectos.parada): cuándo acaba la vigente y su número.
var fin_parada := 0
var parada_vigente := 0
## Escala de tiempo vigente (cámara lenta del tutorial; 1 = normal). La parada de impacto vuelve a esta, no a 1.
var escala_tiempo := 1.0
var escala_vigente := 0  ## número de la última orden de escala (para que un fogonazo viejo no pise a uno nuevo)
var tween_escala: Tween


## El recurso guardado con esa clave; si no existe, lo crea con «crear» (una sola vez).
func obtener(clave: Variant, crear: Callable) -> Variant:
	if not _cache.has(clave):
		_cache[clave] = crear.call()
	return _cache[clave]


## Cuántos recursos hay en la caché (lo usa la prueba de memoria: no debe crecer sin fin).
func cuantos() -> int:
	return _cache.size()
