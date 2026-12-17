import SwiftUI

extension Tarifa {
    var color: Color {
        self == .valle
            ? Color(red: 0.10, green: 0.58, blue: 0.33)
            : Color(red: 0.80, green: 0.17, blue: 0.17)
    }

    var colorOscuro: Color {
        self == .valle
            ? Color(red: 0.04, green: 0.34, blue: 0.20)
            : Color(red: 0.47, green: 0.07, blue: 0.07)
    }
}

struct ContentView: View {
    @EnvironmentObject private var ajustes: Ajustes
    @EnvironmentObject private var notificaciones: NotificationScheduler
    @State private var mostrarAjustes = false

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { contexto in
                let ahora = contexto.date
                let tarifa = DeepSeekSchedule.tarifa(en: ahora)
                let siguiente = DeepSeekSchedule.siguienteTransicion(despues: ahora)

                ViewThatFits(in: .vertical) {
                    contenido(ahora: ahora, tarifa: tarifa, siguiente: siguiente)
                    ScrollView {
                        contenido(ahora: ahora, tarifa: tarifa, siguiente: siguiente)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("DeepPeak")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        mostrarAjustes = true
                    } label: {
                        Image(systemName: "bell.badge")
                    }
                    .accessibilityLabel("Avisos")
                }
            }
            .sheet(isPresented: $mostrarAjustes) {
                AjustesAvisos()
                    .environmentObject(ajustes)
                    .environmentObject(notificaciones)
            }
            .task {
                await notificaciones.refrescarPermiso()
                await notificaciones.reprogramar(ajustes: ajustes)
            }
            .onChange(of: ajustes.avisosActivos) { _, activo in
                Task {
                    if activo && !notificaciones.autorizado {
                        await notificaciones.pedirPermiso()
                    }
                    await notificaciones.reprogramar(ajustes: ajustes)
                }
            }
            .onChange(of: ajustes.avisarAlCambiar) { _, _ in reprogramar() }
            .onChange(of: ajustes.avisarAntes) { _, _ in reprogramar() }
            .onChange(of: ajustes.minutosAntes) { _, _ in reprogramar() }
            .onChange(of: ajustes.conSonido) { _, _ in reprogramar() }
        }
    }

    private func contenido(ahora: Date, tarifa: Tarifa, siguiente: Transicion?) -> some View {
        VStack(spacing: 18) {
            TarjetaEstado(tarifa: tarifa, ahora: ahora, siguiente: siguiente)
            TarjetaHorarioHoy(ahora: ahora)
            TarjetaProximosCambios(ahora: ahora)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    private func reprogramar() {
        Task { await notificaciones.reprogramar(ajustes: ajustes) }
    }
}

// MARK: - Tarjeta principal

struct TarjetaEstado: View {
    let tarifa: Tarifa
    let ahora: Date
    let siguiente: Transicion?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 14) {
                LogoDeepSeek()
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text("HORA EN ESPAÑA")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.75))
                    Text(DeepSeekSchedule.horaEspana(ahora))
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                    Text("China \(DeepSeekSchedule.horaChina(ahora))")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.top, 2)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("AHORA MISMO")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.8))

                Text("DeepSeek está en horario \(tarifa.corto)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Label(
                    tarifa.detalle,
                    systemImage: tarifa == .valle ? "arrow.down.circle.fill" : "exclamationmark.circle.fill"
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.92))
            }

            if let siguiente {
                Rectangle()
                    .fill(.white.opacity(0.22))
                    .frame(height: 1)

                HStack(spacing: 10) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 16, weight: .semibold))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("A las \(DeepSeekSchedule.horaEspana(siguiente.fecha)) pasa a horario \(siguiente.tarifa.corto)")
                            .font(.subheadline.weight(.semibold))
                        Text(DeepSeekSchedule.cuentaAtras(hasta: siguiente.fecha, desde: ahora))
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fondo)
        .shadow(color: tarifa.colorOscuro.opacity(0.35), radius: 16, x: 0, y: 10)
    }

    private var fondo: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [tarifa.color, tarifa.colorOscuro],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(alignment: .topTrailing) {
                Circle()
                    .fill(.white.opacity(0.10))
                    .frame(width: 220, height: 220)
                    .offset(x: 70, y: -90)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

/// Marca de la app. Sustituye el símbolo por el logo definitivo cuando lo tengas:
/// basta con ponerlo en Assets.xcassets y cambiar el `Image` de aquí.
struct LogoDeepSeek: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white.opacity(0.18))
                .frame(width: 56, height: 56)
            Image(systemName: "fish.fill")
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(.white)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.28), lineWidth: 1)
        )
    }
}

// MARK: - Contenedor de tarjetas

struct Tarjeta<Contenido: View>: View {
    let titulo: String
    let icono: String
    private let contenido: Contenido

    init(titulo: String, icono: String, @ViewBuilder contenido: () -> Contenido) {
        self.titulo = titulo
        self.icono = icono
        self.contenido = contenido()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(titulo, systemImage: icono)
                .font(.headline)
            contenido
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

// MARK: - Horario de hoy

struct TarjetaHorarioHoy: View {
    let ahora: Date

    var body: some View {
        let info = DeepSeekSchedule.horarioHoy(ahora)
        Tarjeta(titulo: "Horario de hoy", icono: "calendar") {
            if info.esFinDeSemana {
                FilaHorario(color: .green, etiqueta: "Valle", valor: "todo el día")
            } else {
                FilaHorario(color: .red, etiqueta: "Pico", valor: info.ventanasPico.joined(separator: "  ·  "))
                FilaHorario(color: .green, etiqueta: "Valle", valor: "el resto del día")
            }
        }
    }
}

struct FilaHorario: View {
    let color: Color
    let etiqueta: String
    let valor: String

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
            Text(etiqueta)
                .font(.subheadline.weight(.semibold))
                .frame(width: 46, alignment: .leading)
            Text(valor)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Próximos cambios

struct TarjetaProximosCambios: View {
    let ahora: Date

    var body: some View {
        let cambios = Array(DeepSeekSchedule.transiciones(desde: ahora, dias: 4).prefix(4))
        Tarjeta(titulo: "Próximos cambios", icono: "clock") {
            if cambios.isEmpty {
                Text("Sin cambios previstos.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(cambios.enumerated()), id: \.offset) { _, cambio in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(cambio.tarifa.color)
                            .frame(width: 9, height: 9)
                        Text(DeepSeekSchedule.etiquetaDia(cambio.fecha, desde: ahora))
                            .font(.subheadline)
                            .frame(width: 72, alignment: .leading)
                        Text(DeepSeekSchedule.horaEspana(cambio.fecha))
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                        Spacer(minLength: 0)
                        Text(cambio.tarifa.corto)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(cambio.tarifa.color)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(cambio.tarifa.color.opacity(0.14)))
                    }
                }
            }
        }
    }
}
