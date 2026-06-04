import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSplash = true
    @State private var splashDone = false

    var body: some View {
        ZStack {
            if showSplash {
                SplashView(onComplete: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showSplash = false
                        splashDone = true
                    }
                })
                .transition(.opacity)
                .zIndex(1)
            } else {
                if !appState.hasCompletedOnboarding {
                    OnboardingView()
                        .transition(.opacity)
                } else {
                    MainTabView()
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showSplash)
        .animation(.easeInOut(duration: 0.4), value: appState.hasCompletedOnboarding)
    }
}
