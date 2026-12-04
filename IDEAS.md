# Ideas para CNSTRCT

Ideas pensadas a partir de lo que hay instalado y de cómo se usa el equipo: Unity, Blender, DaVinci, Krita, Obsidian, Spotify, anime, juegos, portátil ASUS con monitores externos, móvil Android, LLMs locales, la Biblia RVR1960. Ninguna está empezada.

Cada idea indica **esfuerzo** (S: una tarde · M: un par de días · L: más) y **coste en reposo**, porque el shell tiene que seguir ligero (ver `reviews/`). La regla de siempre: nada de sondeos continuos si se puede escuchar eventos, y los paneles nuevos van en `LazyLoader`.

---

## ★ Las que más rendirían

### 1. Pestaña PROYECTOS en el launcher
> **Hecha (2026-12-04)** en `perf/review-0004`, sin commitear: `scripts/projects.sh`, `services/Projects.qml` y la pestaña en `Launcher.qml`. Prefijo `@`, ↵ abre, ⇧↵ abre la carpeta en Operator.

Abrir directamente el proyecto, no la app: proyectos de Unity, `.blend` recientes, carpetas de `~/Projects` (con Zed, VS Code o Operator) y bóvedas de Obsidian.
- **Fuentes:** `~/.config/blender/*/config/recent-files.txt`, la lista de proyectos de Unity Hub (`~/.config/UnityHub/projects-v1.json` o el equivalente que use la versión instalada), `~/Projects/*` y `~/.config/obsidian/obsidian.json` (7 bóvedas). Para Obsidian se abre `obsidian://open?vault=…`.
- **Cómo:** un servicio `Projects.qml` que lee esas fuentes **al abrir el launcher** (FileView, sin vigilar), y una nueva `TabChip`. Ordenado por uso, como `Apps.usage`.
- **Esfuerzo:** M · **Reposo:** 0.

### 2. Límite de carga de la batería al 80 %
> **Hecha (2026-12-04)**, sin commitear: `services/Battery.qml`, interruptor en AJUSTES › SISTEMA › BATERÍA y `hooks/90-construct-battery.rules` (hay que instalarla una vez con sudo).

El portátil lo admite (`/sys/class/power_supply/BAT0/charge_control_end_threshold`, ahora a 100). Si pasa mucho tiempo enchufado, es lo que más alarga la vida de la batería.
- **Cómo:** un `Toggle` en AJUSTES › PERFIL DE ENERGÍA. Escribir en sysfs exige root: una regla udev o un servicio systemd de una línea que aplique el valor guardado, o `pkexec` con una acción polkit propia. Desde la barra, `BAT ⚡80%` en lugar de «cargando» cuando se ha detenido al límite.
- **Esfuerzo:** S · **Reposo:** 0.

### 3. Captura → texto (OCR) y QR
Seleccionar una región con ENFOQUE y copiar el texto que contiene (un tutorial en vídeo, un error en una captura, un PDF escaneado), o leer un QR de la pantalla.
- **Cómo:** nuevos modos en `scripts/capture.sh`: `grim -g … | tesseract - - -l spa+eng | wl-copy` y `zbarimg`. Hacen falta `tesseract`, `tesseract-data-spa` y `zbar`. Al terminar, un toast como el de `ColorToast` con el texto copiado.
- **Esfuerzo:** S · **Reposo:** 0.

### 4. Vista general de escritorios (EXPOSÉ / «MAPA»)
Ver en miniatura todas las ventanas de todos los workspaces y saltar a una con el teclado. Útil cuando hay Unity, Blender, navegador, Discord y DaVinci abiertos a la vez.
- **Cómo:** `ScreencopyView` de Quickshell sobre `Hyprland.toplevels`, con una cuadrícula por workspace y el marco en chaflán. Las capturas se toman **solo al abrir** (`live: false`).
- **Esfuerzo:** L · **Reposo:** 0 (panel en LazyLoader). Al abrirlo cuesta algo de GPU; medirlo en headless.

