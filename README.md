<p align="center">
  <img src="docs/icon.png" alt="Icono de DeepPeak" width="96" height="96">
</p>

<h1 align="center">DeepPeak</h1>

<p align="center"><strong>Tarifa pico / valle de DeepSeek en tu iPhone, en tu hora local.</strong></p>

<p align="center">
  <a href="https://github.com/WaPeR/DeepPeak/releases/latest"><img src="docs/badges/release.svg" alt="Release"></a>
  <a href="LICENSE"><img src="docs/badges/license.svg" alt="Licencia: MIT"></a>
  <a href="#requisitos"><img src="docs/badges/platform.svg" alt="Plataforma: iOS 17+"></a>
  <a href="#desarrollo"><img src="docs/badges/built-with.svg" alt="Hecho con SwiftUI"></a>
</p>

<p align="center"><strong>Español</strong> · <a href="README.en.md">English</a></p>

## Capturas

<p align="center">
  <img src="docs/screenshot.png" width="32%" alt="Pantalla principal de DeepPeak en horario valle con la caja de precios y su icono de calculadora">
  &nbsp; &nbsp;
  <img src="docs/calculadora.png" width="32%" alt="Calculadora de gasto de DeepPeak: tokens de entrada, salida y caché, gasto total, comparativa y desglose">
  <br>
  <img src="docs/ajustes.png" width="32%" alt="Ajustes de DeepPeak: avisos, modelo activo con nombre y precios editables y opciones de modelos">
  &nbsp; &nbsp;
  <img src="docs/avisos.png" width="32%" alt="Avisos de DeepPeak dentro de Ajustes: cuándo y con cuánta antelación avisar">
</p>

<p align="center"><em>Pantalla principal, calculadora de gasto, Ajustes y Avisos de DeepPeak en un iPhone 13 Pro. Las capturas usan una tarifa personalizada a la mitad de la oficial.</em></p>

## Qué es

DeepPeak es un indicador para iOS de la tarifa **pico / valle** de DeepSeek en la **hora local de tu sistema**: de un vistazo sabes si ahora mismo DeepSeek cobra precio completo (rojo, pico) o el 50 % menos (verde, valle), cuánto cuestan los tokens del modelo que elijas, cuánto falta para el próximo cambio y puedes recibir avisos antes de que ocurra. Además, incluye una **calculadora de gasto** para estimar el coste de una sesión con los precios del modelo activo.

> Proyecto personal y no oficial. No está afiliado ni respaldado por DeepSeek. Desarrollado por **WaPeR** en Windows con [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio), sin Mac.

## Características

- **Estado en tiempo real** (se actualiza cada segundo): tarjeta verde si DeepSeek está en horario **valle** (precio reducido) o roja si está en **pico** (precio completo), con cuenta atrás hasta el siguiente cambio.
- **Hora local** en grande, siguiendo la **zona horaria del sistema** (ya no se fija la hora de España) y, justo debajo, la **hora en China** en pequeño.
- **Precio actual** del modelo activo bajo el estado: **Entrada**, **Salida** y **Caché** en dólares por 1M tokens. En pico se muestra el precio completo y en valle exactamente la mitad. La caja de precios es pulsable y tiene un discreto icono de calculadora.
- **Calculadora de gasto**:
  - Al tocar la caja de precios se abre una hoja con tres casillas: **Entrada**, **Salida** y **Caché** (en tokens).
  - Usa siempre el modelo activo y arranca con la tarifa vigente en ese momento (**Pico** o **Valle**); puedes cambiar la tarifa en la propia calculadora.
  - Calcula al instante con aritmética decimal y muestra el **gasto total**, una **comparativa** con la otra tarifa y el **desglose** por concepto con el precio aplicado, con hasta 6 decimales.
  - Los valores son efímeros: no se guardan al cerrar la hoja. Un **aviso contextual** sobre la caja de precios se muestra una sola vez la primera vez que se abre la app.
