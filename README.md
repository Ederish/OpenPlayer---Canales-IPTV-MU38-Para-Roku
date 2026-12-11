# OpenPlayer para Roku

Reproductor de medios para Roku TV hecho con BrightScript y SceneGraph. Reproduce video y audio por URL, listas M3U/M3U8 de TV y radio en vivo, y trae acceso directo a las listas públicas de [iptv-org](https://github.com/iptv-org/iptv) por país y por categoría.

La idea viene de VLC, pero no es un port. Roku no ejecuta código nativo, así que todo el decodificado lo hace el reproductor del propio Roku. OpenPlayer no tiene relación con VideoLAN ni con VLC.

![Fondo de OpenPlayer](docs/fondo-openplayer-vista.jpg)

## Funciones

- **Reproductor siempre visible.** Una ventana de 420×236 en la parte derecha sigue reproduciendo mientras navegas por menús y listas. OK sobre el canal que suena o la tecla Play lo pasan a pantalla completa, y Atrás lo regresa a la ventana.
- **Arranque automático.** Al abrir la app se carga `languages/spa.m3u` de iptv-org y empieza a sonar el primer canal disponible. Si un canal falla, prueba los siguientes hasta 10.
- **TV por país.** Lista de 28 países. La base `https://iptv-org.github.io/iptv/countries/` queda fija y solo cambia el código (`sv`, `mx`, `es`, `ar`...).
- **TV por categoría.** Lista de 27 categorías sobre la base `https://iptv-org.github.io/iptv/categories/` (`news`, `music`, `movies`, `kids`...).
- **TV y radio en vivo.** 22 listas predefinidas (Telechancho, M3U.CL por país, IPTV-ORG, TDTChannels) y las listas M3U que guardes tú, marcadas con `[Mia]`.
- **Búsqueda.** Barra en la esquina superior derecha que busca por nombre en la última lista cargada, en favoritos y en recientes.
- **Categorías por `group-title`.** Las listas de más de 100 canales con al menos 2 grupos se abren primero por categoría.
- **Favoritos y recientes.** Se guardan en el registro del Roku y siguen ahí al cerrar el canal.
- **Cambio de canal.** En pantalla completa, Arriba y Abajo pasan al canal anterior o al siguiente de la lista.
- **Pantalla de radio.** Las emisoras muestran su logo (`tvg-logo`), nombre y estado en lugar de una pantalla negra.
- **Abrir URL.** Reproduce un enlace directo. Detecta el formato por la extensión: mp4, mkv, HLS (`.m3u8`), DASH (`.mpd`), mp3, aac, flac. Si la URL no tiene extensión, prueba HLS y luego mp3, aac y mp4.

## Controles

| Tecla | Lista o menú | Pantalla completa |
|---|---|---|
| OK | Reproduce en la ventana. Sobre el canal que ya suena, pantalla completa | Muestra la barra del reproductor |
| Play | Pantalla completa directa | Pausa / reanuda |
| Arriba / Abajo | Navega. En el tope de la lista, va a la búsqueda | Canal anterior / siguiente |
| Derecha | Del menú a la lista. Desde la lista, a la búsqueda | Adelanta |
| Izquierda | De la lista al menú | Retrocede |
| `*` | Menú de opciones: filtrar, favoritos, ver por categoría, borrar historial | Agrega a favoritos |
| Atrás | Regresa a la pantalla anterior. En el menú principal, cierra la app | Vuelve a la ventana pequeña |

## Estructura

```
openplayer-roku/
├── manifest
├── source/
│   ├── main.brs          Punto de entrada, crea la escena
│   └── utils.brs         Parser M3U y detección de formato
├── components/
│   ├── MainScene.xml     Interfaz: menú, lista, buscador, reproductor, fondo
│   ├── MainScene.brs     Lógica de navegación, reproducción y registro
│   ├── M3UTask.xml       Tarea en segundo plano para descargar listas
│   └── M3UTask.brs
└── images/
    ├── fondo.jpg         Fondo de atardecer (1280×720)
    ├── nubes.png         Capa de nubes animada
    ├── icon_focus_hd.png
    ├── icon_side_hd.png
    └── splash_hd.png
```

## Instalación (sideload)

1. Activa el modo desarrollador en el Roku. Con el control: Home ×3, Arriba ×2, Derecha, Izquierda, Derecha, Izquierda, Derecha.
2. Elige **Enable installer and restart**, acepta el acuerdo del SDK y crea una contraseña. Anota la IP que aparece en pantalla.
3. Comprime el contenido del repositorio en un `.zip`. `manifest`, `source/`, `components/` e `images/` tienen que quedar en la raíz del zip, no dentro de una subcarpeta.

   ```bash
   zip -r openplayer-roku.zip manifest source components images
   ```

4. Abre `http://IP-DEL-ROKU` en el navegador. Escribe `http://` completo, porque algunos navegadores cambian a https y la conexión falla.
5. Inicia sesión con el usuario `rokudev` y tu contraseña, sube el zip en **Installer** y presiona **Install** (o **Replace** si ya estaba instalado).

Al reemplazar una versión, el registro se conserva: favoritos, recientes y listas guardadas no se pierden. Si desinstalas el canal, sí se borran.

### Si no carga el instalador

`ERR_CONNECTION_REFUSED` casi siempre significa que el instalador no está activo. Para confirmarlo desde Windows:

```powershell
Test-NetConnection IP-DEL-ROKU -Port 8060
Test-NetConnection IP-DEL-ROKU -Port 80
```

Si el puerto 8060 responde y el 80 no, la IP es correcta y hay que repetir el paso 2.

## Desarrollo

Para validar el código antes de subirlo se usa el compilador de [BrighterScript](https://github.com/rokucommunity/brighterscript):

```bash
npm install -g brighterscript
bsc --rootDir . --stagingDir /tmp/stage --createPackage false
```

Esto detecta errores de compilación que en el Roku solo se ven como "muestra el logo y se cierra". Un ejemplo real de este proyecto: usar `pos` como nombre de variable, que es una palabra reservada de BrightScript.

Para ver los mensajes del canal mientras corre:

```bash
telnet IP-DEL-ROKU 8085
```

La extensión **BrightScript Language** de VS Code permite desplegar y depurar directo desde el editor.

## Limitaciones

- **Códecs.** Solo se reproduce lo que soporta el firmware del Roku: normalmente H.264, HEVC y VP9 según el modelo, en mp4, mkv, HLS y DASH. AVI, FLV y otros formatos no funcionan.
- **Archivos locales.** No hay acceso a disco ni a carpetas de red (SMB, DLNA). Para ver archivos de tu PC, sírvelos por HTTP (por ejemplo `python -m http.server`) y ábrelos con "Abrir URL".
- **Sin ecualizador, filtros ni velocidad de reproducción.** El nodo `Video` de Roku no los ofrece.
- **Canales caídos.** En las listas públicas muchos streams están muertos o bloqueados por región. Es normal que varios fallen.
- **Favoritos por URL.** Se guarda la dirección del stream. Si un canal cambia de URL en su lista original, el favorito deja de funcionar y hay que volver a agregarlo.
- **Listas grandes.** Se muestran los primeros 2000 canales. El filtro y la búsqueda sí recorren la lista completa.

## Contenido de terceros

OpenPlayer no incluye ni aloja ningún canal. Las listas M3U las mantienen terceros (iptv-org, M3U.CL, TDTChannels, Telechancho) y la disponibilidad y los derechos de cada stream dependen de ellos. Un canal con listas IPTV de terceros no pasaría la certificación de la Channel Store de Roku, así que este proyecto está pensado para uso personal por sideload.

## Licencia

Todavía sin licencia definida.
