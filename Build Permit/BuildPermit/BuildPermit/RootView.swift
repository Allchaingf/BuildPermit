import SwiftUI

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                LaunchView(isVisible: $showSplash)
                    .transition(.opacity)
            } else if !hasCompletedOnboarding {
                OnboardingView()
                    .transition(.move(edge: .trailing))
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showSplash)
        .animation(.easeInOut(duration: 0.4), value: hasCompletedOnboarding)
    }
}

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tag(0)
                ProjectsView()
                    .tag(1)
                DocumentHubView()
                    .tag(2)
                TasksView()
                    .tag(3)
                SettingsView()
                    .tag(4)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var appState: AppState

    private let items: [(icon: String, label: String)] = [
        ("square.grid.2x2.fill", "Dashboard"),
        ("folder.fill", "Projects"),
        ("doc.fill", "Documents"),
        ("checklist", "Tasks"),
        ("gearshape.fill", "Settings")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { idx in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = idx
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if selectedTab == idx {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.bpYellow.opacity(0.15))
                                    .frame(width: 44, height: 32)
                            }
                            Image(systemName: items[idx].icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(selectedTab == idx ? .bpYellow : .bpInactive)
                                .scaleEffect(selectedTab == idx ? 1.1 : 1.0)
                        }
                        Text(items[idx].label)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(selectedTab == idx ? .bpYellow : .bpInactive)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .background(
            Color.bpCard
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color.bpBorder),
                    alignment: .top
                )
                .shadow(color: Color.black.opacity(0.4), radius: 12, y: -4)
        )
        .padding(.bottom, 0)
    }
}
