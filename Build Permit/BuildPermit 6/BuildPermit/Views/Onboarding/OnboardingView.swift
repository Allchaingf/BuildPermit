import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()

            TabView(selection: $currentPage) {
                OnboardingPage1().tag(0)
                OnboardingPage2().tag(1)
                OnboardingPage3().tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentPage)

            VStack {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        finishOnboarding()
                    }
                    .font(BPFont.caption(14))
                    .foregroundColor(.textMuted)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }

                Spacer()

                // Bottom controls
                VStack(spacing: 20) {
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<3) { idx in
                            Capsule()
                                .fill(currentPage == idx ? Color.accentY : Color.separator)
                                .frame(width: currentPage == idx ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                        }
                    }

                    if currentPage < 2 {
                        BPPrimaryButton(title: "Next", icon: "arrow.right") {
                            withAnimation { currentPage += 1 }
                        }
                        .padding(.horizontal, 16)
                    } else {
                        BPPrimaryButton(title: "Get Started", icon: "checkmark") {
                            finishOnboarding()
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.4)) {
            appState.hasCompletedOnboarding = true
        }
    }
}

// MARK: - Page 1: Tap to burst (problem statement)
struct OnboardingPage1: View {
    @State private var tapped = false
    @State private var particles: [ParticleData] = []
    @State private var docShake = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Interactive illustration
            ZStack {
                ForEach(particles) { p in
                    Circle()
                        .fill(Color.statusErr)
                        .frame(width: p.size, height: p.size)
                        .offset(x: p.x, y: p.y)
                        .opacity(p.opacity)
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.cardBg)
                        .frame(width: 100, height: 130)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(tapped ? Color.statusErr : Color.separator, lineWidth: 1)
                        )
                    VStack(spacing: 8) {
                        Image(systemName: tapped ? "doc.fill" : "doc.text.fill")
                            .font(.system(size: 32))
                            .foregroundColor(tapped ? .statusErr : .textMuted)
                        if tapped {
                            Text("LOST")
                                .font(BPFont.caption(10))
                                .foregroundColor(.statusErr)
                        }
                    }
                }
                .rotationEffect(.degrees(docShake ? 8 : 0))
                .scaleEffect(tapped ? 0.85 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: docShake)
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: tapped)
                .onTapGesture {
                    triggerBurst()
                }
            }
            .frame(height: 220)

            Text("Tap the document")
                .font(BPFont.caption(12))
                .foregroundColor(.textMuted)
                .padding(.bottom, 4)

            Spacer()

            VStack(spacing: 16) {
                Text("Understand the problem")
                    .font(BPFont.display(28))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Documents get lost. Permits expire unnoticed. Contracts are hard to track. Build Permit solves this.")
                    .font(BPFont.body(16))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(.horizontal, 28)

            Spacer()
            Spacer()
        }
    }

    func triggerBurst() {
        tapped = true
        docShake = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { docShake = false }

        particles = (0..<12).map { i in
            let angle = Double(i) * 30.0
            let distance = CGFloat.random(in: 50...100)
            return ParticleData(
                x: cos(angle * .pi / 180) * distance,
                y: sin(angle * .pi / 180) * distance,
                size: CGFloat.random(in: 4...10),
                opacity: 1.0
            )
        }

        withAnimation(.easeOut(duration: 0.8)) {
            particles = particles.map { p in
                ParticleData(x: p.x * 2, y: p.y * 2, size: p.size, opacity: 0)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            tapped = false
            particles = []
        }
    }
}

struct ParticleData: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
}

// MARK: - Page 2: Drag gesture
struct OnboardingPage2: View {
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    @State private var dropped = false

