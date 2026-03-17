//
//  ContentView.swift
//  Piñata
//
//  Created by Henry Pacheco-Cruz on 9/22/25.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    let initialPinata: PinataType?
    let initialMessageTexts: [String]?

    init(initialPinata: PinataType? = nil, initialMessageTexts: [String]? = nil) {
        self.initialPinata = initialPinata
        self.initialMessageTexts = initialMessageTexts
    }
    
    @State private var pinataOffset: CGFloat = 0
    @State private var pinataRotation: Double = 0
    @State private var isBroken: Bool = false
    @State private var showConfetti: Bool = false
    @State private var showMessages: Bool = false
    @State private var tapCount: Int = 0
    @State private var pinataScale: CGFloat = 1.0
    @State private var confettiParticles: [ConfettiParticle] = []
    @State private var fireworkSparks: [FireworkSpark] = []
    @State private var messages: [BirthdayMessage] = []
    @State private var selectedPinata: PinataType = PinataType.classic
    @AppStorage("musicMuted") private var musicMuted: Bool = false
    @AppStorage("selectedBatSkin") private var selectedBatSkin: String = BatSkin.classic.rawValue
    @State private var batIdleAngle: Double = -60
    @State private var batAngle: Double = 0 // swing delta added to idle
    @State private var batTrackingPhase: Double = 0
    @State private var screenShake: CGSize = .zero
    @State private var showFlash: Bool = false
    
    private var birthdayMessages: [BirthdayMessage] {
        let defaultTexts: [String] = [
            "Happy Birthday! 🎉",
            "Hope your day is magical! ✨",
            "You deserve all the happiness! 💝",
            "Another year of awesome! 🌟",
            "Celebrate big today! 🎊"
        ]

        // Choose source texts and normalize them into a simple [String]
        let rawTexts: [String] = initialMessageTexts ?? defaultTexts

        // Clean up whitespace and drop empties – split into separate steps to help the type-checker
        let trimmed: [String] = rawTexts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let texts: [String] = trimmed.filter { !$0.isEmpty }

        // Fixed palette to cycle through
        let palette: [Color] = [.pink, .purple, .orange, .blue, .green, .yellow, .teal]

        // Build messages with a simple for-loop to avoid heavy closure inference
        var result: [BirthdayMessage] = []
        result.reserveCapacity(texts.count)
        for (idx, text) in texts.enumerated() {
            let color = palette[idx % palette.count]
            result.append(BirthdayMessage(text: text, color: color))
        }
        return result
    }
    
    var body: some View {
        ZStack {
            // Beautiful gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.9, green: 0.4, blue: 0.7),
                    Color(red: 0.4, green: 0.6, blue: 1.0),
                    Color(red: 0.3, green: 0.8, blue: 0.9)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Piñata string
                Rectangle()
                    .fill(Color.brown)
                    .frame(width: 2, height: 100)
                    .offset(x: pinataOffset * 0.7)
                    .rotationEffect(.degrees(Double(pinataOffset) * 0.2), anchor: .top)
                    .scaleEffect(y: 1.0 + abs(pinataOffset) * 0.005, anchor: .top)
                    .opacity(isBroken ? 0 : 1)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: pinataOffset)
                    .animation(.easeOut(duration: 0.5), value: isBroken)
                
                // Piñata
                ZStack {
                    if !isBroken {
                        // Intact piñata
                        selectedPinata.view()
                            .scaleEffect(pinataScale)
                            .rotationEffect(.degrees(pinataRotation))
                            .rotation3DEffect(.degrees(Double(pinataOffset) * 0.25), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                            .offset(x: pinataOffset)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 5, y: 5)
                    }
                    
                    // Bat overlay (always visible, floating in front, fast tracking)
                    let baseAngle = batIdleAngle + sin(batTrackingPhase) * 6 // fast sway/tracking
                    let swingAngle = baseAngle + batAngle
                    Group {
                        // motion trails
                        ThemedBatView(skin: BatSkin(rawValue: selectedBatSkin) ?? .classic)
                            .frame(width: 160, height: 28)
                            .id(selectedBatSkin)
                            .rotationEffect(.degrees(swingAngle - 12 + 180), anchor: .trailing)
                            .offset(x: 0 + screenShake.width * 0.6, y: 10 + screenShake.height * 0.6)
                            .opacity(0.18)
                            .blur(radius: 1.6)
                            .allowsHitTesting(false)
                        ThemedBatView(skin: BatSkin(rawValue: selectedBatSkin) ?? .classic)
                            .frame(width: 160, height: 28)
                            .id(selectedBatSkin)
                            .rotationEffect(.degrees(swingAngle - 6 + 180), anchor: .trailing)
                            .offset(x: 0 + screenShake.width * 0.3, y: 10 + screenShake.height * 0.3)
                            .opacity(0.28)
                            .blur(radius: 1.0)
                            .allowsHitTesting(false)
                        // main bat
                        ThemedBatView(skin: BatSkin(rawValue: selectedBatSkin) ?? .classic)
                            .frame(width: 160, height: 28)
                            .id(selectedBatSkin)
                            .rotationEffect(.degrees(swingAngle + 180), anchor: .trailing)
                            .offset(x: 0 + screenShake.width, y: 10 + screenShake.height)
                            .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                            .allowsHitTesting(false)
                    }
                }
                .onTapGesture {
                    handleTap()
                }
                .onAppear {
                    if let initial = initialPinata { selectedPinata = initial }
                    startSwaying()
                    // fast tracking sway
                    withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                        batTrackingPhase = .pi
                    }
                    // Start bat idle sway (always visible)
                    withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                        batIdleAngle = -64
                    }
                    if musicMuted {
                        SoundManager.shared.stop(name: "Menu", ext: "mp3")
                        SoundManager.shared.stop(name: "Gameplay", ext: "mp3")
                    } else {
                        SoundManager.shared.stop(name: "Menu", ext: "mp3")
                        SoundManager.shared.playLoop(name: "Gameplay", ext: "mp3", volume: 0.6)
                    }
                }
                .onDisappear {
                    SoundManager.shared.stop(name: "Gameplay", ext: "mp3")
                }
                .onChange(of: musicMuted) { muted in
                    if muted {
                        SoundManager.shared.stop(name: "Gameplay", ext: "mp3")
                    } else {
                        SoundManager.shared.playLoop(name: "Gameplay", ext: "mp3", volume: 0.6)
                    }
                }
                
                Spacer()
                
                // Instructions
                if !isBroken && tapCount < 3 {
                    VStack(spacing: 10) {
                        Text("Tap the piñata!")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("Taps: \(tapCount)/3")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(15)
                    .shadow(radius: 5)
                }
                
                Spacer()
            }
            
            // Confetti particles
            ForEach(confettiParticles.indices, id: \.self) { index in
                if index < confettiParticles.count {
                    Rectangle()
                        .fill(confettiParticles[index].color)
                        .frame(width: confettiParticles[index].size, height: confettiParticles[index].size)
                        .rotationEffect(.degrees(confettiParticles[index].rotation))
                        .position(confettiParticles[index].position)
                        .opacity(confettiParticles[index].opacity)
                }
            }
            
            // Firework sparks
            ForEach(fireworkSparks.indices, id: \.self) { index in
                if index < fireworkSparks.count {
                    Circle()
                        .fill(fireworkSparks[index].color)
                        .frame(width: fireworkSparks[index].size, height: fireworkSparks[index].size)
                        .position(fireworkSparks[index].position)
                        .opacity(fireworkSparks[index].opacity)
                        .blendMode(.screen)
                }
            }
            
            // Birthday messages
            ForEach(messages.indices, id: \.self) { index in
                if index < messages.count {
                    MessageBubbleView(
                        text: messages[index].text,
                        color: messages[index].color,
                        isLeft: messages[index].position.x < UIScreen.main.bounds.width / 2
                    )
                    .position(messages[index].position)
                    .scaleEffect(messages[index].scale)
                    .rotationEffect(messages[index].wiggle ? .degrees(3) : .degrees(-3))
                    .animation(.easeInOut(duration: 1.0), value: messages[index].wiggle)
                    .opacity(messages[index].opacity)
                    .shadow(radius: 5)
                }
            }
            
            // Removed add message button overlay
            
            // Removed custom add message sheet
            
            // Flash overlay on break
            if showFlash {
                Rectangle()
                    .fill(Color.white)
                    .ignoresSafeArea()
                    .opacity(0.8)
                    .transition(.opacity)
            }
            
            // Bottom controls bar
            VStack {
                Spacer()
                VStack(spacing: 8) {
                    Text("Bat Skin")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
                    Picker("Bat Skin", selection: Binding(get: { BatSkin(rawValue: selectedBatSkin) ?? .classic }, set: { selectedBatSkin = $0.rawValue; SoundManager.shared.play(name: "button_tap", ext: "wav") })) {
                        ForEach(BatSkin.allCases) { skin in
                            Text(skin.displayName).tag(skin)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.25), lineWidth: 1))
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
    }
    
    func handleTap() {
        guard !isBroken else { return }
        
        HapticManager.impact(.medium)
        SoundManager.shared.play(name: "button_tap", ext: "wav")
        SoundManager.shared.play(name: "thunk", ext: "wav")
        
        // Snappy arcade swing: quick forward, strong follow-through, spring settle
        withAnimation(.easeOut(duration: 0.08)) { batAngle = 28 }
        withAnimation(.easeIn(duration: 0.16).delay(0.08)) { batAngle = -80 }
        withAnimation(.interpolatingSpring(stiffness: 260, damping: 16).delay(0.26)) { batAngle = -6 }
        // Screen shake
        withAnimation(.easeOut(duration: 0.06)) { screenShake = CGSize(width: 8, height: -6) }
        withAnimation(.easeOut(duration: 0.08).delay(0.06)) { screenShake = CGSize(width: -6, height: 4) }
        withAnimation(.easeOut(duration: 0.12).delay(0.14)) { screenShake = .zero }
        
        // Immediate feedback
        withAnimation(.easeInOut(duration: 0.1)) {
            pinataScale = 0.9
        }
        
        withAnimation(.easeInOut(duration: 0.2).delay(0.1)) {
            pinataScale = 1.1
        }
        
        withAnimation(.easeInOut(duration: 0.1).delay(0.2)) {
            pinataScale = 1.0
        }
        
        // More violent swaying with each tap
        let intensity = CGFloat(tapCount + 1) * 15
        withAnimation(.easeInOut(duration: 0.3)) {
            pinataOffset = intensity
            pinataRotation = Double(tapCount + 1) * 10
        }
        
        withAnimation(.spring(response: 0.8, dampingFraction: 0.4).delay(0.3)) {
            pinataOffset = 0
            pinataRotation = 0
        }
        
        tapCount += 1
        
        // Break after 3 taps
        if tapCount >= 3 {
            breakPinata()
        }
    }
    
    func breakPinata() {
        HapticManager.notification(.success)
        HapticManager.impact(.heavy)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            SoundManager.shared.playMiddle(name: "confetti", ext: "wav", segmentDuration: 2.0, volume: 1.0, fadeOutDuration: 0.6)
        }
        // quick flash for impact
        showFlash = true
        withAnimation(.easeOut(duration: 0.25)) {
            showFlash = false
        }
        // Piñata breaking animation
        withAnimation(.easeOut(duration: 0.5)) {
            isBroken = true
            pinataScale = 0
            pinataRotation = 360
            batAngle = 0
            screenShake = .zero
        }
        
        // Create confetti explosion and fireworks
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            createConfettiExplosion()
            launchFireworks()
            // second burst for extra intensity
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                createConfettiExplosion()
            }
            showBirthdayMessages()
        }
    }
    
    func createConfettiExplosion() {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
        let centerX = UIScreen.main.bounds.width / 2
        let centerY = UIScreen.main.bounds.height / 2 - 50
        
        for i in 0..<150 {
            var particle = ConfettiParticle(
                position: CGPoint(x: centerX, y: centerY),
                color: colors.randomElement() ?? .red,
                velocity: CGPoint(
                    x: CGFloat.random(in: (-240)...240),
                    y: CGFloat.random(in: (-360)...(-140))
                )
            )
            particle.size = CGFloat.random(in: 6...12)
            confettiParticles.append(particle)
        }
        
        animateConfetti()
    }
    
    func animateConfetti() {
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            guard !confettiParticles.isEmpty else {
                timer.invalidate()
                return
            }
            
            for index in confettiParticles.indices.reversed() {
                if index < confettiParticles.count {
                    confettiParticles[index].update()
                    
                    // Remove particles that are off screen or faded
                    if confettiParticles[index].position.y > UIScreen.main.bounds.height + 50 ||
                       confettiParticles[index].opacity <= 0 {
                        confettiParticles.remove(at: index)
                    }
                }
            }
        }
    }
    
    func launchFireworks() {
        let screen = UIScreen.main.bounds
        let centers: [CGPoint] = [
            CGPoint(x: screen.width * 0.3, y: screen.height * 0.3),
            CGPoint(x: screen.width * 0.7, y: screen.height * 0.28),
            CGPoint(x: screen.width * 0.5, y: screen.height * 0.22)
        ]
        for center in centers {
            let sparkCount = 36
            for i in 0..<sparkCount {
                let angle = (Double(i) / Double(sparkCount)) * 2 * Double.pi + Double.random(in: -0.1...0.1)
                let speed = Double.random(in: 140...240)
                let vx = cos(angle) * speed
                let vy = sin(angle) * speed
                let spark = FireworkSpark(
                    position: center,
                    velocity: CGPoint(x: vx, y: vy),
                    color: [.yellow, .orange, .pink, .purple, .blue, .cyan].randomElement() ?? .yellow,
                    size: CGFloat.random(in: 2.5...4.5),
                    opacity: 1.0
                )
                fireworkSparks.append(spark)
            }
        }
        animateFireworks()
    }

    func animateFireworks() {
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            guard !fireworkSparks.isEmpty else {
                timer.invalidate()
                return
            }
            for idx in fireworkSparks.indices.reversed() {
                if idx < fireworkSparks.count {
                    // update simple physics
                    fireworkSparks[idx].position.x += fireworkSparks[idx].velocity.x * 0.016
                    fireworkSparks[idx].position.y += fireworkSparks[idx].velocity.y * 0.016
                    fireworkSparks[idx].velocity.x *= 0.985
                    fireworkSparks[idx].velocity.y *= 0.985
                    fireworkSparks[idx].velocity.y += 100 * 0.016 // slight gravity
                    fireworkSparks[idx].opacity -= 0.011
                    if fireworkSparks[idx].opacity <= 0 ||
                        fireworkSparks[idx].position.y > UIScreen.main.bounds.height + 50 {
                        fireworkSparks.remove(at: idx)
                    }
                }
            }
        }
    }
    
    func showBirthdayMessages() {
        for (index, message) in birthdayMessages.enumerated() {
            var messageToShow = message
            
            let screen = UIScreen.main.bounds
            let centerX = screen.width / 2
            // Safer vertical margins and dynamic spacing so everything fits
            let marginTop: CGFloat = 140
            let marginBottom: CGFloat = 120
            let availableHeight = max(1, screen.height - marginTop - marginBottom)
            let count = birthdayMessages.count
            let desiredSpacing: CGFloat = 56
            // Use count (not count-1) so first/last centers land within margins
            let spacing = min(desiredSpacing, availableHeight / CGFloat(max(count, 1)))
            let startY = marginTop + spacing / 2
            
            // Wavy horizontal layout for visual appeal, with safe horizontal insets
            let amplitude = min(140, (screen.width - 160) / 2)
            let phase = CGFloat(index) * 0.9
            var xPos = centerX + sin(phase) * amplitude + CGFloat.random(in: (-16)...16)
            xPos = min(max(80, xPos), screen.width - 80)
            let yPos = startY + CGFloat(index) * spacing
            messageToShow.position = CGPoint(x: xPos, y: yPos)
            
            // Scale longer texts down slightly so bubbles stay compact
            let len = message.text.count
            let finalScale = max(0.8, 1.0 - CGFloat(max(0, len - 14)) * 0.012)
            messageToShow.finalScale = finalScale
            
            messages.append(messageToShow)
            
            // Animate message appearance
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.3) {
                if index < messages.count {
                    HapticManager.impact(.light)
                    SoundManager.shared.play(name: "button_tap", ext: "wav")
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        messages[index].scale = messages[index].finalScale
                        messages[index].opacity = 1.0
                        messages[index].wiggle = true
                    }
                    // Limit wiggle to ~3 cycles
                    let cycles = 3
                    let wiggleDuration = 1.0
                    for t in 1...(cycles * 2) {
                        DispatchQueue.main.asyncAfter(deadline: .now() + wiggleDuration * Double(t)) {
                            if index < messages.count {
                                messages[index].wiggle.toggle()
                            }
                        }
                    }
                }
            }
        }
    }
    
    func startSwaying() {
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            guard !isBroken else { return }
            
            withAnimation(.linear(duration: 0.016)) {
                pinataOffset = sin(Date().timeIntervalSince1970 * 1.5) * 10
                pinataRotation = sin(Date().timeIntervalSince1970 * 1.2) * 3
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// New MessageBubbleView for better message styling
struct MessageBubbleView: View {
    let text: String
    let color: Color
    let isLeft: Bool
    
    var body: some View {
        let screenWidth = UIScreen.main.bounds.width
        let maxWidth = min(screenWidth * 0.6, 260)
        HStack(alignment: .bottom, spacing: 6) {
            if isLeft {
                Triangle()
                    .fill(color)
                    .frame(width: 14, height: 12)
                    .rotationEffect(.degrees(45))
                    .offset(x: 6, y: 8)
            }
            Text(text)
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(maxWidth: maxWidth, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.75)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                )
                .fixedSize(horizontal: false, vertical: true)
                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
            if !isLeft {
                Triangle()
                    .fill(color)
                    .frame(width: 14, height: 12)
                    .rotationEffect(.degrees(-135))
                    .offset(x: -6, y: 8)
            }
        }
    }
}

// Haptics & Sound
struct HapticManager {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.prepare()
        gen.impactOccurred()
    }
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let gen = UINotificationFeedbackGenerator()
        gen.prepare()
        gen.notificationOccurred(type)
    }
}

