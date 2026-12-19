import SwiftUI
import UIKit
import AudioToolbox
import AVFoundation

private enum GameColors {
    static let pink = Color(red: 0.96, green: 0.38, blue: 0.72)
    static let violet = Color(red: 0.45, green: 0.30, blue: 0.62)
    static let panel = Color(red: 0.10, green: 0.08, blue: 0.16).opacity(0.78)
}

struct ContentView: View {
    @State private var dialogue = "...Huh? Are you awake? ♡"
    @State private var expression: CharacterExpression = .resting
    @State private var affection = 85
    @State private var interactionCount = 0
    @State private var showSettings = false
    @State private var showJournal = false
    @State private var showGift = false
    @State private var musicOn = false
    @State private var vibrationOn = true
    @State private var soundOn = true
    @State private var isBreathing = false
    @State private var characterVoice = AVSpeechSynthesizer()
    @State private var showLook = false
    @AppStorage("soundEnabled") private var storedSound = true
    @AppStorage("vibrationEnabled") private var storedVibration = true

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image("RoomBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .overlay(Color.black.opacity(0.12))
                    .ignoresSafeArea()

                // Cinematic tint and subtle depth.
                LinearGradient(colors: [.black.opacity(0.30), .clear, .black.opacity(0.34)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 16)
                        .padding(.top, geo.safeAreaInsets.top + 8)

                    HStack {
                        sideMenu
                        Spacer(minLength: 0)
                        if showLook {
                            Text("Looking around…")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .padding(10)
                                .background(GameColors.panel, in: Capsule())
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 13)

                    Spacer(minLength: 0)

                    ZStack(alignment: .bottom) {
                        Ellipse()
                            .fill(.black.opacity(0.22))
                            .frame(width: geo.size.width * 0.58, height: 22)
                            .blur(radius: 9)
                            .offset(y: -5)
                        Image(expression.assetName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: min(geo.size.height * 0.53, 440))
                            .scaleEffect(expression == .stretching ? 1.02 : 1)
                            .offset(y: isBreathing ? -3 : 2)
                            .rotationEffect(.degrees(expression == .walking ? (isBreathing ? 1.2 : -1.2) : 0), anchor: .bottom)
                            .animation(.easeInOut(duration: 2.1), value: isBreathing)
                            .animation(.spring(response: 0.42, dampingFraction: 0.78), value: expression)
                            .onTapGesture { react(.tap) }
                        if expression == .surprised || expression == .awake {
                            Text(expression == .awake ? "!" : "…?")
                                .font(.system(size: 29, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.55), radius: 5)
                                .offset(x: geo.size.width * 0.27, y: -geo.size.height * 0.31)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    Spacer(minLength: 0)

                    dialogueBubble
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)

                    actionBar
                        .padding(.horizontal, 12)
                        .padding(.bottom, max(geo.safeAreaInsets.bottom, 8) + 7)
                }
                .ignoresSafeArea(edges: .top)
            }
            .ignoresSafeArea()
            .sheet(isPresented: $showSettings) {
                SettingsScreen(interactionCount: interactionCount, soundEnabled: $storedSound, vibrationEnabled: $storedVibration)
                    .presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showJournal) {
                JournalScreen(interactionCount: interactionCount)
                    .presentationDetents([.medium]).presentationDragIndicator(.visible)
            }
            .confirmationDialog("Choose a small gift", isPresented: $showGift, titleVisibility: .visible) {
                Button("A pink flower") { gift("A flower? It’s so pretty. Thank you! ♡") }
                Button("A sweet treat") { gift("You remembered my favourite treat!") }
                Button("A cute keychain") { gift("I’m putting this on my bag. Thank you!") }
                Button("Cancel", role: .cancel) { }
            }
            .onAppear {
                storedSound = soundOn
                storedVibration = vibrationOn
                withAnimation(.easeInOut(duration: 2.1).repeatForever(autoreverses: true)) { isBreathing = true }
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
    }

    private var header: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("AYHAM’S ROOM")
                    .font(.system(size: 15, weight: .black, design: .rounded)).tracking(2.1)
                Text("A COZY NIGHT… ♡")
                    .font(.system(size: 9, weight: .semibold, design: .rounded)).tracking(1.4)
                    .foregroundStyle(.white.opacity(0.72))
            }
            Spacer(minLength: 4)
            HStack(spacing: 6) {
                Image(systemName: "heart.fill").foregroundStyle(GameColors.pink)
                Text("\(affection)").font(.system(size: 14, weight: .bold, design: .rounded).monospacedDigit())
            }
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(GameColors.panel, in: Capsule())
            roundButton("book.closed") { showJournal = true }
            roundButton("gearshape.fill") { showSettings = true }
            roundButton("pause.fill") { dialogue = "Take your time. I’m right here. ♡" }
        }
        .foregroundStyle(.white)
    }

    private var sideMenu: some View {
        VStack(spacing: 8) {
            sideButton("Talk", icon: "ellipsis.bubble.fill", tint: GameColors.pink) { react(.talk) }
            sideButton("Gift", icon: "gift.fill", tint: .white) { showGift = true }
            sideButton("Kiss", icon: "heart.fill", tint: GameColors.pink) { react(.kiss) }
            sideButton(musicOn ? "Music On" : "Music", icon: "music.note", tint: .white) {
                musicOn.toggle()
                dialogue = musicOn ? "This song is lovely. Let’s listen together. ♡" : "A little quiet is nice too."
            }
        }
    }

    private var dialogueBubble: some View {
        HStack(alignment: .center, spacing: 10) {
            Circle().fill(GameColors.pink.opacity(0.20)).frame(width: 36, height: 36)
                .overlay(Image(systemName: "heart.fill").font(.system(size: 14)).foregroundStyle(GameColors.pink))
            VStack(alignment: .leading, spacing: 4) {
                Text("SARAH")
                    .font(.system(size: 9, weight: .heavy, design: .rounded)).tracking(2)
                    .foregroundStyle(GameColors.pink)
                Text(dialogue)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(dialogue)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.down").font(.system(size: 11, weight: .bold)).foregroundStyle(GameColors.pink)
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { RoundedRectangle(cornerRadius: 20, style: .continuous).fill(.ultraThinMaterial).opacity(0.88) }
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.18), lineWidth: 1))
        .shadow(color: .black.opacity(0.2), radius: 15, y: 5)
    }

    private var actionBar: some View {
        HStack(spacing: 7) {
            actionButton("Sleep", icon: "bed.double.fill", tint: .white) { react(.sleep) }
            actionButton("Talk", icon: "bubble.left.and.bubble.right.fill", tint: GameColors.pink) { react(.talk) }
            actionButton("Look", icon: "eye.fill", tint: .white) {
                showLook.toggle()
                dialogue = showLook ? "The room feels peaceful tonight, doesn’t it?" : "I’m right here. ♡"
            }
            actionButton("Stretch", icon: "figure.cooldown", tint: .purple) { react(.stretch) }
            actionButton("Walk", icon: "figure.walk", tint: .yellow) { react(.walk) }
        }
    }

    private func roundButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 14, weight: .bold))
                .frame(width: 36, height: 36)
                .background(GameColors.panel, in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.16), lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func sideButton(_ title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: icon).font(.system(size: 14, weight: .bold)).foregroundStyle(tint)
                Text(title).font(.system(size: 11, weight: .bold, design: .rounded))
            }
            .padding(.horizontal, 11).frame(height: 37)
            .background(GameColors.panel, in: Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.16), lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func actionButton(_ title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 16, weight: .bold)).foregroundStyle(tint)
                Text(title).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity).frame(height: 58)
            .background { RoundedRectangle(cornerRadius: 15, style: .continuous).fill(.ultraThinMaterial).opacity(0.84) }
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.17), lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func gift(_ line: String) {
        affection = min(100, affection + 5)
        update(line)
    }

    private func update(_ line: String) {
        interactionCount += 1
        if storedSound { AudioServicesPlaySystemSound(1104) }
        if storedVibration { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) { dialogue = line }
    }

    private func speakCharacter(_ line: String) {
        guard storedSound else { return }
        characterVoice.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: line)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.47
        utterance.pitchMultiplier = 1.08
        utterance.volume = 0.9
        characterVoice.speak(utterance)
    }

    private func react(_ action: RoomAction) {
        interactionCount += 1
        if storedSound { AudioServicesPlaySystemSound(1104) }
        if storedVibration { UIImpactFeedbackGenerator(style: action == .tap ? .medium : .light).impactOccurred() }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
            switch action {
            case .tap:
                expression = .surprised
                dialogue = ["Huh? …What are you doing? ♡", "Oh! You startled me.", "Hmm? Did you need something?"] .randomElement()!
            case .talk:
                expression = .smiling
                dialogue = ["How was your day? Tell me everything. ♡", "I’m happy you’re here.", "Stay a little longer?"] .randomElement()!
                affection = min(100, affection + 1)
            case .kiss:
                expression = .smiling
                affection = min(100, affection + 3)
                dialogue = "Aww… that was a sweet kiss. You made me smile. ♡"
                speakCharacter("Aww… that was a sweet kiss. You made me smile.")
            case .sleep:
                expression = .resting
                dialogue = "Good night… I’ll be right here. ♡"
            case .stretch:
                expression = .stretching
                dialogue = "That feels much better. I needed a stretch!"
            case .walk:
                expression = .walking
                dialogue = "I’ll be right back. Just getting some water."
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.spring()) { expression = .smiling }
                }
            }
        }
    }
}