### 5. Modo juego automático
Ahora se activa a mano. Podría entrar solo cuando Steam, Heroic o Lutris lanzan un juego a pantalla completa (Dota 2, Persona 3 Reload…) y salir al cerrarlo.
- **Cómo:** escuchar `Hyprland.rawEvent` (`openwindow`/`closewindow`/`fullscreen`) y comprobar la clase (`steam_app_\d+`, `gamescope`, o una lista en AJUSTES). Sin sondeo.
- **Extra:** mientras dure, silenciar las notificaciones de Discord/Equibop salvo menciones (filtro por app en `Notifs`).
- **Esfuerzo:** S–M · **Reposo:** 0 (eventos).

---

## Creatividad y desarrollo

### 6. «Avísame cuando acabe»
Renders de Blender, exportaciones de DaVinci y Kdenlive, compilaciones de Unity o un `paru -Syu`: una notificación (y un chip en la barra) cuando termina el proceso elegido.
- **Cómo:** el comando `vigilar <nombre|pid>` en el launcher. Un `Process` con `tail --pid=N -f /dev/null` (bloquea sin consumir) que notifica al salir. El chip `◴ BLENDER` aparece solo mientras vigila.
- **Esfuerzo:** S · **Reposo:** ~0.

### 7. Atajos de la app activa (CHULETA)
Pulsar un atajo y ver una superposición con los atajos de la app en primer plano (Blender, Krita, DaVinci, Unity, Zed) o los de Hyprland.
- **Cómo:** archivos `data/keys/<clase>.json` escritos a mano, más los `bind` de Hyprland leídos de `hyprctl binds -j`. El panel elige la chuleta por `Hyprland.activeToplevel`.
- **Esfuerzo:** M (sobre todo escribir las chuletas) · **Reposo:** 0.

### 8. Paleta del color picker → Krita, GIMP, Inkscape, Figma
`Colors` ya guarda una paleta. Faltaría exportarla como `.gpl` (GIMP, Inkscape y Krita la leen) a `~/.local/share/krita/palettes/` y similares, y copiar como lista CSS o JSON para Figma.
- **Extra:** armonías (complementario, triada) calculadas a partir del color elegido.
- **Esfuerzo:** S · **Reposo:** 0.

### 9. Perfiles de la tableta según la app
OpenTabletDriver está instalado. Al enfocar Krita, cargar un preset (área, presión) y otro distinto para Blender o para el escritorio.
- **Cómo:** `otd loadsettings <archivo>` al cambiar `activeToplevel`. Los presets se eligen en AJUSTES.
- **Esfuerzo:** S–M · **Reposo:** 0 (evento de foco).

### 10. Cámara Canon conectada → eoslink
Al enchufar la EOS 2000D, una notificación con las acciones «Abrir eoslink» y «Descargar fotos».
- **Cómo:** sin sondeo: una regla udev que haga `qs … ipc call camera plugged`, o vigilar `/dev/bus/usb` con `inotifywait`.
- **Esfuerzo:** S · **Reposo:** 0.

---

## Día a día

### 11. Buscar y guardar en Obsidian (the-raven-syndicate)
La bóveda que más se usa, `the-raven-syndicate`, sirve de almacén de datos, no de diario. Lo útil es **encontrar** rápido y **guardar** sin abrir Obsidian.
- **Buscar:** `o: término` en el launcher busca en títulos y contenido de la bóveda y muestra las notas con la línea que coincide. Enter la abre en Obsidian (`obsidian://open?vault=the-raven-syndicate&file=…`). Mayús+Enter copia la línea encontrada.
- **Guardar:** `o+ título: texto` crea una nota nueva en una carpeta de entrada (`Inbox/` o la que se configure), con la fecha en el frontmatter. Si el portapapeles tiene una imagen, se guarda como adjunto enlazado.
- **Cómo:** `rg --json` sobre la bóveda (`/mnt/data/projects/obsidian/the-raven-syndicate`) en un `Process`, solo mientras se escribe (con un retardo como el de `Files`). Las demás bóvedas, con `o#c++: …`. La bóveda por defecto se elige en AJUSTES.
- **Esfuerzo:** S–M · **Reposo:** 0.

