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

            // ── Animals tab ──────────────────────────────────────────
            AnimalsTabView(
                lastAnimalIndex: $lastAnimalIndex,
                isUnlocked: store.isUnlocked,
                showPaywall: $showPaywall
            )
            .tabItem {
                Label("Animals", systemImage: "pawprint.fill")
            }
            .tag(0)

            // ── Colors tab ───────────────────────────────────────────
            ColorsView()
                .tabItem {
                    Label("Colors", systemImage: "paintpalette.fill")
                }
                .tag(1)
        }
        .tint(Color(red: 1.0, green: 0.50, blue: 0.10))
        .sheet(isPresented: $showPaywall) {
            PaywallView(store: store, isPresented: $showPaywall)
        }
    }
}

/// The paging animal cards wrapped for the tab.
struct AnimalsTabView: View {
    @Binding var lastAnimalIndex: Int
    let isUnlocked: Bool
    @Binding var showPaywall: Bool

    var body: some View {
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
                .ignoresSafeArea()
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea(edges: .top)
        .onChange(of: lastAnimalIndex) { newIndex in
            // Snap back and show paywall if user swipes past the free animals
            if !isUnlocked && newIndex >= freeAnimalCount {
                lastAnimalIndex = freeAnimalCount - 1
                showPaywall = true
            }
        }
    }
}

#Preview {
    ContentView()
}
