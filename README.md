<table><tr>
<td><a href="https://www.youtube.com/@ludoanalisiscrucial"><img src="recursos/logo-ludoanalisis-crucial.png" width="64" alt="LudoAnálisis Crucial"></a></td>
<td>Una herramienta de <b><a href="https://www.youtube.com/@ludoanalisiscrucial">LudoAnálisis Crucial</a></b>, el canal de análisis técnico de videojuegos retro.<br>
🎬 <a href="https://www.youtube.com/@ludoanalisiscrucial">Ver el vídeo: Tomb Raider en Saturn y PlayStation</a> · 📺 <a href="https://www.youtube.com/@ludoanalisiscrucial?sub_confirmation=1">Suscríbete al canal</a></td>
</tr></table>

# Modo foto para Tomb Raider (1996) en BizHawk

Congela el mundo en mitad de la partida y suelta la cámara: muévela por el nivel, haz fotos y graba vídeo. Vuelves a
pulsar y la partida sigue justo donde estaba.

Lo hicimos para el vídeo de **LudoAnálisis Crucial** sobre Tomb Raider en Saturn y PlayStation, y aquí lo tienes para
que hagas tus propias fotos.

![El mismo sitio y la misma cámara en las tres versiones](capturas/04_tres_versiones.png)

*Mismo sitio de Caves y misma posición de cámara en las tres versiones, hecho con este script.*

