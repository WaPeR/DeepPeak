import SwiftUI
import Foundation

/// Datos con los que se abre la calculadora: el modelo activo queda fijo mientras la hoja está visible.
struct EntradaCalculadora: Identifiable {
    let id = UUID()
    let modelo: ModeloTarifa
    let tarifaInicial: Tarifa
}

enum CampoCalculadora: String, CaseIterable, Hashable {
    case entrada
    case salida
    case cache

    var titulo: String {
        switch self {
        case .entrada: Textos.tokensEntrada
        case .salida: Textos.tokensSalida
        case .cache: Textos.tokensCache
        }
    }

    var tituloCorto: String {
        switch self {
        case .entrada: Textos.entradaTitulo
        case .salida: Textos.salidaTitulo
        case .cache: Textos.cacheTitulo
        }
    }

    var icono: String {
        switch self {
        case .entrada: "arrow.down.left"
        case .salida: "arrow.up.right"
        case .cache: "memorychip"
        }
    }

    var campoPrecio: CampoPrecio {
        switch self {
        case .entrada: .entrada
        case .salida: .salida
        case .cache: .cache
        }
    }
}

/// Aritmética y formato de la calculadora. Usa `Decimal` para evitar errores de coma flotante.
enum CalculadoraFormato {
    private static let posix = Locale(identifier: "en_US_POSIX")

    static func decimal(_ valor: Double) -> Decimal {
        Decimal(string: String(valor), locale: posix) ?? Decimal(valor)
    }

    static func tokens(_ texto: String) -> Decimal {
        Decimal(string: texto, locale: posix) ?? 0
    }

    static func coste(tokens: Decimal, precioPorMillon: Double) -> Decimal {
        guard tokens > 0 else { return 0 }
        return tokens * decimal(precioPorMillon) / Decimal(1_000_000)
    }

    static func moneda(_ valor: Decimal) -> String {
        if valor > 0, valor < Decimal(string: "0.0000005", locale: posix) ?? 0 {
            return "< $0.000001"
        }
        let formato = NumberFormatter()
        formato.locale = Locale(identifier: "en_US")
        formato.numberStyle = .currency
        formato.currencyCode = "USD"
        formato.currencySymbol = "$"
        formato.minimumFractionDigits = 2
        formato.maximumFractionDigits = 6
        formato.usesGroupingSeparator = true
        return formato.string(from: NSDecimalNumber(decimal: valor)) ?? "$0.00"
    }

    static func entero(_ texto: String) -> String {
        guard let valor = Decimal(string: texto, locale: posix), valor > 0 else { return "0" }
        let formato = NumberFormatter()
        formato.locale = Textos.locale
        formato.numberStyle = .decimal
        formato.maximumFractionDigits = 0
        return formato.string(from: NSDecimalNumber(decimal: valor)) ?? texto
    }
}

struct TotalesCalculadora {
    let entrada: Decimal
    let salida: Decimal
    let cache: Decimal
    let total: Decimal
    let totalAlternativo: Decimal
    let hayTokens: Bool

    init(tokensEntrada: Decimal, tokensSalida: Decimal, tokensCache: Decimal, precios: PreciosDeepSeek, preciosAlternativos: PreciosDeepSeek) {
        entrada = CalculadoraFormato.coste(tokens: tokensEntrada, precioPorMillon: precios.entrada)
        salida = CalculadoraFormato.coste(tokens: tokensSalida, precioPorMillon: precios.salida)
        cache = CalculadoraFormato.coste(tokens: tokensCache, precioPorMillon: precios.cache)
        total = entrada + salida + cache
        totalAlternativo =
            CalculadoraFormato.coste(tokens: tokensEntrada, precioPorMillon: preciosAlternativos.entrada)
            + CalculadoraFormato.coste(tokens: tokensSalida, precioPorMillon: preciosAlternativos.salida)
            + CalculadoraFormato.coste(tokens: tokensCache, precioPorMillon: preciosAlternativos.cache)
        hayTokens = tokensEntrada > 0 || tokensSalida > 0 || tokensCache > 0
    }
}

struct CalculadoraGasto: View {
    let entrada: EntradaCalculadora

    @Environment(\.dismiss) private var dismiss
    @State private var tarifa: Tarifa
    @State private var tokensEntrada = ""
    @State private var tokensSalida = ""
    @State private var tokensCache = ""
    @FocusState private var enfocado: CampoCalculadora?

    init(entrada: EntradaCalculadora) {
        self.entrada = entrada
        _tarifa = State(initialValue: entrada.tarifaInicial)
    }

