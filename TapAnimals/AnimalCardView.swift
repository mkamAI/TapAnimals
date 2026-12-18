import SwiftUI

struct AnimalCardView: View {

    let animal: Animal
    let index: Int
    let total: Int
    var isLocked: Bool = false
    var onLockedTap: (() -> Void)? = nil

    @State private var bounceScale: CGFloat = 1.0
    @State private var showSoundLabel: Bool = false
    @State private var showNamePop: Bool = false
    @State private var hasBeenTapped: Bool = false

    @State private var bounceTask: Task<Void, Never>?
    @State private var labelTask: Task<Void, Never>?
    @State private var speakTask: Task<Void, Never>?
    @State private var factTask: Task<Void, Never>?
    @State private var showFact: Bool = false

    // Short landscape windows (folded iPhone Duo / iPhone on its side) get a tighter layout
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var isCompactHeight: Bool { verticalSizeClass == .compact }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [animal.topColor, animal.bottomColor]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Counter pill
                Text("\(index + 1) of \(total)")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 18)
                    .padding(.vertical, isCompactHeight ? 5 : 8)
                    .background(Capsule().fill(Color.white.opacity(0.25)))
                    .padding(.bottom, isCompactHeight ? 6 : 12)

                // "Tap to learn!" nudge — visible only before first tap
                Text("Tap to learn!")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.80))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.white.opacity(0.20)))
                    .opacity(hasBeenTapped ? 0 : 1)
                    .animation(.easeOut(duration: 0.4), value: hasBeenTapped)
                    .padding(.bottom, isCompactHeight ? 4 : 10)

                // Animal emoji
                Text(animal.emoji)
                    .font(.system(size: isCompactHeight ? 96 : 150))
                    .scaleEffect(bounceScale)
                    .animation(.spring(response: 0.3, dampingFraction: 0.4), value: bounceScale)
                    .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 5)

                // Animal name — pops on tap
                Text(animal.name)
                    .font(.system(size: isCompactHeight ? 40 : 52, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                    .scaleEffect(showNamePop ? 1.12 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.5), value: showNamePop)
                    .padding(.top, isCompactHeight ? 4 : 14)

                // Sound label (e.g. "Woof!")
                Text(animal.soundLabel)
                    .font(.system(size: isCompactHeight ? 26 : 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.90))
                    .padding(.top, isCompactHeight ? 2 : 6)
                    .opacity(showSoundLabel ? 1.0 : 0.0)
                    .scaleEffect(showSoundLabel ? 1.0 : 0.5)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: showSoundLabel)

                // Fun fact bubble (premium — only shows when not locked)
                if !isLocked {
                    Text("💡 \(animal.fact)")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.black.opacity(0.25))
                        )
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        .opacity(showFact ? 1.0 : 0.0)
                        .scaleEffect(showFact ? 1.0 : 0.85)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: showFact)
                }

                Spacer()

                // Swipe hint
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                    Text("Swipe to explore")
                    Image(systemName: "chevron.right")
                }
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.55))
                .padding(.bottom, isCompactHeight ? 10 : 32)
            }
        }
        .contentShape(Rectangle())
        .overlay {
            if isLocked {
                ZStack {
                    Color.black.opacity(0.45).ignoresSafeArea()
                    VStack(spacing: 16) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                        Text("Unlock All Animals")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("Tap to continue learning!")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.85))
                    }
                }
            }
        }
        .onAppear {
            HapticManager.shared.prepare(.medium)
        }
        .onDisappear {
            bounceTask?.cancel()
            labelTask?.cancel()
            speakTask?.cancel()
            factTask?.cancel()
            showFact = false
            SoundManager.shared.stopAll()
        }
        .simultaneousGesture(TapGesture().onEnded { handleTap() })
    }

    private func handleTap() {
        // If this card is locked, show the paywall instead
        if isLocked {
            HapticManager.shared.impact(.medium)
            onLockedTap?()
            return
        }

        hasBeenTapped = true

        // 1. Haptic
        HapticManager.shared.impact(.medium)

        // 2. Animal sound
        SoundManager.shared.play(animal.soundFile, animalName: animal.name)

        // 3. Bounce
        bounceTask?.cancel()
        bounceTask = Task { @MainActor in
            bounceScale = 1.35
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            bounceScale = 1.0
        }

        // 4. Name pop
        showNamePop = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(200))
            showNamePop = false
        }

        // 5. Sound label pop
        labelTask?.cancel()
        showSoundLabel = true
        labelTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1400))
            guard !Task.isCancelled else { return }
            showSoundLabel = false
        }

        // 6. Voice says the name after ~1.8 seconds
        speakTask?.cancel()
        speakTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1800))
            guard !Task.isCancelled else { return }
            SoundManager.shared.speak("This is a \(animal.name)!")
        }

        // 7. Fun fact appears and is spoken after ~3.5 seconds (premium: only when unlocked)
        if !isLocked {
            factTask?.cancel()
            showFact = false
            factTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(3500))
                guard !Task.isCancelled else { return }
                showFact = true
                SoundManager.shared.speak(animal.fact)
                try? await Task.sleep(for: .milliseconds(6000))
                guard !Task.isCancelled else { return }
                withAnimation { showFact = false }
            }
        }
    }
}

#Preview {
    AnimalCardView(animal: Animal.all[0], index: 0, total: Animal.all.count)
}
