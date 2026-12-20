import Foundation

/// Textos de la interfaz. Español si la región del sistema es España; inglés en el resto.
enum Textos {
    static var espanol: Bool {
        Locale.autoupdatingCurrent.region?.identifier == "ES"
    }

    static var locale: Locale {
        Locale(identifier: espanol ? "es_ES" : "en_GB")
    }

    private static func t(_ es: String, _ en: String) -> String {
        espanol ? es : en
    }

    // MARK: - Pantalla principal

    static var horaLocal: String { t("HORA LOCAL", "LOCAL TIME") }
    static var ahoraMismo: String { t("AHORA MISMO", "RIGHT NOW") }
    static var horarioHoy: String { t("Horario de hoy", "Today's schedule") }
    static var pico: String { t("Pico", "Peak") }
    static var valle: String { t("Valle", "Off-peak") }
    static var todoElDia: String { t("todo el día", "all day") }
    static var finDeSemana: String { t("Fin de semana", "Weekend") }
    static var festivoChina: String { t("Festivo en China", "Chinese holiday") }
    static var restoDelDia: String { t("el resto del día", "the rest of the day") }

    /// Texto de la tarjeta «Horario de hoy» cuando es valle todo el día.
    static func detalleTodoElDia(_ motivo: MotivoValleTodoElDia?) -> String {
        switch motivo {
        case .finDeSemana: "\(todoElDia) · \(finDeSemana)"
        case .festivoChino: "\(todoElDia) · \(festivoChina)"
        case nil: todoElDia
        }
    }
    static var proximosCambios: String { t("Próximos cambios", "Upcoming changes") }
    static var sinCambios: String { t("Sin cambios previstos.", "No upcoming changes.") }
    static var hoy: String { t("Hoy", "Today") }
    static var manana: String { t("Mañana", "Tomorrow") }

    static var entrada: String { t("ENTRADA", "INPUT") }
    static var salida: String { t("SALIDA", "OUTPUT") }
    static var cache: String { t("CACHÉ", "CACHE HIT") }
    static var porMillon: String { t("por 1M tokens", "per 1M tokens") }

    static var entradaTitulo: String { t("Entrada", "Input") }
    static var salidaTitulo: String { t("Salida", "Output") }
    static var cacheTitulo: String { t("Caché", "Cache hit") }
    static var preciosPico: String { t("Precios por 1M tokens (pico)", "Prices per 1M tokens (peak)") }
    static var precioOficial: String { t("Oficial", "Official") }

    // MARK: - Frases con tarifa

    static func corto(_ tarifa: Tarifa) -> String {
        switch tarifa {
        case .pico: t("pico", "peak")
        case .valle: t("valle", "off-peak")
        }
    }

    static func detalle(_ tarifa: Tarifa) -> String {
        switch tarifa {
        case .pico: t("Precio completo", "Full price")
        case .valle: t("Precio reducido: un 50% menos", "Discounted: 50% off")
        }
    }

    static func estado(_ tarifa: Tarifa) -> String {
        t("DeepSeek está en horario \(corto(tarifa))",
          "DeepSeek is in \(corto(tarifa)) hours")
    }

    static func cambio(_ hora: String, _ tarifa: Tarifa) -> String {
        t("A las \(hora) pasa a horario \(corto(tarifa))",
          "At \(hora) it switches to \(corto(tarifa))")
    }

    static func en(_ intervalo: String) -> String {
        t("en \(intervalo)", "in \(intervalo)")
    }

    // MARK: - Ajustes

    static var ajustes: String { t("Ajustes", "Settings") }
    static var avisos: String { t("Avisos", "Notifications") }
    static var modelo: String { t("Modelo", "Model") }
    static var modeloPie: String {
        t("La pantalla principal muestra los precios de este modelo en dólares por millón de tokens, según la tarifa vigente (pico o valle).",
          "The main screen shows this model's prices in US dollars per million tokens, using the current rate (peak or off-peak).")
    }

    static var notificarme: String { t("Avisarme de los cambios de tarifa", "Notify me about rate changes") }
    static var conSonido: String { t("Con sonido", "With sound") }
    static var cuando: String { t("Cuándo", "When") }
    static var alCambiar: String { t("Cuando empieza o termina el horario", "When the schedule starts or ends") }
    static var conAntelacion: String { t("Avisar con antelación", "Warn me in advance") }
    static func minutosAntes(_ minutos: Int) -> String {
        t("\(minutos) minutos antes", "\(minutos) minutes before")
    }
    static var permitirNotificaciones: String { t("Permitir notificaciones", "Allow notifications") }
    static var listo: String { t("Listo", "Done") }

    static var acercaDe: String { t("Acerca de", "About") }
    static var version: String { t("Versión", "Version") }
    static var desarrolladaPor: String { t("Desarrollada por", "Developed by") }
    static var desarrollado: String { t("Creada con SwiftWin Studio en Windows.", "Made with SwiftWin Studio on Windows.") }

    // MARK: - Notificaciones

    static var empiezaPico: String { t("Empieza el horario pico", "Peak hours start") }
    static var vuelveValle: String { t("Vuelve el horario valle", "Off-peak hours return") }

    static func cuerpoCambio(_ hora: String, _ tarifa: Tarifa) -> String {
        switch tarifa {
        case .pico:
            t("Desde las \(hora) DeepSeek cobra precio completo.",
              "From \(hora) DeepSeek charges full price.")
        case .valle:
            t("Desde las \(hora) DeepSeek vuelve al 50% de descuento.",
              "From \(hora) DeepSeek returns to 50% off.")
        }
    }

    static func tituloAntes(_ minutos: Int) -> String {
        t("En \(minutos) min cambia la tarifa", "Rate changes in \(minutos) min")
    }

    static func cuerpoAntes(_ hora: String, _ tarifa: Tarifa) -> String {
        switch tarifa {
        case .pico:
            t("A las \(hora) empieza el horario pico.", "At \(hora) peak hours start.")
        case .valle:
            t("A las \(hora) vuelve el horario valle.", "At \(hora) off-peak hours return.")
        }
    }

    // MARK: - Precios

    /// Formato de precios: hasta 4 decimales, sin ceros sobrantes y con un mínimo de 2
    /// (0.15 → $0.15, 0.60 → $0.60, 0.006 → $0.006, 0.0015 → $0.0015).
    static func precio(_ valor: Double) -> String {
        let redondeado = (valor * 10000).rounded() / 10000
        let texto = String(format: "%.4f", redondeado)
        let partes = texto.split(separator: ".", omittingEmptySubsequences: false)
        var decimales = partes.count > 1 ? String(partes[1]) : ""
        while decimales.count > 2 && decimales.hasSuffix("0") {
            decimales.removeLast()
        }
        return "$\(partes[0]).\(decimales)"
    }

    /// Número sin símbolo de moneda, para los campos editables de Ajustes.
    static func numero(_ valor: Double) -> String {
        let redondeado = (valor * 10000).rounded() / 10000
        var texto = String(format: "%.4f", redondeado)
        while texto.contains(".") && (texto.hasSuffix("0") || texto.hasSuffix(".")) {
            texto.removeLast()
        }
        return texto
    }
}
