import Foundation

@MainActor
final class Ajustes: ObservableObject {
    @Published var avisosActivos: Bool { didSet { guardar() } }
    @Published var avisarAlCambiar: Bool { didSet { guardar() } }
    @Published var avisarAntes: Bool { didSet { guardar() } }
    @Published var minutosAntes: Int { didSet { guardar() } }
    @Published var conSonido: Bool { didSet { guardar() } }
    @Published var modelo: ModeloDeepSeek { didSet { guardar() } }

    init() {
        let ud = UserDefaults.standard
        avisosActivos = ud.bool(forKey: "avisosActivos")
        avisarAlCambiar = ud.object(forKey: "avisarAlCambiar") == nil ? true : ud.bool(forKey: "avisarAlCambiar")
        avisarAntes = ud.bool(forKey: "avisarAntes")
        minutosAntes = ud.object(forKey: "minutosAntes") == nil ? 10 : ud.integer(forKey: "minutosAntes")
        conSonido = ud.object(forKey: "conSonido") == nil ? true : ud.bool(forKey: "conSonido")
        modelo = ModeloDeepSeek(rawValue: ud.string(forKey: "modelo") ?? "") ?? .flash1214
    }

    // MARK: - Precios editables

    /// Precio pico guardado para un modelo y campo. Si no se ha editado, el oficial.
    func precioPico(_ modelo: ModeloDeepSeek, campo: CampoPrecio) -> Double {
        let ud = UserDefaults.standard
        let clave = clavePrecio(modelo, campo)
        guard ud.object(forKey: clave) != nil else {
            return modelo.preciosPico.valor(campo)
        }
        return ud.double(forKey: clave)
    }

    func setPrecioPico(_ valor: Double, modelo: ModeloDeepSeek, campo: CampoPrecio) {
        guard valor >= 0, valor.isFinite else { return }
        UserDefaults.standard.set(valor, forKey: clavePrecio(modelo, campo))
        objectWillChange.send()
    }

    func restablecerPrecios(_ modelo: ModeloDeepSeek) {
        let ud = UserDefaults.standard
        for campo in CampoPrecio.allCases {
            ud.removeObject(forKey: clavePrecio(modelo, campo))
        }
        objectWillChange.send()
    }

    func restablecerPrecio(_ modelo: ModeloDeepSeek, campo: CampoPrecio) {
        UserDefaults.standard.removeObject(forKey: clavePrecio(modelo, campo))
        objectWillChange.send()
    }

    func precios(para modelo: ModeloDeepSeek, tarifa: Tarifa) -> PreciosDeepSeek {
        let pico = PreciosDeepSeek(
            entrada: precioPico(modelo, campo: .entrada),
            salida: precioPico(modelo, campo: .salida),
            cache: precioPico(modelo, campo: .cache)
        )
        return tarifa == .pico ? pico : pico.mitad
    }

    private func clavePrecio(_ modelo: ModeloDeepSeek, _ campo: CampoPrecio) -> String {
        "precio.\(modelo.rawValue).\(campo.rawValue)"
    }

    private func guardar() {
        let ud = UserDefaults.standard
        ud.set(avisosActivos, forKey: "avisosActivos")
        ud.set(avisarAlCambiar, forKey: "avisarAlCambiar")
        ud.set(avisarAntes, forKey: "avisarAntes")
        ud.set(minutosAntes, forKey: "minutosAntes")
        ud.set(conSonido, forKey: "conSonido")
        ud.set(modelo.rawValue, forKey: "modelo")
    }
}
