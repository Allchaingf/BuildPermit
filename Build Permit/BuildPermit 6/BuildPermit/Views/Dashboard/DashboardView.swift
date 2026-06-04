import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var projectsVM: ProjectsViewModel
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @EnvironmentObject var tasksVM: TasksViewModel
    @State private var showAddProject = false
    @State private var showReports = false
    @State private var appeared = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Build Permit")
                                    .font(BPFont.display(26))
                                    .foregroundColor(.textPrimary)
                                Text("Document control center")
                                    .font(BPFont.body(14))
                                    .foregroundColor(.textMuted)
                            }
                            Spacer()
                            // Warnings badge
                            if documentsVM.expiringSoon.count + documentsVM.expired.count > 0 {
                                ZStack {
                                    Circle()
                                        .fill(Color.statusErr.opacity(0.15))
                                        .frame(width: 42, height: 42)
                                    Image(systemName: "bell.badge.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.statusErr)
                                    Text("\(documentsVM.expiringSoon.count + documentsVM.expired.count)")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(3)
                                        .background(Color.statusErr)
                                        .clipShape(Circle())
                                        .offset(x: 10, y: -10)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -10)

                        // Quick stats row
                        HStack(spacing: 12) {
                            DashStatCard(value: "\(projectsVM.activeProjects.count)", label: "Projects", icon: "building.2.fill", color: .accentB)
                            DashStatCard(value: "\(documentsVM.documents.count)", label: "Documents", icon: "doc.fill", color: .accentY)
                            DashStatCard(value: "\(tasksVM.pendingTasks.count)", label: "Tasks", icon: "checklist", color: .accentO)
                        }
                        .padding(.horizontal, 16)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 15)

                        // Warnings section
                        if !documentsVM.expiringSoon.isEmpty || !documentsVM.expired.isEmpty {
                            WarningsCard(expiringSoon: documentsVM.expiringSoon, expired: documentsVM.expired)
                                .padding(.horizontal, 16)
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 20)
                        }

                        // Active project
                        if let project = projectsVM.activeProjects.first {
                            ActiveProjectCard(project: project)
                                .padding(.horizontal, 16)
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 20)
                        }

                        // Today's tasks
                        if !tasksVM.todayTasks.isEmpty {
                            TodayActionsCard()
                                .padding(.horizontal, 16)
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 20)
                        }

                        // Quick actions
                        QuickActionsRow(showAddProject: $showAddProject, showReports: $showReports)
                            .padding(.horizontal, 16)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)

                        // Recent documents
                        if !documentsVM.documents.isEmpty {
                            RecentDocumentsSection()
                                .padding(.horizontal, 16)
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 20)
                        }

                        Color.clear.frame(height: 90)
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                appeared = true
            }
        }
        .sheet(isPresented: $showAddProject) {
            AddProjectView()
        }
        .sheet(isPresented: $showReports) {
            ReportsView()
        }
    }
}

struct DashStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        BPCard {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(color)
                Text(value)
                    .font(BPFont.display(24))
                    .foregroundColor(.textPrimary)
                Text(label)
                    .font(BPFont.caption(11))
                    .foregroundColor(.textMuted)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct WarningsCard: View {
    let expiringSoon: [BPDocument]
    let expired: [BPDocument]

    var body: some View {
        BPCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.statusErr)
                    Text("Warnings")
                        .font(BPFont.heading(16))
                        .foregroundColor(.textPrimary)
                }
                ForEach(expired.prefix(2)) { doc in
                    WarningRow(doc: doc, type: "expired")
                }
                ForEach(expiringSoon.prefix(2)) { doc in
                    WarningRow(doc: doc, type: "expiring")
                }
            }
        }
    }
}

struct WarningRow: View {
    let doc: BPDocument
    let type: String

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(type == "expired" ? Color.statusErr : Color.statusWarn)
                .frame(width: 8, height: 8)
            Text(doc.title)
                .font(BPFont.body(14))
                .foregroundColor(.textPrimary)
                .lineLimit(1)
            Spacer()
            Text(type == "expired" ? "Expired" : "Expiring soon")
                .font(BPFont.caption(11))
                .foregroundColor(type == "expired" ? .statusErr : .statusWarn)
        }
    }
}

