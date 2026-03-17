import SwiftUI

struct MainMenuView: View {
    @State private var selectedPinata: PinataType = .classic
    @State private var isAnimating: Bool = false
    @AppStorage("musicMuted") private var musicMuted: Bool = false
    @AppStorage("darkModeEnabled") private var darkModeEnabled: Bool = false
    @State private var stars: [Star] = []

    var body: some View {
        NavigationStack {
            ZStack {
                // Vibrant gradient background to match the app vibe
                LinearGradient(
                    colors: darkModeEnabled
                        ? [
                            Color(red: 0.06, green: 0.02, blue: 0.12),
                            Color(red: 0.04, green: 0.06, blue: 0.22),
                            Color(red: 0.02, green: 0.12, blue: 0.22)
                        ]
                        : [
                            Color(red: 0.9, green: 0.4, blue: 0.7),
                            Color(red: 0.4, green: 0.6, blue: 1.0),
                            Color(red: 0.3, green: 0.8, blue: 0.9)
                        ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                if darkModeEnabled {
                    NightOverlayView(stars: stars)
                        .allowsHitTesting(false)
                }

                VStack(spacing: 24) {
                    Spacer(minLength: 20)

                    // Title
                    VStack(spacing: 8) {
                        Text("Piñata Party")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
                            .shadow(color: darkModeEnabled ? Color.purple.opacity(0.8) : .clear, radius: darkModeEnabled ? 16 : 0)
                            .shadow(color: darkModeEnabled ? Color.blue.opacity(0.5) : .clear, radius: darkModeEnabled ? 28 : 0)
                        Text("Send it and celebrate!")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                            .shadow(color: darkModeEnabled ? Color.purple.opacity(0.6) : .clear, radius: darkModeEnabled ? 10 : 0)
                    }
                    .padding(.top, 16)

                    // Featured card with selected piñata preview
                    ZStack {
                        RoundedRectangle(cornerRadius: 28)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 28)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 8)

                        VStack(spacing: 14) {
                            selectedPinata.view()
                                .scaleEffect(1.0)
                                .rotationEffect(.degrees(isAnimating ? 3 : -3))
                                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isAnimating)
                                .padding(.top, 10)

                            Picker("Piñata", selection: $selectedPinata) {
                                ForEach(PinataType.allCases) { type in
                                    Text(type.rawValue.capitalized).tag(type)
                                }
                            }
                            .pickerStyle(.segmented)
                            .onChange(of: selectedPinata) { _ in
                                SoundManager.shared.play(name: "button_tap", ext: "wav")
                            }
                            .padding(.horizontal)

                            HStack {
                                NavigationLink {
                                    MessageComposerView(selectedPinata: selectedPinata)
                                } label: {
                                    Label("Start", systemImage: "play.fill")
                                        .font(.headline)
                                        .padding(.horizontal, 22)
                                        .padding(.vertical, 12)
                                        .background(
                                            LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                                                .clipShape(Capsule())
                                        )
                                        .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 6)
                                        .shadow(color: darkModeEnabled ? Color.pink.opacity(0.6) : .clear, radius: darkModeEnabled ? 14 : 0)
                                        .shadow(color: darkModeEnabled ? Color.purple.opacity(0.6) : .clear, radius: darkModeEnabled ? 24 : 0)
                                        .foregroundStyle(.white)
                                }
                                .simultaneousGesture(TapGesture().onEnded {
                                    HapticManager.impact(.medium)
                                    SoundManager.shared.play(name: "button_tap", ext: "wav")
                                })
                            }
                            .padding(.bottom, 14)
                        }
                        .padding(.vertical, 8)
                    }
                    .frame(maxWidth: 360)
                    .padding(.horizontal)

                    // Tips / flavor text
                    VStack(spacing: 6) {
                        Label("Enjoy confetti and birthday wishes!", systemImage: "sparkles")
                            .foregroundStyle(.white.opacity(0.95))
                    }
                    .font(.subheadline)
                    .padding(12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.2), lineWidth: 1))

                    Spacer()
                }
                .padding(.bottom, 24)
            }
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 8) {
                    Button(action: { darkModeEnabled.toggle(); SoundManager.shared.play(name: "button_tap", ext: "wav") }) {
                        Image(systemName: darkModeEnabled ? "moon.fill" : "sun.max.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1))
                            .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
                    }
                    .accessibilityLabel(darkModeEnabled ? "Switch to light mode" : "Switch to dark mode")

                    Button(action: { musicMuted.toggle(); SoundManager.shared.play(name: "button_tap", ext: "wav") }) {
                        Image(systemName: musicMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.3), lineWidth: 1))
                            .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
                    }
                    .accessibilityLabel(musicMuted ? "Unmute music" : "Mute music")
                }
                .padding(.top, 12)
                .padding(.trailing, 12)
            }
            .onAppear {
                // kick off subtle preview animation
                isAnimating = true
                if stars.isEmpty {
                    let bounds = UIScreen.main.bounds
                    let count = 90
                    stars = (0..<count).map { _ in
                        Star(
                            x: CGFloat.random(in: 0...bounds.width),
                            y: CGFloat.random(in: 0...bounds.height),
                            baseOpacity: Double.random(in: 0.15...0.6),
                            size: CGFloat.random(in: 1.0...2.4),
                            speed: Double.random(in: 0.6...1.2),
                            phase: Double.random(in: 0...(Double.pi * 2))
                        )
                    }
                }
                // respect mute state
                if musicMuted {
                    SoundManager.shared.stop(name: "Menu", ext: "mp3")
                } else {
                    SoundManager.shared.playLoop(name: "Menu", ext: "mp3", volume: 0.7)
                }
            }
            .onChange(of: musicMuted) { muted in
                if muted {
                    SoundManager.shared.stop(name: "Menu", ext: "mp3")
                } else {
                    SoundManager.shared.playLoop(name: "Menu", ext: "mp3", volume: 0.7)
                }
            }
            .preferredColorScheme(darkModeEnabled ? .dark : .light)
        }
    }
}

struct Star: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let baseOpacity: Double
    let size: CGFloat
    let speed: Double
    let phase: Double
}

struct StarfieldView: View {
    let stars: [Star]
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(stars) { star in
                    Circle()
                        .fill(Color.white)
                        .frame(width: star.size, height: star.size)
                        .position(x: star.x, y: star.y)
                        .opacity(max(0, min(1, star.baseOpacity + 0.35 * sin(t * star.speed + star.phase))))
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct NightOverlayView: View {
    let stars: [Star]
    var body: some View {
        ZStack {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                AngularGradient(
                    colors: [
                        Color.purple,
                        Color.blue,
                        Color.cyan,
                        Color.pink,
                        Color.purple
                    ],
                    center: .center
                )
                .rotationEffect(.degrees((t.truncatingRemainder(dividingBy: 60)) * 6))
                .opacity(0.22)
                .blur(radius: 90)
                .blendMode(.screen)
                .ignoresSafeArea()
            }
            StarfieldView(stars: stars)
                .blendMode(.screen)
                .opacity(0.85)
            RadialGradient(
                colors: [.clear, Color.black.opacity(0.6)],
                center: .center,
                startRadius: 0,
                endRadius: 600
            )
            .ignoresSafeArea()
        }
    }
}

#Preview {
    MainMenuView()
}
