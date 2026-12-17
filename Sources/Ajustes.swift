import Foundation

@MainActor
final class Ajustes: ObservableObject {
    @Published var avisosActivos: Bool { didSet { guardar() } }
    @Published var avisarAlCambiar: Bool { didSet { guardar() } }
    @Published var avisarAntes: Bool { didSet { guardar() } }
    @Published var minutosAntes: Int { didSet { guardar() } }
    @Published var conSonido: Bool { didSet { guardar() } }

    init() {
        let ud = UserDefaults.standard
        avisosActivos = ud.bool(forKey: "avisosActivos")
        avisarAlCambiar = ud.object(forKey: "avisarAlCambiar") == nil ? true : ud.bool(forKey: "avisarAlCambiar")
        avisarAntes = ud.bool(forKey: "avisarAntes")
        minutosAntes = ud.object(forKey: "minutosAntes") == nil ? 10 : ud.integer(forKey: "minutosAntes")
        conSonido = ud.object(forKey: "conSonido") == nil ? true : ud.bool(forKey: "conSonido")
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