struct ActiveProjectCard: View {
    let project: BPProject
    @State private var progressAnim: Double = 0

    var body: some View {
        BPCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Active Project")
                            .font(BPFont.caption(11))
                            .foregroundColor(.textMuted)
                        Text(project.name)
                            .font(BPFont.heading(17))
                            .foregroundColor(.textPrimary)
                    }
                    Spacer()
                    StatusBadgeStr(label: project.status.rawValue, color: project.status.color)
                }

                // Progress bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Progress")
                            .font(BPFont.caption(12))
                            .foregroundColor(.textMuted)
                        Spacer()
                        Text("\(Int(project.progress * 100))%")
                            .font(BPFont.mono(13))
                            .foregroundColor(.accentY)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.separator).frame(height: 8)
                            Capsule()
                                .fill(LinearGradient(colors: [.accentY, .accentO], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geo.size.width * progressAnim, height: 8)
                        }
                    }
                    .frame(height: 8)
                }

                HStack(spacing: 16) {
                    Label("\(project.documentCount) docs", systemImage: "doc.fill")
                        .font(BPFont.caption(12))
                        .foregroundColor(.textSecondary)
                    Label("\(project.taskCount) tasks", systemImage: "checklist")
                        .font(BPFont.caption(12))
                        .foregroundColor(.textSecondary)
                    Spacer()
                    Text(project.address)
                        .font(BPFont.caption(11))
                        .foregroundColor(.textMuted)
                        .lineLimit(1)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3)) {
                progressAnim = project.progress
            }
        }
    }
}

struct TodayActionsCard: View {
    @EnvironmentObject var tasksVM: TasksViewModel

    var body: some View {
        BPCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sun.max.fill")
                        .foregroundColor(.accentY)
                    Text("Today's Actions")
                        .font(BPFont.heading(16))
                        .foregroundColor(.textPrimary)
                    Spacer()
                    Text("\(tasksVM.todayTasks.count) tasks")
                        .font(BPFont.caption(12))
                        .foregroundColor(.textMuted)
                }
                ForEach(tasksVM.todayTasks.prefix(3)) { task in
                    HStack(spacing: 10) {
                        Button(action: { tasksVM.markDone(task) }) {
                            Image(systemName: "circle")
                                .font(.system(size: 18))
                                .foregroundColor(.accentY)
                        }
                        Text(task.title)
                            .font(BPFont.body(14))
                            .foregroundColor(.textPrimary)
                        Spacer()
                        StatusBadgeStr(label: task.priority.rawValue, color: task.priority.color)
                    }
                }
            }
        }
    }
}

struct QuickActionsRow: View {
    @Binding var showAddProject: Bool
    @Binding var showReports: Bool
    @EnvironmentObject var documentsVM: DocumentsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)

            HStack(spacing: 12) {
                QuickActionButton(icon: "plus.circle.fill", label: "Add Project", color: .accentB) {
                    showAddProject = true
                }
                QuickActionButton(icon: "checkmark.circle.fill", label: "Checklist", color: .accentY) {
                    // navigate to checklist via notification
                }
                QuickActionButton(icon: "chart.bar.fill", label: "Reports", color: .accentO) {
                    showReports = true
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(color)
                Text(label)
                    .font(BPFont.caption(11))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.cardBg)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(color.opacity(0.2), lineWidth: 1)
            )
            .scaleEffect(pressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: pressed)
    }
}

struct RecentDocumentsSection: View {
    @EnvironmentObject var documentsVM: DocumentsViewModel
    @State private var showDoc: BPDocument? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Documents")
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)

            ForEach(documentsVM.documents.prefix(3)) { doc in
                DocumentRowCard(doc: doc)
                    .onTapGesture { showDoc = doc }
            }
        }
        .sheet(item: $showDoc) { doc in
            DocumentDetailView(doc: doc)
        }
    }
}