private enum RoomAction { case tap, talk, kiss, sleep, stretch, walk }
private enum CharacterExpression {
    case resting, smiling, surprised, awake, stretching, walking
    var assetName: String {
        switch self {
        case .resting: return "Pose0"
        case .surprised: return "Pose1"
        case .awake: return "Pose2"
        case .smiling: return "Pose3"
        case .walking: return "Pose4"
        case .stretching: return "Pose8"
        }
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
                    LabeledContent("Art style", value: "2D anime visual novel")
                    LabeledContent("Character poses", value: "9 illustrated poses")
                    LabeledContent("Dialogue", value: "English")
                    LabeledContent("Character voice", value: "English text-to-speech")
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
                Text("A cozy night at home.").font(.system(size: 22, weight: .bold, design: .rounded))
                Text("Sarah has finished her workout and is spending a quiet evening with you. Talk, bring her a gift, or enjoy the music together.")
                    .font(.system(size: 15)).foregroundStyle(.secondary)
                HStack { Label("\(interactionCount) interactions", systemImage: "hand.tap"); Spacer(); Label("Chapter 01", systemImage: "book.closed") }
                    .font(.caption.weight(.semibold)).foregroundStyle(GameColors.violet)
                Spacer()
            }
            .padding(22).navigationTitle("Room Journal")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}


