import SwiftUI
import UIKit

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
    @State private var calculadora: EntradaCalculadora?
    @AppStorage("pistaCalculadoraVista") private var pistaCalculadoraVista = false
    @State private var mostrarPista = false

    var body: some View {
        VStack(spacing: 8) {
            cabecera

            TimelineView(.periodic(from: .now, by: 1)) { contexto in
                let ahora = contexto.date
                let tarifa = DeepSeekSchedule.tarifa(en: ahora)
                let siguiente = DeepSeekSchedule.siguienteTransicion(despues: ahora)

                ScrollView {
                    contenido(ahora: ahora, tarifa: tarifa, siguiente: siguiente)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $mostrarAjustes) {
            AjustesGenerales()
                .environmentObject(ajustes)
                .environmentObject(notificaciones)
        }
        .sheet(item: $calculadora) { entrada in
            CalculadoraGasto(entrada: entrada)
        }
        .task {
            await notificaciones.refrescarPermiso()
            await notificaciones.reprogramar(ajustes: ajustes)
        }
        .task {
            guard !pistaCalculadoraVista else { return }
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled, !pistaCalculadoraVista, calculadora == nil, !mostrarAjustes else { return }
            mostrarPista = true
        }
        .onChange(of: mostrarPista) { _, mostrando in
            if !mostrando {
                pistaCalculadoraVista = true
            }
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

    private var cabecera: some View {
        HStack(spacing: 12) {
            Text("DeepPeak")
                .font(.system(size: 32, weight: .bold, design: .rounded))
            Spacer(minLength: 8)

            botonCabecera("gearshape", Textos.ajustes) { mostrarAjustes = true }
                .background(Capsule().fill(Color(.secondarySystemFill)))
                .overlay(Capsule().strokeBorder(.white.opacity(0.10), lineWidth: 0.8))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func botonCabecera(_ icono: String, _ etiqueta: String, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: icono)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 46, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(etiqueta)
    }

    private func contenido(ahora: Date, tarifa: Tarifa, siguiente: Transicion?) -> some View {
        VStack(spacing: 12) {
            TarjetaEstado(
                tarifa: tarifa,
                ahora: ahora,
                siguiente: siguiente,
                modelo: ajustes.modeloActivo,
                precios: ajustes.precios(para: tarifa),
                mostrarPista: $mostrarPista,
                alAbrirCalculadora: abrirCalculadora
            )
            TarjetaHorarioHoy(ahora: ahora)
            TarjetaProximosCambios(ahora: ahora)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 6)
    }

    private func reprogramar() {
        Task { await notificaciones.reprogramar(ajustes: ajustes) }
    }

    private func abrirCalculadora() {
        calculadora = EntradaCalculadora(
            modelo: ajustes.modeloActivo,
            tarifaInicial: DeepSeekSchedule.tarifa(en: Date())
        )
    }
}

// MARK: - Tarjeta principal

struct TarjetaEstado: View {
    let tarifa: Tarifa
    let ahora: Date
    let siguiente: Transicion?
    let modelo: ModeloTarifa
    let precios: PreciosDeepSeek
    @Binding var mostrarPista: Bool
    let alAbrirCalculadora: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 14) {
                LogoDeepSeek()
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(Textos.horaLocal)
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.78))
                    Text(DeepSeekSchedule.horaLocal(ahora))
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
                Text(Textos.ahoraMismo)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.8))

                Text(Textos.estado(tarifa))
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

            PrecioActual(
                modelo: modelo,
                precios: precios,
                mostrarPista: $mostrarPista,
                alTocar: alAbrirCalculadora
            )

            if let siguiente {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 16, weight: .semibold))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Textos.cambio(DeepSeekSchedule.horaLocal(siguiente.fecha), siguiente.tarifa))
                            .font(.system(size: 16, weight: .semibold))
                        Text(DeepSeekSchedule.cuentaAtras(hasta: siguiente.fecha, desde: ahora))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white)
            }
        }
        .padding(16)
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

/// Precios del modelo elegido para la tarifa vigente (pico o valle).
/// Al tocarlos se abre la calculadora de gasto.
struct PrecioActual: View {
    let modelo: ModeloTarifa
    let precios: PreciosDeepSeek
    @Binding var mostrarPista: Bool
    let alTocar: () -> Void

    var body: some View {
        Button(action: alTocar) {
            contenido
        }
        .buttonStyle(PrecioBotonStyle())
        .accessibilityLabel(Textos.calcAccesibilidad)
        .accessibilityHint(Textos.calcAccesibilidadPista)
        .popover(isPresented: $mostrarPista, attachmentAnchor: .rect(.bounds), arrowEdge: .top) {
            PistaCalculadora { mostrarPista = false }
                .presentationCompactAdaptation(.popover)
        }
    }

    private var contenido: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 0) {
                PrecioColumna(titulo: Textos.entrada, valor: Textos.precio(precios.entrada))
                separador
                PrecioColumna(titulo: Textos.salida, valor: Textos.precio(precios.salida))
                separador
                PrecioColumna(titulo: Textos.cache, valor: Textos.precio(precios.cache))
            }

            Text("\(modelo.nombreVisible) · \(Textos.porMillon)")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.78))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 16)
                .overlay(alignment: .trailing) {
                    Image(systemName: "plus.forwardslash.minus")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                }
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.white.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(0.10), lineWidth: 0.8)
        )
    }

    private var separador: some View {
        Rectangle()
            .fill(.white.opacity(0.22))
            .frame(width: 1, height: 26)
    }
}

private struct PrecioBotonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct PrecioColumna: View {
    let titulo: String
    let valor: String

    var body: some View {
        VStack(spacing: 4) {
            Text(titulo)
                .font(.system(size: 11, weight: .bold))
                .tracking(0.4)
                .foregroundStyle(.white.opacity(0.78))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(valor)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Marca de la app: la ballena oficial de DeepSeek en blanco, sin reloj.
struct LogoDeepSeek: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white.opacity(0.18))
                .frame(width: 56, height: 56)
            // SwiftWin copia los PNG como recursos sueltos (sin Assets.car), así que
            // la ballena se carga con UIImage(named:) en lugar de Image("Ballena").
            if let ballena = UIImage(named: "Ballena") {
                Image(uiImage: ballena)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 38, height: 29)
            } else {
                Image(systemName: "fish.fill")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(.white)
            }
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
        VStack(alignment: .leading, spacing: 10) {
            Label(titulo, systemImage: icono)
                .font(.headline)
            contenido
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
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
        Tarjeta(titulo: Textos.horarioHoy, icono: "calendar") {
            if info.todoElDiaValle {
                FilaHorario(color: .green, etiqueta: Textos.valle, valor: Textos.detalleTodoElDia(info.motivo))
            } else {
                FilaHorario(color: .red, etiqueta: Textos.pico, valor: info.ventanasPico.joined(separator: "  ·  "))
                FilaHorario(color: .green, etiqueta: Textos.valle, valor: Textos.restoDelDia)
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
                .frame(minWidth: 60, alignment: .leading)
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
        Tarjeta(titulo: Textos.proximosCambios, icono: "clock") {
            if cambios.isEmpty {
                Text(Textos.sinCambios)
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
                        Text(DeepSeekSchedule.horaLocal(cambio.fecha))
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
