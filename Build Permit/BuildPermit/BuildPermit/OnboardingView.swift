import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var isExiting = false

    var body: some View {
        ZStack {
            Color.bpBackground.ignoresSafeArea()

            TabView(selection: $currentPage) {
                OnboardingPage1(currentPage: $currentPage)
                    .tag(0)
                OnboardingPage2(currentPage: $currentPage)
                    .tag(1)
                OnboardingPage3(currentPage: $currentPage, onComplete: complete)
                    .tag(2)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

            // Overlay controls
            VStack {
                HStack {
                    Spacer()
                    Button("Skip") {
                        complete()
                    }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.bpInactive)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                }
                .padding(.top, 12)

                Spacer()

                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { idx in
                        Capsule()
                            .fill(idx == currentPage ? Color.bpYellow : Color.bpBorder)
                            .frame(width: idx == currentPage ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .scaleEffect(isExiting ? 0.9 : 1.0)
        .opacity(isExiting ? 0 : 1.0)
    }

    private func complete() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            isExiting = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Page 1: Tap to burst animation
struct OnboardingPage1: View {
    @Binding var currentPage: Int
    @State private var hasBurst = false
    @State private var particles: [ParticleData] = []
    @State private var iconScale: CGFloat = 1.0
    @State private var iconGlow: CGFloat = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.bpBackground, Color.bpDeep],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            // Particles
            ForEach(particles) { p in
                Circle()
                    .fill(p.color)
                    .frame(width: p.size, height: p.size)
                    .offset(p.offset)
                    .opacity(p.opacity)
            }

            VStack(spacing: 32) {
                Spacer()

                // Tappable icon
                ZStack {
                    Circle()
                        .fill(Color.bpYellow.opacity(0.1 + iconGlow * 0.2))
                        .frame(width: 160, height: 160)
                        .scaleEffect(1.0 + iconGlow * 0.1)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.bpYellow, Color.bpOrange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: Color.bpYellow.opacity(0.5), radius: 20)

                    Image(systemName: "doc.text.below.ecg")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(Color(hex: "0F172A"))
                }
                .scaleEffect(iconScale)
                .onTapGesture {
                    burst()
                }

                Text(hasBurst ? "Tap to see!" : "Tap the icon!")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.bpInactive)
                    .animation(.easeInOut, value: hasBurst)

                VStack(spacing: 12) {
                    Text("Understand the problem")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.bpTextPrimary)
                        .multilineTextAlignment(.center)

                    Text("Documents get lost.\nDeadlines are missed.\nNo one knows what's approved.")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.bpTextSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                }
                .padding(.horizontal, 32)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        currentPage = 1
                    }
                } label: {
                    Text("Next")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "0F172A"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.bpYellow)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 80)
            }
        }
        .onAppear { startGlow() }
        .onDisappear { stopGlow() }
    }

    private func startGlow() {
        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
            iconGlow = 1.0
        }
    }

    private func stopGlow() {
        iconGlow = 0
    }

    private func burst() {
        hasBurst = true
        withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
            iconScale = 0.85
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                iconScale = 1.0
            }
        }

        particles = (0..<20).map { _ in
            ParticleData(
                id: UUID(),
                color: [Color.bpYellow, Color.bpOrange, Color.bpBlue, Color.bpGreen].randomElement()!,
                size: CGFloat.random(in: 6...14),
                offset: CGSize(width: CGFloat.random(in: -160...160), height: CGFloat.random(in: -160...160)),
                opacity: Double.random(in: 0.7...1.0)
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeOut(duration: 0.6)) {
                for i in 0..<particles.count {
                    particles[i].opacity = 0
                }
            }
        }
    }
}

struct ParticleData: Identifiable {
    let id: UUID
    var color: Color
    var size: CGFloat
    var offset: CGSize
    var opacity: Double
}

