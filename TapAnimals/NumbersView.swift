import SwiftUI

// MARK: - Model

private struct NumberItem: Identifiable {
    let id = UUID()
    let number: Int
    let emoji: String
    let color: Color
    let textColor: Color
    let word: String
}

private let numberItems: [NumberItem] = [
    NumberItem(number: 1,  emoji: "🐶", color: Color(red: 1.0,  green: 0.80, blue: 0.30), textColor: .white,                                     word: "One"),
    NumberItem(number: 2,  emoji: "🐱", color: Color(red: 0.85, green: 0.70, blue: 1.0),  textColor: .white,                                     word: "Two"),
    NumberItem(number: 3,  emoji: "🐮", color: Color(red: 0.30, green: 0.80, blue: 0.50), textColor: .white,                                     word: "Three"),
    NumberItem(number: 4,  emoji: "🦁", color: Color(red: 1.0,  green: 0.65, blue: 0.15), textColor: .white,                                     word: "Four"),
    NumberItem(number: 5,  emoji: "🐘", color: Color(red: 0.55, green: 0.75, blue: 0.95), textColor: .white,                                     word: "Five"),
    NumberItem(number: 6,  emoji: "🐸", color: Color(red: 0.25, green: 0.78, blue: 0.45), textColor: .white,                                     word: "Six"),
    NumberItem(number: 7,  emoji: "🐯", color: Color(red: 1.0,  green: 0.55, blue: 0.10), textColor: .white,                                     word: "Seven"),
    NumberItem(number: 8,  emoji: "🐧", color: Color(red: 0.30, green: 0.55, blue: 0.90), textColor: .white,                                     word: "Eight"),
    NumberItem(number: 9,  emoji: "🐰", color: Color(red: 1.0,  green: 0.75, blue: 0.85), textColor: Color(red: 0.6, green: 0.1, blue: 0.3),    word: "Nine"),
    NumberItem(number: 10, emoji: "🐠", color: Color(red: 0.10, green: 0.72, blue: 0.92), textColor: .white,                                     word: "Ten"),
]

// MARK: - Card

private struct NumberCardView: View {
    let item: NumberItem
    var onTap: () -> Void = {}
    @State private var scale: CGFloat = 1.0
    @State private var showWord: Bool = false
    @State private var emojiCount: Int = 0

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(item.color)
                .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)

            VStack(spacing: 6) {
                // Big number
                Text("\(item.number)")
                    .font(.system(size: 56, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                // Word
                Text(item.word)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(item.textColor.opacity(0.9))
                    .opacity(showWord ? 1.0 : 0.6)
                    .scaleEffect(showWord ? 1.15 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.5), value: showWord)

                // Emoji row (count = item.number, max 5 shown per row)
                let clamped = min(emojiCount, item.number)
                if clamped > 0 {
                    let rows = (clamped + 4) / 5
                    VStack(spacing: 2) {
                        ForEach(0..<rows, id: \.self) { row in
                            HStack(spacing: 2) {
                                let start = row * 5
                                let end   = min(start + 5, clamped)
                                ForEach(start..<end, id: \.self) { _ in
                                    Text(item.emoji)
                                        .font(.system(size: 18))
                                }
                            }
                        }
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(10)
        }
        .scaleEffect(scale)
        .animation(.spring(response: 0.3, dampingFraction: 0.45), value: scale)
        .onTapGesture { handleTap() }
    }

    private func handleTap() {
        onTap()
        HapticManager.shared.impact(.medium)
        SoundManager.shared.speak("\(item.number). \(item.word).")

        scale = 1.10
        showWord = true
        withAnimation(.easeInOut(duration: 0.4)) { emojiCount = item.number }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(240))
            scale = 1.0
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(1600))
            showWord = false
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(3000))
            withAnimation { emojiCount = 0 }
        }
    }
}

// MARK: - Locked overlay

private struct NumbersLockedView: View {
    let onUnlock: () -> Void
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("🔢")
                    .font(.system(size: 64))
                Text("Numbers is Premium")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Unlock to count 1–10 with fun\nanimal friends and counting sounds!")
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

// MARK: - Main View

struct NumbersView: View {
    @ObservedObject var store: StoreKitManager
    @Binding var showPaywall: Bool

    @AppStorage("numbersTapCount") private var tapCount: Int = 0
    private static let freeTapLimit = 3

    private var isLocked: Bool {
        !store.isUnlocked && tapCount >= Self.freeTapLimit
    }

    let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.88, blue: 1.0),
                    Color(red: 0.70, green: 0.50, blue: 0.95)
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Numbers")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 60)
                    .padding(.bottom, 4)

                Text("Tap each number to count!")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 18)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(numberItems) { item in
                            NumberCardView(item: item, onTap: {
                                if !store.isUnlocked { tapCount += 1 }
                            })
                            .aspectRatio(1.0, contentMode: .fit)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 32)
                }
            }

            if isLocked {
                NumbersLockedView { showPaywall = true }
            }
        }
    }
}

#Preview {
    NumbersView(store: StoreKitManager.shared, showPaywall: .constant(false))
}
