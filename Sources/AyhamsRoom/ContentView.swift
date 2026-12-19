import SwiftUI
import UIKit
import AudioToolbox

private enum RoomPalette {
    static let wallTop = Color(red: 0.10, green: 0.13, blue: 0.21)
    static let wallBottom = Color(red: 0.25, green: 0.18, blue: 0.20)
    static let wood = Color(red: 0.23, green: 0.15, blue: 0.13)
    static let linen = Color(red: 0.79, green: 0.74, blue: 0.72)
    static let accent = Color(red: 0.91, green: 0.69, blue: 0.53)
}

struct ContentView: View {
    @State private var dialogue = "Hey… you’re back. I just finished my workout."
    @State private var expression: CharacterExpression = .resting
    @State private var showSettings = false
    @State private var showJournal = false
    @State private var interactionCount = 0
    @State private var cameraOffset: CGSize = .zero
    @State private var isBreathing = false
    @State private var showTapHint = true
    @AppStorage("soundEnabled") private var soundEnabled = true
    @AppStorage("vibrationEnabled") private var vibrationEnabled = true
    @State private var affection = 72

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                BedroomScene(cameraOffset: cameraOffset)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 12)
                        .onChanged { value in
                            let limit: CGFloat = 24
                            cameraOffset = CGSize(width: min(max(value.translation.width * 0.12, -limit), limit),
                                                  height: min(max(value.translation.height * 0.08, -limit), limit))
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) { cameraOffset = .zero }
                        })

                // Soft cinematic vignette and warm bedside light.
                RadialGradient(colors: [.clear, .black.opacity(0.40)], center: .center, startRadius: 120, endRadius: 520)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    topBar
                    Spacer(minLength: 8)

                    ZStack(alignment: .bottom) {
                        BedCharacterStage(expression: expression, isBreathing: isBreathing)
                            .frame(height: min(geometry.size.height * 0.47, 390))
                            .contentShape(Rectangle())
                            .onTapGesture {
                                showTapHint = false
                                respond(to: .gentleTap)
                            }

                        if showTapHint {
                            Text("TAP TO CHECK ON HER")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2.1)
                                .foregroundStyle(.white.opacity(0.78))
                                .padding(.horizontal, 13).padding(.vertical, 8)
                                .background(.black.opacity(0.25), in: Capsule())
                                .padding(.bottom, 4)
                                .allowsHitTesting(false)
                        }
                    }

                    Spacer(minLength: 10)
                    dialoguePanel
                    actionBar
                }
                .padding(.top, geometry.safeAreaInsets.top + 8)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom, 10) + 8)
                .padding(.horizontal, 18)

            }
            .ignoresSafeArea()
            .sheet(isPresented: $showSettings) {
                SettingsScreen(interactionCount: interactionCount, soundEnabled: $soundEnabled, vibrationEnabled: $vibrationEnabled)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showJournal) {
                JournalScreen(interactionCount: interactionCount)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2.3).repeatForever(autoreverses: true)) { isBreathing = true }
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
    }

    private var topBar: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("AYHAM’S ROOM")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(2.5)
                Text("HOME  ·  AFTER THE WORKOUT")
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.62))
            }
            HStack(spacing: 5) {
                Image(systemName: "heart.fill").foregroundStyle(Color.pink)
                Text("\(affection)%").font(.system(size: 11, weight: .bold, design: .rounded).monospacedDigit())
            }
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(.black.opacity(0.24), in: Capsule())
            Spacer(minLength: 4)
            Text(Date.now.formatted(date: .omitted, time: .shortened))
                .font(.system(size: 11, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(.white.opacity(0.75))
                .padding(.horizontal, 11).padding(.vertical, 9)
                .background(.black.opacity(0.22), in: Capsule())
            Button { showJournal = true } label: {
                Image(systemName: "book.closed")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 37, height: 37)
                    .background(.black.opacity(0.25), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.12), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Journal")
            Button { showSettings = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 37, height: 37)
                    .background(.black.opacity(0.25), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.12), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .foregroundStyle(.white)
    }

    private var dialoguePanel: some View {
        HStack(alignment: .top, spacing: 11) {
            ZStack {
                Circle().fill(RoomPalette.accent.opacity(0.20)).frame(width: 34, height: 34)
                Image(systemName: "quote.opening").font(.system(size: 13, weight: .bold)).foregroundStyle(RoomPalette.accent)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text("HER")
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .tracking(1.8)
                    .foregroundStyle(RoomPalette.accent)
                Text(dialogue)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(dialogue)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.ultraThinMaterial).opacity(0.82) }
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(.white.opacity(0.12), lineWidth: 1))
    }

    private var actionBar: some View {
        HStack(spacing: 9) {
            actionButton("Wake her", symbol: "sun.max.fill", tint: .orange) { respond(to: .wake) }
            actionButton("Say hello", symbol: "bubble.left.fill", tint: .cyan) { respond(to: .hello) }
            actionButton("Water", symbol: "drop.fill", tint: .mint) { respond(to: .water) }
            actionButton("Stretch", symbol: "figure.cooldown", tint: .purple) { respond(to: .stretch) }
            actionButton("Walk", symbol: "figure.walk", tint: .yellow) { respond(to: .walk) }
        }
        .padding(.top, 12)
    }

    private func actionButton(_ title: String, symbol: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Image(systemName: symbol).font(.system(size: 17, weight: .semibold)).foregroundStyle(tint)
                Text(title).font(.system(size: 10, weight: .semibold, design: .rounded)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity).frame(height: 61)
            .background { RoundedRectangle(cornerRadius: 15, style: .continuous).fill(.ultraThinMaterial).opacity(0.72) }
            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(.white.opacity(0.10), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func respond(to action: RoomAction) {
        interactionCount += 1
        if soundEnabled { AudioServicesPlaySystemSound(1104) }
        if vibrationEnabled { UIImpactFeedbackGenerator(style: action == .wake ? .medium : .light).impactOccurred() }
        if action == .hello || action == .water { affection = min(100, affection + 2) }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
            switch action {
            case .gentleTap:
                expression = .surprised
                dialogue = ["Hmm? Did you need something?", "Oh, hey. I was resting for a minute.", "You startled me! Everything okay?"] .randomElement()!
            case .wake:
                expression = .awake
                dialogue = ["Okay, okay… I'm awake!", "Just a little longer? Please?", "I’m up. Let me fix my hair first."] .randomElement()!
            case .hello:
                expression = .smiling
                dialogue = ["Hey, welcome home!", "How was your day?", "Come sit with me for a while."] .randomElement()!
            case .water:
                expression = .smiling
                dialogue = ["Water would be perfect, thank you.", "You always remember. Thanks!", "That workout made me so thirsty."] .randomElement()!
            case .stretch:
                expression = .stretching
                dialogue = ["A good stretch feels amazing.", "My workout was tougher than I expected.", "Give me a second to loosen up."] .randomElement()!
            case .walk:
                expression = .walking
                dialogue = ["I’ll grab my water bottle.", "Just taking a few steps.", "Coming right over!"] .randomElement()!
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { expression = .smiling }
                }
            }
        }
    }
}

