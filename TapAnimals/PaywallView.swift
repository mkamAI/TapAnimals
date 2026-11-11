import SwiftUI

struct PaywallView: View {

    @ObservedObject var store: StoreKitManager
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.55, blue: 0.10),
                    Color(red: 0.85, green: 0.25, blue: 0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Animal emojis
                Text("🐘 🦁 🐸 🦒")
                    .font(.system(size: 52))
                    .padding(.bottom, 20)

                // Headline
                Text("Full Learning Pack")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Text("Unlock everything your toddler needs\nto learn animals, numbers & shapes!")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 12)

                // Feature list
                VStack(alignment: .leading, spacing: 14) {
                    featureRow("🐾", "All 20 animals with authentic sounds")
                    featureRow("🎨", "All 10 colors — unlock 6 more!")
                    featureRow("💡", "Fun animal facts after every sound")
                    featureRow("🔢", "Numbers 1–10 with counting animals")
                    featureRow("🔷", "8 shapes — circles, stars & more")
                    featureRow("🎮", "Guess the Animal quiz game")
                    featureRow("♾️", "One-time purchase, no subscription")
                }
                .padding(.horizontal, 40)
                .padding(.top, 28)

                Spacer()

                // Error message
                if let error = store.errorMessage {
                    Text(error)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 8)
                }

                // Purchase button
                Button {
                    Task { await store.purchase() }
                } label: {
                    ZStack {
                        if store.isPurchasing {
                            ProgressView()
                                .tint(Color(red: 1.0, green: 0.50, blue: 0.10))
                                .scaleEffect(1.2)
                        } else {
                            Text(priceButtonLabel)
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.05))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 28)
                .disabled(store.isPurchasing)

                // Restore purchases
                Button {
                    Task { await store.restore() }
                } label: {
                    Text("Restore Purchase")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.80))
                }
                .padding(.top, 14)

                // Maybe later
                Button {
                    isPresented = false
                } label: {
                    Text("Maybe Later")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.55))
                }
                .padding(.top, 10)
                .padding(.bottom, 44)
            }
        }
        .onChange(of: store.isUnlocked) { unlocked in
            if unlocked { isPresented = false }
        }
    }

    // MARK: - Helpers

    private var priceButtonLabel: String {
        if let product = store.product {
            return "Unlock for \(product.displayPrice)"
        }
        return "Unlock Full Learning Pack"
    }

    private func featureRow(_ emoji: String, _ text: String) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Text(emoji)
                .font(.system(size: 24))
                .frame(width: 34)
            Text(text)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white)
            Spacer()
        }
    }
}

#Preview {
    PaywallView(store: StoreKitManager.shared, isPresented: .constant(true))
}
