# Deadlock Mod Shortcut

[English](README.md) | [Español](README.es.md)

Abrí **Deadlock** con mods en un doble clic desde un acceso directo propio en Windows. La herramienta no toca tu icono normal de Steam o del Escritorio.

Podés crear todos los accesos directos que quieras, cada uno con su propia carpeta de mods `.vpk` (por ejemplo, un acceso para Jump School, otro para skins o HUD, y otro para práctica local). Sin `.exe` y sin nada extra para instalar: usa Windows PowerShell 5.1 y WinForms.

## Enfoque

- **Doble clic y a jugar:** Creás el acceso directo una vez y después alcanza con un doble clic para abrir Deadlock con esos mods, sin pasar por otra app.
- **Varios accesos con distintos mods:** Creá accesos separados con distinto nombre, icono, opciones de inicio y carpeta de mods: uno con todos tus mods, otro con algunos. Cada acceso copia su propia carpeta de `.vpk` en `game\citadel\addons\` al abrirse y los saca al cerrar Deadlock.
- **Tu icono normal de Deadlock sigue igual:** Tu icono común de Steam o del Escritorio sigue abriendo el juego normal (si no le pusiste mods vos): `gameinfo.gi` se parchea y los VPK propios se copian solo mientras corre el acceso con mods, y todo se limpia al cerrarse Deadlock.

## Funciones

- **Cambio instantáneo de idioma (EN / ES):** Los botones `EN` y `ES` cambian toda la interfaz y los mensajes del lanzador en segundo plano entre inglés y español rioplatense, y recuerdan tu elección.
- **Autodetección por Steam:** Lee el `libraryfolders.vdf` de Steam para encontrar `game\citadel\gameinfo.gi` en cualquiera de tus unidades, o te deja elegir la carpeta a mano.
- **Sincronización de varios mods, incluso con nombres repetidos:**
  - Escanea la carpeta de mods elegida (incluyendo subcarpetas) buscando archivos `.vpk`.
  - Soporta 0, 1 o varios mods, paquetes multi-chunk (`*_dir.vpk` + `*_000.vpk`) y nombres repetidos (como varios mods llamados `pak01_dir.vpk`), asignándoles slots `pakNN_dir.vpk` en `game\citadel\addons\`.
  - **Cuida tus VPK previos:** Nunca pisa ni borra archivos `.vpk` que ya tuvieras en `addons\`, y te avisa antes de habilitar `citadel/addons` si detecta VPK previos.
- **Personalización opcional:** Carpeta donde guardar el acceso directo (si queda vacía va al Escritorio), nombre propio e icono `.ico`, `.exe` o imagen (`.png`, `.jpg`, `.jpeg`, `.bmp` — se convierte sola en `.ico` multitamaño sin deformarse).
- **Opciones de inicio:**
  - **Mapa directo:** Pasa `+map <nombre_del_mapa>` al iniciar.
  - **Cargar mapa dos veces (consola F7):** Espera la primera carga en `console.log`, enfoca Deadlock, abre la consola con `F7`, escribe `map <nombre_del_mapa>` y cierra la consola (ideal para mapas como Jump School sin guardar binds permanentes).
  - **`+sv_cheats 1`:** Casilla para sesiones locales o de práctica.
- **Limpieza y reparación en un clic:** El botón **Quitar mods y reparar gameinfo.gi** restaura `gameinfo.gi`, borra restos de VPK propios, iconos generados y accesos creados por esta herramienta (los accesos que moviste o copiaste a mano se borran a mano), y deja intactos los VPK previos que ya tenías.

## Requisitos

- Windows 10 / 11 (Windows PowerShell 5.1, ya viene con Windows)
- Steam + Deadlock instalados

## Cómo usarlo

1. Descargá y descomprimí la carpeta del release en una ubicación fija de tu PC (no muevas ni borres esa carpeta después, porque los accesos creados ejecutan `scripts\Launch.ps1` desde ahí).
2. Hacé doble clic en **`Deadlock Mod Shortcut.bat`**.
3. Verificá la ruta en **Instalación de Deadlock** (se autodetecta por Steam, o podés hacer clic en **Examinar...**).
4. Elegí la **Carpeta con tus mods** que contenga los `.vpk` que querés usar en ese acceso directo.
5. *(Opcional)* Elegí carpeta de destino, nombre del acceso, icono custom, mapa directo, carga doble o `+sv_cheats 1`.
6. Hacé clic en **Crear / actualizar acceso directo**.
7. Si querés tener más accesos con otras carpetas de mods, repetí cambiando el nombre del acceso y la carpeta de mods.
8. Hacé doble clic en cualquier acceso creado para jugar con esos mods; la herramienta no toca tu icono normal de Steam o del Escritorio.

## Cómo funciona por dentro

- Cuando abrís un **acceso directo con mods**, el script en segundo plano copia los `.vpk` de ese perfil en `game\citadel\addons\` como `pakNN_dir.vpk`, inserta tres líneas marcadas (`// deadlock-mod-shortcut`) en `game\citadel\gameinfo.gi` y abre Deadlock mediante Steam (`steam.exe -applaunch 1422450 ...`).
- Deadlock bloquea `gameinfo.gi` y los `.vpk` activos mientras está abierto. El script espera a que cierres Deadlock, quita las líneas marcadas para dejar `gameinfo.gi` idéntico byte a byte y borra de `addons\` únicamente los `.vpk` que copió (sin tocar VPK previos tuyos).
- Si un corte de luz o el cierre del script en segundo plano deja `gameinfo.gi` parcheado o VPK propios en `addons\`, la próxima vez que abras cualquier acceso con mods o uses **Quitar mods y reparar gameinfo.gi** se limpian esos restos automáticamente.

## Aviso importante

Modificar archivos del juego (`gameinfo.gi` y cargar archivos `.vpk` custom) queda bajo tu propia responsabilidad. Restaurar `gameinfo.gi` al cerrar el juego solo mantiene limpios los inicios normales y **no** garantiza inmunidad frente a sistemas anti-cheat, VAC o baneos. Revisá siempre las reglas vigentes de Valve y Deadlock antes de usar mods, especialmente en partidas online. Si ya activaste mods a mano o con otra herramienta antes, el Deadlock normal también va a cargar los `.vpk` de `addons\` (la app te avisa si lo detecta).

## Licencia

Licencia MIT — Copyright (c) 2026 Plufito. Ver [LICENSE](LICENSE).
