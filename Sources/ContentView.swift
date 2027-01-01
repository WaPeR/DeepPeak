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
        VStack(spacing: 0) {
            cabecera

            TimelineView(.periodic(from: .now, by: 1)) { contexto in
                let ahora = contexto.date
                let tarifa = DeepSeekSchedule.tarifa(en: ahora)
                let siguiente = DeepSeekSchedule.siguienteTransicion(despues: ahora)
                let anterior = DeepSeekSchedule.anteriorTransicion(antes: ahora)

                ScrollView {
                    contenido(
                        ahora: ahora,
                        tarifa: tarifa,
                        siguiente: siguiente,
                        anterior: anterior
                    )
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
                .background(Circle().fill(Color(.secondarySystemFill)))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private func botonCabecera(_ icono: String, _ etiqueta: String, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: icono)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(etiqueta)
    }

    private func contenido(
        ahora: Date,
        tarifa: Tarifa,
        siguiente: Transicion?,
        anterior: Transicion?
    ) -> some View {
        VStack(spacing: 16) {
            TarjetaEstado(
                tarifa: tarifa,
                ahora: ahora,
                siguiente: siguiente,
                anterior: anterior,
                modelo: ajustes.modeloActivo,
                precios: ajustes.precios(para: tarifa),
                mostrarPista: $mostrarPista,
                alAbrirCalculadora: abrirCalculadora
            )
            TarjetaHorarioHoy(ahora: ahora)
            TarjetaProximosCambios(ahora: ahora)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 28)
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
    let anterior: Transicion?
    let modelo: ModeloTarifa
    let precios: PreciosDeepSeek
    @Binding var mostrarPista: Bool
    let alAbrirCalculadora: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                LogoDeepSeek()
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(Textos.horaLocal)
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.78))
                    Text(DeepSeekSchedule.horaLocal(ahora))
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                    Text("China \(DeepSeekSchedule.horaChina(ahora))")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(0.72))
                        .padding(.top, 1)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(Textos.ahoraMismo)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.80))

                Text(Textos.estado(tarifa))
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)

                Label {
                    Text(tarifa.detalle)
                } icon: {
                    Image(systemName: tarifa == .valle ? "arrow.down.circle.fill" : "exclamationmark.circle.fill")
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.92))
            }

            PrecioActual(
                modelo: modelo,
                precios: precios,
                mostrarPista: $mostrarPista,
                alTocar: alAbrirCalculadora
            )

            if let siguiente {
                BloqueProximoCambio(
                    siguiente: siguiente,
                    anterior: anterior,
                    ahora: ahora
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fondo)
        .shadow(color: tarifa.colorOscuro.opacity(0.30), radius: 14, x: 0, y: 8)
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
    }
}

// MARK: - Próximo cambio y progreso del periodo

struct BloqueProximoCambio: View {
    let siguiente: Transicion
    let anterior: Transicion?
    let ahora: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(Textos.cambio(DeepSeekSchedule.horaLocal(siguiente.fecha), siguiente.tarifa))
                    .font(.system(size: 16, weight: .semibold))
                Text(DeepSeekSchedule.cuentaAtras(hasta: siguiente.fecha, desde: ahora))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.84))
            }

            if let inicio = anterior?.fecha {
                barraProgreso(inicio: inicio, fin: siguiente.fecha)
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func barraProgreso(inicio: Date, fin: Date) -> some View {
        let total = fin.timeIntervalSince(inicio)
        let fraccion = total > 0
            ? min(max(ahora.timeIntervalSince(inicio) / total, 0), 1)
            : 0

        return VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.white.opacity(0.22))
                    Capsule()
                        .fill(.white)
                        .frame(width: max(6, geo.size.width * fraccion))
                }
            }
            .frame(height: 6)
            .accessibilityElement()
            .accessibilityLabel(Textos.progresoPeriodo)
            .accessibilityValue("\(Int((fraccion * 100).rounded()))%")

            HStack(spacing: 8) {
                Text(DeepSeekSchedule.horaConDia(inicio, desde: ahora))
                Spacer(minLength: 0)
                Text(DeepSeekSchedule.horaConDia(fin, desde: ahora))
            }
            .font(.system(size: 11, weight: .medium))
            .monospacedDigit()
            .foregroundStyle(.white.opacity(0.78))
        }
    }
}

// MARK: - Precios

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
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 0) {
                PrecioColumna(titulo: Textos.entrada, valor: Textos.precio(precios.entrada))
                separador
                PrecioColumna(titulo: Textos.salida, valor: Textos.precio(precios.salida))
                separador
                PrecioColumna(titulo: Textos.cache, valor: Textos.precio(precios.cache))
            }

            Text("\(modelo.nombreVisible) · \(Textos.porMillon)")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.black.opacity(0.56))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 18)
                .overlay(alignment: .trailing) {
                    Image(systemName: "plus.forwardslash.minus")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.45))
                }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white)
        )
    }

    private var separador: some View {
        Rectangle()
            .fill(Color.black.opacity(0.12))
            .frame(width: 1, height: 28)
    }
}