// MARK: - Page 2: Drag gesture
struct OnboardingPage2: View {
    @Binding var currentPage: Int
    @State private var dragOffset: CGSize = .zero
    @State private var docRotation: Double = -8
    @State private var inFolder = false
    @State private var folderScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.bpDeep, Color(hex: "0D1B2A")],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 20) {
                    Text("Track everything")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.bpTextPrimary)

                    Text("Keep important details in one place.")
                        .font(.system(size: 16))
                        .foregroundColor(.bpTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)

                Spacer()

                // Interactive drag
                ZStack {
                    // Folder target
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(inFolder ? Color.bpGreen.opacity(0.2) : Color.bpCard)
                                .frame(width: 120, height: 100)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(inFolder ? Color.bpGreen : Color.bpBorder, lineWidth: 1.5)
                                )
                            Image(systemName: "folder.fill")
                                .font(.system(size: 36))
                                .foregroundColor(inFolder ? .bpGreen : .bpYellow)
                        }
                        .scaleEffect(folderScale)
                        Text(inFolder ? "Saved!" : "Drop here")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(inFolder ? .bpGreen : .bpInactive)
                    }
                    .offset(y: 80)

                    // Draggable document
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.bpCard)
                            .frame(width: 90, height: 110)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.bpBorder, lineWidth: 1)
                            )
                        VStack(spacing: 6) {
                            Image(systemName: "doc.badge.checkmark")
                                .font(.system(size: 28))
                                .foregroundColor(.bpYellow)
                            Text("Permit.pdf")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.bpTextSecondary)
                        }
                    }
                    .rotationEffect(.degrees(dragOffset == .zero ? docRotation : Double(dragOffset.width) * 0.1))
                    .offset(dragOffset)
                    .opacity(inFolder ? 0 : 1)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                dragOffset = value.translation
                                let dist = sqrt(pow(value.translation.width, 2) + pow(value.translation.height - 80, 2))
                                if dist < 60 {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        folderScale = 1.1
                                    }
                                } else {
                                    withAnimation { folderScale = 1.0 }
                                }
                            }
                            .onEnded { value in
                                let dist = sqrt(pow(value.translation.width, 2) + pow(value.translation.height - 80, 2))
                                if dist < 80 {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        inFolder = true
                                        folderScale = 1.2
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            inFolder = false
                                            dragOffset = .zero
                                            folderScale = 1.0
                                        }
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                        dragOffset = .zero
                                        folderScale = 1.0
                                    }
                                }
                            }
                    )
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: inFolder)
                }
                .frame(height: 280)

                Text("Drag the document to the folder")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.bpInactive)
                    .padding(.top, 8)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        currentPage = 2
                    }
                } label: {
                    Text("Next")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "0F172A"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.bpYellow)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 80)
            }
        }
    }
}

// MARK: - Page 3: Scroll parallax
struct OnboardingPage3: View {
    @Binding var currentPage: Int
    var onComplete: () -> Void

    @State private var scrollOffset: CGFloat = 0
    @State private var checkStates = [false, false, false]
    @State private var buttonScale: CGFloat = 1.0

    private let checks = [
        ("checkmark.shield.fill", "Store permits & contracts"),
        ("bell.badge.fill", "Get deadline reminders"),
        ("chart.bar.fill", "Track progress with reports")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0D1B2A"), Color.bpBackground],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Parallax icon cluster
                ZStack {
                    ForEach(0..<3, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.bpCard)
                            .frame(width: 56, height: 56)
                            .overlay(
                                Image(systemName: checks[i].0)
                                    .font(.system(size: 22))
                                    .foregroundColor(checkStates[i] ? .bpGreen : .bpYellow)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(checkStates[i] ? Color.bpGreen : Color.bpBorder, lineWidth: 1)
                            )
                            .offset(x: CGFloat([-80, 0, 80][i]), y: CGFloat([-20, 20, -20][i]))
                            .scaleEffect(checkStates[i] ? 1.15 : 1.0)
                            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: checkStates[i])
                    }
                }
                .frame(height: 120)

                Spacer().frame(height: 40)

                VStack(spacing: 12) {
                    Text("Get better results")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.bpTextPrimary)

                    Text("Use clear checks, reports and reminders.")
                        .font(.system(size: 16))
                        .foregroundColor(.bpTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 36)

                // Interactive checklist
                VStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { i in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                                checkStates[i].toggle()
                            }
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(checkStates[i] ? Color.bpGreen : Color.clear)
                                        .frame(width: 28, height: 28)
                                    Circle()
                                        .stroke(checkStates[i] ? Color.bpGreen : Color.bpBorder, lineWidth: 2)
                                        .frame(width: 28, height: 28)
                                    if checkStates[i] {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                Text(checks[i].1)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(checkStates[i] ? .bpTextPrimary : .bpTextSecondary)
                                Spacer()
                            }
                            .padding(14)
                            .background(checkStates[i] ? Color.bpGreen.opacity(0.1) : Color.bpCard)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(checkStates[i] ? Color.bpGreen.opacity(0.4) : Color.bpBorder, lineWidth: 1)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 24)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                        buttonScale = 0.94
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            buttonScale = 1.0
                        }
                        onComplete()
                    }
                } label: {
                    Text("Get Started")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "0F172A"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            LinearGradient(
                                colors: [Color.bpYellow, Color.bpOrange],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color.bpYellow.opacity(0.35), radius: 12, y: 4)
                }
                .scaleEffect(buttonScale)
                .padding(.horizontal, 32)
                .padding(.bottom, 80)
            }
        }
        .onAppear {
            for i in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.3) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        checkStates[i] = true
                    }
                }
            }
        }
        .onDisappear {
            checkStates = [false, false, false]
        }
    }
}
