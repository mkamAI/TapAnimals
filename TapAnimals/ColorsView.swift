import SwiftUI

struct ColorItem: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
    let textColor: Color
    let emoji: String
}

private let learningColors: [ColorItem] = [
    ColorItem(name: "Red",    color: Color(red: 0.95, green: 0.20, blue: 0.20), textColor: .white, emoji: "🍎"),
    ColorItem(name: "Orange", color: Color(red: 1.00, green: 0.55, blue: 0.10), textColor: .white, emoji: "🍊"),
    ColorItem(name: "Yellow", color: Color(red: 1.00, green: 0.88, blue: 0.10), textColor: Color(red: 0.5, green: 0.4, blue: 0.0), emoji: "🌟"),
    ColorItem(name: "Green",  color: Color(red: 0.18, green: 0.75, blue: 0.35), textColor: .white, emoji: "🌿"),
    ColorItem(name: "Blue",   color: Color(red: 0.15, green: 0.50, blue: 0.95), textColor: .white, emoji: "🫐"),
    ColorItem(name: "Purple", color: Color(red: 0.60, green: 0.25, blue: 0.85), textColor: .white, emoji: "🍇"),
    ColorItem(name: "Pink",   color: Color(red: 1.00, green: 0.60, blue: 0.75), textColor: Color(red: 0.6, green: 0.1, blue: 0.3), emoji: "🌸"),
    ColorItem(name: "Brown",  color: Color(red: 0.60, green: 0.35, blue: 0.18), textColor: .white, emoji: "🐻"),
    ColorItem(name: "White",  color: Color(red: 0.95, green: 0.95, blue: 0.97), textColor: Color(red: 0.3, green: 0.3, blue: 0.35), emoji: "☁️"),
    ColorItem(name: "Black",  color: Color(red: 0.15, green: 0.15, blue: 0.18), textColor: .white, emoji: "🐼"),
]

private let freeColorCount = 4

struct ColorCardView: View {
    let item: ColorItem
    var isLocked: Bool = false
    var onLockedTap: (() -> Void)? = nil
    @State private var scale: CGFloat = 1.0
    @State private var showName: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(item.color)

            VStack(spacing: 8) {
                Text(item.emoji)
                    .font(.system(size: 52))
                Text(item.name)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(item.textColor)
                    .opacity(showName ? 1.0 : 0.6)
                    .scaleEffect(showName ? 1.15 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.5), value: showName)
            }

            // Lock overlay
            if isLocked {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.black.opacity(0.45))
                VStack(spacing: 6) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.white)
                    Text(item.name)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.white.opacity(0.80))
                }
            }
        }
        .scaleEffect(scale)
        .animation(.spring(response: 0.3, dampingFraction: 0.4), value: scale)
        .onTapGesture {
            if isLocked {
                HapticManager.shared.impact(.medium)
                onLockedTap?()
            } else {
                handleTap()
            }
        }
    }

    private func handleTap() {
        HapticManager.shared.impact(.medium)
        SoundManager.shared.speak(item.name)

        scale = 1.12
        showName = true
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(250))
            scale = 1.0
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(900))
            showName = false
        }
    }
}

struct ColorsView: View {
    @ObservedObject var store: StoreKitManager
    @Binding var showPaywall: Bool
    let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 1.0, green: 0.92, blue: 0.80),
                    Color(red: 1.0, green: 0.75, blue: 0.50)
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Colors")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.55, green: 0.28, blue: 0.05))
                    .padding(.top, 60)
                    .padding(.bottom, 4)

                Text("Tap each color to learn its name!")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 0.65, green: 0.38, blue: 0.10))
                    .padding(.bottom, 18)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(Array(learningColors.enumerated()), id: \.offset) { index, item in
                            ColorCardView(
                                item: item,
                                isLocked: !store.isUnlocked && index >= freeColorCount,
                                onLockedTap: { showPaywall = true }
                            )
                            .aspectRatio(1.0, contentMode: .fit)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 32)
                }
            }
        }
    }
}

#Preview {
    ColorsView(store: StoreKitManager.shared, showPaywall: .constant(false))
}