    let items = ["Permit", "Contract", "Warranty", "Receipt"]
    let colors: [Color] = [.accentY, .accentB, .statusOk, .accentO]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                // Drop zone
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        style: StrokeStyle(lineWidth: 2, dash: [8])
                    )
                    .foregroundColor(dropped ? Color.statusOk : (isDragging ? Color.accentY : Color.separator))
                    .frame(width: 160, height: 100)
                    .overlay(
                        VStack(spacing: 6) {
                            Image(systemName: dropped ? "checkmark.circle.fill" : "tray.and.arrow.down.fill")
                                .font(.system(size: 24))
                                .foregroundColor(dropped ? .statusOk : .textMuted)
                            Text(dropped ? "Organized!" : "Drop here")
                                .font(BPFont.caption(13))
                                .foregroundColor(dropped ? .statusOk : .textMuted)
                        }
                    )
                    .offset(y: 70)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)

                // Draggable card
                if !dropped {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.cardBg)
                            .frame(width: 120, height: 70)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.accentY, lineWidth: 1)
                            )
                        HStack(spacing: 8) {
                            Image(systemName: "doc.text.fill")
                                .foregroundColor(.accentY)
                            Text("Permit")
                                .font(BPFont.heading(14))
                                .foregroundColor(.textPrimary)
                        }
                    }
                    .scaleEffect(isDragging ? 1.05 : 1.0)
                    .shadow(color: Color.accentY.opacity(isDragging ? 0.4 : 0), radius: 15)
                    .offset(x: dragOffset.width, y: dragOffset.height - 30)
                    .gesture(
                        DragGesture()
                            .onChanged { val in
                                dragOffset = val.translation
                                isDragging = true
                            }
                            .onEnded { val in
                                isDragging = false
                                if val.translation.height > 60 {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        dropped = true
                                    }
                                    dragOffset = .zero
                                } else {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        dragOffset = .zero
                                    }
                                }
                            }
                    )
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
                }
            }
            .frame(height: 220)

            Text(dropped ? "Document saved ✓" : "Drag the document down")
                .font(BPFont.caption(12))
                .foregroundColor(dropped ? .statusOk : .textMuted)
                .padding(.bottom, 4)
                .animation(.easeInOut, value: dropped)

            Spacer()

            VStack(spacing: 16) {
                Text("Track everything")
                    .font(BPFont.display(28))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Keep all permits, contracts, warranties, and receipts in one secure place with deadlines and reminders.")
                    .font(BPFont.body(16))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(.horizontal, 28)

            Spacer()
            Spacer()
        }
    }
}

// MARK: - Page 3: Scroll-driven animation
struct OnboardingPage3: View {
    @State private var checkItems = [false, false, false, false]
    @State private var progressValue: Double = 0
    @State private var appeared = false

    let checks = ["Deadlines tracked", "Reminders set", "Documents organized", "Reports ready"]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Illustration
            VStack(spacing: 12) {
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color.separator, lineWidth: 8)
                        .frame(width: 100, height: 100)

                    Circle()
                        .trim(from: 0, to: progressValue)
                        .stroke(
                            AngularGradient(colors: [.accentY, .accentO], center: .center),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: progressValue)

                    Text("\(Int(progressValue * 100))%")
                        .font(BPFont.display(22))
                        .foregroundColor(.textPrimary)
                }

                // Checklist items animate in
                VStack(spacing: 8) {
                    ForEach(0..<4) { i in
                        HStack(spacing: 12) {
                            Image(systemName: checkItems[i] ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(checkItems[i] ? .statusOk : .textMuted)
                                .font(.system(size: 18))
                            Text(checks[i])
                                .font(BPFont.body(14))
                                .foregroundColor(checkItems[i] ? .textPrimary : .textMuted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30)
                        .opacity(appeared ? 1 : 0)
                        .offset(x: appeared ? 0 : -20)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(i) * 0.15 + 0.3), value: appeared)
                    }
                }
            }
            .frame(height: 220)
            .onAppear {
                appeared = true
                animateChecks()
            }
            .onDisappear {
                appeared = false
                checkItems = [false, false, false, false]
                progressValue = 0
            }

            Spacer()

            VStack(spacing: 16) {
                Text("Get better results")
                    .font(BPFont.display(28))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Use clear checklists, automated reminders and PDF reports. Never miss a deadline again.")
                    .font(BPFont.body(16))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(.horizontal, 28)

            Spacer()
            Spacer()
        }
    }

    func animateChecks() {
        for i in 0..<4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.4 + 0.5) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    checkItems[i] = true
                    progressValue = Double(i + 1) / 4.0
                }
            }
        }
    }
}
