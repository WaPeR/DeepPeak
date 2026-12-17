import Foundation

/// Precios de un modelo de DeepSeek, en dólares por millón de tokens.
struct PreciosDeepSeek {
    let entrada: Double
    let salida: Double
    let cache: Double

    var mitad: PreciosDeepSeek {
        PreciosDeepSeek(entrada: entrada / 2, salida: salida / 2, cache: cache / 2)
    }

    func valor(_ campo: CampoPrecio) -> Double {
        switch campo {
        case .entrada: entrada
        case .salida: salida
        case .cache: cache
        }
    }
}

enum CampoPrecio: String, CaseIterable {
    case entrada
    case salida
    case cache

    var titulo: String {
        switch self {
        case .entrada: Textos.entrada
        case .salida: Textos.salida
        case .cache: Textos.cache
        }
    }
}

/// Modelos de DeepSeek disponibles para mostrar sus precios en la pantalla principal.
/// Tarifas oficiales comprobadas el 17/12/2026.
enum ModeloDeepSeek: String, CaseIterable, Identifiable {
    case flash1214
    case flash1017
    case pro0813

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .flash1214: "DeepSeek V4.1 Flash 1214"
        case .flash1017: "DeepSeek V4.1 Flash 1017"
        case .pro0813: "DeepSeek V4 Pro 0813"
        }
    }

    /// Precios oficiales en horario pico (el valle es exactamente la mitad).
    var preciosPico: PreciosDeepSeek {
        switch self {
        case .flash1214, .flash1017:
            PreciosDeepSeek(entrada: 0.30, salida: 1.20, cache: 0.006)
        case .pro0813:
            PreciosDeepSeek(entrada: 1.32, salida: 3.96, cache: 0.044)
        }
    }
}
