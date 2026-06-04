import SwiftUI

enum TabItem: Int, CaseIterable {
    case dashboard, documents, tasks, calendar, settings

    var icon: String {
        switch self {
        case .dashboard: return "square.grid.2x2.fill"
        case .documents: return "doc.fill"
        case .tasks: return "checklist"
        case .calendar: return "calendar"
        case .settings: return "gearshape.fill"
        }
    }
    var label: String {
        switch self {
        case .dashboard: return "Home"
        case .documents: return "Documents"
        case .tasks: return "Tasks"
        case .calendar: return "Calendar"
        case .settings: return "Settings"
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab: TabItem = .dashboard
    @EnvironmentObject var tasksVM: TasksViewModel
    @EnvironmentObject var documentsVM: DocumentsViewModel

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.bgPrimary.ignoresSafeArea()

            TabView(selection: $selectedTab) {
                DashboardView().tag(TabItem.dashboard)
                DocumentHubView().tag(TabItem.documents)
                TasksView().tag(TabItem.tasks)
                CalendarView().tag(TabItem.calendar)
                SettingsView().tag(TabItem.settings)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom tab bar
            CustomTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: TabItem
    @EnvironmentObject var tasksVM: TasksViewModel
    @EnvironmentObject var documentsVM: DocumentsViewModel

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                TabBarItem(tab: tab, selectedTab: $selectedTab, badge: badge(for: tab))
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.separator, lineWidth: 0.5)
                )
                .shadow(color: Color.black.opacity(0.5), radius: 20, y: -4)
        )
    }

    func badge(for tab: TabItem) -> Int {
        switch tab {
        case .tasks: return tasksVM.overdueTasks.count
        case .documents: return documentsVM.expired.count + documentsVM.expiringSoon.count
        default: return 0
        }
    }
}

struct TabBarItem: View {
    let tab: TabItem
    @Binding var selectedTab: TabItem
    var badge: Int = 0
    @State private var pressed = false

    var isSelected: Bool { selectedTab == tab }

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        }) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                        .foregroundColor(isSelected ? .accentY : .textMuted)
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)

                    if badge > 0 {
                        Text("\(badge)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .padding(3)
                            .background(Color.statusErr)
                            .clipShape(Circle())
                            .offset(x: 8, y: -6)
                    }
                }

                Text(tab.label)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular, design: .rounded))
                    .foregroundColor(isSelected ? .accentY : .textMuted)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(pressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: pressed)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
    }
}
