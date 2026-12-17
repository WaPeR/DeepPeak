import SwiftUI
import UserNotifications

@main
struct DeepSeekTarifaApp: App {
    @StateObject private var ajustes = Ajustes()
    @StateObject private var notificaciones = NotificationScheduler()

    init() {
        UNUserNotificationCenter.current().delegate = DelegadoNotificaciones.compartido
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ajustes)
                .environmentObject(notificaciones)
        }
    }
}
