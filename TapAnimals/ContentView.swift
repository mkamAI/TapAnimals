import SwiftUI

// First N animals available for free before paywall appears
private let freeAnimalCount = 4

struct ContentView: View {

    @AppStorage("lastAnimalIndex") private var lastAnimalIndex: Int = 0
    @State private var selectedTab: Int = 0
    @State private var showPaywall: Bool = false
    @StateObject private var store = StoreKitManager.shared

    var body: some View {
        TabView(selection: $selectedTab) {

            // ── Animals tab (Quiz button lives here) ─────────────────
            AnimalsTabView(
                lastAnimalIndex: $lastAnimalIndex,
                isUnlocked: store.isUnlocked,
                showPaywall: $showPaywall,
                store: store
            )
            .tabItem {
                Label("Animals", systemImage: "pawprint.fill")
            }
            .tag(0)

            // ── Colors tab (4 free, rest locked) ─────────────────────
            ColorsView(store: store, showPaywall: $showPaywall)
                .tabItem {
                    Label("Colors", systemImage: "paintpalette.fill")
                }
                .tag(1)

            // ── Numbers tab (premium) ────────────────────────────────
            NumbersView(store: store, showPaywall: $showPaywall)
                .tabItem {
                    Label("Numbers", systemImage: "123.rectangle.fill")
                }
                .tag(2)

            // ── Shapes tab (premium) ─────────────────────────────────
            ShapesView(store: store, showPaywall: $showPaywall)
                .tabItem {
                    Label("Shapes", systemImage: "seal.fill")
                }
                .tag(3)

        }
        .tint(Color(red: 1.0, green: 0.50, blue: 0.10))
        .adaptiveTabStyle()
        .sheet(isPresented: $showPaywall) {
            PaywallView(store: store, isPresented: $showPaywall)
        }
    }
}

// MARK: - Animals Tab (with Quiz button overlay)

struct AnimalsTabView: View {
    @Binding var lastAnimalIndex: Int
    let isUnlocked: Bool
    @Binding var showPaywall: Bool
    @ObservedObject var store: StoreKitManager

    @State private var showQuiz: Bool = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TabView(selection: $lastAnimalIndex) {
                ForEach(Array(Animal.all.enumerated()), id: \.offset) { offset, animal in
                    AnimalCardView(
                        animal: animal,
                        index: offset,
                        total: Animal.all.count,
                        isLocked: !isUnlocked && offset >= freeAnimalCount,
                        onLockedTap: { showPaywall = true }
                    )
                    .tag(offset)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .top)
            .background(
                Animal.all[min(max(lastAnimalIndex, 0), Animal.all.count - 1)].bottomColor
                    .ignoresSafeArea()
            )
            .onChange(of: lastAnimalIndex) { newIndex in
                if !isUnlocked && newIndex >= freeAnimalCount {
                    lastAnimalIndex = freeAnimalCount - 1
                    showPaywall = true
                }
            }

            // ── Quiz button ──────────────────────────────────────────
            Button {
                HapticManager.shared.impact(.light)
                if store.isUnlocked {
                    showQuiz = true
                } else {
                    showPaywall = true
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 15, weight: .bold))
                    Text("Quiz")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.30))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
                )
            }
            .padding(.top, 56)
            .padding(.trailing, 16)
        }
        .fullScreenCover(isPresented: $showQuiz) {
            QuizFullScreenView(store: store, showPaywall: $showPaywall, isPresented: $showQuiz)
        }
    }
}

// MARK: - Quiz wrapped for full-screen presentation

struct QuizFullScreenView: View {
    @ObservedObject var store: StoreKitManager
    @Binding var showPaywall: Bool
    @Binding var isPresented: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            QuizView(store: store, showPaywall: $showPaywall)

            Button {
                isPresented = false
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.white.opacity(0.75))
                    .shadow(color: .black.opacity(0.20), radius: 4, x: 0, y: 2)
            }
            .padding(.top, 56)
            .padding(.leading, 20)
        }
    }
}

#Preview {
    ContentView()
}

// MARK: - Adaptive layout helpers (iPhone Duo / large displays)

extension View {
    /// Tab bar on compact width (folded iPhone Duo, iPhone); sidebar-capable on regular width (unfolded iPhone Duo, iPad).
    @ViewBuilder
    func adaptiveTabStyle() -> some View {
        if #available(iOS 18.0, *) {
            self.tabViewStyle(.sidebarAdaptable)
        } else {
            self
        }
    }
}
