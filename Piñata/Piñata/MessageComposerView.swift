import SwiftUI

struct MessageComposerView: View {
    let selectedPinata: PinataType
    @State private var messages: [String] = [""]
    @FocusState private var focusedField: Int?
    @AppStorage("darkModeEnabled") private var darkModeEnabled: Bool = false
    @State private var stars: [Star] = []

    private var sanitizedMessages: [String] {
        messages
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        ZStack {
            // Background gradient to match app vibe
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

            ScrollView {
                VStack(spacing: 20) {
                    // Preview card
                    ZStack {
                        RoundedRectangle(cornerRadius: 28)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 28)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 8)

                        VStack(spacing: 10) {
                            selectedPinata.view()
                                .frame(maxHeight: 180)
                                .padding(.top, 10)

                            Text("Create messages that will burst out!")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .shadow(color: darkModeEnabled ? Color.purple.opacity(0.6) : .clear, radius: darkModeEnabled ? 10 : 0)
                                .padding(.bottom, 8)
                        }
                        .padding(.vertical, 8)
                    }
                    .frame(maxWidth: 360)
                    .padding(.horizontal)

                    // Messages editor card
                    ZStack {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 22)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Your Messages")
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(sanitizedMessages.count)/6")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                            .padding(.bottom, 4)

                            ForEach(Array(messages.enumerated()), id: \.offset) { idx, _ in
                                messageRow(index: idx)
                            }

                            Button {
                                addMessage()
                            } label: {
                                Label("Add Message", systemImage: "plus")
                                    .font(.headline)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule().fill(Color.white.opacity(0.2))
                                    )
                                    .overlay(
                                        Capsule().stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
                                    .foregroundStyle(.white)
                            }
                            .disabled(messages.count >= 6)
                            .opacity(messages.count >= 6 ? 0.5 : 1.0)
                            .padding(.top, 6)
                        }
                        .padding(16)
                    }
                    .frame(maxWidth: 360)
                    .padding(.horizontal)

                    // Start button
                    NavigationLink {
                        ContentView(initialPinata: selectedPinata, initialMessageTexts: sanitizedMessages)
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
                            .foregroundStyle(.white)
                    }
                    .disabled(sanitizedMessages.isEmpty)
                    .opacity(sanitizedMessages.isEmpty ? 0.5 : 1)
                    .padding(.top, 4)
                    .simultaneousGesture(TapGesture().onEnded { focusedField = nil })
                    .simultaneousGesture(TapGesture().onEnded {
                        SoundManager.shared.stop(name: "Menu", ext: "mp3")
                    })
                }
                .padding(.vertical, 20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationTitle("Compose")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                    SoundManager.shared.play(name: "button_tap", ext: "wav")
                }
            }
        }
        .onAppear {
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
            focusedField = 0
            // Ensure menu ambience while composing
            SoundManager.shared.playLoop(name: "Menu", ext: "mp3", volume: 0.7)
        }
        .preferredColorScheme(darkModeEnabled ? .dark : .light)
    }

    @ViewBuilder
    private func messageRow(index idx: Int) -> some View {
        HStack(alignment: .center, spacing: 8) {
            TextField("Message \(idx + 1)", text: Binding(
                get: { messages[idx] },
                set: { newValue in
                    let trimmed = String(newValue.prefix(60))
                    messages[idx] = trimmed
                }
            ))
            .textFieldStyle(.roundedBorder)
            .focused($focusedField, equals: idx)
            .submitLabel(.next)
            .onSubmit {
                // Move focus forward
                let nextIndex = min(idx + 1, messages.count - 1)
                focusedField = nextIndex
            }

            if messages.count > 1 {
                Button(role: .destructive) {
                    withAnimation {
                        messages.remove(at: idx)
                        if messages.isEmpty { messages = [""] }
                    }
                    SoundManager.shared.play(name: "button_tap", ext: "wav")
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(Circle().fill(Color.red.opacity(0.6)))
                }
                .accessibilityLabel("Delete message \(idx + 1)")
            }
        }
    }

    private func addMessage() {
        guard messages.count < 6 else { return }
        withAnimation {
            messages.append("")
            focusedField = messages.count - 1
        }
        SoundManager.shared.play(name: "button_tap", ext: "wav")
    }
}

#Preview {
    NavigationStack {
        MessageComposerView(selectedPinata: .classic)
    }
}
