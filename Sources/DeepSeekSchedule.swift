import Foundation

enum Tarifa: String {
    case valle
    case pico

    /// "valle" / "pico", para encajar en frases.
    var corto: String { self == .valle ? "valle" : "pico" }

    var detalle: String {
        self == .valle ? "Precio reducido: un 50% menos" : "Precio completo"
    }
}

struct Transicion {
    let fecha: Date
    /// Tarifa que empieza en esa fecha.
    let tarifa: Tarifa
}

struct HorarioDelDia {
    let ventanasPico: [String]
    let esFinDeSemana: Bool
}

/// Horario de precios de DeepSeek.
///
/// Fuente: página oficial de precios (comprobada el 17/12/2026).
/// Pico: lunes a viernes, 01:00–04:00 y 06:00–10:00 **UTC**.
/// Todo lo demás (noches, fines de semana y festivos chinos) es valle, a mitad de precio.
///
/// Este archivo no importa SwiftUI a propósito: cuando SwiftWin soporte widgets,
/// la extensión del widget puede reutilizarlo tal cual.
struct DeepSeekSchedule {

    static let utc = TimeZone(secondsFromGMT: 0) ?? .current
    static let china = TimeZone(identifier: "Asia/Shanghai") ?? utc
    static let espana = TimeZone(identifier: "Europe/Madrid") ?? utc

    /// Ventanas de precio pico, en horas UTC, de lunes a viernes.
    static let ventanasPicoUTC: [Range<Int>] = [1..<4, 6..<10]

    /// Festivos chinos (formato "aaaa-MM-dd", día en hora de China): valle todo el día.
    /// DeepSeek no publica la lista de días, así que añade aquí los que quieras tratar como festivo.
    static let festivosChina: Set<String> = []

    // MARK: - Cálculo

    static func tarifa(en fecha: Date) -> Tarifa {
        esPico(fecha) ? .pico : .valle
    }

    static func esPico(_ fecha: Date) -> Bool {
        let comps = calendarioUTC.dateComponents([.hour, .weekday], from: fecha)
        guard let hora = comps.hour, let dia = comps.weekday else { return false }
        // weekday: 1 = domingo … 7 = sábado. Pico solo de lunes a viernes.
        guard (2...6).contains(dia) else { return false }
        if esFestivoChino(fecha) { return false }
        return ventanasPicoUTC.contains { $0.contains(hora) }
    }

    static func esFestivoChino(_ fecha: Date) -> Bool {
        guard !festivosChina.isEmpty else { return false }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = china
        let comps = cal.dateComponents([.year, .month, .day], from: fecha)
        guard let y = comps.year, let m = comps.month, let d = comps.day else { return false }
        return festivosChina.contains(String(format: "%04d-%02d-%02d", y, m, d))
    }

    /// El próximo cambio de tarifa después de `de`.
    static func siguienteTransicion(despues de: Date) -> Transicion? {
        let inicioDia = calendarioUTC.startOfDay(for: de)
        // Los cambios solo pueden ocurrir a las 00:00, 01:00, 04:00, 06:00 o 10:00 UTC.
        let horasCandidatas = [0, 1, 4, 6, 10]
        for offset in 0...10 {
            guard let dia = calendarioUTC.date(byAdding: .day, value: offset, to: inicioDia) else { continue }
            for hora in horasCandidatas {
                guard let t = calendarioUTC.date(byAdding: .hour, value: hora, to: dia) else { continue }
                guard t > de else { continue }
                let nueva = tarifa(en: t)
                if nueva != tarifa(en: t.addingTimeInterval(-60)) {
                    return Transicion(fecha: t, tarifa: nueva)
                }
            }
        }
        return nil
    }

    /// Todas las transiciones dentro de los próximos `dias` días.
    static func transiciones(desde: Date, dias: Int) -> [Transicion] {
        var resultado: [Transicion] = []
        var cursor = desde
        let limite = desde.addingTimeInterval(Double(dias) * 86_400)
        while let t = siguienteTransicion(despues: cursor), t.fecha <= limite {
            resultado.append(t)
            cursor = t.fecha
        }
        return resultado
    }

    /// Las ventanas pico de hoy, ya en hora de España.
    static func horarioHoy(_ ref: Date) -> HorarioDelDia {
        let comps = calendarioUTC.dateComponents([.weekday], from: ref)
        let finDeSemana = !(2...6).contains(comps.weekday ?? 1)
        let inicioUTC = calendarioUTC.startOfDay(for: ref)
        var ventanas: [String] = []
        for ventana in ventanasPicoUTC {
            guard let a = calendarioUTC.date(byAdding: .hour, value: ventana.lowerBound, to: inicioUTC),
                  let b = calendarioUTC.date(byAdding: .hour, value: ventana.upperBound, to: inicioUTC) else { continue }
            ventanas.append("\(horaEspana(a)) – \(horaEspana(b))")
        }
        return HorarioDelDia(ventanasPico: ventanas, esFinDeSemana: finDeSemana)
    }

    // MARK: - Formato

    static func horaEspana(_ fecha: Date) -> String { formatoHora.string(from: fecha) }

    static func horaChina(_ fecha: Date) -> String { formatoHoraChina.string(from: fecha) }

    static func diaEspana(_ fecha: Date) -> String { formatoDia.string(from: fecha) }

    /// "Hoy", "Mañana" o "vie 19 dic", comparando en hora de España.
    static func etiquetaDia(_ fecha: Date, desde ahora: Date) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = espana
        if cal.isDate(fecha, inSameDayAs: ahora) { return "Hoy" }
        if let manana = cal.date(byAdding: .day, value: 1, to: ahora),
           cal.isDate(fecha, inSameDayAs: manana) { return "Mañana" }
        return formatoDia.string(from: fecha)
    }

    static func cuentaAtras(hasta: Date, desde: Date) -> String {
        let segundos = max(0, Int(hasta.timeIntervalSince(desde)))
        let dias = segundos / 86_400
        let horas = (segundos % 86_400) / 3_600
        let minutos = (segundos % 3_600) / 60
        let seg = segundos % 60
        if dias > 0 { return "en \(dias) d \(horas) h" }
        if horas > 0 { return "en \(horas) h \(minutos) min" }
        if minutos > 0 { return "en \(minutos) min \(seg) s" }
        return "en \(seg) s"
    }

    // MARK: - Interno

    private static let calendarioUTC: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = utc
        return c
    }()

    private static let formatoHora: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.timeZone = espana
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let formatoHoraChina: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.timeZone = china
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let formatoDia: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.timeZone = espana
        f.dateFormat = "EEE d MMM"
        return f
    }()
}
