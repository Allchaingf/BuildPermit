import SwiftUI

// MARK: - Shared Input Components
struct BPTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.bpInactive)
                .tracking(0.5)
            TextField(placeholder, text: $text)
                .font(.system(size: 15))
                .foregroundColor(.bpTextPrimary)
                .accentColor(.bpYellow)
                .keyboardType(keyboardType)
                .padding(14)
                .background(Color.bpCard)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
        }
    }
}

struct BPPicker: View {
    let label: String
    @Binding var selection: String
    let options: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.bpInactive)
                .tracking(0.5)
            Picker("", selection: $selection) {
                ForEach(options, id: \.self) { opt in Text(opt).tag(opt) }
            }
            .pickerStyle(MenuPickerStyle())
            .accentColor(.bpYellow)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.bpCard)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
        }
    }
}

struct BPTextArea: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.bpInactive)
                .tracking(0.5)
            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .font(.system(size: 15))
                    .foregroundColor(.bpTextPrimary)
                    .accentColor(.bpYellow)
                    .frame(minHeight: 90)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 15))
                        .foregroundColor(.bpInactive)
                        .padding(.top, 8)
                        .padding(.leading, 5)
                        .allowsHitTesting(false)
                }
            }
            .padding(14)
            .background(Color.bpCard)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
        }
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundColor(color)
            Text(title).font(.system(size: 14, weight: .bold)).foregroundColor(.bpTextPrimary)
        }
    }
}

struct StatusBadge: View {
    let status: String
    let color: Color

    var body: some View {
        Text(status)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(8)
    }
}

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
                Text(label).font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(isSelected ? Color(hex: "0F172A") : .bpTextSecondary)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(isSelected ? color : Color.bpCard)
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var valueColor: Color = Color(hex: "E2E8F0")

    var body: some View {
        HStack {
            Text(label).font(.system(size: 13)).foregroundColor(.bpInactive)
            Spacer()
            Text(value).font(.system(size: 13, weight: .semibold)).foregroundColor(valueColor)
        }
        .padding(12).background(Color.bpBackground).cornerRadius(10)
    }
}

struct ProjectProgressRow: View {
    let project: Project
    let animate: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(project.name).font(.system(size: 13, weight: .medium)).foregroundColor(.bpTextPrimary).lineLimit(1)
                Spacer()
                Text("\(Int(project.progressPercent * 100))%").font(.system(size: 12, weight: .bold)).foregroundColor(.bpYellow)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.bpBorder).frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [.bpYellow, .bpOrange], startPoint: .leading, endPoint: .trailing))
                        .frame(width: animate ? geo.size.width * project.progressPercent : 0, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

struct SetReminderView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var date = Date().addingTimeInterval(86400)
    @State private var type: NotificationType = .deadline

    var body: some View {
        NavigationView {
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                VStack(spacing: 16) {
                    BPTextField(label: "Reminder Title", placeholder: "e.g. Renew building permit", text: $title)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Date & Time").font(.system(size: 12, weight: .semibold)).foregroundColor(.bpInactive)
                        DatePicker("", selection: $date, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(CompactDatePickerStyle()).colorScheme(.dark)
                            .padding(14).background(Color.bpCard).cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.bpBorder, lineWidth: 1))
                    }
                    BPPicker(label: "Type", selection: Binding(
                        get: { type.rawValue },
                        set: { type = NotificationType(rawValue: $0) ?? .deadline }
                    ), options: NotificationType.allCases.map { $0.rawValue })
                    Spacer()
                    Button {
                        let notif = AppNotification(id: UUID(), title: title.isEmpty ? "Reminder" : title, type: type, date: date, isRead: false, relatedId: nil)
                        appState.addNotification(notif)
                        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
                            if granted {
                                let content = UNMutableNotificationContent()
                                content.title = "Build Permit"
                                content.body = notif.title
                                content.sound = .default
                                let trigger = UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year,.month,.day,.hour,.minute], from: date), repeats: false)
                                UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: notif.id.uuidString, content: content, trigger: trigger))
                            }
                        }
                        dismiss()
                    } label: {
                        Text("Set Reminder")
                            .font(.system(size: 17, weight: .bold)).foregroundColor(Color(hex: "0F172A"))
                            .frame(maxWidth: .infinity).frame(height: 52).background(Color.bpYellow).cornerRadius(16)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Set Reminder").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss() }.foregroundColor(.bpYellow) }
            }
        }
    }
}
