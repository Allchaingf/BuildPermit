import SwiftUI

// MARK: - Color Palette
extension Color {
    // Backgrounds
    static let bgPrimary     = Color(hex: "#0F172A")
    static let bgDeep        = Color(hex: "#111827")
    static let bgSoft        = Color(hex: "#1A1F2E")
    // Cards
    static let cardBg        = Color(hex: "#1E293B")
    static let cardHover     = Color(hex: "#263244")
    static let separator     = Color(hex: "#334155")
    // Accent Yellow
    static let accentY       = Color(hex: "#FACC15")
    static let accentYActive = Color(hex: "#EAB308")
    static let accentYLight  = Color(hex: "#FDE047")
    // Accent Orange
    static let accentO       = Color(hex: "#F97316")
    static let accentOSoft   = Color(hex: "#FB923C")
    static let accentOLight  = Color(hex: "#FDBA74")
    // Accent Blue
    static let accentB       = Color(hex: "#3B82F6")
    static let accentBSoft   = Color(hex: "#60A5FA")
    // Status
    static let statusOk      = Color(hex: "#22C55E")
    static let statusIn      = Color(hex: "#3B82F6")
    static let statusWarn    = Color(hex: "#FACC15")
    static let statusErr     = Color(hex: "#EF4444")
    // Text
    static let textPrimary   = Color(hex: "#F8FAFC")
    static let textSecondary = Color(hex: "#CBD5E1")
    static let textMuted     = Color(hex: "#64748B")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Typography
struct BPFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    static func heading(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func body(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }
    static func caption(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func mono(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
}

// MARK: - Reusable Components

struct BPCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .background(Color.cardBg)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.separator, lineWidth: 0.5)
            )
    }
}

struct BPPrimaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(BPFont.heading(16))
            }
            .foregroundColor(.bgPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.accentY)
            .cornerRadius(12)
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: pressed)
    }
}

struct BPSecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .medium))
                }
                Text(title)
                    .font(BPFont.heading(15))
            }
            .foregroundColor(.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(Color.cardBg)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.separator, lineWidth: 0.5)
            )
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .pressEvents(onPress: { pressed = true }, onRelease: { pressed = false })
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: pressed)
    }
}

struct BPDangerButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(BPFont.heading(15))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Color.statusErr)
                .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BPTextField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)
            TextField(placeholder.isEmpty ? label : placeholder, text: $text)
                .font(BPFont.body(15))
                .foregroundColor(.textPrimary)
                .padding(12)
                .background(Color.bgSoft)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.separator, lineWidth: 0.5)
                )
        }
    }
}

struct BPTextEditor: View {
    let label: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text("Notes...")
                        .font(BPFont.body(15))
                        .foregroundColor(.textMuted)
                        .padding(.top, 9).padding(.leading, 5)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $text)
                    .font(BPFont.body(15))
                    .foregroundColor(.textPrimary)
                    .frame(minHeight: 80)
                    .background(Color.clear)
                    .colorMultiply(Color.bgSoft)
            }
            .padding(8)
            .background(Color.bgSoft)
            .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.separator, lineWidth: 0.5)
                )
        }
    }
}

struct StatusBadge: View {
    let status: DocumentStatus

    var body: some View {
        Text(status.label)
            .font(BPFont.caption(11))
            .foregroundColor(status.color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.color.opacity(0.15))
            .cornerRadius(6)
    }
}

struct StatusBadgeStr: View {
    let label: String
    let color: Color

    var body: some View {
        Text(label)
            .font(BPFont.caption(11))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(6)
    }
}

// MARK: - Press Events Helper
struct PressActions: ViewModifier {
    var onPress: () -> Void
    var onRelease: () -> Void

    func body(content: Content) -> some View {
        content.simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in onPress() }
                .onEnded { _ in onRelease() }
        )
    }
}

extension View {
    func pressEvents(onPress: @escaping () -> Void, onRelease: @escaping () -> Void) -> some View {
        modifier(PressActions(onPress: onPress, onRelease: onRelease))
    }
}
