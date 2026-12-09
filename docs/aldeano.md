# Ficha: los aldeanos

- Modelo: `arte/personajes/aldeano/aldeano_v1.py`, con dos variantes:
  - `"sombrero"`: sombrero de paja enorme que tapa los ojos;
  - `"bufanda"`: pañuelo a la cabeza y bufanda hasta la nariz.
  Vistas: `blender --background --python aldeano_v1.py -- bufanda`.
- Exportados: `arte/exportados/aldeano_sombrero/` y `arte/exportados/aldeano_bufanda/`. Se generan con
  `blender --background --python arte/personajes/caballero/animaciones_v3.py -- personaje aldeano_sombrero`
  (o `aldeano_bufanda`).
- Animaciones: el mismo muñeco del caballero, pero solo los clips que usa: `reposo`, `caminar`, `correr`,
  `recibir_dano` y `caer_bocabajo`. Tiene además dos clips propios:
  - `reverencia` (40 fotogramas);
  - `asustarse` (36 fotogramas).
- Holguras: `comprobar_choques.py -- personaje aldeano_sombrero reverencia asustarse …` mide las manos contra las mallas
  reales del tronco y la cabeza. Todas son ≥ 0. Las más justas son `asustarse` (0,3 cm) y `reverencia` (0,3 cm):
  la mano llega a la ropa sin entrar.
- Vistas previas: `arte/previews/aldeano/` (frente, juego, hojas) y `arte/previews/aldeano_sombrero/reacciones_v2.png`.
- En el juego:
  - escenas `escenas/aldeano_sombrero.tscn` y `escenas/aldeano_bufanda.tscn`;
  - script `scripts/personajes/aldeano.gd` (`Aldeano extends Personaje`);
  - viven en el nodo `Aldeanos` de `demo.tscn`.

## Diseño (petición de Álvaro)

«Ropas sencillas, con la cara cubierta por grandes sombreros o bufandas.» Lo que se ha hecho:
- Blusón largo de paño con cinturón de cuerda, pañuelo al cuello y botas.
- El aldeano del sombrero lleva un zurrón a la espalda; la del pañuelo, un delantal.
- 2.388 y 2.268 triángulos (tras el suavizado).
- El color del blusón cambia por vecino: el material `ropa` se tiñe en el juego con `color_ropa`. Los materiales
  teñidos se comparten por color en `Recursos`.

## Clips propios

- **`reverencia`**: se lleva la mano derecha al corazón, inclina la cabeza y un poco el torso, aguanta y vuelve a su pose.
  La mano baja por delante, sin rozar la ropa.
- **`asustarse`**: da un respingo, alza los antebrazos por delante de la cara, aparta y agacha la cabeza bajo el
  sombrero o el pañuelo, tiembla, se ladea y se recupera.
  - Con estos brazos tan cortos y la cabeza tan grande, las manos solo llegan a la barbilla. Por eso «taparse» se
    consigue agachando la cabeza.

## Comportamiento (`Aldeano`)

| Estado | Qué hace |
|---|---|
| RUTINA | Pasea despacio (0,55 m/s) alrededor de su sitio, a 1,3 m como mucho, y se para de vez en cuando. |
| REVERENCIA | El caballero entra en su radio 3 (1,75 m) **con la coraza**: el aldeano le mira, hace `reverencia` y suelta un «hum» grave. Luego vuelve a su rutina. |
| SUSTO | El caballero entra en su radio 3 **con la túnica de mago**: el aldeano hace `asustarse` y suelta un «uoooh» grave que cae. Luego vuelve a su rutina. |
| HERIDO | Ha recibido un golpe: le empuja y le interrumpe. |
| HUIDA | Hostil y con el caballero a menos de 5,5 m: corre en dirección contraria a 2,4 m/s, esquivando paredes y sin salir de la aldea. Cuando está a salvo, se para. |
| MUERTO | Al segundo golpe cae bocabajo. **El cuerpo se queda en el suelo para siempre**; ya no estorba ni recibe golpes. |

- **Una reacción por encuentro:** para que repita, el caballero tiene que salir del radio y volver a entrar.
- **Hostilidad:** desde el primer golpe, el aldeano y los vecinos a menos de 6 m le consideran hostil (la aldea se
  alarma). Un aldeano hostil ya no saluda ni se asusta: huye. Dura hasta que se recarga la escena.
- No está en el grupo `enemigos`, así que no se le puede fijar. Su capa de colisión es la nueva `NEUTRALES`: el
  caballero choca con él y sus golpes le alcanzan, pero los enemigos le ignoran.
- Sonidos: `aldeano_reverencia`, `aldeano_susto`, `aldeano_herido` y `aldeano_muere`. De momento son voces sintetizadas
  provisionales: un pulso glotal pasado por dos formantes. Son cortas (0,2–0,6 s) y graves, de bajo (70–140 Hz).
  Para oírlas sin abrir el juego hay copias en `arte/previews/sonidos/`. Se sustituyen poniendo WAV en `juego/audio/<evento>/`.

## En el juego: muñeco de madera (tarea `juguetes`)

- La piel que asoma (el cráneo bajo el sombrero, la franja de cara de la bufanda y las manos) es de **nogal**
  barnizado; la banda de sombra y los ojos, el mismo nogal ×0,3.
- La ropa lleva la trama de tejido y la conserva cuando cada vecino la tiñe de su color.
- Colores: `docs/biblia_arte.md`, «Maderas».
