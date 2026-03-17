import SwiftUI

// Types of Piñatas available in the app
enum PinataType: String, CaseIterable, Identifiable {
    case classic
    case unicorn
    case rocket

    var id: String { rawValue }

    // Convenience view factory for each type
    @ViewBuilder
    func view() -> some View {
        switch self {
        case .classic:
            PinataClassicView()
        case .unicorn:
            PinataUnicornView()
        case .rocket:
            PinataRocketView()
        }
    }
}

// Classic piñata (moved from ContentView)
struct PinataClassicView: View {
    let bodyColors: [Color] = [.pink, .orange, .yellow, .green, .teal, .blue, .purple]

    var body: some View {
        ZStack {
            // Body with layered fringes and highlights
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color.yellow.opacity(0.95), Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 160, height: 110)
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 4, y: 6)

                VStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        Rectangle()
                            .fill(bodyColors[i % bodyColors.count])
                            .frame(height: 110/7)
                    }
                }
                .frame(width: 160, height: 110, alignment: .top)
                .mask(RoundedRectangle(cornerRadius: 24).frame(width: 160, height: 110))

                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    .frame(width: 160, height: 110)

                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), .clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                    .frame(width: 160, height: 110)
                    .blendMode(.softLight)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
            }

            // Head with stripes, eye, and smile
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        LinearGradient(
                            colors: [.pink, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 65)
                    .shadow(color: .black.opacity(0.12), radius: 6, x: 2, y: 4)

                VStack(spacing: 0) {
                    ForEach(0..<5, id: \.self) { i in
                        Rectangle()
                            .fill(bodyColors[(i + 2) % bodyColors.count])
                            .frame(height: 65/5)
                    }
                }
                .frame(width: 80, height: 65)
                .mask(RoundedRectangle(cornerRadius: 18).frame(width: 80, height: 65))

                // Eye
                Circle()
                    .fill(Color.black)
                    .frame(width: 10, height: 10)
                    .overlay(
                        Circle()
                            .fill(Color.white)
                            .frame(width: 3, height: 3)
                            .offset(x: -2, y: -2)
                    )
                    .offset(x: -10, y: -8)

                // Smile
                Path { path in
                    let rect = CGRect(x: 20, y: 40, width: 30, height: 16)
                    path.addArc(
                        center: CGPoint(x: rect.midX, y: rect.midY),
                        radius: rect.width / 2,
                        startAngle: .degrees(200),
                        endAngle: .degrees(340),
                        clockwise: false
                    )
                }
                .stroke(Color.black, lineWidth: 2)
            }
            .offset(x: -90, y: -48)

            // Ears (uses Triangle shape defined elsewhere in the module)
            Triangle()
                .fill(
                    LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 26, height: 36)
                .rotationEffect(.degrees(-10))
                .offset(x: -115, y: -92)
            Triangle()
                .fill(
                    LinearGradient(colors: [.blue, .teal], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 22, height: 32)
                .rotationEffect(.degrees(10))
                .offset(x: -78, y: -90)

            // Legs
            HStack(spacing: 18) {
                RoundedRectangle(cornerRadius: 6).fill(Color.blue).frame(width: 10, height: 28)
                RoundedRectangle(cornerRadius: 6).fill(Color.green).frame(width: 10, height: 32)
                RoundedRectangle(cornerRadius: 6).fill(Color.orange).frame(width: 10, height: 26)
                RoundedRectangle(cornerRadius: 6).fill(Color.pink).frame(width: 10, height: 30)
            }
            .offset(y: 70)

            // Tail
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 78, y: -10))
                    path.addQuadCurve(to: CGPoint(x: 110, y: -30), control: CGPoint(x: 95, y: -40))
                }
                .stroke(Color.purple, style: StrokeStyle(lineWidth: 5, lineCap: .round))

                Circle()
                    .fill(Color.pink)
                    .frame(width: 10, height: 10)
                    .offset(x: 110, y: -30)
            }

            // Attachment ring
            Circle()
                .stroke(Color.gray.opacity(0.8), lineWidth: 3)
                .frame(width: 18, height: 18)
                .background(Circle().fill(Color.white.opacity(0.6)))
                .offset(y: -72)
        }
        .frame(width: 200, height: 180)
    }
}

// Whimsical unicorn piñata with 3D texture
struct PinataUnicornView: View {
    var body: some View {
        ZStack {
            // Body with soft, pearly texture
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(red: 0.95, green: 0.9, blue: 1.0)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 160, height: 110)
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 4, y: 6)

                // Subtle pastel bands for texture
                VStack(spacing: 0) {
                    ForEach(0..<6, id: \.self) { i in
                        Rectangle()
                            .fill([
                                Color(red: 1.0, green: 0.85, blue: 0.9),
                                Color(red: 1.0, green: 0.95, blue: 0.85),
                                Color(red: 0.9, green: 1.0, blue: 0.9),
                                Color(red: 0.85, green: 0.95, blue: 1.0),
                                Color(red: 0.95, green: 0.9, blue: 1.0),
                                Color(red: 1.0, green: 0.9, blue: 0.95)
                            ][i])
                            .opacity(0.55)
                            .frame(height: 110/6)
                    }
                }
                .frame(width: 160, height: 110, alignment: .top)
                .mask(RoundedRectangle(cornerRadius: 24).frame(width: 160, height: 110))