private enum RoomAction { case gentleTap, wake, hello, water, stretch, walk }
private enum CharacterExpression {
    case resting, awake, smiling, surprised, stretching, walking
    var assetName: String {
        switch self {
        case .resting: return "Pose0"
        case .awake: return "Pose2"
        case .smiling: return "Pose3"
        case .surprised: return "Pose1"
        case .stretching: return "Pose8"
        case .walking: return "Pose4"
        }
    }
}

private struct BedroomScene: View {
    let cameraOffset: CGSize

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                LinearGradient(colors: [RoomPalette.wallTop, RoomPalette.wallBottom, Color(red: 0.10, green: 0.09, blue: 0.13)], startPoint: .top, endPoint: .bottom)

                // Window and night sky.
                RoundedRectangle(cornerRadius: 7)
                    .fill(Color(red: 0.06, green: 0.10, blue: 0.18))
                    .frame(width: w * 0.43, height: h * 0.27)
                    .overlay {
                        ZStack {
                            LinearGradient(colors: [Color(red: 0.10, green: 0.16, blue: 0.27), Color(red: 0.23, green: 0.17, blue: 0.25)], startPoint: .top, endPoint: .bottom)
                            Circle().fill(Color(red: 0.95, green: 0.85, blue: 0.70)).frame(width: 31).blur(radius: 1).offset(x: 48, y: -25)
                            ForEach(0..<14, id: \.self) { i in
                                Circle().fill(.white.opacity(i.isMultiple(of: 3) ? 0.75 : 0.35)).frame(width: 2, height: 2)
                                    .offset(x: CGFloat((i * 37) % 120) - 60, y: CGFloat((i * 23) % 75) - 38)
                            }
                            HStack(spacing: 0) { Rectangle().fill(.black.opacity(0.25)).frame(width: 3); Spacer(); Rectangle().fill(.black.opacity(0.25)).frame(width: 3) }
                            Rectangle().fill(.black.opacity(0.30)).frame(height: 4)
                        }.clipShape(RoundedRectangle(cornerRadius: 5))
                    }
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color(red: 0.35, green: 0.25, blue: 0.23), lineWidth: 8))
                    .position(x: w * 0.50 + cameraOffset.width * 0.25, y: h * 0.24 + cameraOffset.height * 0.2)

                // Headboard.
                RoundedRectangle(cornerRadius: 22)
                    .fill(LinearGradient(colors: [Color(red: 0.32, green: 0.23, blue: 0.23), RoomPalette.wood], startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.91, height: h * 0.23)
                    .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 2).padding(.horizontal, 18).padding(.top, 12) }
                    .position(x: w * 0.5 + cameraOffset.width * 0.65, y: h * 0.55 + cameraOffset.height * 0.35)

                // Bed frame and mattress.
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(red: 0.19, green: 0.13, blue: 0.13))
                    .frame(width: w * 1.08, height: h * 0.42)
                    .position(x: w * 0.5, y: h * 0.80 + cameraOffset.height * 0.55)
                RoundedRectangle(cornerRadius: 24)
                    .fill(LinearGradient(colors: [Color(red: 0.88, green: 0.83, blue: 0.79), RoomPalette.linen], startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 1.02, height: h * 0.35)
                    .overlay(alignment: .top) {
                        RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.32), lineWidth: 1).padding(8)
                    }
                    .position(x: w * 0.5, y: h * 0.76 + cameraOffset.height * 0.55)

                HStack(spacing: w * 0.17) {
                    pillow
                    pillow
                }
                .position(x: w * 0.5, y: h * 0.62 + cameraOffset.height * 0.4)

                // Bedside furniture and warm lamp.
                Group {
                RoundedRectangle(cornerRadius: 8).fill(RoomPalette.wood).frame(width: w * 0.19, height: h * 0.19)
                    .position(x: w * 0.09, y: h * 0.66)
                RoundedRectangle(cornerRadius: 5).fill(Color(red: 0.30, green: 0.20, blue: 0.17)).frame(width: w * 0.16, height: 8)
                    .position(x: w * 0.09, y: h * 0.60)
                LampView().frame(width: 54, height: 86).position(x: w * 0.09, y: h * 0.52)
                Circle().fill(Color.orange.opacity(0.16)).frame(width: 180).blur(radius: 35).position(x: w * 0.12, y: h * 0.50)
                }

                // Floor strip.
                Rectangle().fill(Color.black.opacity(0.22)).frame(height: h * 0.13).position(x: w * 0.5, y: h * 0.96)
            }
            .offset(x: cameraOffset.width * 0.25, y: cameraOffset.height * 0.20)
            .animation(.easeOut(duration: 0.18), value: cameraOffset)
        }
    }

    private var pillow: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(LinearGradient(colors: [.white, Color(red: 0.78, green: 0.73, blue: 0.71)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: 95, height: 54)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.65), lineWidth: 1))
            .shadow(color: .black.opacity(0.12), radius: 5, y: 3)
    }
}

