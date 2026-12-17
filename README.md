# DeepPeak

**Español** | [English](README.en.md)

Indicador para iOS de la tarifa **pico / valle** de DeepSeek en hora de España: de un vistazo sabes si ahora mismo DeepSeek cobra precio completo (rojo, pico) o el 50 % menos (verde, valle), cuánto falta para el próximo cambio y puedes recibir avisos antes de que ocurra.

> Proyecto personal y no oficial. No está afiliado ni respaldado por DeepSeek. Desarrollado en Windows con [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio), sin Mac.

<p align="center">
  <img src="docs/screenshot.png" alt="Pantalla principal de DeepPeak en horario valle" width="300">
  &nbsp;&nbsp;
  <img src="docs/icon.png" alt="Icono de DeepPeak" width="220">
</p>

## Qué hace

- **Estado en tiempo real** (se actualiza cada segundo): tarjeta verde si DeepSeek está en horario **valle** (precio reducido) o roja si está en **pico** (precio completo), con cuenta atrás hasta el siguiente cambio.
- **Hora en España** en grande y, justo debajo, la **hora en China** en pequeño, ambas en tiempo real.
- **Horario de hoy**: ventanas de pico del día y el resto como valle.
- **Próximos cambios**: lista de los siguientes pasos entre pico y valle con día y hora.
- **Avisos** (notificaciones locales):
  - al empezar o terminar el horario pico (interruptor «Cuando empieza o termina el horario»);
  - con antelación configurable: **5, 10, 15 o 30 minutos antes**;
  - con sonido activado o desactivado;
  - se programan para los próximos 6 días.
- **Pantalla principal sin scroll**: todo cabe de una vez; solo se activa desplazamiento si el tamaño de letra de accesibilidad es extremo.
- **Icono propio**: el pez de la app sobre el verde valle de la interfaz, con un reloj de contorno simple marcando las **11:00** (inicio del horario valle en España en invierno).

## Horario de DeepSeek

Comprobado en la página oficial de precios el **17/12/2026**:

- **Pico**: lunes a viernes, `01:00–04:00` y `06:00–10:00` **UTC**.
  - En España peninsular (CET, invierno): `02:00–05:00` y `07:00–11:00`.
  - En China (UTC+8): `09:00–12:00` y `14:00–18:00`.
- **Valle**: todo lo demás (noches, fines de semana y festivos chinos), a mitad de precio.
- Los **festivos chinos** son valle todo el día. DeepSeek no publica la lista de fechas, así que `festivosChina` está vacío en `Sources/DeepSeekSchedule.swift`; puedes añadir ahí los días que quieras tratar como festivo (`"aaaa-MM-dd"`).

## Widget: pendiente

El **widget de pantalla de inicio está pendiente de crear**. SwiftWin Studio 0.1.2 solo compila una app de iPhone única y no soporta extensiones de app (widgets), así que todavía no se ha podido incluir.

La lógica de tarifas está aislada a propósito en `Sources/DeepSeekSchedule.swift`, **sin importar SwiftUI**, para poder reutilizarla tal cual en la extensión del widget en cuanto se añada soporte (por ejemplo con `xtool` dentro de WSL).

## Instalación

1. Descarga el IPA de la última release: [`DeepPeak-1.0-unsigned.ipa`](../../releases/latest).
2. El IPA está **sin firmar**: fírmalo e instálalo con tu propia cuenta de Apple usando Sideloadly, AltStore o Plumesign.
3. Con una cuenta gratuita de Apple, la instalación **caduca a los 7 días** y hay que volver a firmarla.

Para compilarlo tú mismo hace falta [SwiftWin Studio](https://github.com/Dadon-11/SwiftWin-Studio) en Windows y un iPhone conectado por USB (iOS 17 o superior):

```powershell
swiftwin build --ipa
```

El bundle id es `com.waper.deepseektarifa` y la versión actual es la `1.0` (build `1`).

## Estructura del proyecto

```text
DeepSeekTarifa/
├── swiftwin.toml                 # Configuración de SwiftWin (nombre, bundle id, versión)
├── Sources/
│   ├── DeepSeekTarifaApp.swift   # Punto de entrada de la app
│   ├── ContentView.swift         # Pantalla principal y tarjetas
│   ├── DeepSeekSchedule.swift    # Lógica de horario pico/valle (sin SwiftUI)
│   ├── AjustesAvisos.swift       # Hoja de configuración de avisos
│   ├── Ajustes.swift             # Preferencias persistidas (UserDefaults)
│   └── Notificaciones.swift      # Programación de notificaciones locales
├── Assets.xcassets/
│   └── AppIcon.appiconset/       # Icono 1024×1024
└── docs/                         # Captura e icono para el README
```

## Notas

- La app es solo para iPhone (SwiftUI, iOS 17+); no hay versión para iPad, Mac, reloj ni visionOS.
- Los avisos dependen de que iOS tenga la app instalada y con permiso de notificaciones; al reinstalar o caducar la firma hay que volver a conceder permiso.
- DeepSeek y sus marcas pertenecen a sus respectivos propietarios.
