import SwiftUI

@main
struct BuildPermitApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var projectsVM = ProjectsViewModel()
    @StateObject private var documentsVM = DocumentsViewModel()
    @StateObject private var tasksVM = TasksViewModel()
    @StateObject private var notificationsVM = NotificationsViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(projectsVM)
                .environmentObject(documentsVM)
                .environmentObject(tasksVM)
                .environmentObject(notificationsVM)
                .preferredColorScheme(appState.colorScheme)
        }
    }
}
