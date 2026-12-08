# RocketMac

[![CI](https://github.com/chitorlando/rocketmac/actions/workflows/ci.yml/badge.svg)](https://github.com/chitorlando/rocketmac/actions/workflows/ci.yml)

**Mantenimiento y limpieza para macOS. Libre, nativo y de código abierto.**

RocketMac, antes llamada CleanMac, es una alternativa gratuita a las suites comerciales de limpieza para Mac.
Está escrita en Swift y SwiftUI, con Sparkle para las actualizaciones, y su código es pequeño,
modular y fácil de auditar. No hay suscripciones, telemetría ni anuncios.

> Proyecto personal sin ánimo de lucro. No está afiliado a MacPaw ni a CleanMyMac.

---

## Funciones

| Estado | Función | Qué hace |
| :----: | ------- | -------- |
| ✅ | **Basura del sistema** | Encuentra cachés y registros de tu usuario y restos de Xcode (Derived Data, Device Support y cachés de los simuladores). Deja fuera las cachés de iCloud y de las cuentas, cuyo borrado podría forzar una resincronización o cerrar tu sesión. Con Acceso total al disco encuentra también tu Papelera y la de los discos externos, y las copias de seguridad del iPhone y el iPad que guarda Finder. Ninguna de las dos se marca sola: la copia más reciente de cada dispositivo aparece señalada para que la conserves, y la Papelera se vacía a través de Finder solo después de que confirmes que lo que contiene se borra para siempre. |
| ✅ | **Privacidad** | Borra las cachés de Chrome, Edge, Brave, Arc, Vivaldi, Opera y Firefox, agrupadas por navegador con su icono. De Safari solo borra las pocas que guarda en `~/Library/Caches`: casi todas están en su contenedor, que RocketMac nunca toca. Solo toca carpetas de caché conocidas: el historial, las cookies, las contraseñas, las sesiones y los marcadores nunca se listan. Las cachés de un navegador abierto quedan bloqueadas hasta que sales de él. |
| ✅ | **Desinstalador** | Lista las apps de `/Applications` y `~/Applications` con lo que ocupan y encuentra sus residuos en la Library de tu usuario: datos de soporte, cachés, preferencias, contenedores, estado guardado, registros, datos web, agentes de inicio y scripts. Permite buscar y ordenar por nombre o tamaño. También recibe las apps que el Mapa del disco encuentra en otras carpetas, como Descargas. Señala las apps abiertas y las que, aun cerradas, dejan procesos en segundo plano, con sus nombres, y las detiene por ti: solo detenerlas, o detenerlas y desinstalarlas. |
| ✅ | **Seguridad** | Revisa, en palabras sencillas y sin cambiar nada, lo bien protegido que está tu Mac: si están activados FileVault, el firewall, Gatekeeper, la Protección de la integridad del sistema y las actualizaciones de seguridad automáticas, y si las definiciones de XProtect están al día. Comprueba la firma de las apps de `/Applications` y `~/Applications` (y de sus subcarpetas) y avisa de las que no tienen firma, la tienen dañada, no están firmadas con un certificado de Apple o que Gatekeeper no abriría, con quién las firmó. No revisa la copia de RocketMac que estás usando: se distribuye con un certificado propio, sin notarización de Apple, así que siempre saldría como desarrollador sin verificar; cualquier otra copia sí se revisa. Revisa los agentes y daemons de launchd (los mismos que Ítems de inicio) y señala los que ejecutan un programa sin firma o con la firma dañada, o algo de una carpeta temporal, compartida u oculta, como `/tmp`, `/Users/Shared` o `~/.config`. Lista, solo para informar, las apps con Acceso total al disco, Grabación de pantalla, Accesibilidad, Monitorización de entrada, Cámara o Micrófono, leyendo en modo de solo lectura las bases de datos de privacidad (TCC) de tu usuario y del sistema, para lo que necesita Acceso total al disco; solo avisa si una de esas apps no tiene firma o la tiene dañada. Cada hallazgo explica por qué importa y ofrece el siguiente paso: abrir el panel de Ajustes del Sistema que lo cambia, mostrarlo en Finder, abrir la app en el Desinstalador o ver sus ítems de inicio. Para buscar señales de malware y adware está **Malware**. No pide la contraseña de administrador y no envía nada. |
| ✅ | **Malware** | Busca, solo leyendo, señales conocidas de malware y adware con las listas que Apple ya guarda en tu Mac. Comprueba las apps, los programas de launchd y las extensiones de Safari contra las listas de bloqueo de Apple. Lee los informes de los análisis que XProtect hace en segundo plano: cuándo terminó el último, cuántos hubo en la última semana y qué malware encontró y si pudo eliminarlo; para eso hace falta una cuenta de administrador, pero no su contraseña. Busca políticas de navegador que imponen extensiones, la página de inicio, el buscador o las páginas de arranque, extensiones instaladas desde fuera de la tienda del navegador, perfiles de configuración y si una organización gestiona el Mac. Revisa los proxies, los servidores DNS configurados a mano y las redirecciones de `/etc/hosts`. Cada hallazgo explica qué es en palabras sencillas y ofrece el siguiente paso: mover a la Papelera un archivo tuyo, como un agente de `~/Library/LaunchAgents`, después de que lo confirmes; abrir la app en el Desinstalador; mostrarlo en Finder; abrir la app donde se deshace, como el navegador, o el panel de Ajustes del Sistema que lo cambia (Ítems de inicio, Perfiles o Red). Lo que pertenece al sistema solo se puede quitar con la contraseña de administrador, así que te muestra dónde hacerlo. No es un antivirus: no analiza el contenido de tus archivos ni funciona en segundo plano, y un resultado limpio no demuestra que tu Mac no tenga malware; XProtect te sigue protegiendo. No envía nada. |
| ✅ | **Archivos grandes y antiguos** | Recorre tu carpeta de inicio en busca de archivos de 50 MB o más y los filtra por tipo, tamaño, último uso y nombre. Puedes detener el análisis y revisar lo encontrado hasta entonces. También busca solo en una carpeta que elijas en el Mapa del disco, con las mismas exclusiones que el análisis completo. En RocketMac > Ajustes… (⌘,) eliges el tamaño mínimo, de 10 MB a 1 GB, que se aplica desde el siguiente análisis. Allí también excluyes carpetas, que ni este análisis ni el de Duplicados recorren desde el siguiente; el Mapa del disco las sigue mostrando. |
| ✅ | **Duplicados** | Busca en tu carpeta de inicio archivos idénticos de 1 MB o más: compara el tamaño, los primeros 64 KB y el SHA-256 completo. Muestra el espacio recuperable de cada grupo y sugiere qué copia conservar. También puede buscar solo en una carpeta que elijas en el Mapa del disco, con las mismas exclusiones que en toda la carpeta de inicio. En RocketMac > Ajustes… (⌘,) eliges el tamaño mínimo que compara, de 100 KB a 100 MB, que se aplica desde el siguiente análisis. Las carpetas que excluyas allí tampoco se analizan aquí. |
| ✅ | **Mantenimiento** | Cinco tareas a elegir: vaciar la caché DNS, liberar memoria, reindexar Spotlight, reconstruir Launch Services y restablecer la caché de Quick Look. |
| ✅ | **Mapa del disco** | Dibuja en anillos lo que ocupa cada carpeta de tu carpeta de inicio, junto a una lista ordenada por tamaño. Lo recorre todo: también la Biblioteca (`~/Library`) y los ítems ocultos, como la Papelera (`~/.Trash`) o las cachés de herramientas como `~/.npm`. Cuenta el espacio que cada archivo ocupa de verdad en el disco, mide las apps y demás paquetes como un solo elemento, no sigue los enlaces simbólicos y nunca descarga lo que solo está en iCloud u otro servicio en la nube: cuenta lo que hay en este Mac. Las carpetas que no puede leer, como Mail o Mensajes sin Acceso total al disco, aparecen con un candado y sin tamaño, y un aviso te lleva a darle ese permiso; sin él tampoco entra en los contenedores de otras apps, para que macOS no te pregunte en cada análisis. Puedes entrar en las carpetas, volver con las migas y mover a la Papelera lo que no necesites. Con clic derecho sobre un elemento de la lista puedes mostrarlo en Finder, copiar su ruta o pasarlo a otra función, como el Desinstalador si es una app o Basura del sistema si es una carpeta que limpia, como Caches. |
| ✅ | **Ítems de inicio** | Lista lo que arranca al iniciar sesión o funciona en segundo plano: los agentes de `~/Library/LaunchAgents` («Solo tú») y los agentes y daemons de `/Library` («Todos los usuarios»), con la app a la que pertenecen. Marca como huérfanos los que apuntan a un programa que ya no existe. Tus agentes se pueden mover a la Papelera; los de `/Library` solo se muestran en Finder. Abre también los ajustes de ítems de inicio de macOS. |
| ✅ | **Monitor** | Muestra en directo el uso de la CPU con su historial, la memoria y su presión, el espacio del disco de arranque y del de tu carpeta de inicio, y tus procesos que más CPU o memoria usan. Solo lee: no cierra ni cambia nada, y deja de medir cuando no está a la vista. En RocketMac > Ajustes… (⌘,) eliges si se actualiza cada 1, 2 o 5 segundos; la preferencia se guarda solo en tu Mac. También está en la barra de menús: su icono abre un resumen con la CPU, la memoria y su presión, el espacio libre del disco de arranque y los tres procesos que más CPU usan, que solo se mide mientras está abierto, y botones para abrir RocketMac o el Monitor. También muestra lo que ocupa la Papelera, que mide cada vez que se abre (sin Acceso total al disco no puede medirla), y la vacía con «Vaciar Papelera…» a través de Finder, solo después de que confirmes que lo que contiene se borra para siempre. Mientras el icono está en la barra de menús, RocketMac sigue abierto al cerrar su ventana. En los ajustes generales lo quitas de la barra de menús o eliges ver allí el uso de la CPU, que entonces se mide sin pausa al ritmo del Monitor. |

Al terminar un análisis, una limpieza o el mantenimiento, RocketMac reproduce un sonido breve de los
que ya trae macOS, como el de Finder al mover a la Papelera o al vaciarla, y uno más grave si Malware
encuentra una amenaza. Estos efectos de sonido se desactivan en RocketMac > Ajustes… > General, y
tampoco suenan si en Ajustes del Sistema > Sonido está desactivado «Reproducir efectos de sonido
de la interfaz de usuario».

## Seguridad primero

- **Todo va a la Papelera.** Nada se borra directamente, así que cualquier limpieza se puede deshacer.
  La única excepción es vaciar la Papelera, que siempre pide confirmación aparte y en la que Intro cancela.
  Las apps protegidas, como las de la App Store, se mueven a través de Finder con tu contraseña
  de administrador y conservan la opción «Devolver».
- **Siempre revisas antes de limpiar.** Ves cada elemento y puedes desmarcar lo que quieras.
  En Basura del sistema y Privacidad todo sale marcado, salvo las cachés de un navegador abierto y, en Privacidad,
  los datos que los sitios guardan con sus service workers, que solo se marcan a mano; en el Desinstalador,
  Archivos grandes, Duplicados e Ítems de inicio no se marca nada hasta que lo eliges tú.
- **Apps abiertas y residuos compartidos.** No se puede desinstalar una app abierta: hay que detenerla antes.
  El Desinstalador puede hacerlo por ti, junto con los procesos que la app deja en segundo plano: primero le pide
  que salga, para que pueda pedirte que guardes, y solo la fuerza si no lo hace y tú lo confirmas, porque así se pierde
  lo que no hayas guardado.
  Los residuos que comparten varias copias de una misma app nunca se marcan solos.
- **Mapa del disco con candado.** Dentro de la Biblioteca (`~/Library`) solo se puede borrar el contenido
  de Caches y Logs, salvo las cachés que guardan la sincronización con iCloud; lo demás se abre en Finder.
  Llaveros, Mail, Mensajes, iCloud Drive y los contenedores de apps nunca se tocan, las bibliotecas de Fotos,
  Música y TV y las carpetas estándar como Documentos no se borran enteras, y las apps se eliminan
  con el Desinstalador. Los ítems ocultos, como `~/.ssh` o la carpeta `.git` de un proyecto, solo se muestran,
  lo que está en la Papelera se libera vaciándola, y una carpeta que no se pudo leer no se puede borrar.
- **Privacidad solo con cachés.** Cada navegador tiene una lista de carpetas de caché permitidas: todo lo que
  no está en ella, como el historial, las cookies o las contraseñas, nunca aparece. Las cachés que Safari guarda
  en su contenedor quedan fuera, como todos los contenedores de apps. Si el navegador está abierto,
  RocketMac te pide que salgas de él y nunca lo cierra a la fuerza.
- **Duplicados sin riesgo.** Siempre queda al menos una copia de cada grupo, y los clones de APFS,
  que comparten sus datos en el disco, cuentan como una sola copia física.
- **Fuera de los archivos del sistema.** RocketMac trabaja con tu carpeta de usuario y las apps instaladas,
  y nunca modifica `/Library` ni `/System`: Ítems de inicio solo lee los de `/Library`. Mantenimiento solo actúa
  cuando eliges y ejecutas sus tareas, y pide la contraseña de administrador una sola vez.
- **Ítems de inicio sin sorpresas.** RocketMac no habla con launchd: solo lee sus listas de propiedades.
  Un agente que mueves a la Papelera deja de ejecutarse en tu próximo inicio de sesión.
- **Red solo para actualizar.** Sparkle consulta GitHub para buscar versiones y descargar
  actualizaciones y sus notas. La limpieza y los análisis se realizan en tu Mac; no hay
  telemetría ni envío de los archivos analizados. Malware compara con las listas que Apple
  ya guarda en tu Mac, sin consultar ningún servidor.

## Requisitos

- macOS 13 Ventura o posterior
- Xcode 26 o posterior (Swift 6.2) para compilar
- Xcode 27 o posterior (Swift 6.4) para `make strings`, igual que la CI

## Descargar e instalar

1. Descarga [RocketMac.dmg](https://github.com/chitorlando/rocketmac/releases/latest/download/RocketMac.dmg).
2. Abre el DMG y arrastra **RocketMac** al acceso a **Aplicaciones** que aparece dentro.
3. Expulsa el DMG y abre **RocketMac desde Aplicaciones**. Después puedes borrar el DMG.

La distribución es gratuita y no usa una cuenta de pago de Apple: la app está firmada
con un certificado propio, sin Developer ID ni notarización. Si macOS bloquea la
primera apertura, intenta abrirla y luego ve a **Ajustes del Sistema → Privacidad
y seguridad → Abrir igualmente**. No necesitas desactivar Gatekeeper. Desde la 1.1.1
todas las versiones usan el mismo certificado, así que los permisos que concedas se
conservan al actualizar.

**[Guía de instalación y actualizaciones](docs/INSTALLING.md)**: instrucciones paso a
paso, permisos opcionales y qué hacer si macOS bloquea la apertura o no aparece una actualización.

## Recibir actualizaciones

- A partir de los primeros inicios, Sparkle te preguntará si quieres **buscar
  actualizaciones automáticamente**. Acepta para recibir avisos de nuevas versiones.
- Con esa opción habilitada, RocketMac busca aproximadamente **una vez al día mientras
  está abierta** y tienes conexión a internet. El aviso no tiene por qué aparecer en
  cuanto se publica una versión ni cada vez que abres la app.
- Para comprobarlo en cualquier momento, usa **RocketMac → Buscar actualizaciones…**
  en la barra de menús de macOS; en inglés, **Check for Updates…**.
- En **RocketMac → Ajustes… (⌘,) → General** puedes activar o desactivar la búsqueda
  automática, ver tu versión y cuándo se buscó por última vez, y buscar al momento con
  **Buscar ahora**.
- Cuando haya una versión nueva, revisa sus novedades y acepta la instalación.
  Sparkle descarga, verifica y reemplaza la app, y la reinicia. **No hace falta volver
  a descargar el DMG ni borrar la versión anterior.**

La instalación automática está desactivada por defecto. Las descargas se verifican
con una clave Ed25519 gratuita, independiente de los certificados de Apple.
Las copias anteriores a la integración de Sparkle necesitan una última instalación
manual; después podrán actualizarse desde la app.

## Si usabas CleanMac

RocketMac se llamaba CleanMac hasta la versión 1.0.0. Con el nombre cambió también el
identificador de la app, así que CleanMac no puede instalar RocketMac por sí sola: su
menú **Buscar actualizaciones…** te avisa de la nueva versión y te lleva a su página
de descarga. Para pasarte, una sola vez:

1. Descarga e instala RocketMac como se explica arriba.
2. Ábrela. La primera vez copia tus ajustes de CleanMac: el idioma, los efectos de
   sonido, las carpetas excluidas, el Monitor y la búsqueda de actualizaciones.
3. Concede otra vez Acceso total al disco y la automatización de Finder. macOS los
   asocia al identificador de la app, y la pantalla de bienvenida te guía.
4. Borra CleanMac. El Desinstalador de RocketMac la trata como cualquier otra app y
   encuentra también sus restos.

## Instalación desde el código

```bash
git clone https://github.com/chitorlando/rocketmac.git
cd rocketmac
make app      # genera build/RocketMac.app
make install  # la copia a /Applications
```

Las compilaciones locales usan firma ad hoc, así que macOS puede pedir otra vez los
permisos a cada una. Las versiones publicadas se firman con el certificado del proyecto
(ver [docs/RELEASING.md](docs/RELEASING.md)).

## Permisos de macOS

macOS puede pedirte estos permisos. Todos se gestionan en Ajustes del Sistema > Privacidad y seguridad.

La primera vez que abres RocketMac, una pantalla de bienvenida te explica los dos más importantes,
el Acceso total al disco y la Automatización de Finder, y te lleva a concederlos. Los dos son opcionales:
puedes continuar u omitirlos, y volver a esa pantalla cuando quieras desde el menú RocketMac > Permisos….

- macOS no deja que una app se conceda a sí misma el Acceso total al disco. El botón «Abrir Ajustes»
  abre la lista correcta, donde solo tienes que activar RocketMac, y la pantalla se pone en verde
  en cuanto lo haces. Para comprobarlo, RocketMac intenta abrir, sin leerlo, un archivo que solo
  ese permiso deja abrir; macOS nunca muestra un aviso por ello.
- La Automatización de Finder solo se pide al pulsar «Permitir», con el aviso de macOS.
- Mientras el Acceso total al disco está desactivado, un aviso discreto bajo la barra lateral lleva
  a la pantalla de permisos. Si lo tenías activado y se pierde, por ejemplo tras una actualización,
  la pantalla vuelve a aparecer al abrir la app.

- **Acceso total al disco.** Opcional y recomendado: permite analizar carpetas protegidas.
  Sin él, la app simplemente las omite, y el Mapa del disco las muestra con un candado.
- **Automatización de Finder.** Al desinstalar una app protegida, RocketMac pide a Finder que la mueva
  a la Papelera, para que puedas recuperarla con «Devolver».
- **Escritorio, Documentos y Descargas.** En el primer análisis de Archivos grandes, Duplicados
  o Mapa del disco, que recorren tu carpeta de inicio.
- **Datos de otras apps.** Cuando el Desinstalador mide los contenedores de otras apps en tu Biblioteca.
  El Mapa del disco no entra en ellos hasta que le das Acceso total al disco, con el que macOS no pregunta.
- **Cuenta de administrador.** Malware solo puede leer los informes de los análisis de XProtect
  desde una cuenta de administrador. No pide la contraseña.
- **Contraseña de administrador.** En Mantenimiento, para las tareas que lo necesitan (DNS, memoria
  y Spotlight), una sola vez por ejecución.

## Desarrollo

```bash
open Package.swift   # abre el proyecto en Xcode
make run             # compila y lanza la app
make test            # ejecuta los tests
make dmg             # compila la app universal y genera build/RocketMac.dmg
make strings         # sincroniza los String Catalogs con el código
make clean           # borra los productos de compilación
./scripts/make-app-icon.sh  # regenera el icono de la app
```

Cada pull request se compila y se prueba en GitHub Actions ([`ci.yml`](.github/workflows/ci.yml)):
compilación limpia, tests, String Catalogs sincronizados (`make strings`) y empaquetado de la app
en versión universal, para Apple silicon e Intel (`./scripts/build-app.sh release arm64 x86_64`).

Cada ejecución publica esa app como artefacto `RocketMac-universal`, disponible durante 14 días,
así que puedes probarla en un Mac que no pueda compilar el proyecto:

```bash
rm -rf build                                         # por si ya había una app
gh run list --workflow ci.yml                        # busca la ejecución y copia su ID
gh run download <ID> -n RocketMac-universal -D build  # descarga build/RocketMac.app.zip
ditto -x -k build/RocketMac.app.zip build             # conserva los permisos y la firma
open build/RocketMac.app
```

### Publicaciones

Los tags estables `vMAJOR.MINOR.PATCH` activan el workflow `release.yml`: pruebas,
compilación universal, DMG, firma Ed25519 y GitHub Release con `appcast.xml`.
No usa certificados ni servicios de notarización de Apple.

Consulta [la guía de publicación](docs/RELEASING.md) para configurar la clave de
Sparkle, preparar las notas en ambos idiomas y publicar una versión.

### Arquitectura

El proyecto es un paquete de Swift dividido en módulos con una sola responsabilidad cada uno.

```
Sources/
├── RocketMacCore/         Lógica sin interfaz: recorrido de archivos, tamaños, selección, Papelera, procesos, navegadores e ítems de launchd
├── RocketMacUI/           Sistema de diseño, componentes comunes y contrato de las funciones
├── SystemJunkFeature/    Basura del sistema
├── PrivacyFeature/       Privacidad
├── UninstallerFeature/   Desinstalador
├── SecurityFeature/      Seguridad
├── MalwareFeature/       Malware
├── LargeFilesFeature/    Archivos grandes y antiguos
├── DuplicatesFeature/    Duplicados
├── DiskMapFeature/      Mapa del disco
├── MaintenanceFeature/   Mantenimiento
├── LoginItemsFeature/    Ítems de inicio
├── MonitorFeature/       Monitor
├── OnboardingFeature/    Bienvenida y permisos de la primera vez
└── RocketMacApp/          Punto de entrada, barra lateral y composición de dependencias
```

Cada función es un módulo con su dominio, su presentación y su interfaz, y depende solo de
`RocketMacCore` y `RocketMacUI`:

- **`FeatureModule`** es el contrato que implementa cada función: identificador, título, icono, tema,
  sección, la vista que muestra y los sonidos de sus momentos clave, que la app reproduce.
- **`FeatureSection`** agrupa las funciones en la barra lateral: Limpieza, Protección, Aplicaciones, Archivos y Rendimiento.
- **`AppComposition`** es el único sitio que conoce todas las funciones y crea sus dependencias reales.

Para añadir una función, crea su target en `Package.swift` (con sus tests), implementa `FeatureModule`
con un constructor `live()` y regístralo en `AppComposition.makeModules()`. Si estaba anunciada,
quítala de `UpcomingFeature.roadmap`. Las demás funciones no cambian.

### Principios del código

- **SOLID.** Las dependencias se inyectan mediante protocolos pequeños, lo que permite probarlas con dobles.
- **Componentes pequeños.** Una vista o un tipo por archivo, con una sola responsabilidad.
- **Concurrencia segura.** Swift 6 en modo estricto. El trabajo pesado nunca bloquea la interfaz.
- **Dependencias acotadas.** Frameworks de Apple y Sparkle para las actualizaciones;
  su distribución binaria oficial está fijada por versión y checksum en `Package.swift`.

## Idiomas

RocketMac está disponible en **inglés** y **español**. La app sigue el idioma de macOS
y, si prefieres usarla en un idioma distinto al del sistema, puedes elegirlo solo para ella en
RocketMac > Ajustes… o en Ajustes del Sistema > General > Idioma y región > Aplicaciones.
Los dos cambian la misma preferencia, que se aplica la próxima vez que abres RocketMac.

### Añadir y traducir textos

El inglés es el idioma base: los textos se escriben en inglés en el código y cada módulo
guarda sus traducciones en un String Catalog, `Sources/<Módulo>/Resources/Localizable.xcstrings`.

1. Escribe el texto en inglés indicando el bundle del módulo y un comentario para quien traduzca:
   - En las vistas: `Text("Scan", bundle: .module, comment: "…")`. `Button`, `Section` y `Label`
     se escriben con su variante de etiqueta personalizada para poder pasar `bundle: .module`.
   - Fuera de las vistas: `String(localized: "Scan", bundle: .module, comment: "…")`.
2. Ejecuta `make strings`. Compila el proyecto, añade las claves nuevas al catálogo de cada módulo
   y marca como `stale` las que ya no se usan.
3. Abre el catálogo en Xcode, o edita su JSON, y escribe la traducción `es` de cada clave nueva.
   Si el texto lleva un número, usa variaciones plurales (`one` y `other`) en inglés y en español.
4. Ejecuta `make strings` otra vez y borra las claves `stale` que queden.

`make test` incluye una comprobación de cobertura (`LocalizationTests`): falla si alguna clave
no tiene traducción al español, si queda alguna clave `stale` o si el español usa plurales
y el inglés no.

## Contribuir

Las contribuciones son bienvenidas. Abre un issue para comentar la idea antes de un pull request grande.
La [guía de contribución](CONTRIBUTING.md) explica cómo preparar el cambio y qué se revisa.

Si encuentras un fallo de seguridad, no abras un issue: repórtalo en privado como indica
[SECURITY.md](SECURITY.md).

## Licencia

Distribuido bajo la [licencia MIT](LICENSE).