### 11b. Gridrun desde el shell
Gridrun es tuyo, así que la integración puede hacerse bien en los dos lados:
- **Añadir:** `t: llamar al taller mañana` en el launcher crea la tarea sin abrir la app.
- **Ver:** las tareas de hoy y las vencidas en el centro de control (marcables), y un contador `☐ 3` en la barra si hay vencidas.
- **Cómo:** hoy Gridrun no expone nada local (`shared_preferences.json` solo guarda la sesión y las marcas de sincronización). Opciones, de menos a más trabajo: (a) un deep link `gridrun://add?text=…` registrado en el `.desktop`, que basta para «añadir»; (b) un archivo de exportación que Gridrun reescribe al cambiar las tareas (`~/.local/share/gridrun/today.json`), que el shell lee con `FileView` y `watchChanges` sin sondear; (c) un pequeño socket o CLI local para leer y marcar. Con (a) y (b) ya se cubre casi todo.
- **Esfuerzo:** S en el shell, más lo que haya que tocar en Gridrun · **Reposo:** 0.

### 12. Pomodoro / enfoque
Un chip `◷ 18:42` en la barra. Al empezar se activa No molestar y al terminar aparece una notificación con la duración. Con historial semanal en el centro de control.
- **Cómo:** un servicio `Focus.qml` con un `Timer` de 1 s **solo mientras corre**. Cuidado con el nombre: `modules/capture/Focus.qml` ya existe, así que este podría llamarse `Pulse` o `Session`.
- **Esfuerzo:** S · **Reposo:** 0 (y un repintado por segundo mientras corre; podría mostrar solo minutos).

### 13. Buscar versículos en el launcher
Ya está `data/verses.json`, generado desde `rvr1960.json`. `v: juan 3 16` o `v: amor` buscaría en toda la RVR1960 y copiaría o mostraría el pasaje.
- **Cómo:** `scripts/gen-verses.py` genera hoy solo los versículos del día. Haría falta un índice completo (unos 4 MB de JSON), cargado **solo al usar el prefijo `v:`** y liberado al cerrar. También podría ser un proceso con `jq`/`rg` sobre el JSON, que no ocupa nada en el shell.
- **Esfuerzo:** S–M · **Reposo:** 0.

### 14. Preguntar a un modelo local
`?: cómo se dice esto en inglés` en el launcher, con Ollama o LM Studio (ambos instalados) y la respuesta en el propio panel. Todo local, sin enviar nada fuera.
- **Variantes:** traducir o resumir el texto seleccionado (`wl-paste -p`), o explicar un error copiado.
- **Cómo:** `curl` con streaming a `localhost:11434/api/generate`. Si el servidor no está levantado, ofrecer arrancarlo.
- **Esfuerzo:** M · **Reposo:** 0 (el modelo solo consume mientras responde).

### 15. Acciones sobre el portapapeles
En BUFFER: «pegar como texto plano», «formatear JSON», MAYÚS/minús, «quitar saltos de línea», «abrir enlace», «guardar imagen como…».
- **Esfuerzo:** S · **Reposo:** 0.

### 16. Historial de capturas
Una pestaña en ENFOQUE o un panel propio con las últimas capturas y grabaciones, para arrastrarlas a Discord, Telegram o Figma (`ripdrag` está instalado), abrirlas con `swappy` para anotar o borrarlas.
- **Esfuerzo:** M · **Reposo:** 0.

### 17. Letras sincronizadas en el panel de música
Para Spotify: la línea actual de la letra en el panel MEDIA, en verde terminal con la siguiente atenuada (y opcionalmente en el chip de la barra).
- **Cómo:** LRCLIB (API pública, sin clave) por artista, título y duración, con caché en disco. La posición sale de MPRIS. Es el único caso que envía datos fuera (título y artista): que se active en AJUSTES.
- **Esfuerzo:** M · **Reposo:** un `Timer` solo con el panel abierto y la música sonando.