                // Specular highlight
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.5), .clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
                    .frame(width: 160, height: 110)
                    .blendMode(.softLight)

                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                    .frame(width: 160, height: 110)
            }

            // Head with horn and face
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.95, blue: 1.0), Color(red: 0.98, green: 0.88, blue: 1.0)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 82, height: 66)
                    .shadow(color: .black.opacity(0.12), radius: 6, x: 2, y: 4)

                // Eye
                Circle()
                    .fill(Color.black)
                    .frame(width: 10, height: 10)
                    .overlay(
                        Circle()
                            .fill(Color.white)
                            .frame(width: 3, height: 3)
                            .offset(x: -2, y: -2)
                    )
                    .offset(x: -10, y: -8)

                // Smile
                Path { path in
                    let rect = CGRect(x: 20, y: 40, width: 30, height: 16)
                    path.addArc(
                        center: CGPoint(x: rect.midX, y: rect.midY),
                        radius: rect.width / 2,
                        startAngle: .degrees(200),
                        endAngle: .degrees(340),
                        clockwise: false
                    )
                }
                .stroke(Color.black, lineWidth: 2)
            }
            .offset(x: -92, y: -50)

            // Horn
            Triangle()
                .fill(
                    LinearGradient(colors: [Color.yellow, Color.orange], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 18, height: 40)
                .overlay(Triangle().stroke(Color.white.opacity(0.4), lineWidth: 1))
                .offset(x: -118, y: -98)

            // Mane (layered colorful locks)
            Group {
                Capsule()
                    .fill(LinearGradient(colors: [.pink, .purple], startPoint: .top, endPoint: .bottom))
                    .frame(width: 22, height: 54)
                    .rotationEffect(.degrees(-18))
                    .offset(x: -70, y: -68)
                Capsule()
                    .fill(LinearGradient(colors: [.blue, .teal], startPoint: .top, endPoint: .bottom))
                    .frame(width: 18, height: 48)
                    .rotationEffect(.degrees(-8))
                    .offset(x: -62, y: -58)
                Capsule()
                    .fill(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
                    .frame(width: 16, height: 44)
                    .rotationEffect(.degrees(6))
                    .offset(x: -56, y: -54)
            }
            .shadow(color: .black.opacity(0.12), radius: 4, x: 2, y: 4)

            // Legs
            HStack(spacing: 18) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 10, height: 28)
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(colors: [.teal, .blue], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 10, height: 32)
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 10, height: 26)
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(colors: [.pink, .purple], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 10, height: 30)
            }
            .offset(y: 70)

            // Tail
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 78, y: -8))
                    path.addQuadCurve(to: CGPoint(x: 112, y: -26), control: CGPoint(x: 96, y: -40))
                }
                .stroke(Color.purple, style: StrokeStyle(lineWidth: 5, lineCap: .round))

                Circle()
                    .fill(
                        LinearGradient(colors: [.pink, .purple], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: 12, height: 12)
                    .offset(x: 112, y: -26)
            }

            // Attachment ring
            Circle()
                .stroke(Color.gray.opacity(0.8), lineWidth: 3)
                .frame(width: 18, height: 18)
                .background(Circle().fill(Color.white.opacity(0.6)))
                .offset(y: -72)
        }
        .frame(width: 210, height: 190)
    }
}

// Retro rocket piñata with metallic sheen and depth
struct PinataRocketView: View {
    var body: some View {
        ZStack {
            // Rocket body
            ZStack {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.95, green: 0.3, blue: 0.35), Color(red: 0.7, green: 0.1, blue: 0.2)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 80, height: 170)
                    .shadow(color: .black.opacity(0.18), radius: 10, x: 4, y: 8)

                // Metallic highlight band
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(colors: [Color.white.opacity(0.6), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 60, height: 140)
                    .blendMode(.softLight)

                Capsule()
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                    .frame(width: 80, height: 170)
            }
            .offset(y: -4)

            // Nose cone
            Triangle()
                .fill(
                    LinearGradient(colors: [.gray.opacity(0.9), .gray.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 50, height: 46)
                .overlay(Triangle().stroke(Color.white.opacity(0.3), lineWidth: 1))
                .offset(y: -120)

            // Fins
            Group {
                Triangle()
                    .fill(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(210))
                    .offset(x: -54, y: 20)
                Triangle()
                    .fill(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(-30))
                    .offset(x: 54, y: 20)
            }
            .shadow(color: .black.opacity(0.18), radius: 6, x: 2, y: 4)

            // Window
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(colors: [Color.white, Color.blue.opacity(0.3)], center: .center, startRadius: 2, endRadius: 24)
                    )
                    .frame(width: 42, height: 42)
                Circle()
                    .stroke(Color.white.opacity(0.8), lineWidth: 3)
                    .frame(width: 44, height: 44)
                Circle()
                    .stroke(Color.black.opacity(0.15), lineWidth: 1)
                    .frame(width: 46, height: 46)
            }
            .offset(y: -20)

            // Exhaust flame
            ZStack {
                Capsule()
                    .fill(LinearGradient(colors: [.yellow, .orange, .red], startPoint: .top, endPoint: .bottom))
                    .frame(width: 18, height: 54)
                    .offset(y: 96)
                    .shadow(color: .orange.opacity(0.4), radius: 8, x: 0, y: 4)
                Capsule()
                    .fill(LinearGradient(colors: [.white, .yellow.opacity(0.9)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 10, height: 36)
                    .offset(y: 96)
            }

            // Attachment ring
            Circle()
                .stroke(Color.gray.opacity(0.8), lineWidth: 3)
                .frame(width: 18, height: 18)
                .background(Circle().fill(Color.white.opacity(0.6)))
                .offset(y: -140)
        }
        .frame(width: 210, height: 220)
    }
}