- **Modelos y tarifas editables**:
  - Por defecto hay un único modelo, **DeepSeek V4.1 Flash 1214**, con precios oficiales de ejemplo `$0.30 / $1.20 / $0.006` por 1M tokens en pico.
  - En Ajustes puedes cambiar su **nombre** y sus precios de Entrada, Salida y Caché. En valle se aplica siempre la mitad, con hasta 4 decimales para mostrar importes como `$0.0015`.
  - **Añadir otro modelo** crea un modelo nuevo con precios de ejemplo y lo deja seleccionado. Si hay más de uno, aparece el selector **«Modelo en la pantalla principal»** con marca de verificación.
  - **Restablecer tarifa oficial** recupera el nombre y los precios oficiales del modelo activo. El primer modelo no se puede eliminar; el resto se pueden borrar deslizando o con **Eliminar modelo** (con confirmación).
  - Al actualizar desde versiones anteriores se conserva el modelo seleccionado y sus precios personalizados.
- **Ajustes reorganizados**: la cabecera principal solo muestra el botón de **Ajustes** (engranaje); los avisos están dentro de Ajustes, en la fila **Avisos**.
- **Idioma según la región**: la interfaz y los avisos salen en **español** si la región del sistema es **España** y en **inglés** en cualquier otra región.
- **Horario de hoy**: ventanas de pico del día y el resto como valle, en tu hora local. Si es valle todo el día, indica el motivo: «todo el día · Fin de semana» o «todo el día · Festivo en China».
- **Próximos cambios**: lista de los siguientes pasos entre pico y valle con día y hora locales.
- **Avisos** (notificaciones locales, dentro de Ajustes):
  - al empezar o terminar el horario pico (interruptor «Cuando empieza o termina el horario»);
  - con antelación configurable: **5, 10, 15 o 30 minutos antes**;
  - con sonido activado o desactivado;
  - se programan para los próximos 6 días.
- **Pantalla principal sin scroll**: todo cabe de una vez; solo se activa desplazamiento si el tamaño de letra de accesibilidad es extremo.
- **Widgets de pantalla de inicio** (pequeño 2×2 y mediano 4×2): muestran el estado pico/valle con los mismos colores que la app, sin precios. El mediano añade el próximo cambio con la cuenta atrás integrada en el aviso. Se actualizan en cada cambio de tarifa y al tocarlos abren la app.
- **Cabecera propia**: título «DeepPeak» y, a la derecha, una cápsula con el botón de **Ajustes** (engranaje).
- **Icono y marca propios**: la ballena del logo oficial de DeepSeek en blanco sobre el verde valle de la interfaz, con un reloj de contorno simple marcando las **11:00** en el icono de la app y la misma ballena sin reloj en la tarjeta principal.

## Horario de DeepSeek

Comprobado en la página oficial de precios el **17/12/2026**:

- **Pico**: lunes a viernes, `01:00–04:00` y `06:00–10:00` **UTC**.
  - En España peninsular (CET, invierno) son las `02:00–05:00` y `07:00–11:00`; en verano, una hora menos.
  - En China (UTC+8): `09:00–12:00` y `14:00–18:00`.
- **Valle**: todo lo demás (noches, fines de semana y festivos chinos), a mitad de precio.
- La app muestra todas las horas en la **zona horaria del sistema** y calcula los «días» según tu calendario local.
- Los **festivos chinos** son valle todo el día. La app incluye los días oficiales de **2027** en `festivosChina` (`Sources/DeepSeekSchedule.swift`), según el aviso del Consejo de Estado chino; para años siguientes basta con añadir sus fechas (`"aaaa-MM-dd"`).

## Requisitos

- iPhone con iOS 17 o superior (la app es solo para iPhone).
- Una cuenta de Apple y una herramienta de firma (Sideloadly, AltStore o Plumesign) para instalar el IPA sin firmar.
- Para compilarlo tú mismo: [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) en Windows y un iPhone conectado por USB.

## Instalación

