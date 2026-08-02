import AppKit
import SwiftUI
import UserNotifications
import YTNCore
import YTNNotifications

@main
struct YouTubeLiveNotificationsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel()

    var body: some Scene {
        MenuBarExtra {
            MenuContentView()
                .environmentObject(model)
                .onAppear { model.start() }
        } label: {
            Label(AppIdentity.name, systemImage: model.isChecking ? "dot.radiowaves.left.and.right" : "play.rectangle")
                .task { model.start() }
        }
        .menuBarExtraStyle(.menu)

        Window(AppIdentity.name, id: "main") {
            MainView()
                .environmentObject(model)
        }
        .defaultSize(width: 860, height: 620)
        .defaultLaunchBehavior(CommandLine.arguments.contains("--show-window") ? .presented : .suppressed)
        .windowResizability(.contentMinSize)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = self
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        SystemNotificationPolicy.foregroundOptions
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard let value = response.notification.request.content.userInfo["url"] as? String,
              let url = URL(string: value) else { return }
        _ = await MainActor.run { NSWorkspace.shared.open(url) }
    }
}