final class SoundManager: NSObject {
    static let shared = SoundManager()
    
    private override init() {
        super.init()
        configureAudioSession()
    }

    private var players: [String: AVAudioPlayer] = [:]
    private var transientPlayers: [AVAudioPlayer] = []
    
    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true, options: [])
        } catch {
            // silently ignore audio session errors
        }
    }
    
    func play(name: String, ext: String) {
        // Try cached player first (for the requested ext)
        let requestedKey = name + "." + ext
        if let player = players[requestedKey] {
            player.numberOfLoops = 0 // ensure one-shot
            player.volume = 1.0
            player.currentTime = 0
            player.play()
            #if DEBUG
            print("[SoundManager] Played cached: \(requestedKey)")
            #endif
            return
        }
        // Resolve URL with fallback extensions if needed
        let fallbackExts = [ext, "wav", "mp3", "m4a", "caf", "aiff"].removingDuplicates()
        var resolvedURL: URL? = nil
        var resolvedExt: String = ext
        for candidateExt in fallbackExts {
            if let url = Bundle.main.url(forResource: name, withExtension: candidateExt) {
                resolvedURL = url
                resolvedExt = candidateExt
                break
            }
        }
        #if DEBUG
        if resolvedURL == nil {
            print("[SoundManager] Missing resource: \(name) with extensions: \(fallbackExts.joined(separator: ", "))")
        }
        #endif
        guard let url = resolvedURL else { return }
        let key = name + "." + resolvedExt
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = 0 // ensure one-shot
            player.volume = 1.0
            player.prepareToPlay()
            players[key] = player
            player.play()
            #if DEBUG
            if key != requestedKey { print("[SoundManager] Fallback used for \(name): \(key)") }
            #endif
        } catch {
            // fail silently if asset is missing or can't be played
        }
    }

    /// Play a specific segment of an audio file without caching the player (to avoid interfering with other uses).
    /// - Parameters:
    ///   - name: Resource name (without extension)
    ///   - ext: Preferred extension (fallbacks will be tried)
    ///   - startAt: Start time in seconds within the file
    ///   - duration: Duration to play in seconds
    ///   - volume: Output volume (0.0 - 1.0)
    func playSegment(name: String, ext: String, startAt: TimeInterval, duration: TimeInterval, volume: Float = 1.0, fadeOutDuration: TimeInterval? = nil) {
        // Resolve URL with fallback extensions if needed
        let fallbackExts = [ext, "wav", "mp3", "m4a", "caf", "aiff"].removingDuplicates()
        var resolvedURL: URL? = nil
        var resolvedExt: String = ext
        for candidateExt in fallbackExts {
            if let url = Bundle.main.url(forResource: name, withExtension: candidateExt) {
                resolvedURL = url
                resolvedExt = candidateExt
                break
            }
        }
        guard let url = resolvedURL else { return }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = 0
            player.volume = volume
            player.prepareToPlay()
            // Clamp start time within file duration
            let safeStart = max(0, min(startAt, max(0, player.duration - 0.01)))
            player.currentTime = safeStart
            transientPlayers.append(player)
            player.play()
            let remaining = max(0, player.duration - safeStart)
            let stopAfter = min(duration, remaining)

            if let fade = fadeOutDuration, fade > 0 {
                let fadeStart = max(0, stopAfter - fade)
                Timer.scheduledTimer(withTimeInterval: fadeStart, repeats: false) { [weak self, weak player] _ in
                    if let p = player {
                        self?.fadeOut(player: p, duration: min(fade, stopAfter))
                    }
                }
            }

            Timer.scheduledTimer(withTimeInterval: stopAfter, repeats: false) { [weak self, weak player] _ in
                player?.stop()
                if let p = player {
                    self?.transientPlayers.removeAll { $0 === p }
                }
            }
        } catch {
            // silently ignore errors
        }
    }
    
    private func fadeOut(player: AVAudioPlayer, duration: TimeInterval, finalVolume: Float = 0.0) {
        guard duration > 0 else { player.volume = finalVolume; return }
        let step: TimeInterval = 0.05
        let steps = max(1, Int(duration / step))
        let startVolume = player.volume
        var currentStep = 0
        Timer.scheduledTimer(withTimeInterval: step, repeats: true) { timer in
            currentStep += 1
            let progress = min(1.0, Double(currentStep) / Double(steps))
            player.volume = startVolume + (finalVolume - startVolume) * Float(progress)
            if progress >= 1.0 {
                timer.invalidate()
            }
        }
    }

    /// Play the middle segment of an audio file for the given duration.
    func playMiddle(name: String, ext: String, segmentDuration: TimeInterval, volume: Float = 1.0, fadeOutDuration: TimeInterval? = nil) {
        // Resolve URL with fallback extensions if needed
        let fallbackExts = [ext, "wav", "mp3", "m4a", "caf", "aiff"].removingDuplicates()
        var resolvedURL: URL? = nil
        for candidateExt in fallbackExts {
            if let url = Bundle.main.url(forResource: name, withExtension: candidateExt) {
                resolvedURL = url
                break
            }
        }
        guard let url = resolvedURL else { return }
        do {
            let probe = try AVAudioPlayer(contentsOf: url)
            let startAt = max(0, (probe.duration - segmentDuration) / 2)
            // Use the segment player to actually play (so we retain and stop correctly)
            playSegment(name: name, ext: ext, startAt: startAt, duration: segmentDuration, volume: volume, fadeOutDuration: fadeOutDuration)
        } catch {
            // silently ignore errors
        }
    }

    /// Play a looping audio track, useful for background music.
    /// If a player for this key already exists, it will be reused and restarted.
    func playLoop(name: String, ext: String, volume: Float = 1.0) {
        let key = name + "." + ext
        if let player = players[key] {
            player.numberOfLoops = -1
            player.volume = volume
            if !player.isPlaying {
                player.currentTime = 0
                player.play()
            }
            return
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else { return }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = volume
            player.prepareToPlay()
            players[key] = player
            player.play()
        } catch {
            // fail silently if asset is missing or can't be played
        }
    }

    /// Stop a specific audio track if it's currently playing.
    func stop(name: String, ext: String) {
        let key = name + "." + ext
        if let player = players[key] {
            player.stop()
            player.currentTime = 0
        }
    }

    /// Stop all currently playing audio.
    func stopAll() {
        for (_, player) in players {
            player.stop()
        }
    }
}

private extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var seen: Set<Element> = []
        return self.filter { seen.insert($0).inserted }
    }
}

// Supporting structures
struct ConfettiParticle {
    var position: CGPoint
    var color: Color
    var velocity: CGPoint
    var rotation: Double = 0
    var rotationSpeed: Double = Double.random(in: (-10)...10)
    var opacity: Double = 1.0
    var size: CGFloat = 8.0
    
    mutating func update() {
        position.x += velocity.x * 0.016
        position.y += velocity.y * 0.016
        velocity.y += 300 * 0.016 // gravity
        velocity.x *= 0.995 // air resistance
        rotation += rotationSpeed
        opacity = max(0, opacity - 0.005)
    }
}

struct FireworkSpark {
    var position: CGPoint
    var velocity: CGPoint
    var color: Color
    var size: CGFloat
    var opacity: Double
}

struct BirthdayMessage {
    let text: String
    let color: Color
    var position: CGPoint = .zero
    var scale: CGFloat = 0.1
    var opacity: Double = 0.0
    var finalScale: CGFloat = 1.0
    var wiggle: Bool = false
}

extension Color {
    static var random: Color {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange, .pink]
        return colors.randomElement() ?? .red
    }
}

struct ThemedBatView: View {
    let skin: BatSkin
    var body: some View {
        ZStack(alignment: .trailing) {
            switch skin {
            case .classic:
                Capsule()
                    .fill(LinearGradient(colors: [Color(red: 0.78, green: 0.58, blue: 0.36), Color(red: 0.64, green: 0.44, blue: 0.26)], startPoint: .leading, endPoint: .trailing))
                    .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1))
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [Color.brown.opacity(0.95), Color.black.opacity(0.65)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 38, height: 26)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.2), lineWidth: 1))
                    .offset(x: 0)
            case .neon:
                Capsule()
                    .fill(LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing))
                    .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                    .shadow(color: .pink.opacity(0.5), radius: 6)
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom))
                    .frame(width: 38, height: 26)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.3), lineWidth: 1))
                    .offset(x: 0)
            case .candy:
                Capsule()
                    .fill(LinearGradient(colors: [.white, .pink.opacity(0.9)], startPoint: .leading, endPoint: .trailing))
                    .overlay(Capsule().stroke(Color.pink.opacity(0.5), lineWidth: 1))
                    .overlay(
                        HStack(spacing: 0) {
                            ForEach(0..<8, id: \.self) { idx in
                                (idx % 2 == 0 ? Color.pink : Color.white).opacity(0.35)
                            }
                        }.mask(Capsule())
                    )
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [.pink, .red], startPoint: .top, endPoint: .bottom))
                    .frame(width: 38, height: 26)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.3), lineWidth: 1))
                    .offset(x: 0)
            case .galaxy:
                Capsule()
                    .fill(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                    .overlay(AngularGradient(colors: [.purple, .blue, .cyan, .pink, .purple], center: .center).mask(Capsule()).opacity(0.4))
                    .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [.black, .purple], startPoint: .top, endPoint: .bottom))
                    .frame(width: 38, height: 26)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.25), lineWidth: 1))
                    .offset(x: 0)
            case .metal:
                Capsule()
                    .fill(LinearGradient(colors: [.gray.opacity(0.9), .gray.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                    .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                    .shadow(color: .black.opacity(0.2), radius: 4)
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom))
                    .frame(width: 38, height: 26)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.3), lineWidth: 1))
                    .offset(x: 0)
            }
            // end cap
            Circle()
                .fill(LinearGradient(colors: [Color.white.opacity(0.9), Color.white.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 10, height: 10)
                .offset(x: 8)
                .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.6))
        }
    }
}

#Preview {
    ContentView(initialPinata: PinataType.classic)
}
