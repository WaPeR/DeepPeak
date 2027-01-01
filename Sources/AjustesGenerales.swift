import SwiftUI

struct AjustesGenerales: View {
    @EnvironmentObject private var ajustes: Ajustes
    @Environment(\.dismiss) private var dismiss
    @State private var confirmarEliminar = false
    @State private var confirmarRestablecer = false

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.5.0"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NavigationLink {
                        AjustesAvisos()
                    } label: {
                        HStack {
                            Label(Textos.avisos, systemImage: "bell.badge")
                            Spacer()
                            Text(ajustes.avisosActivos ? Textos.activados : Textos.desactivados)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if ajustes.tarifas.count > 1 {
                    Section(Textos.modeloPantallaPrincipal) {
                        ForEach(ajustes.tarifas) { modelo in
                            Button {
                                ajustes.seleccionar(modelo.id)
                            } label: {
                                HStack {
                                    Text(modelo.nombreVisible)
                                    Spacer()
                                    if modelo.id == ajustes.modeloActivoID {
                                        Image(systemName: "checkmark")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(Color.accentColor)
                                    }
                                }
                                .foregroundStyle(.primary)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    ajustes.eliminarModelo(modelo.id)
                                } label: {
                                    Label(Textos.eliminar, systemImage: "trash")
                                }
                            }
                        }
                    }
                }

                Section {
                    HStack {
                        Text(Textos.nombre)
                        TextField(
                            Textos.nombreModelo,
                            text: Binding(
                                get: { ajustes.modeloActivo.nombre },
                                set: { ajustes.renombrarActivo($0) }
                            )
                        )
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                    }

                    ForEach(CampoPrecio.allCases, id: \.self) { campo in
                        FilaPrecio(
                            titulo: titulo(campo),
                            valor: ajustes.modeloActivo.precios.valor(campo),
                            alCambiar: { ajustes.setPrecioActivo($0, campo: campo) }
                        )
                        .id("\(ajustes.modeloActivoID.uuidString)-\(campo.rawValue)")
                    }
                } header: {
                    Text(ajustes.tarifas.count > 1 ? Textos.editarTarifa : Textos.tarifa)
                } footer: {
                    Text(Textos.tarifaPie)
                }

                Section {
                    Button {
                        ajustes.agregarModelo()
                    } label: {
                        Label(Textos.anadirModelo, systemImage: "plus.circle.fill")
                    }

                    Button {
                        confirmarRestablecer = true
                    } label: {
                        Label(Textos.restablecerTarifa, systemImage: "arrow.counterclockwise")
                    }
                    .confirmationDialog(
                        Textos.restablecerTarifaPregunta,
                        isPresented: $confirmarRestablecer,
                        titleVisibility: .visible
                    ) {
                        Button(Textos.restablecer, role: .destructive) {
                            ajustes.restablecerActivo()
                        }
                        Button(Textos.cancelar, role: .cancel) {}
                    } message: {
                        Text(Textos.restablecerTarifaDetalle)
                    }

                    if ajustes.tarifas.count > 1 {
                        Button(role: .destructive) {
                            confirmarEliminar = true
                        } label: {
                            Label(Textos.eliminarModelo, systemImage: "trash")
                        }
                        .confirmationDialog(
                            Textos.eliminarModeloPregunta,
                            isPresented: $confirmarEliminar,
                            titleVisibility: .visible
                        ) {
                            Button(Textos.eliminar, role: .destructive) {
                                ajustes.eliminarModelo(ajustes.modeloActivoID)
                            }
                            Button(Textos.cancelar, role: .cancel) {}
                        } message: {
                            Text(Textos.eliminarModeloDetalle)
                        }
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

/// Campo editable para un precio del modelo.
private struct FilaPrecio: View {
    let titulo: String
    let valor: Double
    let alCambiar: (Double) -> Void

    @State private var texto = ""
    @FocusState private var enfocado: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(titulo)
            Spacer(minLength: 12)
            HStack(spacing: 3) {
                Text("$")
                    .foregroundStyle(.secondary)
                TextField("0.000000", text: $texto)
                    .keyboardType(.decimalPad)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: true, vertical: false)
                    .focused($enfocado)
                    .onChange(of: texto) { _, nuevo in
                        let limpio = nuevo
                            .replacingOccurrences(of: ",", with: ".")
                            .trimmingCharacters(in: .whitespaces)
                        if let numero = Double(limpio), numero.isFinite, numero >= 0 {
                            alCambiar(numero)
                        }
                    }
                    .onChange(of: valor) { _, nuevo in
                        if !enfocado {
                            texto = Textos.numero(nuevo)
                        }
                    }
                    .onChange(of: enfocado) { _, activo in
                        if !activo {
                            texto = Textos.numero(valor)
                        }
                    }
            }
        }
        .onAppear {
            texto = Textos.numero(valor)
        }
    }
}
