import SwiftUI

struct SplashView: View {
    var onComplete: () -> Void

    @State private var isVisible = true
    // Phase 1 - background
    @State private var bgGradientShift = false
    // Phase 2 - floating document layers
    @State private var doc1Offset: CGFloat = 60
    @State private var doc1Opacity: Double = 0
    @State private var doc1Rotation: Double = -15
    @State private var doc2Offset: CGFloat = 40
    @State private var doc2Opacity: Double = 0
    @State private var doc2Rotation: Double = 10
    @State private var doc3Offset: CGFloat = 50
    @State private var doc3Opacity: Double = 0
    @State private var doc3Rotation: Double = -5
    // Floating animation
    @State private var floatCycle = false
    // Phase 3 - logo
    @State private var logoScale: CGFloat = 0.3
    @State private var logoOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    // Phase 4 - exit
    @State private var exitScale: CGFloat = 1.0
    @State private var exitOpacity: Double = 1.0
    // Glow
    @State private var glowPulse = false

    var body: some View {
        ZStack {
            // LAYER 1: Background gradient
            LinearGradient(
                colors: bgGradientShift
                    ? [Color(hex: "#0F172A"), Color(hex: "#1A1F2E"), Color(hex: "#111827")]
                    : [Color(hex: "#111827"), Color(hex: "#0F172A"), Color(hex: "#0D1117")],
                startPoint: bgGradientShift ? .topLeading : .bottomTrailing,
                endPoint: bgGradientShift ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()
            .animation(.linear(duration: 3).repeatForever(autoreverses: true), value: bgGradientShift)

            // Grid pattern overlay
            GeometryReader { geo in
                Canvas { context, size in
                    let spacing: CGFloat = 40
                    var x: CGFloat = 0
                    while x < size.width {
                        var y: CGFloat = 0
                        while y < size.height {
                            context.fill(
                                Path(ellipseIn: CGRect(x: x, y: y, width: 1.5, height: 1.5)),
                                with: .color(Color.white.opacity(0.04))
                            )
                            y += spacing
                        }
                        x += spacing
                    }
                }
            }
            .ignoresSafeArea()

            // LAYER 2: Floating document cards
            ZStack {
                // Doc 1 - permit
                SplashDocCard(icon: "checkmark.seal.fill", color: .accentY, label: "Permit", rotation: doc1Rotation + (floatCycle ? 2 : -2))
                    .offset(x: -90, y: doc1Offset + (floatCycle ? -8 : 8))
                    .opacity(doc1Opacity)

                // Doc 2 - contract
                SplashDocCard(icon: "doc.text.fill", color: .accentB, label: "Contract", rotation: doc2Rotation + (floatCycle ? -3 : 3))
                    .offset(x: 80, y: doc2Offset + (floatCycle ? 10 : -10))
                    .opacity(doc2Opacity)

                // Doc 3 - warranty
                SplashDocCard(icon: "shield.fill", color: .statusOk, label: "Warranty", rotation: doc3Rotation + (floatCycle ? 1 : -1))
                    .offset(x: 0, y: doc3Offset + (floatCycle ? -6 : 6))
                    .opacity(doc3Opacity)
            }
            .offset(y: -60)

            // LAYER 3: Central logo + text
            VStack(spacing: 0) {
                Spacer()

                // Glow behind logo
                Circle()
                    .fill(Color.accentY.opacity(glowPulse ? 0.20 : 0.10))
                    .frame(width: 120, height: 120)
                    .blur(radius: 30)

                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [Color.accentY, Color.accentO],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 80, height: 80)
                        .shadow(color: Color.accentY.opacity(0.5), radius: 20)

                    Image(systemName: "doc.badge.gearshape.fill")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.bgPrimary)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
                .offset(y: -60)

                VStack(spacing: 8) {
                    Text("Build Permit")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.textPrimary)
                        .offset(y: titleOffset)
                        .opacity(titleOpacity)

                    Text("Smart repair assistant")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.textMuted)
                        .opacity(subtitleOpacity)
                }
                .offset(y: -50)

                Spacer()
            }

        }
        .scaleEffect(exitScale)
        .opacity(exitOpacity)
        .onAppear {
            runSplashSequence()
        }
        .onDisappear {
            isVisible = false
            bgGradientShift = false
            floatCycle = false
            glowPulse = false
        }
    }

    func runSplashSequence() {
        // Phase 1: Background builds (0–0.6s)
        withAnimation(.linear(duration: 3).repeatForever(autoreverses: true)) {
            bgGradientShift = true
        }

        // Phase 2: Document cards animate in (0.6–1.4s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                doc1Offset = -120; doc1Opacity = 0.9; doc1Rotation = -12
                doc2Offset = -100; doc2Opacity = 0.8; doc2Rotation = 8
                doc3Offset = -140; doc3Opacity = 0.85; doc3Rotation = -3
            }
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                floatCycle = true
            }
        }

        // Phase 3: Logo entrance (1.4–2.2s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) {
                titleOffset = 0
                titleOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                subtitleOpacity = 1.0
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                glowPulse = true
            }
        }

        // Phase 4: Exit (2.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
            guard isVisible else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                exitScale = 1.08
            }
            withAnimation(.easeIn(duration: 0.35).delay(0.15)) {
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                onComplete()
            }
        }
    }
}

struct SplashDocCard: View {
    let icon: String
    let color: Color
    let label: String
    var rotation: Double

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundColor(.textSecondary)
        }
        .frame(width: 72, height: 68)
        .background(Color.cardBg)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: color.opacity(0.2), radius: 10)
        .rotationEffect(.degrees(rotation))
    }
}
