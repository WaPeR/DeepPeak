import SwiftUI
import WidgetKit

// MARK: - Colores y textos del widget

extension Tarifa {
    var colorInicioWidget: Color {
        self == .valle
            ? Color(red: 0.10, green: 0.58, blue: 0.33)
            : Color(red: 0.80, green: 0.17, blue: 0.17)
    }

    var colorFinWidget: Color {
        self == .valle
            ? Color(red: 0.04, green: 0.34, blue: 0.20)
            : Color(red: 0.47, green: 0.07, blue: 0.07)
    }

    var iconoEstadoWidget: String {
        self == .valle ? "arrow.down.circle.fill" : "exclamationmark.circle.fill"
    }
}

enum TextosWidget {
    static var nombre: String { "DeepPeak" }

    static var descripcion: String {
        Textos.espanol
            ? "Muestra si DeepSeek está en horario pico o valle y cuándo cambia."
            : "Shows whether DeepSeek is in peak or off-peak hours and when it switches."
    }

    static func estadoCorto(_ tarifa: Tarifa) -> String {
        (tarifa == .valle ? Textos.valle : Textos.pico).uppercased()
    }

    static var prefijoCuentaAtras: String {
        Textos.espanol ? "en " : "in "
    }
}

// MARK: - Timeline

struct EntradaWidget: TimelineEntry {
    let date: Date
    let tarifa: Tarifa
    let siguiente: Transicion?
}

struct ProveedorWidget: TimelineProvider {
    func placeholder(in context: Context) -> EntradaWidget {
        entrada(para: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (EntradaWidget) -> Void) {
        completion(entrada(para: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EntradaWidget>) -> Void) {
        let ahora = Date()
        let limite = ahora.addingTimeInterval(7 * 86_400)
        var entradas: [EntradaWidget] = [entrada(para: ahora)]
        var cursor = ahora

        // Una entrada por cada cambio pico/valle de los próximos 7 días.
        // WidgetKit cambia de entrada justo en cada transición; al final pide un timeline nuevo.
        for _ in 0..<40 {
            guard let siguiente = DeepSeekSchedule.siguienteTransicion(despues: cursor),
                  siguiente.fecha <= limite else { break }
            cursor = siguiente.fecha
            entradas.append(entrada(para: cursor))
        }

        completion(Timeline(entries: entradas, policy: .atEnd))
    }

    private func entrada(para fecha: Date) -> EntradaWidget {
        EntradaWidget(
            date: fecha,
            tarifa: DeepSeekSchedule.tarifa(en: fecha),
            siguiente: DeepSeekSchedule.siguienteTransicion(despues: fecha)
        )
    }
}

// MARK: - Vistas

struct VistaWidget: View {
    let entrada: EntradaWidget
    @Environment(\.widgetFamily) private var familia

    var body: some View {
        Group {
            if familia == .systemSmall {
                VistaWidgetPequeno(entrada: entrada)
            } else {
                VistaWidgetMediano(entrada: entrada)
            }
        }
        .environment(\.locale, Textos.locale)
        .containerBackground(for: .widget) {
            FondoWidget(tarifa: entrada.tarifa)
        }
    }
}

struct FondoWidget: View {
    let tarifa: Tarifa

    var body: some View {
        LinearGradient(
            colors: [tarifa.colorInicioWidget, tarifa.colorFinWidget],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct LogoBallenaWidget: View {
    var tamano: CGFloat = 30

    var body: some View {
        Image("Ballena")
            .resizable()
            .scaledToFit()
            .frame(width: tamano * 0.72, height: tamano * 0.72)
            .frame(width: tamano, height: tamano)
            .background(
                RoundedRectangle(cornerRadius: tamano * 0.30, style: .continuous)
                    .fill(.white.opacity(0.18))
            )
    }
}

struct VistaWidgetPequeno: View {
    let entrada: EntradaWidget

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 4) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(Textos.ahoraMismo)
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.2)
                        .foregroundStyle(.white.opacity(0.80))
                        .lineLimit(1)
                    Text(TextosWidget.estadoCorto(entrada.tarifa))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }
                Spacer(minLength: 4)
                LogoBallenaWidget(tamano: 32)
            }

            Spacer(minLength: 4)

            Label(entrada.tarifa.detalle, systemImage: entrada.tarifa.iconoEstadoWidget)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }
}

struct VistaWidgetMediano: View {
    let entrada: EntradaWidget

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(Textos.ahoraMismo)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.80))
                    .lineLimit(1)
                Spacer(minLength: 8)
                LogoBallenaWidget(tamano: 24)
            }

            Spacer(minLength: 4)

            Text(Textos.estado(entrada.tarifa))
                .font(.system(size: 21, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.78)
                .fixedSize(horizontal: false, vertical: true)

            Label(entrada.tarifa.detalle, systemImage: entrada.tarifa.iconoEstadoWidget)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 3)

            if let siguiente = entrada.siguiente {
                Spacer(minLength: 4)
                if let inicio = DeepSeekSchedule.anteriorTransicion(antes: entrada.date)?.fecha {
                    BarraProgresoWidget(ahora: entrada.date, inicio: inicio, fin: siguiente.fecha)
                        .padding(.bottom, 6)
                }
                (Text(Textos.cambio(DeepSeekSchedule.horaLocal(siguiente.fecha), siguiente.tarifa))
                    + Text(" (")
                    + Text(TextosWidget.prefijoCuentaAtras)
                    + Text(siguiente.fecha, style: .relative)
                    + Text(")"))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }
}

struct BarraProgresoWidget: View {
    let ahora: Date
    let inicio: Date
    let fin: Date

    var body: some View {
        let total = fin.timeIntervalSince(inicio)
        let fraccion = total > 0
            ? min(max(ahora.timeIntervalSince(inicio) / total, 0), 1)
            : 0

        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.22))
                Capsule()
                    .fill(.white)
                    .frame(width: max(5, geo.size.width * fraccion))
            }
        }
        .frame(height: 5)
        .accessibilityLabel(Textos.progresoPeriodo)
        .accessibilityValue("\(Int((fraccion * 100).rounded()))%")
    }
}

// MARK: - Widget

struct WidgetDeepPeak: Widget {
    let kind = "DeepPeakWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ProveedorWidget()) { entrada in
            VistaWidget(entrada: entrada)
        }
        .configurationDisplayName(TextosWidget.nombre)
        .description(TextosWidget.descripcion)
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct DeepPeakWidgets: WidgetBundle {
    var body: some Widget {
        WidgetDeepPeak()
    }
}
