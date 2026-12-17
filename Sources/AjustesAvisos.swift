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
                    Toggle(Textos.notificarme, isOn: $ajustes.avisosActivos)
                    if ajustes.avisosActivos {
                        Toggle(Textos.conSonido, isOn: $ajustes.conSonido)
                    }
                }

                if ajustes.avisosActivos {
                    Section(Textos.cuando) {
                        Toggle(Textos.alCambiar, isOn: $ajustes.avisarAlCambiar)
                        Toggle(Textos.conAntelacion, isOn: $ajustes.avisarAntes)
                        if ajustes.avisarAntes {
                            ForEach(opcionesAntelacion, id: \.self) { minutos in
                                Button {
                                    ajustes.minutosAntes = minutos
                                } label: {
                                    HStack {
                                        Text(Textos.minutosAntes(minutos))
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
                            Button(Textos.permitirNotificaciones) {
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
            .navigationTitle(Textos.avisos)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Textos.listo) { dismiss() }
                }
            }
            .task {
                await notificaciones.refrescarPermiso()
            }
        }
    }
}
