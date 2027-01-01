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
    static var progresoPeriodo: String { t("Progreso del periodo actual", "Current period progress") }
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
    static var masCambios: String { t("Más cambios", "Later changes") }
    static var sinCambios: String { t("Sin cambios previstos.", "No upcoming changes.") }
    static var sinMasCambios: String { t("No hay más cambios previstos.", "No further changes scheduled.") }
    static var hoy: String { t("Hoy", "Today") }
    static var manana: String { t("Mañana", "Tomorrow") }

    static var entrada: String { t("ENTRADA", "INPUT") }
    static var salida: String { t("SALIDA", "OUTPUT") }
    static var cache: String { t("CACHÉ", "CACHE HIT") }
    static var porMillon: String { t("por 1M tokens", "per 1M tokens") }

    static var entradaTitulo: String { t("Entrada", "Input") }
    static var salidaTitulo: String { t("Salida", "Output") }
    static var cacheTitulo: String { t("Caché", "Cache hit") }
    static var tarifaPie: String {
        t("Precios en dólares por 1M tokens en horario pico. En horario valle se aplica la mitad.",
          "Prices in US dollars per 1M tokens at peak. Off-peak is half.")
    }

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
    static var activados: String { t("Activados", "On") }
    static var desactivados: String { t("Desactivados", "Off") }

    static var tarifas: String { t("Tarifas", "Rates") }
    static var tarifa: String { t("Tarifa", "Rate") }
    static var editarTarifa: String { t("Editar tarifa", "Edit rate") }
    static var modeloPantallaPrincipal: String { t("Modelo en la pantalla principal", "Model on the main screen") }
    static var nombre: String { t("Nombre", "Name") }
    static var nombreModelo: String { t("Nombre del modelo", "Model name") }
    static var modeloPersonalizado: String { t("Modelo personalizado", "Custom model") }
    static var nuevoModelo: String { t("Nuevo modelo", "New model") }
    static var anadirModelo: String { t("Añadir otro modelo", "Add another model") }
    static var eliminarModelo: String { t("Eliminar modelo", "Delete model") }
    static var restablecerTarifa: String { t("Restablecer tarifa oficial", "Reset to official rate") }
    static var restablecerTarifaPregunta: String { t("¿Restablecer la tarifa oficial?", "Reset to the official rate?") }
    static var restablecerTarifaDetalle: String {
        t("Se sustituirán el nombre y los precios de este modelo por los de DeepSeek V4.1 Flash 1214.",
          "This model's name and prices will be replaced with DeepSeek V4.1 Flash 1214.")
    }
    static var eliminarModeloPregunta: String { t("¿Eliminar este modelo?", "Delete this model?") }
    static var eliminarModeloDetalle: String {
        t("Se quitará de la lista. Si era el activo, la pantalla principal pasará a otro modelo.",
          "It will be removed from the list. If it was active, the main screen will switch to another model.")
    }
    static var restablecer: String { t("Restablecer", "Reset") }
    static var eliminar: String { t("Eliminar", "Delete") }
    static var cancelar: String { t("Cancelar", "Cancel") }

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

    // MARK: - Calculadora de gasto y aviso de primer uso

    static var calculadoraGasto: String { t("Calculadora de gasto", "Cost calculator") }
    static var tipCalcTitulo: String { t("Calculadora de gasto", "Cost calculator") }
    static var tipCalcCuerpo: String {
        t("Toca la caja de precios para calcular el gasto de una sesión.",
          "Tap the price box to calculate the cost of a session.")
    }
    static var entendido: String { t("Entendido", "Got it") }
    static var calcAccesibilidad: String { t("Abrir calculadora de gasto", "Open cost calculator") }
    static var calcAccesibilidadPista: String {
        t("Calcula el gasto de una sesión según los precios mostrados.",
          "Calculates a session's cost using the displayed prices.")
    }
    static var tokensEntrada: String { t("Entrada (tokens)", "Input (tokens)") }
    static var tokensSalida: String { t("Salida (tokens)", "Output (tokens)") }
    static var tokensCache: String { t("Caché (tokens)", "Cache hit (tokens)") }
    static var gastoTotal: String { t("Gasto total", "Total cost") }
    static var desglose: String { t("Desglose", "Breakdown") }
    static var limpiar: String { t("Limpiar", "Clear") }
    static var calcPie: String {
        t("Escribe los tokens de la sesión. Se aplican los precios del modelo activo y la tarifa elegida; el gasto se actualiza al instante.",
          "Enter the session tokens. The active model's prices for the selected rate are applied; the cost updates instantly.")
    }
    static var calcTarifasMillon: String {
        t("Tarifas en dólares por 1M tokens", "Rates in US dollars per 1M tokens")
    }
    static func calcComparacion(actual: Tarifa, alternativo: String) -> String {
        switch actual {
        case .pico:
            t("En horario valle costaría \(alternativo)", "At off-peak it would cost \(alternativo)")
        case .valle:
            t("En horario pico costaría \(alternativo)", "At peak it would cost \(alternativo)")
        }
    }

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

    /// Formato de precios: hasta 6 decimales, sin ceros sobrantes y con un mínimo de 2
    /// (0.15 → $0.15, 0.60 → $0.60, 0.006 → $0.006, 0.0015 → $0.0015, 0.00075 → $0.00075).
    static func precio(_ valor: Double) -> String {
        let redondeado = (valor * 1_000_000).rounded() / 1_000_000
        let texto = String(format: "%.6f", redondeado)
        let partes = texto.split(separator: ".", omittingEmptySubsequences: false)
        var decimales = partes.count > 1 ? String(partes[1]) : ""
        while decimales.count > 2 && decimales.hasSuffix("0") {
            decimales.removeLast()
        }
        return "$\(partes[0]).\(decimales)"
    }

    /// Número sin símbolo de moneda, para los campos editables de Ajustes.
    static func numero(_ valor: Double) -> String {
        let redondeado = (valor * 1_000_000).rounded() / 1_000_000
        var texto = String(format: "%.6f", redondeado)
        while texto.contains(".") && (texto.hasSuffix("0") || texto.hasSuffix(".")) {
            texto.removeLast()
        }
        return texto
    }
}