### 18. Emisoras de PyRadio en el panel de música
Cuando Spotify no está sonando, una lista con las emisoras de `~/.config/pyradio/stations.csv`, para elegir una y reproducirla con `mpv` (sale por MPRIS y el panel la controla igual).
- **Esfuerzo:** S · **Reposo:** 0.

---

## Anime y lectura

### 19. Próximo episodio (AniList)
En el centro de control: los animes en curso de tu lista de AniList con «EP 7 · en 2d 04h». Clic para buscarlo con `ani-cli-es`.
- **Cómo:** la API GraphQL pública de AniList (`MediaListCollection` con `status: CURRENT` y `nextAiringEpisode`). Se consulta al abrir el panel, con una caché de unas horas. El usuario de AniList se pone en AJUSTES.
- **Esfuerzo:** M · **Reposo:** 0.

---

## Sistema

### 20. Actualizaciones y snapshots
Un chip `↑ 23` cuando hay paquetes pendientes (`checkupdates`, de `pacman-contrib`, que está instalado). Clic: kitty con `paru`. En el centro de control, el último snapshot de snapper («antes de actualizar: hace 3 d»).
- **Cómo:** `checkupdates` cada 3–6 h (no consume entre medias), y la consulta repetida al volver de la suspensión.
- **Esfuerzo:** S · **Reposo:** un proceso cada pocas horas.

### 21. Brillo de los monitores externos (DDC/CI)
`ddcutil` está instalado. Las teclas de brillo podrían ajustar también el monitor externo que está enfocado, con el mismo OSD.
- **Cómo:** `ddcutil setvcp 10 <valor> --bus N`. Es lento (~100–200 ms), así que conviene agrupar las pulsaciones como `Brightness` (80 ms) y mapear el bus con la salida de Hyprland una vez al arrancar.
- **Esfuerzo:** M · **Reposo:** 0.

### 22. Batería de los auriculares y el mando
Mostrar la batería de los dispositivos Bluetooth (UPower ya los expone: `UPower.devices`) en el centro de control y avisar al 15 %.
- **Esfuerzo:** S · **Reposo:** 0 (D-Bus).

### 23. Móvil Android
Al conectar el móvil por USB o con `adb` por WiFi, un chip `▣ MÓVIL` con acciones: espejar (`scrcpy`), enviar archivo (LocalSend) y captura del móvil (`adb exec-out screencap`).
- **Esfuerzo:** M · **Reposo:** casi 0 si se usa `adb track-devices` (un solo proceso bloqueado).

### 24. VPN en el centro de control
`networkmanager-openvpn` está instalado. Un `Toggle` por conexión VPN usando `Quickshell.Networking`, o `nmcli` solo al pulsar.
- **Esfuerzo:** S · **Reposo:** 0.

### 25. Luz nocturna automática
`hyprsunset` hoy se enciende y apaga a mano. Podría hacerlo sola a una hora fija o con la hora real del atardecer (calculada en local con la latitud configurada, sin red).
- **Esfuerzo:** S · **Reposo:** un `Timer` hasta la siguiente transición, no periódico.

---

## Para grabar y emitir

### 26. Modo EMISIÓN
Con OBS grabando (o con el REC del propio shell), ocultar el contenido de las notificaciones (solo «Discord · 1 mensaje»), tapar el SSID de la barra y evitar que el portapapeles muestre vistas previas.
- **Cómo:** OBS expone su estado por obs-websocket; también basta con mirar el proceso o el chip REC. Un flag en `ShellState` que los módulos respetan.
- **Esfuerzo:** S–M · **Reposo:** 0.

---

## Decisiones tomadas
- **Tareas:** Gridrun (no Todoist) → idea 11b.
- **Obsidian:** la bóveda principal es `the-raven-syndicate`, usada como almacén de datos y sin nota diaria → idea 11 enfocada a buscar y guardar.
- **Calendario:** no se usa Google Calendar; el calendario del centro de control se queda como está.

## Pendiente de saber
- **AniList:** ¿hay cuenta? Si no, la idea 19 podría sacar la lista de `trackma` (instalado) o de un archivo local.
