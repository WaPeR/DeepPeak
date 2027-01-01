import Foundation

enum Tarifa: String {
    case valle
    case pico

    /// "valle" / "pico" (o "off-peak" / "peak"), para encajar en frases.
    var corto: String { Textos.corto(self) }

    var detalle: String { Textos.detalle(self) }
}

struct Transicion {
    let fecha: Date
    /// Tarifa que empieza en esa fecha.
    let tarifa: Tarifa
}

/// Motivo por el que un día local es valle de principio a fin.
enum MotivoValleTodoElDia {
    /// Sábado o domingo en el calendario local.
    case finDeSemana
    /// Festivo oficial en China (tiene prioridad si cae en fin de semana).
    case festivoChino
}

struct HorarioDelDia {
    let ventanasPico: [String]
    /// Ventanas de pico del día local como intervalos reales, para dibujar la línea horaria.
    let intervalosPico: [DateInterval]
    /// true si el día local no tiene ninguna ventana de pico (fin de semana o festivo).
    let todoElDiaValle: Bool
    /// Por qué es valle todo el día; nil si hay ventanas de pico o si es un caso raro de zona horaria.
    let motivo: MotivoValleTodoElDia?
}

/// Horario de precios de DeepSeek.
///
/// Fuente: página oficial de precios (comprobada el 17/12/2026).
/// Pico: lunes a viernes, 01:00–04:00 y 06:00–10:00 **UTC**.
/// Todo lo demás (noches, fines de semana y festivos chinos) es valle, a mitad de precio.
///
/// Las horas se muestran en la zona horaria del sistema del usuario.
/// Este archivo no importa SwiftUI a propósito: cuando SwiftWin soporte widgets,
/// la extensión del widget puede reutilizarlo tal cual.
struct DeepSeekSchedule {

    static let utc = TimeZone(secondsFromGMT: 0) ?? .current
    static let china = TimeZone(identifier: "Asia/Shanghai") ?? utc
    static var local: TimeZone { .autoupdatingCurrent }

    /// Ventanas de precio pico, en horas UTC, de lunes a viernes.
    static let ventanasPicoUTC: [Range<Int>] = [1..<4, 6..<10]

    /// Festivos chinos (formato "aaaa-MM-dd", día en hora de China): valle todo el día.
    /// Fuente: Consejo de Estado de China, 国办发明电〔2026〕10号 (5/11/2026).
    /// https://www.gov.cn/zhengce/content/202611/content_7085101.htm
    static let festivosChina: Set<String> = [
        // Año Nuevo
        "2027-01-01", "2027-01-02", "2027-01-03",
        // Año Nuevo chino
        "2027-02-05", "2027-02-06", "2027-02-07",
        "2027-02-08", "2027-02-09", "2027-02-10",
        "2027-02-11", "2027-02-12", "2027-02-13",
        // Qingming
        "2027-04-03", "2027-04-04", "2027-04-05",
        // Día del Trabajo
        "2027-05-01", "2027-05-02", "2027-05-03",
        "2027-05-04", "2027-05-05",
        // Dragon Boat
        "2027-06-09",
        // Medio Otoño
        "2027-09-15",
        // Día Nacional
        "2027-10-01", "2027-10-02", "2027-10-03",
        "2027-10-04", "2027-10-05", "2027-10-06",
        "2027-10-07",
    ]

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