1. Descarga el IPA de la release: [`DeepPeak-0.6.0-unsigned.ipa`](https://github.com/WaPeR/DeepPeak/releases/latest).
2. El IPA está **sin firmar**: fírmalo e instálalo con tu propia cuenta de Apple usando Sideloadly, AltStore o Plumesign.
3. Con una cuenta gratuita de Apple, la instalación **caduca a los 7 días** y hay que volver a firmarla.

## Uso

- Abre la app: la tarjeta principal cambia entre **verde (valle)** y **roja (pico)** y la cuenta atrás indica cuánto falta para el próximo cambio.
- Toca la **caja de precios** para abrir la **calculadora de gasto**: escribe los tokens de Entrada, Salida y Caché y consulta el total, la comparativa y el desglose. Para ocultar el teclado, toca fuera de las casillas o desliza.
- Pulsa el **engranaje** de la cabecera para abrir **Ajustes**.
- En **Ajustes** edita el nombre y los precios del modelo activo, añade otros modelos, elige cuál se muestra en la pantalla principal y restablece o elimina modelos.
- Entra en **Ajustes → Avisos** para activar «Avisarme de los cambios de tarifa», el sonido, el aviso al empezar o terminar el horario y la antelación (5, 10, 15 o 30 minutos). Concede el permiso de notificaciones la primera vez.

## Privacidad y seguridad

- **Todo se queda en el iPhone**: los modelos, precios y ajustes se guardan en el dispositivo; la app no tiene servidor propio ni envía datos a terceros.
- **Calculadora efímera**: los tokens que escribes solo se usan para calcular el gasto mientras la hoja está abierta; no se guardan ni se envían.
- **Sin cuentas**: no hay registro ni inicio de sesión.
- **Avisos locales**: las notificaciones se programan en el propio iPhone; dependen de que la app esté instalada y con permiso concedido, y al reinstalar o caducar la firma hay que volver a concederlo.
- **Precios orientativos**: se basan en las tarifas publicadas por DeepSeek y pueden editarse en Ajustes.
- DeepSeek y sus marcas pertenecen a sus respectivos propietarios.

## Desarrollo

### Compilar desde fuente

Para compilarlo tú mismo hace falta [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) en Windows y un iPhone conectado por USB (iOS 17 o superior):

```powershell
swiftwin build --ipa
```

El bundle id es `com.waper.deepseektarifa` y la versión actual es la `0.6.0`.

La app sola se puede compilar en Windows con SwiftWin, pero la extensión del widget necesita Xcode y XcodeGen. El workflow de GitHub Actions (`.github/workflows/widget.yml`) genera el proyecto y publica el IPA sin firmar con app + widget.

### Estructura del proyecto

```text
DeepSeekTarifa/
├── swiftwin.toml                 # Configuración de SwiftWin (nombre, bundle id, versión)
├── Sources/
│   ├── DeepSeekTarifaApp.swift   # Punto de entrada de la app
│   ├── ContentView.swift         # Pantalla principal, cabecera, tarjetas y caja de precios pulsable
│   ├── CalculadoraGasto.swift    # Calculadora de gasto y aviso contextual de primer uso
│   ├── DeepSeekSchedule.swift    # Lógica de horario pico/valle (sin SwiftUI) y formato local
│   ├── ModeloDeepSeek.swift      # Modelos, tarifas y precios oficiales de ejemplo
│   ├── Textos.swift              # Textos en español / inglés según la región
│   ├── Ajustes.swift             # Preferencias persistidas (modelos, precios, avisos) y migración
│   ├── AjustesGenerales.swift    # Pantalla de Ajustes: avisos, modelos, precios y acerca de
│   ├── AjustesAvisos.swift       # Pantalla de Avisos dentro de Ajustes
│   └── Notificaciones.swift      # Programación de notificaciones locales
├── Assets.xcassets/
│   ├── AppIcon.appiconset/       # Icono 1024×1024 (ballena + reloj 11:00)
│   └── Ballena.imageset/         # Ballena blanca sin reloj para la pantalla principal
└── docs/                         # Capturas e icono para el README
```

## Notas

- La app es solo para iPhone (SwiftUI, iOS 17+); no hay versión para iPad, Mac, reloj ni visionOS.

### Widget: pendiente

El **widget de pantalla de inicio está pendiente de crear**. SwiftWin Studio 0.1.2 solo compila una app de iPhone única y no soporta extensiones de app (widgets), así que todavía no se ha podido incluir.

La lógica de tarifas está aislada a propósito en `Sources/DeepSeekSchedule.swift`, **sin importar SwiftUI**, para poder reutilizarla tal cual en la extensión del widget en cuanto se añada soporte (por ejemplo con `xtool` dentro de WSL).

## Licencia

MIT © 2026 Jose Angel (WaPeR). Consulta [LICENSE](LICENSE).