private struct LampView: View {
    var body: some View {
        VStack(spacing: 0) {
            Trapezoid().fill(Color(red: 0.87, green: 0.72, blue: 0.53)).frame(width: 42, height: 34)
                .shadow(color: .orange.opacity(0.2), radius: 12)
            Rectangle().fill(Color(red: 0.55, green: 0.40, blue: 0.30)).frame(width: 4, height: 32)
            Ellipse().fill(Color(red: 0.42, green: 0.29, blue: 0.23)).frame(width: 32, height: 8)
        }
    }
}

private struct Trapezoid: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.width * 0.18, y: 0))
            p.addLine(to: CGPoint(x: rect.width * 0.82, y: 0))
            p.addLine(to: CGPoint(x: rect.width, y: rect.height))
            p.addLine(to: CGPoint(x: 0, y: rect.height))
            p.closeSubpath()
        }
    }
}

private struct BedCharacterStage: View {
    let expression: CharacterExpression
    let isBreathing: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .center) {
                Ellipse().fill(Color.black.opacity(0.15)).frame(width: geo.size.width * 0.93, height: 24).offset(y: geo.size.height * 0.38)
                Image(expression.assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width * 1.04, height: geo.size.height * 0.98)
                    .blendMode(.screen)
                    .scaleEffect(expression == .stretching ? 1.025 : (expression == .walking ? 0.99 : 1.0))
                    .rotationEffect(.degrees(expression == .walking ? (isBreathing ? 1.4 : -1.4) : 0), anchor: .bottom)
                    .offset(y: isBreathing ? -2 : 2)
                    .animation(.easeInOut(duration: 2.3), value: isBreathing)
                    .animation(.spring(response: 0.42, dampingFraction: 0.75), value: expression)

                if expression == .awake || expression == .surprised {
                    Text(expression == .awake ? "!" : "…?")
                        .font(.system(size: 25, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.4), radius: 5)
                        .offset(x: geo.size.width * 0.35, y: -geo.size.height * 0.29)
                        .transition(.scale.combined(with: .opacity))
                } else if expression == .smiling {
                    Image(systemName: "sparkles")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundStyle(RoomPalette.accent)
                        .offset(x: geo.size.width * 0.36, y: -geo.size.height * 0.27)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityLabel("Adult anime character resting on the bed after a workout")
    }
}