*[English summary below](#english)*

---

## Qué necesitas

- **[BizHawk](https://tasvideos.org/BizHawk)** para Windows (probado con la **2.11.1**). Es gratuito.
  Mednafen por separado no sirve: no admite scripts. BizHawk usa por dentro los núcleos de Mednafen para Saturn y
  PlayStation, así que la emulación es la misma.
- **Tu copia del juego**, en una de estas versiones (se detecta sola):

| Consola | Versión |
|---|---|
| PlayStation | **Tomb Raider (USA) (Rev 1)** |
| Sega Saturn | **Tomb Raider (USA)**, el original de 1996 |
| Sega Saturn | **Tomb Raider Saturn Remix** («Engineering Sample 1») |

- Las BIOS de la consola en la carpeta `Firmware` de BizHawk, como para jugar normalmente.

Aquí no hay ROMs ni BIOS, ni enlaces a ellas.

## Cómo se usa

1. Abre el juego en BizHawk y empieza a jugar.
2. Menú **Tools → Lua Console**. En la consola, **Script → Open Script…** y elige `modo_foto_tomb_raider.lua`.
   Si sale en verde, está funcionando.

   ![La consola Lua con el script cargado](capturas/01_consola_lua.png)

3. Juega normal. Arriba a la izquierda verás el aviso durante unos segundos:

   ![Jugando con el script cargado](capturas/02_jugando.png)

4. Donde quieras, pulsa **C** en el teclado (o **L2 + R2** a la vez en PlayStation, **Z + C** en Saturn).
   El mundo se queda quieto: Lara, los enemigos, el agua… y la cámara queda suelta, con la ayuda en pantalla.

   ![Modo foto](capturas/03_modo_foto.png)

5. Mueve la cámara, haz fotos y vídeo. Vuelve a pulsar **C** para seguir jugando: la cámara del juego vuelve sola
   detrás de Lara.

Para quitarlo, para el script en la consola Lua (o cierra BizHawk). Si estaba congelado, el juego vuelve a su código
original.

## Controles

| Acción | Teclado | Mando de PlayStation | Mando de Saturn |
|---|---|---|---|
| Entrar / salir del modo foto | **C** | **L2 + R2** a la vez | **Z + C** a la vez |
| Avanzar / retroceder | W / S | Cruceta ↑ ↓ | Cruceta ↑ ↓ |
| Girar | ← → | Cruceta ← → | Cruceta ← → |
| De lado | A / D | L1 / R1 | L / R |
| Subir / bajar | R / F (o E / Q) | △ / X | Y / B |
| Mirar arriba / abajo | ↑ / ↓ | □ / ○ | X / A |
| Rápido | Mayúsculas | R2 | Z |
| Lento (para afinar el encuadre) | Control | L2 | C |
| **Foto** | **P** | Start | Start |
| **Grabar / parar vídeo** | **V** | Select | (solo teclado: V) |

## Dónde salen las fotos y los vídeos

En una carpeta `modo_foto/` junto al script, con una subcarpeta por sesión (fecha y hora):

- `foto_01.png`, `foto_02.png`… a la resolución del juego y **sin la ayuda en pantalla**.
- `fotos.txt`: la posición de la cámara de cada foto, por si quieres repetirla en otra versión.
- `video_01/`: un PNG por fotograma (60 por segundo) y `camara.txt` con la cámara de cada uno. Para pasarlo a MP4 con
  [FFmpeg](https://ffmpeg.org/):

  ```
  ffmpeg -framerate 60 -i video_01/%06d.png -c:v libx264 -crf 14 -pix_fmt yuv420p video_01.mp4
  ```

Las fotos salen pequeñas (352×240 en Saturn, unos 400×240 en PlayStation) porque es lo que dibujaba la consola. Para
agrandarlas sin emborronar, escálalas con «vecino más cercano».

## Limitaciones

- **Solo esas tres versiones del disco.** Antes de tocar nada, el script comprueba que cada instrucción que va a
  cambiar es la esperada. Con otra versión dice «no reconozco esta versión del juego» y no toca nada.
- **En menús, inventario, cargas y vídeos no funciona**: hace falta estar jugando.
- **Si la cámara se mete en la roca o sale de la sala, se ve negro.** Tomb Raider solo dibuja la sala donde está la
  cámara y las que se ven por sus puertas: así decidía el motor qué pintar. Si cruzas a otra sala por un sitio raro,
  puede dibujar mal. No es un fallo del script; es cómo está hecho el juego, y es curioso de ver.
- La tecla **C** también puede estar asignada a un botón del juego en tu configuración de BizHawk. Si te molesta, usa
  la combinación del mando.
- El texto de la pantalla va sin tildes porque la letra de BizHawk no las tiene. Cambia `IDIOMA = "es"` por `"en"` al
  principio del script para verlo en inglés.

## Cómo funciona

El script no usa ningún modo del emulador: cambia unas pocas instrucciones del propio juego en la memoria.

En el motor de Tomb Raider, cada fotograma se divide en dos fases: una que **mueve** el mundo (Lara, enemigos, efectos y
la cámara, que va detrás de Lara) y otra que lo **dibuja**. El script deja la segunda tal cual y sustituye la primera.

- **PlayStation**: en el bucle principal, la llamada que mueve el mundo pasa a llamar solo a la rutina de la cámara, y
  se anulan las 46 escrituras con las que esa rutina recoloca la cámara detrás de Lara. Así sigue calculando la sala y
  la vista, pero con la posición que escribe el script en cada fotograma.
- **Saturn (1996)**: el bucle de control se cambia por un trocito de código SH-2 que llama a `GetFloor` (para que la
  sala siga a la cámara) y a `LookAt` con nuestra posición y nuestro objetivo.
- **Saturn Remix**: tiene un motor propio; su cámara es un objeto con posición y dos ángulos. Las primeras instrucciones
  del paso que mueve todos los objetos se cambian por un salto a su `LookAt` con nuestra cámara.

Al volver, se ponen las instrucciones originales y el juego sigue como si nada. Las direcciones y los detalles están
comentados en el propio script.

## Créditos y licencia

- Script: **LudoAnálisis Crucial**. Licencia MIT (archivo `LICENSE`): úsalo, cámbialo y compártelo.
- **Tomb Raider** es de Core Design / Eidos (hoy Crystal Dynamics). **Tomb Raider Saturn Remix** es obra de
  [AJBats](https://github.com/AJBats/saturn-tr-remix); este script solo mueve su cámara.
- Hecho con [BizHawk](https://github.com/TASEmulators/BizHawk).

¿Has hecho una foto bonita? Compártela en los comentarios del vídeo.

---

## English

**Photo mode for Tomb Raider (1996) in BizHawk.** Freeze the world mid-game, fly the camera around, take screenshots
and record video; press again and the game resumes exactly where it was.

- **Needs** [BizHawk](https://tasvideos.org/BizHawk) (tested with 2.11.1) and one of: **Tomb Raider (USA) (Rev 1)** for
  PlayStation, **Tomb Raider (USA)** for Saturn (1996), or **Tomb Raider Saturn Remix** ("Engineering Sample 1").
  The version is detected automatically. No ROMs or BIOS here.
- **Use**: load the game, open **Tools → Lua Console → Script → Open Script…** and pick `modo_foto_tomb_raider.lua`.
  While playing, press **C** (or **L2+R2** on PlayStation, **Z+C** on Saturn).
- **Keyboard**: W S move · A D strafe · arrows turn and look · R F up/down · Shift fast · Ctrl slow · **P photo** ·
  **V video** · C back to the game. Gamepad controls are in the table above.
- Set `IDIOMA = "en"` at the top of the script for English on-screen text.
- Output goes to `modo_foto/<date_time>/` next to the script: PNG photos, a PNG sequence per video (60 fps) and the
  camera position of every shot.
- Outside the camera's room you'll see black: the engine only draws the current room and those visible through its
  portals.
- How it works: the script patches a few instructions in RAM so the game stops updating the world but keeps drawing
  every frame from our camera. Every patched instruction is verified first; on any other disc version nothing is
  touched. Original code is restored when you go back or stop the script.

MIT licence.
