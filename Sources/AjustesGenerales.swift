import SwiftUI

struct AjustesGenerales: View {
    @EnvironmentObject private var ajustes: Ajustes
    @Environment(\.dismiss) private var dismiss

    private var version: String {
        let corta = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.2"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(corta) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(Textos.modelo) {
                    Picker(Textos.modelo, selection: $ajustes.modelo) {
                        ForEach(ModeloDeepSeek.allCases) { modelo in
                            Text(modelo.nombre).tag(modelo)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section(Textos.preciosPico) {
                    ForEach(CampoPrecio.allCases, id: \.self) { campo in
                        FilaPrecio(
                            titulo: titulo(campo),
                            oficial: ajustes.modelo.preciosPico.valor(campo),
                            valor: ajustes.precioPico(ajustes.modelo, campo: campo),
                            alCambiar: { nuevo in
                                if let nuevo {
                                    ajustes.setPrecioPico(nuevo, modelo: ajustes.modelo, campo: campo)
                                } else {
                                    ajustes.restablecerPrecio(ajustes.modelo, campo: campo)
                                }
                            }
                        )
                        .id("\(ajustes.modelo.rawValue)-\(campo.rawValue)")
                    }
                }

                Section(Textos.acercaDe) {
                    LabeledContent(Textos.version, value: version)
                    LabeledContent(Textos.desarrolladaPor, value: "WaPeR")
                    Text(Textos.desarrollado)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(Textos.ajustes)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Textos.listo) { dismiss() }
                }
            }
        }
    }

    private func titulo(_ campo: CampoPrecio) -> String {
        switch campo {
        case .entrada: Textos.entradaTitulo
        case .salida: Textos.salidaTitulo
        case .cache: Textos.cacheTitulo
        }
    }
}

/// Campo editable para un precio del modelo. Vacío restablece el precio oficial.
private struct FilaPrecio: View {
    let titulo: String
    let oficial: Double
    let valor: Double
    let alCambiar: (Double?) -> Void

    @State private var texto = ""
    @FocusState private var enfocado: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(titulo)
            Spacer(minLength: 12)
            HStack(spacing: 3) {
                Text("$")
                    .foregroundStyle(.secondary)
                TextField(Textos.numero(oficial), text: $texto)
                    .keyboardType(.decimalPad)
                    .monospacedDigit()
                    .fixedSize(horizontal: true, vertical: false)
                    .focused($enfocado)
                    .onChange(of: texto) { _, nuevo in
                        let limpio = nuevo
                            .replacingOccurrences(of: ",", with: ".")
                            .trimmingCharacters(in: .whitespaces)
                        if limpio.isEmpty {
                            alCambiar(nil)
                        } else if let numero = Double(limpio), numero.isFinite, numero >= 0 {
                            alCambiar(numero)
                        }
                    }
                    .onChange(of: valor) { _, nuevo in
                        if !enfocado {
                            texto = Textos.numero(nuevo)
                        }
                    }
            }
        }
        .onAppear {
            texto = Textos.numero(valor)
        }
    }
}