private struct SettingsScreen: View {
    let interactionCount: Int
    @Binding var soundEnabled: Bool
    @Binding var vibrationEnabled: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Experience") {
                    Toggle("Sound effects", isOn: $soundEnabled)
                    Toggle("Haptic feedback", isOn: $vibrationEnabled)
                }
                Section("Game information") {
                    LabeledContent("Interactions", value: "\(interactionCount)")
                    LabeledContent("Art style", value: "2D anime sprite poses")
                    LabeledContent("Character poses", value: "9 illustrated poses")
                    LabeledContent("Camera", value: "First-person inspired")
                    LabeledContent("Dialogue", value: "English")
                }
                Section {
                    Text("Ayham’s Room is a lightweight, single-room 2D character game. The character uses a nine-pose sprite atlas for pose changes, with SwiftUI motion effects. Drag to look around, tap her, or use the action buttons.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}

private struct JournalScreen: View {
    let interactionCount: Int
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("A calm evening at home.")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text("She has finished her workout and is taking a short break. Check in, say hello, or bring her some water.")
                    .font(.system(size: 15)).foregroundStyle(.secondary)
                HStack {
                    Label("\(interactionCount) interactions", systemImage: "hand.tap")
                    Spacer()
                    Label("Chapter 01", systemImage: "book.closed")
                }
                .font(.caption.weight(.semibold)).foregroundStyle(RoomPalette.accent)
                Spacer()
            }
            .padding(22)
            .navigationTitle("Room Journal")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}


