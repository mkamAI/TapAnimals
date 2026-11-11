import SwiftUI

// MARK: - Quiz Question

private struct QuizQuestion {
    let answer: Animal           // the animal whose sound plays
    let choices: [Animal]        // 3 choices (answer included)
}

private func generateQuestion(excluding previous: Animal?) -> QuizQuestion {
    let pool = Animal.all
    let answer = pool.filter { $0.name != previous?.name }.randomElement() ?? pool[0]
    var wrongs = pool.filter { $0.name != answer.name }.shuffled().prefix(2)
    var choices = ([answer] + wrongs).shuffled()
    return QuizQuestion(answer: answer, choices: choices)
}

// MARK: - Answer Button

private struct ChoiceButton: View {
    let animal: Animal
    let state: AnswerState
    let action: () -> Void

    enum AnswerState { case idle, correct, wrong }

    var bg: Color {
        switch state {
        case .idle:    return .white
        case .correct: return Color(red: 0.20, green: 0.80, blue: 0.45)
        case .wrong:   return Color(red: 0.92, green: 0.25, blue: 0.25)
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(animal.emoji)
                    .font(.system(size: 36))
                Text(animal.name)
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(state == .idle ? Color(red: 0.2, green: 0.2, blue: 0.25) : .white)
                Spacer()
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.08), radius: 5, x: 0, y: 2)
            .scaleEffect(state == .correct ? 1.04 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.55), value: state)
        }
        .disabled(state != .idle)
    }
}

// MARK: - Locked overlay

private struct QuizLockedView: View {
    let onUnlock: () -> Void
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("🎮")
                    .font(.system(size: 64))
                Text("Quiz is Premium")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Guess the animal from its sound!\nUnlock for unlimited rounds.")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button(action: onUnlock) {
                    Text("Unlock Full Learning Pack")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.05))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                }
                .padding(.horizontal, 36)
                .padding(.top, 6)
            }
        }
    }
}

// MARK: - Main Quiz View

struct QuizView: View {

    @ObservedObject var store: StoreKitManager
    @Binding var showPaywall: Bool

    @State private var accessGranted: Bool = false
    @State private var question: QuizQuestion = generateQuestion(excluding: nil)
    @State private var answerStates: [String: ChoiceButton.AnswerState] = [:]
    @State private var score: Int = 0
    @State private var total: Int = 0
    @State private var resultText: String = ""
    @State private var showResult: Bool = false
    @State private var nextTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.90, blue: 1.0),
                    Color(red: 0.70, green: 0.45, blue: 0.95)
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // Header
                HStack {
                    Text("🎮 Animal Quiz")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Text("⭐️ \(score)/\(total)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.90))
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 24)

                // Play sound card
                VStack(spacing: 16) {
                    Text("Which animal makes this sound?")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(red: 0.35, green: 0.15, blue: 0.60))
                        .multilineTextAlignment(.center)

                    Button {
                        HapticManager.shared.impact(.light)
                        SoundManager.shared.play(question.answer.soundFile, animalName: question.answer.name)
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "speaker.wave.3.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Color(red: 0.55, green: 0.25, blue: 0.88))
                            Text("Tap to play sound")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(Color(red: 0.55, green: 0.25, blue: 0.88))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 110)
                        .background(Color.white.opacity(0.85))
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(color: Color(red: 0.55, green: 0.25, blue: 0.88).opacity(0.20), radius: 10, x: 0, y: 4)
                    }
                }
                .padding(.horizontal, 24)

                // Result text
                if showResult {
                    Text(resultText)
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                        .padding(.top, 20)
                        .transition(.scale.combined(with: .opacity))
                }

                Spacer()

                // Choice buttons
                VStack(spacing: 12) {
                    ForEach(question.choices, id: \.name) { animal in
                        ChoiceButton(
                            animal: animal,
                            state: answerStates[animal.name] ?? .idle
                        ) {
                            handleChoice(animal)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .animation(.easeInOut(duration: 0.3), value: showResult)

            // Locked overlay
            if !store.isUnlocked && !accessGranted {
                QuizLockedView { showPaywall = true }
            }
        }
        .onAppear {
            accessGranted = store.isUnlocked
            if accessGranted {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(600))
                    SoundManager.shared.play(question.answer.soundFile, animalName: question.answer.name)
                }
            }
        }
        .onChange(of: store.isUnlocked) { unlocked in
            if unlocked { accessGranted = true }
        }
        .onDisappear {
            nextTask?.cancel()
            SoundManager.shared.stopAll()
        }
    }

    // MARK: - Logic

    private func handleChoice(_ chosen: Animal) {
        nextTask?.cancel()
        total += 1
        let correct = chosen.name == question.answer.name
        HapticManager.shared.impact(correct ? .light : .medium)

        withAnimation {
            answerStates[chosen.name] = correct ? .correct : .wrong
            if !correct {
                answerStates[question.answer.name] = .correct
            }
            resultText = correct ? "🎉 Correct!" : "❌ It was a \(question.answer.name)!"
            showResult = true
        }

        if correct {
            score += 1
            SoundManager.shared.speak("Yes! That's a \(question.answer.name)!")
        } else {
            SoundManager.shared.speak("Oops! That was a \(question.answer.name).")
        }

        nextTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(2200))
            guard !Task.isCancelled else { return }
            let prev = question.answer
            withAnimation {
                question = generateQuestion(excluding: prev)
                answerStates = [:]
                showResult = false
            }
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            SoundManager.shared.play(question.answer.soundFile, animalName: question.answer.name)
        }
    }
}

#Preview {
    QuizView(store: StoreKitManager.shared, showPaywall: .constant(false))
}
