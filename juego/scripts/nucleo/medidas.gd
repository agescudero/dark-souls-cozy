class_name Medidas
## Unidades de diseño compartidas por todo el juego.
##
## RADIO (decisión de Álvaro, dic. 2026): los radios de cualquier efecto se dan en «personajes» alrededor del
## nuestro, no en metros.
##   radio 0 = nuestra zona (nuestro propio cuerpo)
##   radio 1 = cabe un personaje pegado al nuestro
##   radio 2 = dos personajes más allá del nuestro, etc.
## Con cuerpos de 0,25 m de radio (0,5 m de ancho): radio N = 0,25 + 0,5·N metros desde el centro del personaje.
## radio 0 = 0,25 m · radio 1 = 0,75 m · radio 2 = 1,25 m · radio 3 = 1,75 m.
## Un personaje está dentro si parte de su cuerpo entra en la zona (solo rozar el borde no cuenta: lo aplica
## Golpe.golpeables_en()). Uso: Golpe.golpeables_en(mundo, centro, Medidas.radio(1)).

const RADIO_CUERPO := 0.25  ## m: radio de la cápsula de colisión del caballero y de los esqueletos
const ANCHO_PERSONAJE := RADIO_CUERPO * 2.0


## Metros desde el centro del personaje hasta el borde de la zona de radio n (en personajes; admite decimales).
static func radio(n: float) -> float:
	return RADIO_CUERPO + ANCHO_PERSONAJE * n
