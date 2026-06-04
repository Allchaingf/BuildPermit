import SwiftUI
import UserNotifications

// MARK: - Section Header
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
                .font(BPFont.heading(14))
                .foregroundColor(.textPrimary)
        }
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let label: String
    let value: String
    var valueColor: Color = .textPrimary

    var body: some View {
        HStack {
            Text(label)
                .font(BPFont.body(13))
                .foregroundColor(.textMuted)
            Spacer()
            Text(value)
                .font(BPFont.heading(13))
                .foregroundColor(valueColor)
        }
        .padding(12)
        .background(Color.bgPrimary)
        .cornerRadius(10)
    }
}

// MARK: - Category Pill
struct CategoryPill: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 12))
                Text(label).font(BPFont.heading(13))
            }
            .foregroundColor(isSelected ? .bgPrimary : .textSecondary)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(isSelected ? color : Color.cardBg)
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Project Progress Row (Reports)
struct ProjectProgressRow: View {
    let project: BPProject
    let animate: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(project.name)
                    .font(BPFont.body(13))
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                Spacer()
                Text("\(Int(project.progress * 100))%")
                    .font(BPFont.heading(12))
                    .foregroundColor(.accentY)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.separator).frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [.accentY, .accentO], startPoint: .leading, endPoint: .trailing))
                        .frame(width: animate ? geo.size.width * project.progress : 0, height: 8)
                        .animation(.easeOut(duration: 0.8), value: animate)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Nav Row (Settings)
struct NavRow: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(BPFont.body(15))
                    .foregroundColor(.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.textMuted)
            }
            .padding(.horizontal, 16).padding(.vertical, 13)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Activity View (Share Sheet)
struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Set Reminder View
struct SetReminderView: View {
    @EnvironmentObject var notificationsVM: NotificationsViewModel
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var date = Date().addingTimeInterval(86400)

    var body: some View {
        NavigationView {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                VStack(spacing: 16) {
                    BPTextField(label: "Reminder Title", text: $title, placeholder: "e.g. Renew building permit")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Date & Time")
                            .font(BPFont.caption(12))
                            .foregroundColor(.textMuted)
                        DatePicker("", selection: $date, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(CompactDatePickerStyle())
                            .colorScheme(.dark)
                            .padding(12)
                            .background(Color.bgSoft)
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.separator, lineWidth: 0.5))
                    }
                    Spacer()
                    BPPrimaryButton(title: "Set Reminder", icon: "bell.fill") {
                        notificationsVM.scheduleDeadlineNotification(
                            title: "Build Permit",
                            body: title.isEmpty ? "Reminder" : title,
                            date: date,
                            id: UUID().uuidString
                        )
                        dismiss()
                    }
                }
                .padding(16)
            }
            .navigationTitle("Set Reminder").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.accentY)
                }
            }
        }
    }
}
