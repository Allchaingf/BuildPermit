import SwiftUI
import Combine

class AppState: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("themeMode") var themeMode: String = "dark" {
        didSet { updateColorScheme() }
    }
    @AppStorage("currency") var currency: String = "USD"
    @AppStorage("units") var units: String = "metric"

    @Published var colorScheme: ColorScheme? = .dark

    init() {
        updateColorScheme()
    }

    func updateColorScheme() {
        switch themeMode {
        case "dark": colorScheme = .dark
        case "light": colorScheme = .light
        default: colorScheme = nil
        }
    }
}
