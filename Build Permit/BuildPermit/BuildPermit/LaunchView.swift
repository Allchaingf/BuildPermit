import SwiftUI

struct LaunchView: View {
    @Binding var isVisible: Bool

    // Animation states
    @State private var bgGradientAngle: Double = 0
    @State private var showDocLayer = false
    @State private var docScale: [CGFloat] = [0.3, 0.3, 0.3, 0.3]
    @State private var docOpacity: [Double] = [0, 0, 0, 0]
    @State private var docOffset: [CGSize] = [
        CGSize(width: -90, height: -60),
        CGSize(width: 70, height: -90),
        CGSize(width: -80, height: 50),
        CGSize(width: 100, height: 40)
    ]
    @State private var docRotation: [Double] = [-15, 12, -8, 18]
    @State private var stampScale: CGFloat = 0.1
    @State private var stampOpacity: Double = 0
    @State private var logoScale: CGFloat = 0.3
    @State private var logoOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var glowPulse: CGFloat = 0.6
    @State private var isExiting = false
    @State private var exitScale: CGFloat = 1.0
    @State private var exitOpacity: Double = 1.0
    @State private var animTimer: Timer?

    var body: some View {
        ZStack {
            // Phase 1: Background
            ZStack {
                Color.bpBackground.ignoresSafeArea()
                LinearGradient(
                    colors: [Color(hex: "0F172A"), Color(hex: "1A1F2E"), Color(hex: "0F172A")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Subtle grid lines
                GeometryReader { geo in
                    Canvas { context, size in
                        let spacing: CGFloat = 40
                        var x: CGFloat = 0
                        while x < size.width {
                            var path = Path()
                            path.move(to: CGPoint(x: x, y: 0))
                            path.addLine(to: CGPoint(x: x, y: size.height))
                            context.stroke(path, with: .color(Color.bpBorder.opacity(0.2)), lineWidth: 0.5)
                            x += spacing
                        }
                        var y: CGFloat = 0
                        while y < size.height {
                            var path = Path()
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: size.width, y: y))
                            context.stroke(path, with: .color(Color.bpBorder.opacity(0.2)), lineWidth: 0.5)
                            y += spacing
                        }
                    }
                }
                .ignoresSafeArea()
            }

            // Phase 2: Floating document sheets
            ForEach(0..<4, id: \.self) { i in
                DocumentSheet(index: i)
                    .offset(docOffset[i])
                    .rotationEffect(.degrees(docRotation[i]))
                    .scaleEffect(docScale[i])
                    .opacity(docOpacity[i])
            }

            // Center stamp glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.bpYellow.opacity(0.25 * glowPulse), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 120
                    )
                )
                .frame(width: 240, height: 240)
                .scaleEffect(stampScale)
                .opacity(stampOpacity)

            // Phase 3: Logo
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [Color.bpYellow, Color.bpOrange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 96, height: 96)
                        .shadow(color: Color.bpYellow.opacity(0.5), radius: 24, x: 0, y: 8)

                    Image(systemName: "doc.badge.checkmark")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(Color(hex: "0F172A"))
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 6) {
                    Text("Build Permit")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.bpTextPrimary)

                    Text("Smart repair assistant")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.bpInactive)
                        .tracking(1.5)
                }
                .offset(y: titleOffset)
                .opacity(titleOpacity)
            }
        }
        .scaleEffect(exitScale)
        .opacity(exitOpacity)
        .onAppear {
            runSplashSequence()
        }
        .onDisappear {
            animTimer?.invalidate()
            animTimer = nil
            resetAll()
        }
    }

    private func runSplashSequence() {
        // Phase 1: bg already visible
        // Phase 2 (0.3s): docs float in
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                for i in 0..<4 {
                    docScale[i] = 1.0
                    docOpacity[i] = 0.6
                }
                stampScale = 1.0
                stampOpacity = 1.0
            }
            startGlowPulse()
            startDocFloat()
        }

        // Phase 3 (1.0s): logo + title
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) {
                logoScale = 1.0
                logoOpacity = 1.0
                titleOffset = 0
                titleOpacity = 1.0
            }
        }

        // Phase 4 (2.8s): exit
        animTimer = Timer.scheduledTimer(withTimeInterval: 2.8, repeats: false) { _ {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                exitScale = 1.3
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                isVisible = false
            }
        }}
    }

    private func startGlowPulse() {
        withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
            glowPulse = 1.0
        }
    }

    private func startDocFloat() {
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            docRotation = [-12, 15, -10, 14]
            docOffset = [
                CGSize(width: -85, height: -70),
                CGSize(width: 75, height: -80),
                CGSize(width: -75, height: 60),
                CGSize(width: 95, height: 50)
            ]
        }
    }

    private func resetAll() {
        bgGradientAngle = 0
        showDocLayer = false
        docScale = [0.3, 0.3, 0.3, 0.3]
        docOpacity = [0, 0, 0, 0]
        stampScale = 0.1
        stampOpacity = 0
        logoScale = 0.3
        logoOpacity = 0
        titleOffset = 30
        titleOpacity = 0
        glowPulse = 0.6
        isExiting = false
        exitScale = 1.0
        exitOpacity = 1.0
    }
}

struct DocumentSheet: View {
    let index: Int
    private let icons = ["doc.text", "doc.badge.checkmark", "signature", "receipt"]
    private let colors: [Color] = [.bpYellow, .bpBlue, .bpOrange, .bpGreen]

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.bpCard)
                .frame(width: 72, height: 90)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.bpBorder, lineWidth: 1)
                )

            VStack(spacing: 6) {
                Image(systemName: icons[index])
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(colors[index])

                ForEach(0..<3) { _ in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.bpBorder)
                        .frame(width: 44, height: 4)
                }
            }
        }
        .shadow(color: Color.black.opacity(0.5), radius: 12)
    }
}