private struct PrecioBotonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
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
                .foregroundStyle(Color.black.opacity(0.54))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(valor)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color.black.opacity(0.88))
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
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.18))
                .frame(width: 52, height: 52)
            // SwiftWin copia los PNG como recursos sueltos (sin Assets.car), así que
            // la ballena se carga con UIImage(named:) en lugar de Image("Ballena").
            if let ballena = UIImage(named: "Ballena") {
                Image(uiImage: ballena)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 35, height: 27)
            } else {
                Image(systemName: "fish.fill")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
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
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icono)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 20, alignment: .leading)
                Text(titulo)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
            }
            contenido
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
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
            VStack(alignment: .leading, spacing: 12) {
                LineaHorarioDia(ahora: ahora, intervalos: info.intervalosPico)

                VStack(alignment: .leading, spacing: 8) {
                    if info.todoElDiaValle {
                        FilaHorario(
                            color: Tarifa.valle.color,
                            etiqueta: Textos.valle,
                            valor: Textos.detalleTodoElDia(info.motivo)
                        )
                    } else {
                        FilaHorario(
                            color: Tarifa.pico.color,
                            etiqueta: Textos.pico,
                            valor: info.ventanasPico.joined(separator: "  ·  ")
                        )
                        FilaHorario(
                            color: Tarifa.valle.color,
                            etiqueta: Textos.valle,
                            valor: Textos.restoDelDia
                        )
                    }
                }
            }
        }
    }
}

/// Línea de 24 horas: base valle, tramos de pico y marca de la hora actual.
struct LineaHorarioDia: View {
    let ahora: Date
    let intervalos: [DateInterval]

    var body: some View {
        let cal = Calendar.autoupdatingCurrent
        let inicio = cal.startOfDay(for: ahora)
        let fin = cal.date(byAdding: .day, value: 1, to: inicio) ?? inicio.addingTimeInterval(86_400)
        let duracion = max(fin.timeIntervalSince(inicio), 1)
        let fraccionAhora = min(max(ahora.timeIntervalSince(inicio) / duracion, 0), 1)

        VStack(spacing: 6) {
            GeometryReader { geo in
                let ancho = geo.size.width
                ZStack(alignment: .leading) {
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Tarifa.valle.color.opacity(0.42))
                        ForEach(Array(intervalos.enumerated()), id: \.offset) { _, intervalo in
                            let desde = min(max(intervalo.start.timeIntervalSince(inicio) / duracion, 0), 1)
                            let hasta = min(max(intervalo.end.timeIntervalSince(inicio) / duracion, 0), 1)
                            Rectangle()
                                .fill(Tarifa.pico.color)
                                .frame(width: max(2, ancho * (hasta - desde)), height: 14)
                                .offset(x: ancho * desde)
                        }
                    }
                    .frame(height: 14)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))

                    Capsule()
                        .fill(Color(.label))
                        .frame(width: 3, height: 18)
                        .offset(x: max(0, min(ancho - 3, ancho * fraccionAhora - 1.5)))
                }
                .frame(width: ancho, height: 18, alignment: .leading)
            }
            .frame(height: 18)
            .accessibilityHidden(true)

            HStack(spacing: 0) {
                Text("00")
                Spacer()
                Text("06")
                Spacer()
                Text("12")
                Spacer()
                Text("18")
                Spacer()
                Text("24")
            }
            .font(.system(size: 11, weight: .medium))
            .monospacedDigit()
            .foregroundStyle(.secondary)
        }
    }
}

struct FilaHorario: View {
    let color: Color
    let etiqueta: String
    let valor: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .padding(.top, 5)
            Text(etiqueta)
                .font(.system(size: 15, weight: .semibold))
                .frame(minWidth: 64, alignment: .leading)
            Text(valor)
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Próximos cambios

struct TarjetaProximosCambios: View {
    let ahora: Date

    var body: some View {
        let cambios = Array(DeepSeekSchedule.transiciones(desde: ahora, dias: 4).prefix(4))
        let grupos = agrupar(cambios)
        Tarjeta(titulo: Textos.proximosCambios, icono: "clock") {
            if cambios.isEmpty {
                Text(Textos.sinCambios)
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(grupos.enumerated()), id: \.offset) { _, grupo in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(grupo.dia)
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.secondary)
                            VStack(spacing: 10) {
                                ForEach(Array(grupo.cambios.enumerated()), id: \.offset) { _, cambio in
                                    FilaCambio(cambio: cambio)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func agrupar(_ cambios: [Transicion]) -> [(dia: String, cambios: [Transicion])] {
        var grupos: [(dia: String, cambios: [Transicion])] = []
        for cambio in cambios {
            let dia = DeepSeekSchedule.etiquetaDia(cambio.fecha, desde: ahora)
            if let indice = grupos.indices.last, grupos[indice].dia == dia {
                grupos[indice].cambios.append(cambio)
            } else {
                grupos.append((dia: dia, cambios: [cambio]))
            }
        }
        return grupos
    }
}

struct FilaCambio: View {
    let cambio: Transicion

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(cambio.tarifa.color)
                .frame(width: 8, height: 8)
            Text(DeepSeekSchedule.horaLocal(cambio.fecha))
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Spacer(minLength: 0)
            Text(cambio.tarifa.corto)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(cambio.tarifa.color)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(cambio.tarifa.color.opacity(0.15)))
        }
    }
}
