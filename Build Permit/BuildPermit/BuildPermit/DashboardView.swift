import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAddProject = false
    @State private var showQuickCheck = false
    @State private var showReport = false
    @State private var animateProgress = false

    private var activeProjects: [Project] { appState.projects.filter { $0.status == .active } }
    private var todayTasks: [AppTask] { appState.todayTasks() }
    private var warnings: [Document] { appState.documentsExpiringSoon() + appState.expiredDocuments() }
    private var overdueTasks: [AppTask] { appState.overdueTasks() }

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Build Permit")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(.bpTextPrimary)
                                Text("Document Control Center")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.bpInactive)
                            }
                            Spacer()
                            ZStack {
                                Circle()
                                    .fill(Color.bpYellow.opacity(0.15))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "doc.badge.checkmark")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundColor(.bpYellow)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)

                        // Active Project Card
                        if let project = activeProjects.first {
                            ActiveProjectCard(project: project, animate: animateProgress)
                                .padding(.horizontal, 16)
                        } else {
                            EmptyProjectCard()
                                .padding(.horizontal, 16)
                        }

                        // Stats row
                        HStack(spacing: 12) {
                            StatMini(
                                icon: "doc.fill",
                                value: "\(appState.documents.count)",
                                label: "Documents",
                                color: .bpBlue
                            )
                            StatMini(
                                icon: "checklist",
                                value: "\(todayTasks.count)",
                                label: "Today",
                                color: .bpYellow
                            )
                            StatMini(
                                icon: "exclamationmark.triangle.fill",
                                value: "\(warnings.count)",
                                label: "Warnings",
                                color: warnings.isEmpty ? .bpGreen : .bpRed
                            )
                        }
                        .padding(.horizontal, 16)

                        // Today Actions
                        if !todayTasks.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(title: "Today Actions", icon: "bolt.fill", color: .bpYellow)
                                ForEach(todayTasks.prefix(3)) { task in
                                    DashTaskRow(task: task)
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        // Warnings
                        if !warnings.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(title: "Warnings", icon: "exclamationmark.triangle.fill", color: .bpOrange)
                                ForEach(warnings.prefix(3)) { doc in
                                    DocumentWarningRow(document: doc)
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        // Overdue Tasks
                        if !overdueTasks.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(title: "Overdue", icon: "clock.badge.exclamationmark", color: .bpRed)
                                ForEach(overdueTasks.prefix(3)) { task in
                                    DashTaskRow(task: task, overdue: true)
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        // Progress per project
                        if !appState.projects.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader(title: "Progress", icon: "chart.bar.fill", color: .bpBlue)
                                ForEach(appState.projects.filter { $0.status == .active }) { project in
                                    ProjectProgressRow(project: project, animate: animateProgress)
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        // Action buttons
                        HStack(spacing: 12) {
                            DashButton(icon: "plus.circle.fill", label: "Add Project", color: .bpYellow) {
                                showAddProject = true
                            }
                            DashButton(icon: "checkmark.circle.fill", label: "Quick Check", color: .bpBlue) {
                                showQuickCheck = true
                            }
                            DashButton(icon: "chart.bar.doc.horizontal", label: "Report", color: .bpOrange) {
                                showReport = true
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(isPresented: $showAddProject) {
            AddProjectView()
        }
        .sheet(isPresented: $showQuickCheck) {
            QuickCheckView()
        }
        .sheet(isPresented: $showReport) {
            ReportsView()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.8)) {
                    animateProgress = true
                }
            }
        }
    }
}

// MARK: - Sub-components
struct ActiveProjectCard: View {
    let project: Project
    let animate: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Project")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.bpYellow)
                        .tracking(1.2)
                    Text(project.name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.bpTextPrimary)
                }
                Spacer()
                StatusBadge(status: project.status.rawValue, color: project.status.color)
            }

            HStack(spacing: 6) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.bpInactive)
                Text(project.address)
                    .font(.system(size: 13))
                    .foregroundColor(.bpTextSecondary)
                    .lineLimit(1)
            }

            // Progress
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Rooms Progress")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.bpInactive)
                    Spacer()
                    Text("\(Int(project.progressPercent * 100))%")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.bpYellow)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.bpBorder)
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [.bpYellow, .bpOrange],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .frame(width: animate ? geo.size.width * project.progressPercent : 0, height: 6)
                    }
                }
                .frame(height: 6)
            }

            HStack(spacing: 16) {
                Label("\(project.rooms.count) rooms", systemImage: "square.grid.2x2")
                    .font(.system(size: 12))
                    .foregroundColor(.bpTextSecondary)
                Label("Since \(project.startDate.formatted(.dateTime.month(.abbreviated).day()))", systemImage: "calendar")
                    .font(.system(size: 12))
                    .foregroundColor(.bpTextSecondary)
            }
        }
        .padding(18)
        .background(Color.bpCard)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.bpYellow.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.bpYellow.opacity(0.08), radius: 16)
    }
}

