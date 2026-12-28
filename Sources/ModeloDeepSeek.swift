import Foundation

/// Precios de un modelo de DeepSeek, en dólares por millón de tokens.
struct PreciosDeepSeek: Codable, Equatable {
    var entrada: Double
    var salida: Double
    var cache: Double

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

    mutating func set(_ valor: Double, en campo: CampoPrecio) {
        switch campo {
        case .entrada: entrada = valor
        case .salida: salida = valor
        case .cache: cache = valor
        }
    }
}

enum CampoPrecio: String, CaseIterable, Codable {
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

/// Modelo o tarifa personalizada: nombre editable y precios en horario pico.
struct ModeloTarifa: Identifiable, Codable, Equatable {
    var id: UUID
    var nombre: String
    var precios: PreciosDeepSeek

    init(id: UUID = UUID(), nombre: String, precios: PreciosDeepSeek) {
        self.id = id
        self.nombre = nombre
        self.precios = precios
    }

    /// Nombre para mostrar en pantalla; si el campo está vacío, usa un nombre genérico.
    var nombreVisible: String {
        let limpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        return limpio.isEmpty ? Textos.modeloPersonalizado : limpio
    }

    /// Tarifa oficial de ejemplo: DeepSeek V4.1 Flash 1214 (comprobada el 17/12/2026).
    static let nombreOficial = "DeepSeek V4.1 Flash 1214"
    static let preciosOficiales = PreciosDeepSeek(entrada: 0.30, salida: 1.20, cache: 0.006)
    static let oficial = ModeloTarifa(nombre: nombreOficial, precios: preciosOficiales)
}
