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
                ForEach(options, id: \.self) { opt in
                    Text(opt).tag(opt)
                }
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
