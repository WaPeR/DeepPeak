import Foundation

@MainActor
final class Ajustes: ObservableObject {
    @Published var avisosActivos: Bool { didSet { guardar() } }
    @Published var avisarAlCambiar: Bool { didSet { guardar() } }
    @Published var avisarAntes: Bool { didSet { guardar() } }
    @Published var minutosAntes: Int { didSet { guardar() } }
    @Published var conSonido: Bool { didSet { guardar() } }

    /// Modelos creados por el usuario. El primero de la lista no se puede eliminar.
    @Published var tarifas: [ModeloTarifa] { didSet { guardarTarifas() } }
    @Published var modeloActivoID: UUID { didSet { guardarTarifas() } }

    private static let claveTarifas = "tarifas"
    private static let claveActiva = "modeloActivoID"

    init() {
        let ud = UserDefaults.standard
        avisosActivos = ud.bool(forKey: "avisosActivos")
        avisarAlCambiar = ud.object(forKey: "avisarAlCambiar") == nil ? true : ud.bool(forKey: "avisarAlCambiar")
        avisarAntes = ud.bool(forKey: "avisarAntes")
        minutosAntes = ud.object(forKey: "minutosAntes") == nil ? 10 : ud.integer(forKey: "minutosAntes")
        conSonido = ud.object(forKey: "conSonido") == nil ? true : ud.bool(forKey: "conSonido")

        var cargadas: [ModeloTarifa]
        var necesitaGuardar = false
        if let data = ud.data(forKey: Self.claveTarifas),
           let lista = try? JSONDecoder().decode([ModeloTarifa].self, from: data),
           !lista.isEmpty {
            cargadas = lista
        } else {
            cargadas = [Self.tarifaMigrada(ud)]
            necesitaGuardar = true
        }
        tarifas = cargadas

        if let texto = ud.string(forKey: Self.claveActiva),
           let id = UUID(uuidString: texto),
           cargadas.contains(where: { $0.id == id }) {
            modeloActivoID = id
        } else {
            modeloActivoID = cargadas[0].id
            necesitaGuardar = true
        }

        if necesitaGuardar {
            guardarTarifas()
            Self.limpiarClavesAntiguas(ud)
        }
    }

    // MARK: - Tarifas

    var modeloActivo: ModeloTarifa {
        tarifas.first(where: { $0.id == modeloActivoID }) ?? tarifas.first ?? ModeloTarifa.oficial
    }

    private var indiceActivo: Int? {
        tarifas.firstIndex(where: { $0.id == modeloActivoID }) ?? (tarifas.isEmpty ? nil : 0)
    }

    func seleccionar(_ id: UUID) {
        guard id != modeloActivoID, tarifas.contains(where: { $0.id == id }) else { return }
        modeloActivoID = id
    }

    func renombrarActivo(_ nombre: String) {
        guard let i = indiceActivo, tarifas[i].nombre != nombre else { return }
        tarifas[i].nombre = nombre
    }

    func setPrecioActivo(_ valor: Double, campo: CampoPrecio) {
        guard valor >= 0, valor.isFinite, let i = indiceActivo else { return }
        tarifas[i].precios.set(valor, en: campo)
    }

    /// Crea un modelo nuevo con precios de ejemplo y lo deja seleccionado.
    func agregarModelo() {
        let nuevo = ModeloTarifa(nombre: Textos.nuevoModelo, precios: ModeloTarifa.preciosOficiales)
        tarifas.append(nuevo)
        modeloActivoID = nuevo.id
    }

    func eliminarModelo(_ id: UUID) {
        guard tarifas.count > 1, let i = tarifas.firstIndex(where: { $0.id == id }) else { return }
        let eraActivo = id == modeloActivoID
        tarifas.remove(at: i)
        if eraActivo {
            modeloActivoID = tarifas[min(i, tarifas.count - 1)].id
        }
    }

    func restablecerActivo() {
        guard let i = indiceActivo else { return }
        let id = tarifas[i].id
        tarifas[i] = ModeloTarifa(
            id: id,
            nombre: ModeloTarifa.nombreOficial,
            precios: ModeloTarifa.preciosOficiales
        )
    }

    func precios(para tarifa: Tarifa) -> PreciosDeepSeek {
        let pico = modeloActivo.precios
        return tarifa == .pico ? pico : pico.mitad
    }

    // MARK: - Persistencia

    private func guardarTarifas() {
        let ud = UserDefaults.standard
        if let data = try? JSONEncoder().encode(tarifas) {
            ud.set(data, forKey: Self.claveTarifas)
        }
        ud.set(modeloActivoID.uuidString, forKey: Self.claveActiva)
    }

    /// Migra la versión anterior (3 modelos fijos y precios por modelo) a un único modelo editable.
    private static func tarifaMigrada(_ ud: UserDefaults) -> ModeloTarifa {
        let legado = ud.string(forKey: "modelo") ?? ""
        let nombre: String
        let base: PreciosDeepSeek
        switch legado {
        case "flash1017":
            nombre = "DeepSeek V4.1 Flash 1017"
            base = ModeloTarifa.preciosOficiales
        case "pro0813":
            nombre = "DeepSeek V4 Pro 0813"
            base = PreciosDeepSeek(entrada: 1.32, salida: 3.96, cache: 0.044)
        default:
            nombre = ModeloTarifa.nombreOficial
            base = ModeloTarifa.preciosOficiales
        }

        let raw = ["flash1214", "flash1017", "pro0813"].contains(legado) ? legado : "flash1214"
        var precios = base
        for campo in CampoPrecio.allCases {
            let clave = "precio.\(raw).\(campo.rawValue)"
            if ud.object(forKey: clave) != nil {
                let valor = ud.double(forKey: clave)
                if valor.isFinite, valor >= 0 {
                    precios.set(valor, en: campo)
                }
            }
        }
        return ModeloTarifa(nombre: nombre, precios: precios)
    }

    private static func limpiarClavesAntiguas(_ ud: UserDefaults) {
        ud.removeObject(forKey: "modelo")
        for raw in ["flash1214", "flash1017", "pro0813"] {
            for campo in CampoPrecio.allCases {
                ud.removeObject(forKey: "precio.\(raw).\(campo.rawValue)")
            }
        }
    }

    private func guardar() {
        let ud = UserDefaults.standard
        ud.set(avisosActivos, forKey: "avisosActivos")
        ud.set(avisarAlCambiar, forKey: "avisarAlCambiar")
        ud.set(avisarAntes, forKey: "avisarAntes")
        ud.set(minutosAntes, forKey: "minutosAntes")
        ud.set(conSonido, forKey: "conSonido")
    }
}
