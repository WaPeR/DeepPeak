import Foundation
import UserNotifications

/// Enseña las notificaciones también con la app abierta.
final class DelegadoNotificaciones: NSObject, UNUserNotificationCenterDelegate {
    static let compartido = DelegadoNotificaciones()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}

@MainActor
final class NotificationScheduler: ObservableObject {
    @Published var autorizado = false
    @Published var programadas = 0
    @Published var ultimoError: String?

    /// Cuántos días hacia delante se programan avisos. iOS limita a 64 notificaciones pendientes.
    private let diasDeAntelacion = 6

    func refrescarPermiso() async {
        let estado = await UNUserNotificationCenter.current().notificationSettings()
        autorizado = estado.authorizationStatus == .authorized || estado.authorizationStatus == .provisional
    }

    @discardableResult
    func pedirPermiso() async -> Bool {
        do {
            let concedido = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            autorizado = concedido
            return concedido
        } catch {
            ultimoError = error.localizedDescription
            return false
        }
    }

    /// Borra los avisos pendientes y los vuelve a calcular desde ahora.
    func reprogramar(ajustes: Ajustes) async {
        let centro = UNUserNotificationCenter.current()
        centro.removeAllPendingNotificationRequests()
        programadas = 0
        guard ajustes.avisosActivos else { return }

        let ahora = Date()
        var peticiones: [UNNotificationRequest] = []

        for t in DeepSeekSchedule.transiciones(desde: ahora, dias: diasDeAntelacion) {
            let hora = DeepSeekSchedule.horaEspana(t.fecha)
            let sello = Int(t.fecha.timeIntervalSince1970)

            if ajustes.avisarAlCambiar {
                let contenido = UNMutableNotificationContent()
                contenido.title = t.tarifa == .pico ? "Empieza el horario pico" : "Vuelve el horario valle"
                contenido.body = t.tarifa == .pico
                    ? "Desde las \(hora) DeepSeek cobra precio completo."
                    : "Desde las \(hora) DeepSeek vuelve al 50% de descuento."
                contenido.sound = ajustes.conSonido ? .default : nil

                let intervalo = t.fecha.timeIntervalSince(ahora)
                if intervalo > 1 {
                    peticiones.append(UNNotificationRequest(
                        identifier: "cambio-\(sello)",
                        content: contenido,
                        trigger: UNTimeIntervalNotificationTrigger(timeInterval: intervalo, repeats: false)
                    ))
                }
            }

            if ajustes.avisarAntes {
                let minutos = ajustes.minutosAntes
                let contenido = UNMutableNotificationContent()
                contenido.title = "En \(minutos) min cambia la tarifa"
                contenido.body = t.tarifa == .pico
                    ? "A las \(hora) empieza el horario pico."
                    : "A las \(hora) vuelve el horario valle."
                contenido.sound = ajustes.conSonido ? .default : nil

                let intervalo = t.fecha.timeIntervalSince(ahora) - Double(minutos) * 60
                if intervalo > 1 {
                    peticiones.append(UNNotificationRequest(
                        identifier: "aviso-\(sello)",
                        content: contenido,
                        trigger: UNTimeIntervalNotificationTrigger(timeInterval: intervalo, repeats: false)
                    ))
                }
            }
        }

        // Margen bajo el límite de 64 notificaciones pendientes de iOS.
        let recortadas = Array(peticiones.prefix(60))
        for peticion in recortadas {
            do {
                try await centro.add(peticion)
            } catch {
                ultimoError = error.localizedDescription
            }
        }
        programadas = recortadas.count
    }

    func borrarTodas() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        programadas = 0
    }
}
