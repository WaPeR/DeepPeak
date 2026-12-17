import SwiftUI

struct AjustesAvisos: View {
    @EnvironmentObject private var ajustes: Ajustes
    @EnvironmentObject private var notificaciones: NotificationScheduler
    @Environment(\.dismiss) private var dismiss

    private let opcionesAntelacion = [5, 10, 15, 30]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Avisarme de los cambios de tarifa", isOn: $ajustes.avisosActivos)
                    if ajustes.avisosActivos {
                        Toggle("Con sonido", isOn: $ajustes.conSonido)
                    }
                }

                if ajustes.avisosActivos {
                    Section("Cuándo") {
                        Toggle("Cuando empieza o termina el horario", isOn: $ajustes.avisarAlCambiar)
                        Toggle("Avisar con antelación", isOn: $ajustes.avisarAntes)
                        if ajustes.avisarAntes {
                            ForEach(opcionesAntelacion, id: \.self) { minutos in
                                Button {
                                    ajustes.minutosAntes = minutos
                                } label: {
                                    HStack {
                                        Text("\(minutos) minutos antes")
                                        Spacer()
                                        if ajustes.minutosAntes == minutos {
                                            Image(systemName: "checkmark")
                                                .font(.body.weight(.semibold))
                                                .foregroundStyle(Color.accentColor)
                                        }
                                    }
                                    .foregroundStyle(.primary)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if !notificaciones.autorizado {
                        Section {
                            Button("Permitir notificaciones") {
                                Task { await notificaciones.pedirPermiso() }
                            }
                        }
                    }

                    if let error = notificaciones.ultimoError {
                        Section {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
            .navigationTitle("Avisos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { dismiss() }
                }
            }
            .task {
                await notificaciones.refrescarPermiso()
            }
        }
    }
}