struct EmptyProjectCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 36))
                .foregroundColor(.bpYellow)
            Text("No active projects")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.bpTextPrimary)
            Text("Tap Add Project to get started")
                .font(.system(size: 14))
                .foregroundColor(.bpInactive)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(Color.bpCard)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.bpBorder, lineWidth: 1)
        )
    }
}

struct StatMini: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.bpTextPrimary)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.bpInactive)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.bpCard)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.bpBorder, lineWidth: 1)
        )
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.bpTextPrimary)
        }
    }
}

struct DashTaskRow: View {
    @EnvironmentObject var appState: AppState
    let task: AppTask
    var overdue: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(overdue ? Color.bpRed.opacity(0.15) : Color.bpYellow.opacity(0.15))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: overdue ? "clock.badge.exclamationmark" : "checkmark.circle")
                        .font(.system(size: 16))
                        .foregroundColor(overdue ? .bpRed : .bpYellow)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.bpTextPrimary)
                    .lineLimit(1)
                Text(task.dueDate.formatted(.dateTime.month(.abbreviated).day().hour().minute()))
                    .font(.system(size: 12))
                    .foregroundColor(overdue ? .bpRed : .bpInactive)
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    appState.completeTask(task.id)
                }
            } label: {
                Text("Done")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "0F172A"))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.bpGreen)
                    .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.bpCard)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.bpBorder, lineWidth: 1)
        )
    }
}

struct DocumentWarningRow: View {
    let document: Document

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(document.isExpired ? Color.bpRed.opacity(0.15) : Color.bpOrange.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: document.isExpired ? "xmark.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(document.isExpired ? .bpRed : .bpOrange)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(document.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.bpTextPrimary)
                    .lineLimit(1)
                if document.isExpired {
                    Text("EXPIRED")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.bpRed)
                } else if let days = document.daysUntilExpiry {
                    Text("Expires in \(days) day\(days == 1 ? "" : "s")")
                        .font(.system(size: 12))
                        .foregroundColor(.bpOrange)
                }
            }

            Spacer()

            Text(document.category.rawValue)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(document.category.color)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(document.category.color.opacity(0.15))
                .cornerRadius(6)
        }
        .padding(12)
        .background(Color.bpCard)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(document.isExpired ? Color.bpRed.opacity(0.3) : Color.bpOrange.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ProjectProgressRow: View {
    let project: Project
    let animate: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(project.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.bpTextPrimary)
                    Spacer()
                    Text("\(Int(project.progressPercent * 100))%")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.bpYellow)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.bpBorder)
                            .frame(height: 5)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(LinearGradient(colors: [.bpYellow, .bpOrange], startPoint: .leading, endPoint: .trailing))
                            .frame(width: animate ? geo.size.width * project.progressPercent : 0, height: 5)
                    }
                }
                .frame(height: 5)
            }
        }
        .padding(12)
        .background(Color.bpCard)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
    }
}

struct DashButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) { pressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { pressed = false }
            }
            action()
        }) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.bpTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.bpCard)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
        .scaleEffect(pressed ? 0.95 : 1.0)
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatusBadge: View {
    let status: String
    let color: Color

    var body: some View {
        Text(status)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(8)
    }
}

// MARK: - Quick Check
struct QuickCheckView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        // Summary
                        VStack(spacing: 12) {
                            CheckRow(label: "Active projects", value: "\(appState.projects.filter { $0.status == .active }.count)", ok: appState.projects.filter { $0.status == .active }.count > 0)
                            CheckRow(label: "Documents expiring soon", value: "\(appState.documentsExpiringSoon().count)", ok: appState.documentsExpiringSoon().isEmpty)
                            CheckRow(label: "Expired documents", value: "\(appState.expiredDocuments().count)", ok: appState.expiredDocuments().isEmpty)
                            CheckRow(label: "Overdue tasks", value: "\(appState.overdueTasks().count)", ok: appState.overdueTasks().isEmpty)
                            CheckRow(label: "Tasks due today", value: "\(appState.todayTasks().count)", ok: true)
                            CheckRow(label: "Total documents", value: "\(appState.documents.count)", ok: true)
                        }
                        .padding(16)
                        .background(Color.bpCard)
                        .cornerRadius(16)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Quick Check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.bpYellow)
                }
            }
        }
    }
}

struct CheckRow: View {
    let label: String
    let value: String
    let ok: Bool

    var body: some View {
        HStack {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundColor(ok ? .bpGreen : .bpRed)
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.bpTextSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.bpTextPrimary)
        }
        .padding(.vertical, 4)
    }
}