    /// El cambio de tarifa más reciente en o antes de `de`; marca el inicio del periodo actual.
    static func anteriorTransicion(antes de: Date) -> Transicion? {
        let inicioDia = calendarioUTC.startOfDay(for: de)
        // Los cambios solo pueden ocurrir a las 00:00, 01:00, 04:00, 06:00 o 10:00 UTC.
        let horasCandidatas = [10, 6, 4, 1, 0]
        for offset in 0...14 {
            guard let dia = calendarioUTC.date(byAdding: .day, value: -offset, to: inicioDia) else { continue }
            for hora in horasCandidatas {
                guard let t = calendarioUTC.date(byAdding: .hour, value: hora, to: dia) else { continue }
                guard t <= de else { continue }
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

    /// Las ventanas pico del día local de `ref`, ya en la zona horaria del sistema.
    static func horarioHoy(_ ref: Date) -> HorarioDelDia {
        let cal = calendarioLocal
        let inicio = cal.startOfDay(for: ref)
        guard let fin = cal.date(byAdding: .day, value: 1, to: inicio) else {
            return HorarioDelDia(ventanasPico: [], intervalosPico: [], todoElDiaValle: true, motivo: nil)
        }

        var intervalos: [(Date, Date)] = []
        var diaUTC = calendarioUTC.startOfDay(for: inicio.addingTimeInterval(-86_400))

        while diaUTC < fin {
            let dia = calendarioUTC.component(.weekday, from: diaUTC)
            if (2...6).contains(dia) && !esFestivoChino(diaUTC) {
                for ventana in ventanasPicoUTC {
                    guard let a = calendarioUTC.date(byAdding: .hour, value: ventana.lowerBound, to: diaUTC),
                          let b = calendarioUTC.date(byAdding: .hour, value: ventana.upperBound, to: diaUTC) else { continue }
                    let desde = max(a, inicio)
                    let hasta = min(b, fin)
                    if desde < hasta { intervalos.append((desde, hasta)) }
                }
            }
            guard let siguiente = calendarioUTC.date(byAdding: .day, value: 1, to: diaUTC) else { break }
            diaUTC = siguiente
        }

        intervalos.sort { $0.0 < $1.0 }
        let ventanas = intervalos.map { "\(horaLocal($0.0)) – \(horaLocal($0.1))" }
        let intervalosPico = intervalos.map { DateInterval(start: $0.0, end: $0.1) }
        let todoElDiaValle = ventanas.isEmpty

        var motivo: MotivoValleTodoElDia?
        if todoElDiaValle {
            // El día local abarca una o dos fechas en China: si alguna es festiva, manda el festivo.
            if esFestivoChino(inicio) || esFestivoChino(fin.addingTimeInterval(-1)) {
                motivo = .festivoChino
            } else {
                let diaLocal = cal.component(.weekday, from: ref)
                if diaLocal == 1 || diaLocal == 7 { motivo = .finDeSemana }
            }
        }

        return HorarioDelDia(ventanasPico: ventanas, intervalosPico: intervalosPico, todoElDiaValle: todoElDiaValle, motivo: motivo)
    }

    // MARK: - Formato

    static func horaLocal(_ fecha: Date) -> String { formatoHora.string(from: fecha) }

    static func horaChina(_ fecha: Date) -> String { formatoHoraChina.string(from: fecha) }

    static func diaLocal(_ fecha: Date) -> String { formatoDia.string(from: fecha) }

    /// "Hoy", "Mañana" o "vie 19 dic", comparando en la zona horaria del sistema.
    static func etiquetaDia(_ fecha: Date, desde ahora: Date) -> String {
        let cal = calendarioLocal
        if cal.isDate(fecha, inSameDayAs: ahora) { return Textos.hoy }
        if let manana = cal.date(byAdding: .day, value: 1, to: ahora),
           cal.isDate(fecha, inSameDayAs: manana) { return Textos.manana }
        return formatoDia.string(from: fecha)
    }

    /// Hora local, con el día delante solo cuando no es hoy ("02:00", "Mañana 05:00").
    static func horaConDia(_ fecha: Date, desde ahora: Date) -> String {
        let dia = etiquetaDia(fecha, desde: ahora)
        return dia == Textos.hoy ? horaLocal(fecha) : "\(dia) \(horaLocal(fecha))"
    }

    static func cuentaAtras(hasta: Date, desde: Date) -> String {
        let segundos = max(0, Int(hasta.timeIntervalSince(desde)))
        let dias = segundos / 86_400
        let horas = (segundos % 86_400) / 3_600
        let minutos = (segundos % 3_600) / 60
        let seg = segundos % 60
        if dias > 0 { return Textos.en("\(dias) d \(horas) h") }
        if horas > 0 { return Textos.en("\(horas) h \(minutos) min") }
        if minutos > 0 { return Textos.en("\(minutos) min \(seg) s") }
        return Textos.en("\(seg) s")
    }

    // MARK: - Interno

    private static var calendarioUTC: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = utc
        return c
    }

    private static var calendarioLocal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = local
        return c
    }

    private static let formatoHora: DateFormatter = {
        let f = DateFormatter()
        f.locale = Textos.locale
        f.timeZone = .autoupdatingCurrent
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let formatoHoraChina: DateFormatter = {
        let f = DateFormatter()
        f.locale = Textos.locale
        f.timeZone = china
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let formatoDia: DateFormatter = {
        let f = DateFormatter()
        f.locale = Textos.locale
        f.timeZone = .autoupdatingCurrent
        f.dateFormat = "EEE d MMM"
        return f
    }()
}