    var body: some View {
        let preciosActuales = precios
        let totales = totales(precios: preciosActuales)

        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    tarjetaModelo(precios: preciosActuales)
                    tarjetaTotal(totales: totales)
                    tarjetaCampos(precios: preciosActuales)
                    if hayAlgunTexto {
                        tarjetaDesglose(totales: totales, precios: preciosActuales)
                    }
                    pie
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(Textos.calculadoraGasto)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(Textos.limpiar) { limpiar() }
                        .disabled(!hayAlgunTexto)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Textos.listo) { dismiss() }
                }
            }
        }
    }

    // MARK: - Cálculo

    private var precios: PreciosDeepSeek {
        tarifa == .pico ? entrada.modelo.precios : entrada.modelo.precios.mitad
    }

    private var preciosAlternativos: PreciosDeepSeek {
        tarifa == .pico ? entrada.modelo.precios.mitad : entrada.modelo.precios
    }

    private func totales(precios: PreciosDeepSeek) -> TotalesCalculadora {
        TotalesCalculadora(
            tokensEntrada: CalculadoraFormato.tokens(tokensEntrada),
            tokensSalida: CalculadoraFormato.tokens(tokensSalida),
            tokensCache: CalculadoraFormato.tokens(tokensCache),
            precios: precios,
            preciosAlternativos: preciosAlternativos
        )
    }

    private var hayAlgunTexto: Bool {
        !tokensEntrada.isEmpty || !tokensSalida.isEmpty || !tokensCache.isEmpty
    }

    // MARK: - Tarjetas

    private func tarjetaModelo(precios: PreciosDeepSeek) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "cube.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tarifa.color)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(tarifa.color.opacity(0.12)))
                VStack(alignment: .leading, spacing: 1) {
                    Text(entrada.modelo.nombreVisible)
                        .font(.headline)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    Text(Textos.calcTarifasMillon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
            .onTapGesture { enfocado = nil }

            Picker(Textos.tarifa, selection: $tarifa) {
                Text(Textos.pico).tag(Tarifa.pico)
                Text(Textos.valle).tag(Tarifa.valle)
            }
            .pickerStyle(.segmented)
            .accessibilityLabel(Textos.tarifa)

            Text(tarifa.detalle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func tarjetaTotal(totales: TotalesCalculadora) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Textos.gastoTotal)
                .font(.system(size: 11, weight: .bold))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)

            Text(CalculadoraFormato.moneda(totales.total))
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.45)
                .frame(maxWidth: .infinity, alignment: .leading)

            if totales.hayTokens {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 11, weight: .semibold))
                    Text(Textos.calcComparacion(actual: tarifa, alternativo: CalculadoraFormato.moneda(totales.totalAlternativo)))
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onTapGesture { enfocado = nil }
    }

    private func tarjetaCampos(precios: PreciosDeepSeek) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(CampoCalculadora.allCases.enumerated()), id: \.element) { indice, campo in
                filaCampo(campo, precios: precios)
                    .padding(.vertical, 11)
                if indice < CampoCalculadora.allCases.count - 1 {
                    Divider()
                        .padding(.leading, 38)
                }
            }
        }
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func filaCampo(_ campo: CampoCalculadora, precios: PreciosDeepSeek) -> some View {
        let tasa = precios.valor(campo.campoPrecio)
        return HStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: campo.icono)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(tarifa.color)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(tarifa.color.opacity(0.12)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(campo.titulo)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("\(Textos.precio(tasa)) / 1M")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { enfocado = campo }
            Spacer(minLength: 6)
            TextField("0", text: binding(campo))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .frame(maxWidth: 118)
                .focused($enfocado, equals: campo)
                .accessibilityLabel(campo.titulo)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }

    private func tarjetaDesglose(totales: TotalesCalculadora, precios: PreciosDeepSeek) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Textos.desglose)
                .font(.headline)

            filaDesglose(.entrada, coste: totales.entrada, precios: precios)
            filaDesglose(.salida, coste: totales.salida, precios: precios)
            filaDesglose(.cache, coste: totales.cache, precios: precios)

            Divider()

            HStack {
                Text(Textos.gastoTotal)
                    .font(.subheadline.weight(.semibold))
                Spacer(minLength: 8)
                Text(CalculadoraFormato.moneda(totales.total))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture { enfocado = nil }
    }

    private func filaDesglose(_ campo: CampoCalculadora, coste: Decimal, precios: PreciosDeepSeek) -> some View {
        let tasa = precios.valor(campo.campoPrecio)
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(campo.tituloCorto)
                    .font(.subheadline.weight(.medium))
                Text("\(CalculadoraFormato.entero(texto(campo))) tokens × \(Textos.precio(tasa)) / 1M")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            Text(CalculadoraFormato.moneda(coste))
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
        }
    }

    private var pie: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "info.circle")
            Text(Textos.calcPie)
            Spacer(minLength: 0)
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
        .onTapGesture { enfocado = nil }
    }

    // MARK: - Campos de tokens

    private func texto(_ campo: CampoCalculadora) -> String {
        switch campo {
        case .entrada: tokensEntrada
        case .salida: tokensSalida
        case .cache: tokensCache
        }
    }

    private func escribir(_ nuevo: String, en campo: CampoCalculadora) {
        let limpio = String(nuevo.filter { $0 >= "0" && $0 <= "9" }.prefix(15))
        switch campo {
        case .entrada: tokensEntrada = limpio
        case .salida: tokensSalida = limpio
        case .cache: tokensCache = limpio
        }
    }

    private func binding(_ campo: CampoCalculadora) -> Binding<String> {
        Binding(
            get: { texto(campo) },
            set: { escribir($0, en: campo) }
        )
    }

    private func limpiar() {
        tokensEntrada = ""
        tokensSalida = ""
        tokensCache = ""
        enfocado = nil
    }
}

// MARK: - Aviso de primer uso

struct PistaCalculadora: View {
    let alCerrar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "plus.forwardslash.minus")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.accentColor))
                Text(Textos.tipCalcTitulo)
                    .font(.headline)
            }
            Text(Textos.tipCalcCuerpo)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: alCerrar) {
                Text(Textos.entendido)
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .frame(width: 250)
    }
}
